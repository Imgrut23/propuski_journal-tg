import 'dart:async';
import 'package:flutter/material.dart';
import '../data/schedule.dart';
import '../services/journal_service.dart';
import '../services/theme_registry.dart';
import 'lesson_card.dart';

const _weekdayFull = [
  'понедельник',
  'вторник',
  'среда',
  'четверг',
  'пятница',
  'суббота',
  'воскресенье'
];
const _months = [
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
const _totalDays = 7 * 20;

class DiaryScreen extends StatefulWidget {
  const DiaryScreen({
    super.key,
    required this.schedule,
    required this.journal,
  });

  final Schedule schedule;
  final JournalController journal;

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  late DateTime _selectedDate;
  DateTime _now = DateTime.now();
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _selectedDate = _clampDate(DateTime.now());
    _tick = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() => _now = DateTime.now());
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

  void _moveDay(int amount) {
    setState(() =>
        _selectedDate = _clampDate(_selectedDate.add(Duration(days: amount))));
  }

  void _selectDate(DateTime date) =>
      setState(() => _selectedDate = _clampDate(date));

  Future<void> _pickDate() async {
    final last = semesterStart.add(const Duration(days: _totalDays - 1));
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: semesterStart,
      lastDate: last,
    );
    if (picked != null) _selectDate(picked);
  }

  void _showExamsModal(String group) {
    final exams = widget.schedule.allExams(group);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          maxChildSize: 0.92,
          builder: (_, scrollCtrl) => ListView(
            controller: scrollCtrl,
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
            children: [
              Text(
                'Зачёты и экзамены · $group',
                style: Theme.of(ctx)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              if (exams.isEmpty)
                Text('Расписание сессии для этой группы пока не добавлено',
                    style: TextStyle(color: cs.onSurfaceVariant))
              else
                for (final ex in exams)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainer,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: cs.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 9, vertical: 3),
                              decoration: BoxDecoration(
                                color: ex.kind == 'Экзамен'
                                    ? cs.error.withOpacity(0.20)
                                    : cs.primaryContainer,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${ex.kind} · ${ex.date.split('-').reversed.join('.')} · ${ex.time}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: ex.kind == 'Экзамен'
                                      ? cs.error
                                      : cs.onPrimaryContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          ex.subject,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 16),
                        ),
                        if (ex.detail.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(ex.detail,
                              style: TextStyle(
                                  color: cs.onSurfaceVariant, fontSize: 13)),
                        ],
                      ],
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }

  void _openQuickThemeSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => AnimatedBuilder(
        animation: widget.journal,
        builder: (ctx, _) {
          final cs = Theme.of(ctx).colorScheme;
          final isDarkPref = widget.journal.themeBrightness != 'light';
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.72,
            maxChildSize: 0.92,
            builder: (_, scrollCtrl) => ListView(
              controller: scrollCtrl,
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Оформление и темы',
                        style: Theme.of(ctx)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'light', label: Text('День')),
                        ButtonSegment(value: 'dark', label: Text('Ночь')),
                      ],
                      selected: {widget.journal.themeBrightness},
                      onSelectionChanged: (s) =>
                          widget.journal.setThemeBrightness(s.first),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text('Вид карточек',
                    style: TextStyle(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                        fontSize: 13)),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final sp in stylePackOptions)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text('${sp.icon} ${sp.name}'),
                            selected: widget.journal.stylePack == sp.id,
                            onSelected: (_) =>
                                widget.journal.setStylePack(sp.id),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text('Авто-темы',
                    style: TextStyle(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                        fontSize: 13)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('🌤 Небо (7 фаз)'),
                      selected: widget.journal.themeId == 'sky',
                      onSelected: (_) => widget.journal.setTheme('sky'),
                    ),
                    ChoiceChip(
                      label: const Text('🗓 Сезон (авто)'),
                      selected: widget.journal.themeId == 'season',
                      onSelected: (_) => widget.journal.setTheme('season'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text('Все темы (${appThemes.length})',
                    style: TextStyle(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                        fontSize: 13)),
                const SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisExtent: 74,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: appThemes.length,
                  itemBuilder: (_, i) {
                    final t = appThemes[i];
                    final pal = isDarkPref ? t.dark : t.light;
                    final sel = widget.journal.themeId == t.id;
                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => widget.journal.setTheme(t.id),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: pal.card,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: sel ? pal.acc : pal.mute.withOpacity(0.25),
                            width: sel ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(t.icon, style: const TextStyle(fontSize: 18)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                t.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: pal.ink,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            if (sel)
                              Icon(Icons.check_circle_rounded,
                                  color: pal.acc, size: 16),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget? _buildHeroCard(
      BuildContext context, List<Lesson> lessons, ThemePalette palette) {
    final isToday = _selectedDate.year == _now.year &&
        _selectedDate.month == _now.month &&
        _selectedDate.day == _now.day;
    if (!isToday || lessons.isEmpty) return null;

    final minute = _now.hour * 60 + _now.minute;
    Lesson? current;
    double curProg = 0;
    int curLeftMin = 0;
    Lesson? next;
    int nextInMin = 0;

    for (final l in lessons) {
      final sp = l.span;
      if (sp == null) continue;
      if (minute >= sp.$1 && minute < sp.$2) {
        current = l;
        curProg = (minute - sp.$1) / (sp.$2 - sp.$1);
        curLeftMin = sp.$2 - minute;
        break;
      }
      if (minute < sp.$1 && next == null) {
        next = l;
        nextInMin = sp.$1 - minute;
      }
    }

    final target = current ?? next;
    if (target == null) return null;
    final isRunning = current != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(palette.acc.withOpacity(0.22), palette.card),
            Color.alphaBlend(palette.acc2.withOpacity(0.16), palette.soft),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: palette.acc.withOpacity(0.45), width: 1.3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: palette.acc,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  isRunning ? 'СЕЙЧАС ИДЁТ' : 'ДАЛЕЕ ПО РАСПИСАНИЮ',
                  style: TextStyle(
                    color: palette.isDark
                        ? const Color(0xFF10131C)
                        : Colors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                isRunning
                    ? 'осталось $curLeftMin мин'
                    : 'через $nextInMin мин',
                style: TextStyle(
                  color: palette.acc,
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            target.subject,
            style: TextStyle(
              color: palette.ink,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${target.number} · ${target.time.replaceAll('\n', ' ')}',
            style: TextStyle(color: palette.mute, fontSize: 13),
          ),
          if (isRunning) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: curProg.clamp(0.0, 1.0),
                minHeight: 6,
                backgroundColor: palette.ink.withOpacity(0.12),
                valueColor: AlwaysStoppedAnimation<Color>(palette.acc),
              ),
            ),
          ],
        ],
      ),
    );
  }

  double? _progress(DateTime day, Lesson lesson) {
    final span = lesson.span;
    if (span == null ||
        day.year != _now.year ||
        day.month != _now.month ||
        day.day != _now.day) return null;
    final minute = _now.hour * 60 + _now.minute;
    if (minute < span.$1 || minute >= span.$2) return null;
    return (minute - span.$1) / (span.$2 - span.$1);
  }

  String _pairsLeftLabel(List<Lesson> lessons) {
    final isToday = _selectedDate.year == _now.year &&
        _selectedDate.month == _now.month &&
        _selectedDate.day == _now.day;
    if (!isToday || lessons.isEmpty) return '';
    final minute = _now.hour * 60 + _now.minute;
    int left = 0;
    for (final l in lessons) {
      final sp = l.span;
      if (sp != null && sp.$2 > minute) left++;
    }
    if (left == 0) return 'Пары на сегодня закончились';
    final mod10 = left % 10;
    final mod100 = left % 100;
    final word = (mod10 == 1 && mod100 != 11)
        ? 'пара'
        : (mod10 >= 2 && mod10 <= 4 && (mod100 < 10 || mod100 >= 20))
            ? 'пары'
            : 'пар';
    return 'Осталось $left $word';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.journal,
      builder: (context, _) {
        final cs = Theme.of(context).colorScheme;
        final palette = resolveActivePalette(widget.journal.themeId, widget.journal.themeBrightness);
        final heroCard = _buildHeroCard(context, lessons, palette);
        final group = widget.journal.group;
        final lessons = widget.schedule.lessonsOn(group, _selectedDate);
        final period = widget.schedule.periodOn(group, _selectedDate);
        final dayExams = widget.schedule.examsOn(group, _selectedDate);
        final payReminder = widget.journal.activePaymentReminder();
        final width = MediaQuery.sizeOf(context).width;
        final horizontalPad = width >= 700 ? 28.0 : 18.0;
        final me = widget.journal.currentUser;
        final myMark =
            me != null ? widget.journal.getMark(_selectedDate, me) : null;
        final pairsLeft = _pairsLeftLabel(lessons);
        final streak = me != null ? widget.journal.calculateStreak(me) : 0;

        return SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Верхний заголовок: «Дневник» + дата + кнопки сессии и календаря
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                        horizontalPad, 16, horizontalPad, 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'Дневник',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium
                                        ?.copyWith(
                                          color: cs.onSurface,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.5,
                                        ),
                                  ),
                                  if (me != null && streak > 0) ...[
                                    const SizedBox(width: 10),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 9, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: cs.primaryContainer,
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                      child: Text(
                                        '🔥 $streak дн.',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: cs.onPrimaryContainer,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${_weekdayFull[_selectedDate.weekday - 1]}, ${_selectedDate.day} ${_months[_selectedDate.month - 1]}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      color: cs.onSurfaceVariant,
                                      fontWeight: FontWeight.w500,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _openQuickThemeSheet(context),
                          child: Container(
                            width: 44,
                            height: 44,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerHigh,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.palette_outlined,
                              color: cs.onSurface,
                              size: 20,
                            ),
                          ),
                        ),
                        if (widget.schedule.allExams(group).isNotEmpty) ...[
                          GestureDetector(
                            onTap: () => _showExamsModal(group),
                            child: Container(
                              width: 44,
                              height: 44,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                color: cs.surfaceContainerHigh,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.school_outlined,
                                color: cs.onSurface,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                        GestureDetector(
                          onTap: _pickDate,
                          onLongPress: () => _selectDate(_clampDate(_now)),
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: cs.primaryContainer,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.calendar_today_outlined,
                              color: cs.onPrimaryContainer,
                              size: 21,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Чипы выбора группы
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                        horizontalPad, 0, horizontalPad, 12),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final g in widget.schedule.groups)
                            Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: FilterChip(
                                label: Text(g),
                                selected: g == group,
                                onSelected: (_) => widget.journal.setGroup(g),
                                showCheckmark: true,
                                checkmarkColor: cs.onPrimaryContainer,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                labelStyle: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: g == group
                                      ? cs.onPrimaryContainer
                                      : cs.onSurface,
                                ),
                                selectedColor: cs.primaryContainer,
                                backgroundColor: Colors.transparent,
                                side: BorderSide(
                                  color: g == group
                                      ? Colors.transparent
                                      : cs.outlineVariant,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  // Напоминание об оплате обучения (если подходит срок)
                  if (payReminder != null)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                          horizontalPad, 0, horizontalPad, 10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: cs.primaryContainer.withOpacity(0.55),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            const Text('💳 ', style: TextStyle(fontSize: 18)),
                            Expanded(
                              child: Text(
                                'Оплата за 3 курс: ${payReminder.pct}% — ${payReminder.sumByn} руб. (до ${payReminder.to.split('-').reversed.join('.')})',
                                style: const TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w700),
                              ),
                            ),
                            TextButton(
                              onPressed: () => widget.journal
                                  .markInstallmentPaid(payReminder.id),
                              child: const Text('Оплачено'),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Статус пользователя и остаток пар на сегодня
                  if (me != null || pairsLeft.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                          horizontalPad, 0, horizontalPad, 12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainer,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: cs.outlineVariant),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.person_outline_rounded,
                                size: 18, color: cs.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                me != null
                                    ? '$me: ${myMark!.describe()}'
                                    : pairsLeft,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                            if (me != null && pairsLeft.isNotEmpty)
                              Text(
                                pairsLeft,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                      color: cs.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                          ],
                        ),
                      ),
                    ),

                  // Карточки пар / периода / экзамена со свайпом по дням
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onHorizontalDragEnd: (details) {
                        final velocity = details.primaryVelocity ?? 0;
                        if (velocity.abs() > 180) {
                          _moveDay(velocity < 0 ? 1 : -1);
                        }
                      },
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        switchInCurve: Curves.easeOutCubic,
                        child: (lessons.isEmpty &&
                                dayExams.isEmpty &&
                                period == null)
                            ? _EmptyDay(
                                key: ValueKey(
                                    '${_selectedDate.toIso8601String()}-empty'),
                                date: _selectedDate,
                              )
                            : ListView(
                                key: ValueKey(
                                    '$group-${_selectedDate.toIso8601String()}'),
                                padding: EdgeInsets.fromLTRB(
                                    horizontalPad, 2, horizontalPad, 24),
                                children: [
                                  if (heroCard != null) heroCard,
                                  if (period != null)
                                    _PeriodBanner(period: period),
                                  for (final ex in dayExams)
                                    _ExamBanner(exam: ex),
                                  for (int i = 0; i < lessons.length; i++) ...[
                                    LessonCard(
                                      lesson: lessons[i],
                                      palette: palette,
                                      stylePack: widget.journal.stylePack,
                                      progress:
                                          _progress(_selectedDate, lessons[i]),
                                      userMarkCode: _markForIndex(
                                          myMark, lessons[i].number, i),
                                    ),
                                    const SizedBox(height: 12),
                                  ],
                                ],
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _markForIndex(DayMark? myMark, String numberStr, int fallback) {
    if (myMark == null) return '';
    final m = RegExp(r'(\d+)').firstMatch(numberStr);
    int idx = fallback.clamp(0, 3);
    if (m != null) {
      final n = int.tryParse(m.group(1)!);
      if (n != null && n >= 1 && n <= 4) idx = n - 1;
    }
    return myMark.pairs[idx];
  }
}

class _PeriodBanner extends StatelessWidget {
  const _PeriodBanner({required this.period});
  final AcademicPeriod period;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.primaryContainer.withOpacity(0.45),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.primary.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            period.label,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w800, color: cs.primary),
          ),
          const SizedBox(height: 4),
          Text(period.note, style: TextStyle(color: cs.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _ExamBanner extends StatelessWidget {
  const _ExamBanner({required this.exam});
  final ExamItem exam;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.primary, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${exam.kind} · ${exam.time}',
            style: TextStyle(
                color: cs.primary, fontWeight: FontWeight.w800, fontSize: 13),
          ),
          const SizedBox(height: 6),
          Text(
            exam.subject,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
          ),
          if (exam.detail.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(exam.detail, style: TextStyle(color: cs.onSurfaceVariant)),
          ],
        ],
      ),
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
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: cs.surfaceContainerHigh,
                shape: BoxShape.circle,
              ),
              child: Icon(
                weekend
                    ? Icons.weekend_rounded
                    : Icons.event_available_rounded,
                size: 34,
                color: cs.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              weekend ? 'Выходной день' : 'Пар нет',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'Свайпните влево или вправо для смены дня',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
