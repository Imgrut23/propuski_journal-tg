import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

class PracticeBlock {
  final String type; // 'p' paragraph, 't' table
  final dynamic content; // String or List<List<String>>

  PracticeBlock({required this.type, required this.content});

  String toPlainText() {
    if (type == 't' && content is List) {
      return (content as List)
          .map((row) => (row as List).map((c) => c.toString()).join(' | '))
          .join('\n');
    }
    return content.toString();
  }
}

class PracticeItem {
  final String number;
  final List<PracticeBlock> blocks;

  PracticeItem({required this.number, required this.blocks});

  String toPlainText(String kindLabel) {
    final head = number.isNotEmpty ? '$kindLabel $number' : kindLabel;
    final body = blocks.map((b) => b.toPlainText()).join('\n\n');
    return '$head\n$body';
  }
}

class PracticeTopic {
  final String number;
  final String title;
  final List<PracticeItem> questions; // q
  final List<PracticeItem> tasks; // z
  final List<PracticeItem> cases; // k

  PracticeTopic({
    required this.number,
    required this.title,
    required this.questions,
    required this.tasks,
    required this.cases,
  });
}

class PracticeSubject {
  final String id;
  final String title;
  final String sub;
  final List<PracticeTopic> topics;

  PracticeSubject({
    required this.id,
    required this.title,
    required this.sub,
    required this.topics,
  });
}

class PracticeRepository {
  static List<PracticeSubject>? _cache;

  static Future<List<PracticeSubject>> load() async {
    if (_cache != null) return _cache!;
    try {
      _cache = await _read();
    } catch (_) {
      // Ассет отсутствует или повреждён — приложение не падает, раздел будет пустым.
      _cache = <PracticeSubject>[];
    }
    return _cache!;
  }

  static Future<List<PracticeSubject>> _read() async {
    final data = await rootBundle.load('assets/prac.bin');
    final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    final decompressed = gzip.decode(bytes);
    final list = jsonDecode(utf8.decode(decompressed)) as List<dynamic>;
    return list.map((raw) {
      final m = raw as Map<String, dynamic>;
      final rawTopics = (m['topics'] as List<dynamic>? ?? []);
      return PracticeSubject(
        id: (m['id'] ?? '').toString(),
        title: (m['title'] ?? '').toString(),
        sub: (m['sub'] ?? '').toString(),
        topics: rawTopics.map((tr) {
          final tm = tr as Map<String, dynamic>;
          return PracticeTopic(
            number: (tm['n'] ?? '').toString(),
            title: (tm['t'] ?? '').toString(),
            questions: _parseItems(tm['q']),
            tasks: _parseItems(tm['z']),
            cases: _parseItems(tm['k']),
          );
        }).toList(),
      );
    }).toList();
  }

  static List<PracticeItem> _parseItems(dynamic raw) {
    if (raw is! List) return const [];
    return raw.map((it) {
      final m = it as Map<String, dynamic>;
      final blocksRaw = (m['b'] as List<dynamic>? ?? []);
      return PracticeItem(
        number: (m['n'] ?? '').toString(),
        blocks: blocksRaw.map((b) {
          final arr = b as List<dynamic>;
          return PracticeBlock(
            type: arr.isNotEmpty ? arr[0].toString() : 'p',
            content: arr.length > 1 ? arr[1] : '',
          );
        }).toList(),
      );
    }).toList();
  }

  static Future<Set<String>> loadDone() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList('prac:done_list') ?? []).toSet();
  }

  static Future<void> toggleDone(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final current = (prefs.getStringList('prac:done_list') ?? []).toSet();
    if (current.contains(key)) {
      current.remove(key);
    } else {
      current.add(key);
    }
    await prefs.setStringList('prac:done_list', current.toList());
  }
}
