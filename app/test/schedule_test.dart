import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zhurnal/data/schedule.dart';
import 'package:zhurnal/features/diary/views/session_plan.dart';
import 'package:zhurnal/features/diary/widget_sync.dart';

void main() {
  final lessons = File('assets/schedule.json').readAsStringSync();
  final calendar = File('assets/calendar.json').readAsStringSync();
  Schedule load() => Schedule.parse(lessons, calendar);

  test('вшитые файлы разбираются', () {
    final s = load();
    expect(s.groups, containsAll(['4501', '4502', '4503']));
    expect(s.start, DateTime(2026, 8, 31));
    expect(s.allExams('4501'), isNotEmpty);
    expect(s.periodOn('4501', DateTime(2027, 1, 10))?.type, 'session');
  });

  test('испорченные данные отклоняются', () {
    expect(() => Schedule.parse('<html>', calendar), throwsFormatException);
    expect(() => Schedule.parse('{}', calendar), throwsFormatException);
    expect(() => Schedule.parse(lessons, '{}'), throwsFormatException);
    final bad = jsonDecode(calendar) as Map<String, dynamic>;
    bad['semesterStart'] = '2026-09-01';
    expect(
      () => Schedule.parse(lessons, jsonEncode(bad)),
      throwsFormatException,
    );
  });

  test('режим сессии: по порядку и с консультацией', () {
    final items = upcomingSession(
      load().allExams('4501'),
      DateTime(2027, 1, 7, 12),
    );
    expect(items.first.exam.subject, 'Хозяйственное право');
    expect(items.first.consultation?.date, '2027-01-06');
    expect(items.map((i) => i.exam.kind), isNot(contains('Консультация')));
  });

  test('виджет получает только дни с занятиями', () {
    final data = jsonDecode(
      buildWidgetData(load(), '4501', DateTime(2027, 1, 7)),
    ) as Map<String, dynamic>;
    final days = data['days'] as List;
    expect((days.first as Map)['date'], '2027-01-08');
    for (final d in days) {
      expect((d as Map)['lessons'], isNotEmpty);
    }
  });
}
