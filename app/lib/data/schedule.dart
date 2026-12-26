import 'dart:convert';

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

/// Расписание: пары, начало семестра, сессии и экзамены.
///
/// Разбор не зависит от Flutter; загрузкой и обновлением занимается
/// `schedule_repository.dart`.
class Schedule {
  Schedule._(this._days, this.groups, this.start, this.weeks, this._periods,
      this._exams);

  Map<String, List<Lesson>> _days;
  List<String> groups;

  /// Понедельник нулевой недели семестра.
  DateTime start;

  /// Сколько недель показывает дневник.
  int weeks;

  Map<String, List<AcademicPeriod>> _periods;
  Map<String, List<ExamItem>> _exams;

  /// Разбирает `schedule.json` и `calendar.json`. Бросает [FormatException],
  /// если данные испорчены: так плохое обновление с сервера не применится.
  factory Schedule.parse(String scheduleJson, String calendarJson) {
    try {
      final days = <String, List<Lesson>>{};
      final groups = <String>{};
      for (final e in jsonDecode(scheduleJson) as List<dynamic>) {
        final m = e as Map<String, dynamic>;
        groups.add(m['g'] as String);
        days['${m['g']}|${m['d']}|${m['w']}'] = (m['p'] as List<dynamic>)
            .map((x) => Lesson.fromJson(x as Map<String, dynamic>))
            .toList();
      }

      final cal = jsonDecode(calendarJson) as Map<String, dynamic>;
      final start = _date(cal['semesterStart']);
      if (start.weekday != DateTime.monday) {
        throw const FormatException('Семестр должен начинаться с понедельника');
      }
      final weeks = cal['weeks'] as int;
      if (weeks < 1 || weeks > 60) {
        throw const FormatException('Неверное число недель');
      }

      Map<String, List<T>> byGroup<T>(
              Object? raw, T Function(Map<String, dynamic>) make) =>
          (raw as Map<String, dynamic>).map((g, list) => MapEntry(g,
              [for (final x in list as List) make(x as Map<String, dynamic>)]));

      final periods = byGroup(cal['periods'], (m) {
        _date(m['from']);
        if (m['to'] != null) _date(m['to']);
        return AcademicPeriod(
          from: m['from'] as String,
          to: m['to'] as String?,
          type: m['type'] as String,
          label: m['label'] as String,
          note: m['note'] as String,
        );
      });
      final exams = byGroup(cal['exams'], (m) {
        _date(m['date']);
        return ExamItem(
          date: m['date'] as String,
          time: m['time'] as String,
          kind: m['kind'] as String,
          subject: m['subject'] as String,
          detail: m['detail'] as String,
          unconfirmed: m['unconfirmed'] as bool? ?? false,
        );
      });

      return Schedule._(
          days, groups.toList()..sort(), start, weeks, periods, exams);
    } on TypeError catch (e) {
      throw FormatException('Неверный формат расписания: $e');
    }
  }

  static DateTime _date(Object? v) {
    if (v is! String || !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(v)) {
      throw FormatException('Неверная дата: $v');
    }
    return DateTime.parse(v);
  }

  bool get isEmpty => _days.isEmpty;

  /// Заменяет данные на свежие, не меняя сам объект: на него уже ссылаются экраны.
  void replaceWith(Schedule other) {
    _days = other._days;
    groups = other.groups;
    start = other.start;
    weeks = other.weeks;
    _periods = other._periods;
    _exams = other._exams;
  }

  List<Lesson> lessonsOn(String group, DateTime date) {
    final wd = date.weekday; // 1 = пн … 7 = вс
    if (wd > 6) return const [];
    final days = DateTime.utc(date.year, date.month, date.day)
        .difference(DateTime.utc(start.year, start.month, start.day))
        .inDays;
    if (days < 0) return const [];
    return _days['$group|${dayKeys[wd - 1]}|${days ~/ 7}'] ?? const [];
  }

  AcademicPeriod? periodOn(String group, DateTime date) {
    final ymd =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    for (final p in _periods[group] ?? const <AcademicPeriod>[]) {
      if (ymd.compareTo(p.from) >= 0 && (p.to == null || ymd.compareTo(p.to!) <= 0)) {
        return p;
      }
    }
    return null;
  }

  List<ExamItem> examsOn(String group, DateTime date) {
    final ymd =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return (_exams[group] ?? const <ExamItem>[])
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
          start.year, start.month, start.day + week * 7 + dayIdx);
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

  /// Дни, которые показывает дневник: семестр ([weeks] недель), продлённый до
  /// последнего экзамена. В сессию остаются только дни с экзаменами и
  /// консультациями.
  List<DateTime> diaryDays(String group) {
    var end = DateTime(
        start.year, start.month, start.day + 7 * weeks - 1);
    for (final e in allExams(group)) {
      final d = DateTime.parse(e.date);
      if (d.isAfter(end)) end = d;
    }
    final out = <DateTime>[];
    var d = start;
    while (!d.isAfter(end)) {
      final emptySessionDay = periodOn(group, d)?.type == 'session' &&
          examsOn(group, d).isEmpty &&
          lessonsOn(group, d).isEmpty;
      if (!emptySessionDay) out.add(d);
      d = DateTime(d.year, d.month, d.day + 1);
    }
    // Пустой список сломал бы выбор дня.
    if (out.isEmpty) out.add(start);
    return out;
  }

  List<ExamItem> allExams(String group) =>
      _exams[group] ?? const <ExamItem>[];
}
