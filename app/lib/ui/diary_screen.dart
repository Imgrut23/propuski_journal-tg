import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/schedule.dart';
import 'lesson_card.dart';

const _weekdays = ['понедельник', 'вторник', 'среда', 'четверг', 'пятница', 'суббота', 'воскресенье'];
const _months = ['января', 'февраля', 'марта', 'апреля', 'мая', 'июня', 'июля', 'августа', 'сентября', 'октября', 'ноября', 'декабря'];
const _totalDays = 7 * 20;

class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key, required this.schedule});

  final Schedule schedule;

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  late final PageController _pc;
  late String _group;
  int _page = 0;
  DateTime _now = DateTime.now();
  Timer? _tick;

  static DateTime _dateFor(int page) => semesterStart.add(Duration(days: page));

  static int _pageFor(DateTime d) {
    final p = DateTime(d.year, d.month, d.day).difference(semesterStart).inDays;
    return p.clamp(0, _totalDays - 1);
  }

  @override
  void initState() {
    super.initState();
    _group = widget.schedule.groups.first;
    _page = _pageFor(DateTime.now());
    _pc = PageController(initialPage: _page);
    _tick = Timer.periodic(const Duration(seconds: 30), (_) => setState(() => _now = DateTime.now()));
    SharedPreferences.getInstance().then((p) {
      final g = p.getString('group');
      if (g != null && widget.schedule.groups.contains(g) && mounted) setState(() => _group = g);
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    _pc.dispose();
    super.dispose();
  }

  Future<void> _setGroup(String g) async {
    setState(() => _group = g);
    (await SharedPreferences.getInstance()).setString('group', g);
  }

  double? _progress(DateTime day, Lesson l) {
    final s = l.span;
    final t = DateTime.now();
    if (s == null || day.year != t.year || day.month != t.month || day.day != t.day) return null;
    final m = t.hour * 60 + t.minute;
    if (m < s.$1 || m >= s.$2) return null;
    return (m - s.$1) / (s.$2 - s.$1);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final d = _dateFor(_page);
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 12, 4),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Дневник', style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                  Text('${_weekdays[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]}',
                      style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                ]),
              ),
              IconButton.filledTonal(
                tooltip: 'Сегодня',
                icon: const Icon(Icons.today_rounded),
                onPressed: () => _pc.animateToPage(_pageFor(DateTime.now()),
                    duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic),
              ),
            ]),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              children: [
                for (final g in widget.schedule.groups)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(label: Text(g), selected: g == _group, onSelected: (_) => _setGroup(g)),
                  ),
              ],
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pc,
              itemCount: _totalDays,
              onPageChanged: (p) => setState(() => _page = p),
              itemBuilder: (_, i) => _DayPage(
                date: _dateFor(i),
                lessons: widget.schedule.lessonsOn(_group, _dateFor(i)),
                progress: (l) => _progress(_dateFor(i), l),
                now: _now,
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _DayPage extends StatelessWidget {
  const _DayPage({required this.date, required this.lessons, required this.progress, required this.now});

  final DateTime date;
  final List<Lesson> lessons;
  final double? Function(Lesson) progress;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    if (lessons.isEmpty) {
      final cs = Theme.of(context).colorScheme;
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(date.weekday == 7 ? Icons.weekend_rounded : Icons.event_available_rounded, size: 56, color: cs.outline),
          const SizedBox(height: 12),
          Text(date.weekday == 7 ? 'Выходной' : 'Пар нет', style: Theme.of(context).textTheme.titleMedium),
        ]),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 24),
      itemCount: lessons.length,
      itemBuilder: (_, i) => LessonCard(lesson: lessons[i], progress: progress(lessons[i])),
    );
  }
}
