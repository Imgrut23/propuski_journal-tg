import 'dart:typed_data';

import 'package:archive/archive.dart';

/// Файл из ZIP: путь по папкам и содержимое.
class ZipLecture {
  const ZipLecture(this.folders, this.name, this.data);
  final List<String> folders;
  final String name;
  final Uint8List data;
}

/// Проводник Windows пишет русские имена в кодировке CP866, и распаковщик
/// отдаёт их «кракозябрами» (байт = символ). Возвращаем кириллицу.
String fixZipName(String s) {
  final raw = s.codeUnits;
  if (raw.any((c) => c > 255) || !raw.any((c) => c >= 128)) return s;
  return String.fromCharCodes(raw.map((c) {
    if (c >= 0x80 && c <= 0xAF) return 0x410 + c - 0x80; // А…п
    if (c >= 0xE0 && c <= 0xEF) return 0x440 + c - 0xE0; // р…я
    if (c == 0xF0) return 0x401; // Ё
    if (c == 0xF1) return 0x451; // ё
    if (c == 0xFC) return 0x2116; // №
    return c;
  }));
}

/// Все файлы архива без служебного мусора. Работает в отдельном изоляте.
List<ZipLecture> readLecturesZip(Uint8List bytes) {
  final out = <ZipLecture>[];
  for (final f in ZipDecoder().decodeBytes(bytes).files) {
    if (!f.isFile) continue;
    final parts = fixZipName(f.name)
        .replaceAll('\\', '/')
        .split('/')
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty ||
        parts.any((p) => p.startsWith('.') || p == '__MACOSX') ||
        parts.last == 'Thumbs.db' ||
        parts.last == 'desktop.ini') {
      continue;
    }
    final name = parts.removeLast();
    out.add(ZipLecture(
        parts, name, Uint8List.fromList(f.content as List<int>)));
  }
  return out;
}
