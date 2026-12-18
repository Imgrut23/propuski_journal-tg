import '../data/schedule.dart';

const monthsNominative = [
  'Январь',
  'Февраль',
  'Март',
  'Апрель',
  'Май',
  'Июнь',
  'Июль',
  'Август',
  'Сентябрь',
  'Октябрь',
  'Ноябрь',
  'Декабрь'
];

const monthsGenitive = [
  'января',
  'февраля',
  'марта',
  'апреля',
  'мая',
  'июня',
  'июля',
  'августа',
  'сентября',
  'октября',
  'ноября',
  'декабря'
];

const weekdayShortUpper = ['ПН', 'ВТ', 'СР', 'ЧТ', 'ПТ', 'СБ', 'ВС'];
const weekdayShortLower = ['пн', 'вт', 'ср', 'чт', 'пт', 'сб', 'вс'];

String two(int v) => v.toString().padLeft(2, '0');

/// 510 -> «8:30»
String fmtMin(int m) => '${m ~/ 60}:${two(m % 60)}';

/// 510 -> «08:30»
String fmtMinPadded(int m) => '${two(m ~/ 60)}:${two(m % 60)}';

/// «8:30 – 9:50»
String fmtRange(int a, int b) => '${fmtMin(a)} – ${fmtMin(b)}';

/// 500 -> «8 ч 20 мин», 45 -> «45 мин»
String fmtDuration(int minutes) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  if (h == 0) return '$m мин';
  if (m == 0) return '$h ч';
  return '$h ч $m мин';
}

/// «1 пара», «2 пары», «5 пар»
String pairsWord(int n) {
  final mod10 = n % 10;
  final mod100 = n % 100;
  final word = (mod10 == 1 && mod100 != 11)
      ? 'пара'
      : (mod10 >= 2 && mod10 <= 4 && (mod100 < 10 || mod100 >= 20))
          ? 'пары'
          : 'пар';
  return '$n $word';
}

String _norm(String s) =>
    s.toLowerCase().replaceAll('ё', 'е').replaceAll(RegExp(r'\s+'), ' ').trim();

