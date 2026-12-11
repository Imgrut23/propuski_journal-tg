import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/schedule.dart';
import '../services/update_service.dart';
import 'lesson_card.dart';

const _weekdays = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
const _weekdayFull = ['понедельник', 'вторник', 'среда', 'четверг', 'пятница', 'суббота', 'воскресенье'];
const _months = ['января', 'февраля', 'марта', 'апреля', 'мая', 'июня', 'июля', 'августа', 'сентября', 'октября', 'ноября', 'декабря'];
const _totalDays = 7 * 20;

class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key, required this.schedule});
  final Schedule schedule;

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  late String _group;
  late DateTime _selectedDate;
  DateTime _now = DateTime.now();
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _group = widget.schedule.groups.first;
    _selectedDate = _clampDate(DateTime.now());
    _tick = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
    SharedPreferences.getInstance().then((prefs) {
      final saved = prefs.getString('group');
      if (saved != null && widget.schedule.groups.contains(saved) && mounted) {
        setState(() => _group = saved);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      UpdateService.showUpdateDialogIfAvailable(context);
    });
  }

  DateTime _clampDate(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    final last = semesterStart.add(const Duration(days: _totalDays - 1));
    if (day.isBefore(semesterStart)) return semesterStart;
    if (day.isAfter(last)) return last;
    return day;
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _setGroup(String group) async {
    setState(() => _group = group);
    (await SharedPreferences.getInstance()).setString('group', group);
  }

  void _moveDay(int amount) {
    setState(() => _selectedDate = _clampDate(_selectedDate.add(Duration(days: amount))));
  }

  void _selectDate(DateTime date) => setState(() => _selectedDate = _clampDate(date));

  double? _progress(DateTime day, Lesson lesson) {
    final span = lesson.span;
    if (span == null || day.year != _now.year || day.month != _now.month || day.day != _now.day) return null;
    final minute = _now.hour * 60 + _now.minute;
    if (minute < span.$1 || minute >= span.$2) return null;
    return (minute - span.$1) / (span.$2 - span.$1);
  }

  DateTime get _weekStart => _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final lessons = widget.schedule.lessonsOn(_group, _selectedDate);
    final isToday = _selectedDate.year == _now.year && _selectedDate.month == _now.month && _selectedDate.day == _now.day;
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 1050 ? 2 : 1;

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(width >= 700 ? 28 : 18, 18, width >= 700 ? 28 : 18, 12),
                  child: Row(
                    children: [
                      Container(
                        width: 46, height: 46,
                        decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(15)),
                        child: Icon(Icons.menu_book_rounded, color: cs.onPrimaryContainer, size: 25),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Дневник', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -.5)),
                          Text('${_weekdayFull[_selectedDate.weekday - 1]}, ${_selectedDate.day} ${_months[_selectedDate.month - 1]}',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                        ]),
                      ),
                      if (!isToday)
                        FilledButton.tonalIcon(
                          onPressed: () => _selectDate(_clampDate(_now)),
                          icon: const Icon(Icons.today_rounded, size: 18),
                          label: const Text('Сегодня'),
                        )
                      else
                        IconButton.filledTonal(onPressed: () {}, tooltip: 'Сегодня', icon: const Icon(Icons.today_rounded)),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: width >= 700 ? 28 : 14),
                  child: _WeekStrip(weekStart: _weekStart, selected: _selectedDate, onSelect: _selectDate,
                    onPrevious: () => _moveDay(-7), onNext: () => _moveDay(7)),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(width >= 700 ? 28 : 18, 18, width >= 700 ? 28 : 18, 10),
                  child: Row(children: [
                    Text('Группа', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(children: [
                          for (final group in widget.schedule.groups)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(group), selected: group == _group,
                                onSelected: (_) => _setGroup(group),
                                showCheckmark: false,
                                labelStyle: TextStyle(fontWeight: FontWeight.w700, color: group == _group ? cs.onPrimary : cs.onSurface),
                                selectedColor: cs.primary,
                                backgroundColor: cs.surfaceContainerHigh,
                                side: BorderSide(color: group == _group ? cs.primary : cs.outlineVariant),
                              ),
                            ),
                        ]),
                      ),
                    ),
                  ]),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(width >= 700 ? 28 : 18, 4, width >= 700 ? 28 : 18, 10),
                  child: Row(children: [
                    Expanded(child: Text('Расписание на день', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                      decoration: BoxDecoration(color: cs.surfaceContainerHigh, borderRadius: BorderRadius.circular(99)),
                      child: Text('${lessons.length} ${_lessonWord(lessons.length)}', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: cs.onSurfaceVariant, fontWeight: FontWeight.w700)),
                    ),
                  ]),
                ),
                Expanded(
                  child: GestureDetector(
                    onHorizontalDragEnd: (details) {
                      final velocity = details.primaryVelocity ?? 0;
                      if (velocity.abs() > 180) _moveDay(velocity < 0 ? 1 : -1);
                    },
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOutCubic,
                      child: lessons.isEmpty
                        ? _EmptyDay(key: ValueKey('${_selectedDate.toIso8601String()}-empty'), date: _selectedDate)
                        : _LessonsView(
                            key: ValueKey('${_group}-${_selectedDate.toIso8601String()}'),
                            lessons: lessons, date: _selectedDate, progress: _progress, columns: columns,
                            horizontalPadding: width >= 700 ? 28 : 12,
                          ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.swipe_rounded, size: 15, color: cs.outline),
                    const SizedBox(width: 6),
                    Text('Листайте дни в стороны', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: cs.outline)),
                  ]),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _lessonWord(int count) {
  final n = count % 100;
  if (n >= 11 && n <= 14) return 'пар';
  switch (count % 10) { case 1: return 'пара'; case 2: case 3: case 4: return 'пары'; default: return 'пар'; }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.weekStart, required this.selected, required this.onSelect, required this.onPrevious, required this.onNext});
  final DateTime weekStart, selected;
  final ValueChanged<DateTime> onSelect;
  final VoidCallback onPrevious, onNext;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final month = '${_months[weekStart.month - 1]} ${weekStart.year}';
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
      decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(22), border: Border.all(color: cs.outlineVariant.withOpacity(.55))),
      child: Column(children: [
        Row(children: [
          IconButton(onPressed: onPrevious, visualDensity: VisualDensity.compact, icon: const Icon(Icons.chevron_left_rounded)),
          Expanded(child: Text(month, textAlign: TextAlign.center, style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700))),
          IconButton(onPressed: onNext, visualDensity: VisualDensity.compact, icon: const Icon(Icons.chevron_right_rounded)),
        ]),
        Row(children: [
          for (int i = 0; i < 7; i++)
            Expanded(child: _DayButton(date: weekStart.add(Duration(days: i)), selected: _sameDay(weekStart.add(Duration(days: i)), selected), onTap: () => onSelect(weekStart.add(Duration(days: i))))),
        ]),
      ]),
    );
  }
}

