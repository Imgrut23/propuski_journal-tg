import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:http/http.dart' as http;
import 'package:pointycastle/export.dart';

/// Загрузка лекций из приложения: файлы шифруются на телефоне и кладутся
/// в репозиторий через GitHub API, в `web/lectures/` (только папка `web/`
/// публикуется на сайте). Формат тот же, что у tools/lectures_encrypt.py.

const lecturesRepo = 'imgrut23/propuski_journal-tg';
const lecturesBranch = 'main';
const _dir = 'web/lectures';

class UploadError implements Exception {
  const UploadError(this.message, [this.code = 0]);
  final String message;
  final int code;

  @override
  String toString() => message;
}

/// Новый ключ AES-256 в base64url (43 символа), как ждёт сайт.
String newLecturesKey() {
  final r = math.Random.secure();
  return base64Url
      .encode(List<int>.generate(32, (_) => r.nextInt(256)))
      .replaceAll('=', '');
}

class _Args {
  const _Args(this.key, this.data);
  final Uint8List key;
  final Uint8List data;
}

List<int> _hmac(Uint8List key, List<int> data) =>
    Hmac(sha256, key).convert(data).bytes;

Uint8List _seal(_Args a) {
  final iv = Uint8List.fromList(_hmac(
    a.key,
    [...utf8.encode('iv'), ...sha256.convert(a.data).bytes],
  ).sublist(0, 12));
  final cipher = GCMBlockCipher(AESEngine())
    ..init(true, AEADParameters(KeyParameter(a.key), 128, iv, Uint8List(0)));
  return Uint8List.fromList([...iv, ...cipher.process(a.data)]);
}

Uint8List _open(_Args a) {
  final cipher = GCMBlockCipher(AESEngine())
    ..init(
      false,
      AEADParameters(KeyParameter(a.key), 128,
          Uint8List.sublistView(a.data, 0, 12), Uint8List(0)),
    );
  return cipher.process(Uint8List.sublistView(a.data, 12));
}

const _mime = {
  'pdf': 'application/pdf',
  'ppt': 'application/vnd.ms-powerpoint',
  'pptx':
      'application/vnd.openxmlformats-officedocument.presentationml.presentation',
  'doc': 'application/msword',
  'docx':
      'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  'xls': 'application/vnd.ms-excel',
  'xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  'jpg': 'image/jpeg',
  'jpeg': 'image/jpeg',
  'png': 'image/png',
};

class LecturesUploader {
  LecturesUploader({required this.token, required String keyB64})
      : _key = _decodeKey(keyB64);

  final String token;
  final Uint8List _key;

  static Uint8List _decodeKey(String s) {
    try {
      final k = base64Url.decode(base64Url.normalize(s.trim()));
      if (k.length == 32) return k;
    } catch (_) {}
    throw const UploadError('Ключ лекций повреждён. Проверьте его на сайте.');
  }

  static Uri _url(String path) => Uri.parse(
      'https://api.github.com/repos/$lecturesRepo/contents/$path'
      '?ref=$lecturesBranch');

  Map<String, String> get _headers => {
        'Authorization': 'Bearer $token',
        'Accept': 'application/vnd.github+json',
        'Cache-Control': 'no-cache',
      };

  /// Есть ли уже опубликованный список лекций.
  static Future<bool> published(String token) async {
    final r = await http.get(_url('$_dir/index.bin'), headers: {
      'Authorization': 'Bearer $token',
    }).timeout(const Duration(seconds: 30));
    if (r.statusCode == 200) return true;
    if (r.statusCode == 404) return false;
    throw _error(r);
  }

  static UploadError _error(http.Response r) {
    final text = switch (r.statusCode) {
      401 => 'Токен GitHub не подходит или просрочен.',
      403 || 404 => 'У токена нет доступа на запись в $lecturesRepo.',
      _ => 'GitHub ответил ошибкой ${r.statusCode}.',
    };
    return UploadError(text, r.statusCode);
  }

  Future<void> _put(String path, Uint8List data, String message,
      [String? sha]) async {
    final body = jsonEncode({
      'message': message,
      'content': base64.encode(data),
      'branch': lecturesBranch,
      if (sha != null) 'sha': sha,
    });
    for (var attempt = 0;; attempt++) {
      final r = await http
          .put(_url(path), headers: _headers, body: body)
          .timeout(const Duration(minutes: 5));
      if (r.statusCode == 200 || r.statusCode == 201) return;
      // Много файлов подряд: GitHub просит подождать.
      final limited = r.statusCode == 429 ||
          (r.statusCode == 403 &&
              (r.headers.containsKey('retry-after') ||
                  r.body.toLowerCase().contains('rate limit')));
      if (limited) {
        if (attempt >= 5) {
          throw const UploadError(
              'GitHub ограничил частоту загрузки. Повторите через час.', 429);
        }
        final wait = int.tryParse(r.headers['retry-after'] ?? '') ?? 60;
        await Future<void>.delayed(Duration(seconds: wait.clamp(1, 600)));
        continue;
      }
      // Ветка изменилась во время записи нового файла — просто повторяем.
      if (r.statusCode == 409 && sha == null && attempt < 5) {
        await Future<void>.delayed(const Duration(seconds: 3));
        continue;
      }
      throw _error(r);
    }
  }

