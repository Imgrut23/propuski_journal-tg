import 'dart:convert';
import 'dart:io';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import '../data/schedule.dart';
import '../ui/diary_format.dart';

/// Расписание в календарь телефона (.ics), как кнопка 📆 на сайте.
/// Возвращает false, если пар нет или файл нечем открыть.
Future<bool> exportCalendar(Schedule schedule, String group) async {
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
  var count = 0;
  for (var i = 0; i < 200; i++) {
    final day = DateTime(now.year, now.month, now.day + i);
    for (final e in buildDayEntries(schedule, group, day)) {
      if (e.start == null || e.end == null) continue;
      lines.addAll([
        'BEGIN:VEVENT',
        'UID:${stamp(day, e.start!)}-${count++}-$group@propuski',
        'DTSTAMP:$created',
        'DTSTART:${stamp(day, e.start!)}',
        'DTEND:${stamp(day, e.end!)}',
        'SUMMARY:${esc(e.kind.isEmpty ? e.subject : '${e.subject} (${e.kind.toLowerCase()})')}',
        if (e.room.isNotEmpty) 'LOCATION:${esc(e.room)}',
        if (e.teacher.isNotEmpty) 'DESCRIPTION:${esc(e.teacher)}',
        'END:VEVENT',
      ]);
    }
  }
  if (count == 0) return false;
  lines.add('END:VCALENDAR');
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/raspisanie_$group.ics');
  await file.writeAsString('${lines.map(fold).join('\r\n')}\r\n');
  final res = await OpenFilex.open(file.path, type: 'text/calendar');
  return res.type == ResultType.done;
}