class _DayButton extends StatelessWidget {
  const _DayButton({required this.date, required this.selected, required this.onTap});
  final DateTime date;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final today = _sameDay(date, DateTime.now());
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Material(
        color: selected ? cs.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap, borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Column(children: [
              Text(_weekdays[date.weekday - 1], style: Theme.of(context).textTheme.labelSmall?.copyWith(color: selected ? cs.onPrimary.withOpacity(.8) : cs.onSurfaceVariant, fontWeight: FontWeight.w600)),
              const SizedBox(height: 5),
              Container(
                width: 31, height: 31,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: today && !selected ? cs.primaryContainer : Colors.transparent, shape: BoxShape.circle),
                child: Text('${date.day}', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: selected ? cs.onPrimary : today ? cs.onPrimaryContainer : cs.onSurface)),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _LessonsView extends StatelessWidget {
  const _LessonsView({super.key, required this.lessons, required this.date, required this.progress, required this.columns, required this.horizontalPadding});
  final List<Lesson> lessons;
  final DateTime date;
  final double? Function(DateTime, Lesson) progress;
  final int columns;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: EdgeInsets.fromLTRB(horizontalPadding, 2, horizontalPadding, 18),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: columns, mainAxisExtent: 142, crossAxisSpacing: 12, mainAxisSpacing: 10),
      itemCount: lessons.length,
      itemBuilder: (_, i) => LessonCard(lesson: lessons[i], progress: progress(date, lessons[i])),
    );
  }
}

class _EmptyDay extends StatelessWidget {
  const _EmptyDay({super.key, required this.date});
  final DateTime date;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final weekend = date.weekday == DateTime.sunday;
    return Center(child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 76, height: 76, decoration: BoxDecoration(color: cs.secondaryContainer, shape: BoxShape.circle), child: Icon(weekend ? Icons.weekend_rounded : Icons.event_available_rounded, size: 36, color: cs.onSecondaryContainer)),
        const SizedBox(height: 16),
        Text(weekend ? 'Выходной день' : 'Пар нет', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 5),
        Text('На выбранную дату занятий не запланировано', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
      ]),
    ));
  }
}

bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
