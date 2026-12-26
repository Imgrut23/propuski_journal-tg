import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

/// Понедельник нулевой недели семестра: 31 августа 2026.
final DateTime semesterStart = DateTime(2026, 8, 31);
const dayKeys = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat'];

class AcademicPeriod {
  final String from;
  final String? to;
  final String type; // session, vacation, practice
  final String label;
  final String note;

  const AcademicPeriod({
    required this.from,
    this.to,
    required this.type,
    required this.label,
    required this.note,
  });
}

class ExamItem {
  final String date;
  final String time;
  final String kind; // Зачёт, Экзамен, Консультация
  final String subject;
  final String detail;
  final bool unconfirmed;

  const ExamItem({
    required this.date,
    required this.time,
    required this.kind,
    required this.subject,
    required this.detail,
    this.unconfirmed = false,
  });
}

const Map<String, List<AcademicPeriod>> groupPeriods = {
  '4501': [
    AcademicPeriod(from: '2027-01-04', to: '2027-01-24', type: 'session', label: 'Сессия', note: 'Экзаменационная сессия'),
    AcademicPeriod(from: '2027-01-25', to: '2027-02-07', type: 'vacation', label: 'Каникулы', note: 'Занятий нет'),
    AcademicPeriod(from: '2027-05-24', to: '2027-06-13', type: 'session', label: 'Сессия', note: 'Экзаменационная сессия'),
    AcademicPeriod(from: '2027-06-14', to: '2027-07-04', type: 'practice', label: 'Практика', note: 'Производственная практика'),
    AcademicPeriod(from: '2027-07-05', to: null, type: 'vacation', label: 'Каникулы', note: 'Занятий нет'),
  ],
};

const Map<String, List<ExamItem>> groupExams = {
  '4501': [
    ExamItem(date: '2026-12-03', time: '11:30', kind: 'Зачёт', subject: 'Таможенное право', detail: 'Нестер И. С. · ауд. 3-403', unconfirmed: true),
    ExamItem(date: '2026-12-12', time: '10:00', kind: 'Зачёт', subject: 'Налоговое право', detail: 'Дешук А. В. · ауд. 3-403', unconfirmed: true),
    ExamItem(date: '2026-12-17', time: '11:30', kind: 'Зачёт', subject: 'Гражданский процесс', detail: 'Костюк А. С.', unconfirmed: true),
    ExamItem(date: '2026-12-21', time: '14:20', kind: 'Зачёт', subject: 'Криминалистика', detail: 'Пашута И. В., Костюкевич Д. В. · ауд. 3-403, 3-400, 3-302, 3-401', unconfirmed: true),
    ExamItem(date: '2026-12-23', time: '10:00', kind: 'Зачёт', subject: 'Гражданское право', detail: 'Березнев Р. Ю. · ауд. 3-403', unconfirmed: true),
    ExamItem(date: '2026-12-28', time: '14:20', kind: 'Зачёт', subject: 'Физкультура', detail: 'Рудько В. А. · спортзал', unconfirmed: true),
    ExamItem(date: '2027-01-06', time: '08:30–09:50', kind: 'Консультация', subject: 'Хозяйственное право', detail: 'Вильмак Д. Г. · ауд. 3-403 МАШ'),
    ExamItem(date: '2027-01-08', time: '10:00–17:10', kind: 'Экзамен', subject: 'Хозяйственное право', detail: 'Вильмак Д. Г. · ауд. 3-403 МАШ'),
    ExamItem(date: '2027-01-12', time: '10:00–11:20', kind: 'Консультация', subject: 'Криминология', detail: 'Кузьменкова С. В. · ауд. 3-403 МАШ'),
    ExamItem(date: '2027-01-13', time: '10:00–17:10', kind: 'Экзамен', subject: 'Криминология', detail: 'Кузьменкова С. В. · ауд. 3-403 МАШ'),
    ExamItem(date: '2027-01-15', time: '10:00–11:20', kind: 'Консультация', subject: 'Уголовный процесс', detail: 'Мытник П. В. · ауд. 3-403 МАШ'),
    ExamItem(date: '2027-01-18', time: '10:00–17:10', kind: 'Экзамен', subject: 'Уголовный процесс', detail: 'Мытник П. В. · ауд. 3-403 МАШ'),
    ExamItem(date: '2027-01-22', time: '10:00–11:20', kind: 'Консультация', subject: 'Уголовное право', detail: 'Меерсон В. Р. · ауд. 3-403 МАШ'),
    ExamItem(date: '2027-01-23', time: '08:30–15:40', kind: 'Экзамен', subject: 'Уголовное право', detail: 'Меерсон В. Р. · ауд. 3-403 МАШ'),
  ],
};

