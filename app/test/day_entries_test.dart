import 'package:flutter_test/flutter_test.dart';
import 'package:zhurnal/data/schedule.dart';
import 'package:zhurnal/services/notification_service.dart';
import 'package:zhurnal/ui/diary_format.dart';

/// Ключ дня в расписании: «группа|день недели|номер недели семестра».
String _key(DateTime d) {
  final days = DateTime(d.year, d.month, d.day).difference(semesterStart).inDays;
  return '4501|${dayKeys[d.weekday - 1]}|${days ~/ 7}';
}

Lesson _lesson(String subject, String type, String time,
        {String detail = 'Иванов И. И. · ауд. 3-403'}) =>
    Lesson(type: type, number: '1', time: time, subject: subject, detail: detail);

Schedule _schedule(DateTime d, List<Lesson> lessons) =>
    Schedule.forTest({_key(d): lessons});

void main() {
  // Из groupExams: 12.12.2026 в 10:00 — зачёт «Налоговое право».
  final examDay = DateTime(2026, 12, 12);
  // Обычный день без зачётов.
  final plainDay = DateTime(2026, 10, 6);

  test('день без пар и зачётов пустой', () {
    final s = _schedule(plainDay, const []);
    expect(buildDayEntries(s, '4501', plainDay), isEmpty);
  });

  test('зачёт без пары показывается один раз, время разбирается', () {
    final s = _schedule(examDay, const []);
    final e = buildDayEntries(s, '4501', examDay);
    expect(e, hasLength(1));
    expect(e.single.isExam, isTrue);
    expect(e.single.start, 10 * 60);
    expect(e.single.end, 10 * 60 + 80);
  });

  test('зачёт и пара с тем же названием не дублируются', () {
    final s = _schedule(examDay, [
      _lesson('Налоговое право', 'Зачет', '10.00–11.20'),
    ]);
    expect(buildDayEntries(s, '4501', examDay), hasLength(1));
  });

  test('названия с другим регистром, пробелами и скобками считаются одним', () {
    for (final name in ['налоговое  право', 'Налоговое право (зачёт)']) {
      final s = _schedule(examDay, [_lesson(name, 'Зачет', '10.00–11.20')]);
      expect(buildDayEntries(s, '4501', examDay), hasLength(1), reason: name);
    }
  });

  test('другая пара и зачёт остаются двумя записями по порядку времени', () {
    final s = _schedule(examDay, [
      _lesson('Теория государства', 'Лекция', '8.30–9.50'),
    ]);
    final e = buildDayEntries(s, '4501', examDay);
    expect(e, hasLength(2));
    expect(e.first.subject, 'Теория государства');
    expect(e.last.isExam, isTrue);
    expect(e.first.start! < e.last.start!, isTrue);
  });

  test('текст уведомления: время, аудитория, преподаватель', () {
    final s = _schedule(plainDay, [
      _lesson('Криминология', 'Лекция', '8.30–9.50',
          detail: 'Кузьменкова С. В. · ауд. 3-403'),
    ]);
    final e = buildDayEntries(s, '4501', plainDay).single;
    final body = notificationBody(e, 10);
    expect(body, contains('Через 10 мин'));
    expect(body, contains('ауд. 3-403'));
    expect(body, contains('Кузьменкова'));
  });
}
