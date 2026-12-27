import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/schedule.dart';
import 'diary_format.dart';

const weekdayFull = [
  'Понедельник', 'Вторник', 'Среда', 'Четверг', 'Пятница', 'Суббота', 'Воскресенье',
];

/// Горизонт виджета: заведомо больше семестра, чтобы вошло всё расписание.
const widgetDaysAhead = 366;

/// Данные для виджета: только дни, в которые есть занятия.
String buildWidgetData(Schedule schedule, String group, DateTime now) {
  final days = <Map<String, Object>>[];
  for (var i = 0; i < widgetDaysAhead; i++) {
    final d = DateTime(now.year, now.month, now.day + i);
    final entries = buildDayEntries(schedule, group, d);
    if (entries.isEmpty) continue;
    days.add({
      'date': '${d.year}-${two(d.month)}-${two(d.day)}',
      'title': '${weekdayFull[d.weekday - 1]}, ${d.day}',
      // Минута, после которой день считается законченным.
      'end': entries.fold<int>(
        0,
        (m, e) => (e.end ?? 1440) > m ? (e.end ?? 1440) : m,
      ),
      'lessons': [
        for (final e in entries)
          {
            'time': e.startLabel,
            'start': e.start ?? 0,
            'end': e.end ?? 1440,
            'subject': e.subject,
            'info': [e.kind, e.room].where((x) => x.isNotEmpty).join(', '),
            'kind': e.kind,
          },
      ],
    });
  }
  return jsonEncode({'group': group, 'days': days});
}

/// Кладёт расписание туда, где его читает `ScheduleWidget.kt`, и просит
/// виджет перерисоваться.
Future<void> updateHomeWidget(Schedule schedule, String group) async {
  if (!Platform.isAndroid) return;
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'widget:data',
      buildWidgetData(schedule, group, DateTime.now()),
    );
    await const MethodChannel('zhurnal/widget').invokeMethod<void>('update');
  } catch (_) {
    // Виджет — дополнение: его сбой не должен мешать приложению.
  }
}
