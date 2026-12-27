import '../../../data/schedule.dart';
import '../diary_format.dart';

/// Экзамен или зачёт вместе с консультацией перед ним.
class SessionItem {
  const SessionItem(this.exam, this.consultation);
  final ExamItem exam;
  final ExamItem? consultation;
}

/// Ещё не прошедшие зачёты и экзамены по порядку. Сегодняшний остаётся
/// в списке до конца дня.
List<SessionItem> upcomingSession(List<ExamItem> exams, DateTime now) {
  final today = '${now.year}-${two(now.month)}-${two(now.day)}';
  final sorted = [...exams]..sort((a, b) => a.date.compareTo(b.date));
  return [
    for (final e in sorted)
      if (e.kind != 'Консультация' && e.date.compareTo(today) >= 0)
        SessionItem(
          e,
          sorted
              .where(
                (c) =>
                    c.kind == 'Консультация' &&
                    c.date.compareTo(e.date) <= 0 &&
                    sameSubject(c.subject, e.subject),
              )
              .lastOrNull,
        ),
  ];
}