  Future<({String? sha, List<Map<String, dynamic>> files})> _read() async {
    final url = _url('$_dir/index.bin');
    final r = await http
        .get(url, headers: _headers)
        .timeout(const Duration(seconds: 30));
    if (r.statusCode == 404) {
      return (sha: null, files: <Map<String, dynamic>>[]);
    }
    if (r.statusCode != 200) throw _error(r);
    final j = jsonDecode(r.body) as Map<String, dynamic>;
    var sealed = base64
        .decode((j['content'] as String? ?? '').replaceAll(RegExp(r'\s'), ''));
    if (sealed.isEmpty) {
      // Файл больше 1 МБ GitHub отдаёт только «сырым».
      final raw = await http.get(url, headers: {
        ..._headers,
        'Accept': 'application/vnd.github.raw+json',
      }).timeout(const Duration(minutes: 2));
      if (raw.statusCode != 200) throw _error(raw);
      sealed = raw.bodyBytes;
    }
    try {
      final plain = await compute(_open, _Args(_key, sealed));
      final m = jsonDecode(utf8.decode(plain)) as Map<String, dynamic>;
      return (
        sha: j['sha'] as String?,
        files: [
          for (final e in m['files'] as List) Map<String, dynamic>.from(e as Map)
        ],
      );
    } catch (_) {
      // Чужой ключ: ничего не перезаписываем, иначе пропадёт весь список.
      throw const UploadError(
          'Ключ лекций не подходит к уже опубликованным лекциям.');
    }
  }

  /// Читает свежий список, меняет его и сохраняет. Возвращает новый список.
  Future<List<Map<String, dynamic>>> _update(
      void Function(List<Map<String, dynamic>>) change) async {
    for (var attempt = 0;; attempt++) {
      final m = await _read();
      change(m.files);
      final plain = Uint8List.fromList(
          utf8.encode(jsonEncode({'v': 1, 'files': m.files})));
      try {
        await _put('$_dir/index.bin', await compute(_seal, _Args(_key, plain)),
            'лекции: обновлён список', m.sha);
        return m.files;
      } on UploadError catch (e) {
        // Список успели изменить с другого устройства — пробуем ещё раз.
        if (attempt >= 2 || (e.code != 409 && e.code != 422)) rethrow;
      }
    }
  }

  static String _childId(String parent, String name) =>
      parent == 'root' ? name : '$parent/$name';

  Future<List<Map<String, dynamic>>> createFolder(String parent, String name) {
    final id = _childId(parent, name);
    return _update((files) {
      if (files.any((f) => f['id'] == id)) {
        throw const UploadError('Такое имя здесь уже есть.');
      }
      files.add({'id': id, 'name': name, 'dir': true, 'parent': parent});
    });
  }

  /// Убирает файл или папку со всем содержимым из списка.
  Future<List<Map<String, dynamic>>> remove(String id) =>
      _update((files) => files.removeWhere(
          (f) => f['id'] == id || (f['id'] as String).startsWith('$id/')));

  /// Шифрует и отправляет один файл. Возвращает запись для списка.
  Future<Map<String, dynamic>> uploadBlob(
      String parent, String name, Uint8List data) async {
    final id = _childId(parent, name);
    final hash = _hmac(_key, [
      ...utf8.encode('name'),
      ...utf8.encode(id),
      ...sha256.convert(data).bytes,
    ]);
    final blob =
        '${hash.take(16).map((b) => b.toRadixString(16).padLeft(2, '0')).join()}.bin';
    try {
      await _put('$_dir/blobs/$blob', await compute(_seal, _Args(_key, data)),
          'лекция: $name');
    } on UploadError catch (e) {
      // 422 — такой же файл уже лежит в репозитории.
      if (e.code != 422) rethrow;
    }
    final ext = name.contains('.') ? name.split('.').last.toLowerCase() : '';
    return {
      'id': id,
      'name': name,
      'dir': false,
      'parent': parent,
      'size': data.length,
      'mime': _mime[ext] ?? 'application/octet-stream',
      't': DateTime.now().millisecondsSinceEpoch,
      'blob': blob,
    };
  }

  /// Добавляет загруженные файлы в список (одноимённые заменяются).
  Future<List<Map<String, dynamic>>> addFiles(
          List<Map<String, dynamic>> nodes) =>
      _update((files) {
        for (final n in nodes) {
          // Папки из пути файла создаём, если их ещё нет.
          final parts = (n['parent'] as String).split('/');
          if (n['parent'] != 'root') {
            for (var i = 0; i < parts.length; i++) {
              final id = parts.take(i + 1).join('/');
              if (!files.any((f) => f['id'] == id)) {
                files.add({
                  'id': id,
                  'name': parts[i],
                  'dir': true,
                  'parent': i == 0 ? 'root' : parts.take(i).join('/'),
                });
              }
            }
          }
          files.removeWhere((f) => f['id'] == n['id']);
          files.add(n);
        }
      });
}