class Lesson {
  Lesson({
    required this.type,
    required this.number,
    required this.time,
    required this.subject,
    required this.detail,
  });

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
    List<dynamic> raw;
    try {
      raw = jsonDecode(await rootBundle.loadString('assets/schedule.json')) as List<dynamic>;
    } catch (_) {
      raw = const [];
    }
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

  List<Lesson> lessonsOn(String group, DateTime date) {
    final wd = date.weekday; // 1 = пн … 7 = вс
    if (wd > 6) return const [];
    final days = DateTime(date.year, date.month, date.day).difference(semesterStart).inDays;
    if (days < 0) return const [];
    return _days['$group|${dayKeys[wd - 1]}|${days ~/ 7}'] ?? const [];
  }

  AcademicPeriod? periodOn(String group, DateTime date) {
    final ymd =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    for (final p in groupPeriods[group] ?? const <AcademicPeriod>[]) {
      if (ymd.compareTo(p.from) >= 0 && (p.to == null || ymd.compareTo(p.to!) <= 0)) {
        return p;
      }
    }
    return null;
  }

  List<ExamItem> examsOn(String group, DateTime date) {
    final ymd =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return (groupExams[group] ?? const <ExamItem>[])
        .where((e) => e.date == ymd)
        .toList();
  }

  /// (пройдено, всего) пар семестра для группы на момент [now].
  (int, int) pairsProgress(String group, DateTime now) {
    final prefix = '$group|';
    var done = 0, total = 0;
    _days.forEach((key, lessons) {
      if (!key.startsWith(prefix)) return;
      final parts = key.split('|');
      if (parts.length != 3) return;
      final dayIdx = dayKeys.indexOf(parts[1]);
      final week = int.tryParse(parts[2]);
      if (dayIdx < 0 || week == null) return;
      final date = DateTime(
          semesterStart.year, semesterStart.month, semesterStart.day + week * 7 + dayIdx);
      for (final l in lessons) {
        total++;
        final sp = l.span;
        final end = sp == null
            ? DateTime(date.year, date.month, date.day + 1)
            : DateTime(date.year, date.month, date.day, sp.$2 ~/ 60, sp.$2 % 60);
        if (!end.isAfter(now)) done++;
      }
    });
    return (done, total);
  }

  /// Дни, которые показывает дневник: семестр (20 недель), продлённый до
  /// последнего экзамена. В сессию остаются только дни с экзаменами и
  /// консультациями.
  List<DateTime> diaryDays(String group) {
    var end = DateTime(
        semesterStart.year, semesterStart.month, semesterStart.day + 7 * 20 - 1);
    for (final e in allExams(group)) {
      final d = DateTime.parse(e.date);
      if (d.isAfter(end)) end = d;
    }
    final out = <DateTime>[];
    var d = semesterStart;
    while (!d.isAfter(end)) {
      final emptySessionDay = periodOn(group, d)?.type == 'session' &&
          examsOn(group, d).isEmpty &&
          lessonsOn(group, d).isEmpty;
      if (!emptySessionDay) out.add(d);
      d = DateTime(d.year, d.month, d.day + 1);
    }
    return out;
  }

  List<ExamItem> allExams(String group) =>
      groupExams[group] ?? const <ExamItem>[];
}
