import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

/// Понедельник нулевой недели семестра (как в веб-версии: 31 августа 2026).
final DateTime semesterStart = DateTime(2026, 8, 31);
const dayKeys = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat'];

class Lesson {
  Lesson({required this.type, required this.number, required this.time, required this.subject, required this.detail});

  final String type, number, time, subject, detail;

  /// Начало и конец пары в минутах от полуночи (из строки вида «8.30–9.50»).
  (int, int)? get span {
    final m = RegExp(r'(\d{1,2})[.:](\d{2})\D+(\d{1,2})[.:](\d{2})').firstMatch(time);
    if (m == null) return null;
    int g(int i) => int.parse(m.group(i)!);
    return (g(1) * 60 + g(2), g(3) * 60 + g(4));
  }

  factory Lesson.fromJson(Map<String, dynamic> j) => Lesson(
        type: j['t'] as String,
        number: j['n'] as String,
        time: j['time'] as String,
        subject: j['s'] as String,
        detail: j['i'] as String,
      );
}

class Schedule {
  Schedule._(this._days, this.groups);

  final Map<String, List<Lesson>> _days;
  final List<String> groups;

  static Future<Schedule> load() async {
    final raw = jsonDecode(await rootBundle.loadString('assets/schedule.json')) as List<dynamic>;
    final days = <String, List<Lesson>>{};
    final groups = <String>{};
    for (final e in raw) {
      final m = e as Map<String, dynamic>;
      groups.add(m['g'] as String);
      days['${m['g']}|${m['d']}|${m['w']}'] =
          (m['p'] as List<dynamic>).map((x) => Lesson.fromJson(x as Map<String, dynamic>)).toList();
    }
    return Schedule._(days, groups.toList()..sort());
  }

  /// Пары группы на дату. Воскресенье и дни без данных — пустой список.
  List<Lesson> lessonsOn(String group, DateTime date) {
    final wd = date.weekday; // 1 = пн … 7 = вс
    if (wd > 6) return const [];
    final days = DateTime(date.year, date.month, date.day).difference(semesterStart).inDays;
    if (days < 0) return const [];
    return _days['$group|${dayKeys[wd - 1]}|${days ~/ 7}'] ?? const [];
  }
}
