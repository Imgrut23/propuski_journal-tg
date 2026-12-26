import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show compute;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:pointycastle/export.dart';

/// Лекции с сайта: `lectures/index.bin` (зашифрованный список) и
/// `lectures/blobs/<хэш>.bin` (зашифрованные файлы). Формат тот же, что делает
/// tools/lectures_encrypt.py: AES-256-GCM, первые 12 байт — nonce, в конце тег.
/// Ключ — cfg/libKey (base64url, 43 символа), его задаёт админ на сайте.

class LectureNode {
  const LectureNode({
    required this.id,
    required this.name,
    required this.isDir,
    required this.parent,
    this.size = 0,
    this.mime = '',
    this.time = 0,
    this.blob = '',
    this.pdf = '',
  });

  final String id;
  final String name;
  final bool isDir;
  final String parent;
  final int size;
  final String mime;

  /// Время изменения, мс с 1970 (0 — неизвестно).
  final int time;
  final String blob;

  /// PDF-копия презентации (делает tools/lectures_convert.py).
  final String pdf;

  String get ext {
    final i = name.lastIndexOf('.');
    if (i < 0 || i == name.length - 1) return '';
    return name.substring(i).toLowerCase();
  }

  bool get isSlides => !isDir && (ext == '.ppt' || ext == '.pptx');

  bool get isPdf => !isDir && (ext == '.pdf' || mime.contains('pdf'));
}

/// Нет ключа или он не подходит.
class LecturesKeyError implements Exception {
  const LecturesKeyError({required this.missing});
  final bool missing;

  @override
  String toString() => missing ? 'Ключ лекций не задан' : 'Ключ лекций не подходит';
}

/// Сервер ответил кодом, отличным от 200.
class LecturesHttpError implements Exception {
  const LecturesHttpError(this.code);
  final int code;

  @override
  String toString() => 'HTTP $code';
}

class _DecryptArgs {
  const _DecryptArgs(this.key, this.data);
  final Uint8List key;
  final Uint8List data;
}

Uint8List _unb64u(String s) {
  var t = s.trim().replaceAll('-', '+').replaceAll('_', '/');
  while (t.length % 4 != 0) {
    t += '=';
  }
  return base64.decode(t);
}

// Работает в отдельном изоляте: файлы бывают в несколько МБ.
Uint8List _decryptSync(_DecryptArgs a) {
  final iv = Uint8List.sublistView(a.data, 0, 12);
  final body = Uint8List.sublistView(a.data, 12);
  final cipher = GCMBlockCipher(AESEngine())
    ..init(
      false,
      AEADParameters(KeyParameter(a.key), 128, iv, Uint8List(0)),
    );
  return cipher.process(body);
}

class LecturesService {
  LecturesService(this.keyB64);

  static const String base =
      'https://imgrut23.github.io/propuski_journal-tg/lectures/';

  final String keyB64;
  List<LectureNode>? _list;

  Future<Directory> _dir() async {
    final root = await getApplicationSupportDirectory();
    final d = Directory('${root.path}/lectures');
    if (!await d.exists()) await d.create(recursive: true);
    return d;
  }

  Future<Uint8List> _decrypt(Uint8List sealed) async {
    if (keyB64.trim().isEmpty) throw const LecturesKeyError(missing: true);
    Uint8List key;
    try {
      key = _unb64u(keyB64);
    } catch (_) {
      throw const LecturesKeyError(missing: false);
    }
    if (key.length != 32 || sealed.length < 12 + 16) {
      throw const LecturesKeyError(missing: false);
    }
    try {
      return await compute(_decryptSync, _DecryptArgs(key, sealed));
    } catch (_) {
      throw const LecturesKeyError(missing: false);
    }
  }

  List<LectureNode> _parse(Uint8List plain) {
    final j = jsonDecode(utf8.decode(plain)) as Map<String, dynamic>;
    final files = (j['files'] as List?) ?? const [];
    return [
      for (final e in files)
        if (e is Map)
          LectureNode(
            id: e['id'].toString(),
            name: e['name'].toString(),
            isDir: e['dir'] == true,
            parent: (e['parent'] ?? 'root').toString(),
            size: (e['size'] as num?)?.toInt() ?? 0,
            mime: (e['mime'] ?? '').toString(),
            time: (e['t'] as num?)?.toInt() ?? 0,
            blob: (e['blob'] ?? '').toString(),
            pdf: (e['pdf'] ?? '').toString(),
          ),
    ];
  }

  /// Весь список файлов и папок. Если сети нет, берётся копия с прошлого раза.
  Future<List<LectureNode>> manifest({bool force = false}) async {
    if (_list != null && !force) return _list!;
    final dir = await _dir();
    final cache = File('${dir.path}/index.json');
    try {
      final r = await http
          .get(Uri.parse('${base}index.bin'),
              headers: const {'Cache-Control': 'no-cache'})
          .timeout(const Duration(seconds: 20));
      if (r.statusCode != 200) throw LecturesHttpError(r.statusCode);
      final plain = await _decrypt(r.bodyBytes);
      final list = _parse(plain);
      await cache.writeAsBytes(plain, flush: true);
      return _list = list;
    } on LecturesKeyError {
      rethrow;
    } on LecturesHttpError catch (e) {
      // 404 — лекции не опубликованы, копию из кэша не подсовываем.
      if (e.code == 404 || !await cache.exists()) rethrow;
    } catch (_) {
      if (!await cache.exists()) rethrow;
    }
    return _list = _parse(await cache.readAsBytes());
  }

  /// Сразу показать только что сохранённый список, не дожидаясь сайта.
  void useList(List<Map<String, dynamic>> files) {
    _list = _parse(Uint8List.fromList(utf8.encode(jsonEncode({'files': files}))));
  }

  Future<List<LectureNode>> children(String parentId) async {
    final all = await manifest();
    return all.where((n) => n.parent == parentId).toList();
  }

  /// Расшифрованный файл на диске. Имя блоба — хэш содержимого, поэтому
  /// скачанная копия всегда актуальна.
  Future<File> fileFor(LectureNode n) async {
    final dir = await _dir();
    final ext = RegExp(r'^\.[a-z0-9]{1,5}$').hasMatch(n.ext) ? n.ext : '';
    final stem = n.blob.replaceAll(RegExp(r'[^A-Za-z0-9]'), '_');
    final f = File('${dir.path}/$stem$ext');
    if (await f.exists() && await f.length() > 0) return f;

    final r = await http
        .get(Uri.parse('${base}blobs/${n.blob}'))
        .timeout(const Duration(minutes: 2));
    if (r.statusCode != 200) throw LecturesHttpError(r.statusCode);
    final plain = await _decrypt(r.bodyBytes);
    await f.writeAsBytes(plain, flush: true);
    return f;
  }

  /// Размер расшифрованного кэша на диске, в байтах.
  static Future<int> cacheSize() async {
    final root = await getApplicationSupportDirectory();
    final d = Directory('${root.path}/lectures');
    if (!await d.exists()) return 0;
    var sum = 0;
    await for (final e in d.list()) {
      if (e is File) sum += await e.length();
    }
    return sum;
  }

  static Future<void> clearCache() async {
    final root = await getApplicationSupportDirectory();
    final d = Directory('${root.path}/lectures');
    if (await d.exists()) await d.delete(recursive: true);
  }
}