/// Делит строку «Дешук А. В. · ауд. 3-403» на преподавателя и аудиторию.
({String teacher, String room}) splitDetail(String detail) {
  final clean = detail.replaceAll('\n', ' ').trim();
  final m = RegExp(
    r'ауд\.?\s*\d[\w\-/]*(?:\s*,\s*\d[\w\-/]*)*(?:\s+МАШ)?',
    caseSensitive: false,
  ).firstMatch(clean);
  if (m == null) return (teacher: clean, room: '');
  final room = m
      .group(0)!
      .trim()
      .replaceFirst(RegExp(r'^ауд\.?\s*', caseSensitive: false), 'ауд. ');
  var teacher = clean.substring(0, m.start) + ' ' + clean.substring(m.end);
  teacher = teacher.replaceAll('·', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  teacher = teacher.replaceAll(RegExp(r'^[,;\s]+|[,;\s]+$'), '');
  return (teacher: teacher, room: room);
}

/// «сегодня», «завтра», «через 3 дн.», «2 дн. назад»
String relativeDay(DateTime date, DateTime now) {
  final a = DateTime.utc(date.year, date.month, date.day);
  final b = DateTime.utc(now.year, now.month, now.day);
  final d = a.difference(b).inDays;
  if (d == 0) return 'сегодня';
  if (d == 1) return 'завтра';
  if (d == 2) return 'послезавтра';
  if (d == -1) return 'вчера';
  if (d == -2) return 'позавчера';
  if (d > 0) return 'через $d дн.';
  return '${-d} дн. назад';
}

/// Одна запись дня: пара из расписания или зачёт/экзамен/консультация.
class DayEntry {
  const DayEntry({
    required this.subject,
    required this.kind,
    required this.teacher,
    required this.room,
    required this.number,
    required this.start,
    required this.end,
    required this.startLabel,
    required this.rangeLabel,
    this.unconfirmed = false,
    this.isExam = false,
  });

  final String subject;
  final String kind;
  final String teacher;
  final String room;
  final String number;
  final int? start;
  final int? end;
  final String startLabel;
  final String rangeLabel;
  final bool unconfirmed;
  final bool isExam;

  bool get isAssessment {
    final k = _norm(kind);
    return k.contains('зач') || k.contains('экзам') || k.contains('консульт');
  }
}

/// Собирает пары и зачёты выбранного дня в один список, отсортированный по времени.
List<DayEntry> buildDayEntries(Schedule schedule, String group, DateTime date) {
  final lessons = schedule.lessonsOn(group, date);
  // Убираем повторы в самих зачётах (одно и то же название и время).
  final seenExam = <String>{};
  final exams = [
    for (final e in schedule.examsOn(group, date))
      if (seenExam.add('${_key(e.subject)}|${e.time.trim()}')) e
  ];
  final usedExams = <ExamItem>{};
  final out = <DayEntry>[];

  for (final l in lessons) {
    final sp = l.span;
    final parts = splitDetail(l.detail);
    ExamItem? match;
    for (final e in exams) {
      if (_sameSubject(e.subject, l.subject)) {
        match = e;
        break;
      }
    }
    if (match != null) usedExams.add(match);
    final cleanTime = l.time.replaceAll('\n', ' ').trim();
    final type = l.type.trim();
    out.add(DayEntry(
      subject: l.subject,
      kind: type.isNotEmpty ? type : (match?.kind ?? ''),
      teacher: parts.teacher,
      room: parts.room,
      number: l.number,
      start: sp?.$1,
      end: sp?.$2,
      startLabel: sp != null ? fmtMin(sp.$1) : cleanTime,
      rangeLabel: sp != null ? fmtRange(sp.$1, sp.$2) : cleanTime,
      unconfirmed: match?.unconfirmed ?? false,
    ));
  }

  for (final e in exams) {
    if (usedExams.contains(e)) continue;
    // Зачёт уже показан как пара того же дня: второй раз не добавляем.
    if (out.any((o) => _sameSubject(o.subject, e.subject) &&
        (o.isAssessment || _norm(o.kind) == _norm(e.kind)))) {
      continue;
    }
    int? s;
    int? en;
    final rm = RegExp(r'(\d{1,2})[.:](\d{2})\D+(\d{1,2})[.:](\d{2})')
        .firstMatch(e.time);
    if (rm != null) {
      s = int.parse(rm.group(1)!) * 60 + int.parse(rm.group(2)!);
      en = int.parse(rm.group(3)!) * 60 + int.parse(rm.group(4)!);
    } else {
      final sm = RegExp(r'(\d{1,2})[.:](\d{2})').firstMatch(e.time);
      if (sm != null) {
        s = int.parse(sm.group(1)!) * 60 + int.parse(sm.group(2)!);
        en = s + 80;
      }
    }
    final parts = splitDetail(e.detail);
    out.add(DayEntry(
      subject: e.subject,
      kind: e.kind,
      teacher: parts.teacher,
      room: parts.room,
      number: '',
      start: s,
      end: en,
      startLabel: s != null ? fmtMin(s) : e.time,
      rangeLabel: (s != null && en != null) ? fmtRange(s, en) : e.time,
      unconfirmed: e.unconfirmed,
      isExam: true,
    ));
  }

  out.sort((a, b) {
    final x = a.start ?? 1 << 30;
    final y = b.start ?? 1 << 30;
    return x.compareTo(y);
  });
  return out;
}


String _key(String v) =>
    v.toLowerCase().replaceAll('ё', 'е').replaceAll(RegExp(r'[^a-zа-я0-9]'), '');

/// Названия считаются одним предметом, если совпадают после очистки
/// от пробелов, знаков и регистра либо одно содержит другое.
bool _sameSubject(String a, String b) {
  final x = _key(a), y = _key(b);
  if (x.isEmpty || y.isEmpty) return false;
  return x == y || x.contains(y) || y.contains(x);
}
