import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import '../../data/schedule.dart';
import 'diary_format.dart';

/// Что выгружать в календарь.
class CalendarOptions {
  const CalendarOptions({
    this.days = 200,
    this.lessons = true,
    this.exams = true,
    this.remindMinutes = 0,
  });

  /// Сколько дней вперёд, начиная с сегодняшнего.
  final int days;
  final bool lessons;
  final bool exams;

  /// Напоминание за столько минут до начала; 0 — без напоминания.
  final int remindMinutes;
}

/// События, которые попадут в файл: (день, запись).
List<(DateTime, DayEntry)> calendarEvents(
    Schedule schedule, String group, CalendarOptions o) {
  final now = DateTime.now();
  final out = <(DateTime, DayEntry)>[];
  for (var i = 0; i < o.days; i++) {
    final day = DateTime(now.year, now.month, now.day + i);
    for (final e in buildDayEntries(schedule, group, day)) {
      if (e.start == null || e.end == null) continue;
      final exam = e.isExam || e.isAssessment;
      if (exam ? !o.exams : !o.lessons) continue;
      out.add((day, e));
    }
  }
  return out;
}

/// Расписание в календарь телефона (.ics), как кнопка 📆 на сайте.
/// Возвращает false, если пар нет или файл нечем открыть.
Future<bool> exportCalendar(
    Schedule schedule, String group, CalendarOptions options) async {
  String esc(String s) => s
      .replaceAll('\\', '\\\\')
      .replaceAll(';', '\\;')
      .replaceAll(',', '\\,')
      .replaceAll(RegExp(r'\r?\n'), '\\n');
  // Строки iCalendar длиннее 75 байт переносятся с пробелом в начале.
  String fold(String line) {
    final out = StringBuffer();
    var size = 0;
    for (final r in line.runes) {
      final c = String.fromCharCode(r);
      final n = utf8.encode(c).length;
      if (size + n > 75) {
        out.write('\r\n ');
        size = 1;
      }
      out.write(c);
      size += n;
    }
    return out.toString();
  }

  String stamp(DateTime d, int min) =>
      '${d.year}${two(d.month)}${two(d.day)}T${two(min ~/ 60)}${two(min % 60)}00';

  final now = DateTime.now();
  final utc = now.toUtc();
  final created =
      '${stamp(utc, utc.hour * 60 + utc.minute).substring(0, 13)}00Z';
  final lines = [
    'BEGIN:VCALENDAR',
    'VERSION:2.0',
    'PRODID:-//Zhurnal propuskov//Diary $group//RU',
    'X-WR-CALNAME:Расписание $group',
  ];
  final events = calendarEvents(schedule, group, options);
  if (events.isEmpty) return false;
  for (final (day, e) in events) {
    final title =
        e.kind.isEmpty ? e.subject : '${e.subject} (${e.kind.toLowerCase()})';
    // UID зависит только от самой пары: повторный импорт с тем же UID
    // календарь может распознать и не заводить дубликат.
    final id = sha1
        .convert(utf8.encode('$group|${stamp(day, e.start!)}|${e.subject}'))
        .toString();
    lines.addAll([
      'BEGIN:VEVENT',
      'UID:$id@propuski',
      'DTSTAMP:$created',
      'DTSTART:${stamp(day, e.start!)}',
      'DTEND:${stamp(day, e.end!)}',
      'SUMMARY:${esc(title)}',
      if (e.room.isNotEmpty) 'LOCATION:${esc(e.room)}',
      if (e.teacher.isNotEmpty) 'DESCRIPTION:${esc(e.teacher)}',
      if (options.remindMinutes > 0) ...[
        'BEGIN:VALARM',
        'ACTION:DISPLAY',
        'DESCRIPTION:${esc(title)}',
        'TRIGGER:-PT${options.remindMinutes}M',
        'END:VALARM',
      ],
      'END:VEVENT',
    ]);
  }
  lines.add('END:VCALENDAR');
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/raspisanie_$group.ics');
  await file.writeAsString('${lines.map(fold).join('\r\n')}\r\n');
  final res = await OpenFilex.open(file.path, type: 'text/calendar');
  return res.type == ResultType.done;
}
