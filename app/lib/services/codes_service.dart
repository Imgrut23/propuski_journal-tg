import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;

class CodeArticle {
  final String number;
  final String title;
  final String text;
  final String titleLower;
  final String textLower;

  CodeArticle({
    required this.number,
    required this.title,
    required this.text,
  })  : titleLower = title.toLowerCase().replaceAll('ё', 'е'),
        textLower = text.toLowerCase().replaceAll('ё', 'е');
}

class LawCode {
  final String id;
  final String shortName;
  final String topic;
  final String name;
  final String info;
  final List<CodeArticle> articles;

  LawCode({
    required this.id,
    required this.shortName,
    required this.topic,
    required this.name,
    required this.info,
    required this.articles,
  });
}

class CodesRepository {
  static List<LawCode>? _cache;

  static Future<List<LawCode>> load() async {
    if (_cache != null) return _cache!;
    try {
      _cache = await _read();
    } catch (_) {
      // Ассет отсутствует или повреждён — приложение не падает, раздел будет пустым.
      _cache = <LawCode>[];
    }
    return _cache!;
  }

  static Future<List<LawCode>> _read() async {
    final data = await rootBundle.load('assets/codes.bin');
    final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    final decompressed = gzip.decode(bytes);
    final list = jsonDecode(utf8.decode(decompressed)) as List<dynamic>;
    return list.map((raw) {
      final m = raw as Map<String, dynamic>;
      final rawArticles = (m['a'] as List<dynamic>? ?? []);
      return LawCode(
        id: (m['id'] ?? '').toString(),
        shortName: (m['short'] ?? '').toString(),
        topic: (m['topic'] ?? '').toString(),
        name: (m['name'] ?? '').toString(),
        info: (m['info'] ?? '').toString(),
        articles: rawArticles.map((a) {
          final arr = a as List<dynamic>;
          return CodeArticle(
            number: arr.isNotEmpty ? arr[0].toString() : '',
            title: arr.length > 1 ? arr[1].toString() : '',
            text: arr.length > 2 ? arr[2].toString() : '',
          );
        }).toList(),
      );
    }).toList();
  }
}
