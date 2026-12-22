import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../data/schedule.dart';
import 'calendar_export.dart';
import '../../core/fx/fx3d.dart';
import '../../core/journal_service.dart';
import 'report_pdf.dart';
import '../../core/theme/ice_surface.dart';
import '../../core/theme/theme_registry.dart';
import 'diary_format.dart';
import 'lesson_card.dart';
import 'material_bar.dart';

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
  State<DiaryScreen> createState() => DiaryScreenState();
}

class DiaryScreenState extends State<DiaryScreen>
    with WidgetsBindingObserver {
  late DateTime _selectedDate;

  /// Куда листали в последний раз: 1 — вперёд, −1 — назад (для 3D-переворота).
  int _dir = 1;
  DateTime _now = DateTime.now();
  Timer? _tick;

  /// День, для которого уже сработало авто-переключение «пары закончились»
  /// (чтобы после ручного тапа на «Сегодня» экран не прыгал обратно).
  DateTime? _advancedFor;

  // Кэш тяжёлых вычислений: пересчитываются только при изменении данных,
  // а не на каждую минутную перерисовку.
  bool _statsDirty = true;
  String? _statsKey;
  int? _cachedPct;
  int _cachedStreak = 0;
  String? _entriesKey;
  List<DayEntry> _cachedEntries = const [];

  static DateTime _dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.journal.addListener(_markStatsDirty);
    _selectedDate = _clampDate(_now);
    _autoAdvanceIfDayOver(); // открыли приложение вечером — сразу следующий день
    _scheduleTick();
  }

  void _markStatsDirty() => _statsDirty = true;

  /// Таймер срабатывает ровно на границе минуты (а не каждые 30 с),
  /// поэтому «Сейчас/Дальше» и полночь не запаздывают, а лишних перерисовок нет.
  void _scheduleTick() {
    _tick?.cancel();
    final n = DateTime.now();
    final untilNextMinute = Duration(
      milliseconds: 60000 - (n.second * 1000 + n.millisecond) + 50,
    );
    _tick = Timer(untilNextMinute, () {
      _refreshNow();
      _scheduleTick();
    });
  }

  /// Обновляет «сейчас»; на смене суток переключает выбранный день.
  void _refreshNow() {
    if (!mounted) return;
    final prev = _now;
    final now = DateTime.now();
    var selected = _selectedDate;

    // Наступили новые сутки: если смотрели «вчерашний сегодня» — переходим дальше.
    if (_dayOf(now) != _dayOf(prev) && selected == _dayOf(prev)) {
      selected = _clampDate(now);
    }
    final changedDay = selected != _selectedDate;
    setState(() {
      _now = now;
      _selectedDate = selected;
    });
    if (changedDay) _statsDirty = true;
    _autoAdvanceIfDayOver();
  }

  /// Когда закончилась последняя пара сегодняшнего дня — показываем
  /// ближайший учебный день. Срабатывает один раз за день.
  void _autoAdvanceIfDayOver() {
    final today = _dayOf(_now);
    if (_selectedDate != today || _advancedFor == today) return;
    final entries = _entriesFor(widget.journal.group, today);
    final minute = _now.hour * 60 + _now.minute;
    final timed = entries.where((e) => e.end != null).toList();
    if (timed.isEmpty || timed.any((e) => e.end! > minute)) return;
    _advancedFor = today;
    final next = _nextStudyDay(today);
    if (next == _selectedDate) return;
    if (mounted && _tick != null) {
      _dir = 1;
      setState(() => _selectedDate = next);
    } else {
      _selectedDate = next;
    }
  }

  /// Ближайший день с парами/зачётами в пределах недели, иначе просто завтра.
  DateTime _nextStudyDay(DateTime from) {
    final group = widget.journal.group;
    for (int i = 1; i <= 7; i++) {
      final d = _clampDate(DateTime(from.year, from.month, from.day + i));
      if (widget.schedule.lessonsOn(group, d).isNotEmpty ||
          widget.schedule.examsOn(group, d).isNotEmpty) {
        return d;
      }
    }
    return _clampDate(DateTime(from.year, from.month, from.day + 1));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Приложение могло пролежать в фоне всю ночь.
      _refreshNow();
      _scheduleTick();
    } else if (state == AppLifecycleState.paused) {
      _tick?.cancel();
    }
  }

  List<DayEntry> _entriesFor(String group, DateTime date) {
    final key = '$group|${date.year}-${date.month}-${date.day}';
    if (_entriesKey != key) {
      _cachedEntries = buildDayEntries(widget.schedule, group, date);
      _entriesKey = key;
    }
    return _cachedEntries;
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
    WidgetsBinding.instance.removeObserver(this);
    widget.journal.removeListener(_markStatsDirty);
    _tick?.cancel();
    super.dispose();
  }

  void _moveDay(int amount) {
    _dir = amount < 0 ? -1 : 1;
    setState(() =>
        _selectedDate = _clampDate(_selectedDate.add(Duration(days: amount))));
  }

  void _selectDate(DateTime date) {
    final d = _clampDate(date);
    if (d == _dayOf(_now)) _advancedFor = d; // осознанно открыли «сегодня»
    _dir = d.isBefore(_selectedDate) ? -1 : 1;
    setState(() => _selectedDate = d);
  }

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
          final isDarkPref = themeModeIsDark(widget.journal.themeBrightness);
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
                        ButtonSegment(value: 'auto', label: Text('Авто')),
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

  // ---------- Вспомогательные расчёты ----------

  /// Ледяная тема: вкладки, шапка и карточки вморожены в лёд.
  bool get _ice => isIceTheme(widget.journal.themeId);

  bool get _isToday =>
      _selectedDate.year == _now.year &&
      _selectedDate.month == _now.month &&
      _selectedDate.day == _now.day;

  DateTime get _weekMonday => DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day - (_selectedDate.weekday - 1),
      );

  /// «38% пар пройдено» — доля пар семестра, которые уже были.
  String _pairsPercentLabel() {
    final (done, total) =
        widget.schedule.pairsProgress(widget.journal.group, _now);
    if (total == 0) return '';
    final pct = (done * 100 / total).round();
    return '$pct% пройдено';
  }

  String _weekRange() {
    final a = _weekMonday;
    final b = DateTime(a.year, a.month, a.day + 5);
    if (a.month == b.month) {
      return '${a.day}–${b.day} ${_months[b.month - 1]}';
    }
    return '${a.day} ${_months[a.month - 1]} – ${b.day} ${_months[b.month - 1]}';
  }

  String _daySummary(List<DayEntry> entries, AcademicPeriod? period) {
    final parts = <String>[weekdayShortLower[_selectedDate.weekday - 1]];
    if (entries.isEmpty) {
      if (period != null) {
        parts.add(period.label.toLowerCase());
      } else {
        parts.add(_selectedDate.weekday == DateTime.sunday
            ? 'выходной'
            : 'пар нет');
      }
      return parts.join(' · ');
    }
    parts.add(pairsWord(entries.length));
    int? from;
    int? to;
    for (final e in entries) {
      if (e.start != null && (from == null || e.start! < from)) from = e.start;
      if (e.end != null && (to == null || e.end! > to)) to = e.end;
    }
    if (from != null && to != null) {
      parts.add('${fmtMinPadded(from)}–${fmtMinPadded(to)}');
    }
    final kinds = <String>[];
    for (final e in entries) {
      if (!e.isAssessment) continue;
      final k = e.kind.toLowerCase();
      if (!kinds.contains(k)) kinds.add(k);
    }
    if (kinds.isNotEmpty) parts.add(kinds.join(', '));
    return parts.join(' · ');
  }

  /// Процент посещённых часов по отметкам текущего пользователя.
  int? _attendancePct(String? me) {
    if (me == null) return null;
    final today = DateTime(_now.year, _now.month, _now.day);
    final group = widget.journal.group;
    int planned = 0;
    int missed = 0;
    var d = semesterStart;
    while (!d.isAfter(today)) {
      if (d.weekday != DateTime.sunday) {
        final n = widget.schedule.lessonsOn(group, d).length;
        if (n > 0) {
          planned += n * 2;
          missed += widget.journal.getMark(d, me).missedHours;
        }
      }
      d = DateTime(d.year, d.month, d.day + 1);
    }
    if (planned == 0) return null;
    final pct = ((planned - missed) / planned * 100).clamp(0, 100);
    return pct.round();
  }

  /// Индекс записи для карточки «Дальше / Сейчас» и признак «идёт сейчас».
  (int, bool)? _heroTarget(List<DayEntry> entries) {
    if (!_isToday || entries.isEmpty) return null;
    final minute = _now.hour * 60 + _now.minute;
    for (int i = 0; i < entries.length; i++) {
      final s = entries[i].start;
      final e = entries[i].end;
      if (s == null || e == null) continue;
      if (minute >= s && minute < e) return (i, true);
      if (minute < s) return (i, false);
    }
    return null;
  }

  double? _progress(DayEntry e) {
    if (!_isToday || e.start == null || e.end == null) return null;
    final minute = _now.hour * 60 + _now.minute;
    if (minute < e.start! || minute >= e.end!) return null;
    return (minute - e.start!) / (e.end! - e.start!);
  }

  /// Действия дневника (дата, зачёты, PDF, календарь, темы) — открываются из меню-гамбургера.
  void openActions() => _openActions(resolveActivePalette(
      widget.journal.themeId, widget.journal.themeBrightness));

  void _openActions(ThemePalette palette) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        final group = widget.journal.group;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.calendar_today_outlined),
                title: const Text('Выбрать дату'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickDate();
                },
              ),
              if (widget.schedule.allExams(group).isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.school_outlined),
                  title: const Text('Зачёты и экзамены'),
                  onTap: () {
                    Navigator.pop(ctx);
                    _showExamsModal(group);
                  },
                ),
              if (!widget.journal.isGuest && !widget.journal.journalOff)
                ListTile(
                  leading: const Icon(Icons.picture_as_pdf_outlined),
                  title: const Text('Отчёт по пропускам (PDF)'),
                  onTap: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    Navigator.pop(ctx);
                    var ok = false;
                    try {
                      ok = await exportAbsenceReport(widget.journal);
                    } catch (_) {}
                    if (!ok) {
                      messenger.showSnackBar(const SnackBar(
                          content: Text('Не получилось открыть PDF')));
                    }
                  },
                ),
              ListTile(
                leading: const Icon(Icons.event_available_outlined),
                title: const Text('Расписание в календарь'),
                onTap: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  Navigator.pop(ctx);
                  var ok = false;
                  try {
                    ok = await exportCalendar(widget.schedule, group);
                  } catch (_) {}
                  if (!ok) {
                    messenger.showSnackBar(const SnackBar(
                        content: Text(
                            'Не получилось: нет пар или нечем открыть файл календаря')));
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.palette_outlined),
                title: const Text('Оформление и темы'),
                onTap: () {
                  Navigator.pop(ctx);
                  _openQuickThemeSheet(context);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  // ---------- Шапка ----------

  Widget _buildHeader(
    BuildContext context,
    ThemePalette palette,
    List<DayEntry> entries,
    AcademicPeriod? period,
    String? me,
  ) {
    final onAcc = _onAcc(palette);
    final showStats = me != null && !widget.journal.journalOff;
    final statsKey = '$me|${widget.journal.group}|${_now.year}-${_now.month}-${_now.day}';
    if (_statsDirty || _statsKey != statsKey) {
      _cachedPct = showStats ? _attendancePct(me) : null;
      _cachedStreak = showStats ? widget.journal.calculateStreak(me!) : 0;
      _statsKey = statsKey;
      _statsDirty = false;
    }
    final pct = showStats ? _cachedPct : null;
    final monday = _weekMonday;
    final today = DateTime(_now.year, _now.month, _now.day);
    final selDay = DateTime(
        _selectedDate.year, _selectedDate.month, _selectedDate.day);
    DateTime dayAt(int i) =>
        DateTime(monday.year, monday.month, monday.day + i);

    Widget pill(Widget child, {Color? color}) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: color ?? palette.soft.withOpacity(0.8),
            borderRadius: BorderRadius.circular(99),
          ),
          child: child,
        );

    Widget arrow(IconData icon, VoidCallback onTap) => GestureDetector(
          onTap: onTap,
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: palette.soft.withOpacity(0.8),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: palette.ink),
          ),
        );

    final headerMargin = EdgeInsets.fromLTRB(
        10, MediaQuery.of(context).padding.top + 6, 10, 0);
    final headerContent = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              PopupMenuButton<String>(
                tooltip: 'Группа',
                onSelected: widget.journal.setGroup,
                itemBuilder: (_) => [
                  for (final g in widget.schedule.groups)
                    PopupMenuItem<String>(value: g, child: Text(g)),
                ],
                child: pill(
                  Text(
                    widget.journal.group,
                    style: TextStyle(
                      color: palette.acc,
                      fontWeight: FontWeight.w800,
                      fontSize: 11.5,
                    ),
                  ),
                ),
              ),
              if (pct != null) ...[
                const SizedBox(width: 6),
                pill(
                  Text(
                    '$pct%',
                    style: TextStyle(
                      color: palette.ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 11.5,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              Flexible(
                child: Text(
                  _pairsPercentLabel(),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: palette.mute,
                    fontWeight: FontWeight.w700,
                    fontSize: 10.5,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _selectDate(_now),
                onLongPress: _pickDate,
                child: pill(
                  Text(
                    'Сегодня',
                    style: TextStyle(
                      color: palette.ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              arrow(Icons.chevron_left_rounded, () => _moveDay(-7)),
              const SizedBox(width: 6),
              for (int i = 0; i < 6; i++) ...[
                Expanded(
                  child: _DayPill(
                    date: dayAt(i),
                    palette: palette,
                    onAcc: onAcc,
                    selected: dayAt(i) == selDay,
                    isToday: dayAt(i) == today,
                    ice: _ice,
                    hasExam: widget.schedule
                        .examsOn(widget.journal.group, dayAt(i))
                        .isNotEmpty,
                    onTap: () => _selectDate(dayAt(i)),
                  ),
                ),
                if (i < 5) const SizedBox(width: 5),
              ],
              const SizedBox(width: 6),
              arrow(Icons.chevron_right_rounded, () => _moveDay(7)),
            ],
          ),
        ],
      );

    if (_ice) {
      return Padding(
        padding: headerMargin,
        child: IceSurface(
          palette: palette,
          seed: 7,
          cracks: 3,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: headerContent,
          ),
        ),
      );
    }

    return Container(
      margin: headerMargin,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Color.alphaBlend(palette.card.withOpacity(0.92), palette.page),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.acc.withOpacity(0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: headerContent,
    );
  }

  Color _onAcc(ThemePalette p) =>
      p.onAcc;

  // ---------- Карточка «Дальше / Сейчас» ----------

  /// Плашка в карточке дня: «5 пар», а сегодня — «Осталось 3 пары» /
  /// «Пары закончились» (как `pairs-left.js` на сайте; зачёты и экзамены
  /// не считаются).
  String _pairsPillText(List<DayEntry> entries) {
    if (!_isToday) return pairsWord(entries.length);
    final minute = _now.hour * 60 + _now.minute;
    final timed = entries.where((e) => e.end != null && !e.isAssessment);
    if (timed.isEmpty) return pairsWord(entries.length);
    final left = timed.where((e) => e.end! > minute).length;
    if (left == 0) return 'Пары закончились';
    return 'Осталось ${pairsWord(left)}';
  }

  Widget _buildHero(
    ThemePalette palette,
    List<DayEntry> entries,
    int? target,
    bool running,
  ) {
    final finished = target == null && _isToday;
    final idx = target ?? 0;
    final e = entries[idx];
    final upcoming = target != null;
    final kicker = upcoming
        ? '${running ? 'СЕЙЧАС' : 'ДАЛЬШЕ'} · ПАРА ${idx + 1} ИЗ ${entries.length}'
        : finished
            ? 'НА СЕГОДНЯ ВСЁ'
            : '${weekdayShortUpper[_selectedDate.weekday - 1]} ${_selectedDate.day} · ${pairsWord(entries.length).toUpperCase()}';
    final title = upcoming
        ? e.subject
        : finished
            ? 'Пары закончились'
            : 'Первая пара · ${e.subject}';
    final meta = finished
        ? 'Было ${pairsWord(entries.length)}'
        : [
            if (e.kind.isNotEmpty) e.kind,
            e.rangeLabel,
            if (e.room.isNotEmpty) e.room,
          ].join(' · ');
    final onAcc = _onAcc(palette);
    final minute = _now.hour * 60 + _now.minute;
    final left = running ? (e.end! - minute) : 0;
    final inMin = running ? 0 : (e.start! - minute);

    // Объёмный шар: свет сверху слева, тень снизу справа.
    Widget sphere(double size) => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              center: const Alignment(-0.45, -0.5),
              radius: 0.9,
              colors: [
                Colors.white.withOpacity(0.28),
                Colors.white.withOpacity(0.04),
                Colors.black.withOpacity(0.18),
              ],
              stops: const [0, 0.45, 1],
            ),
          ),
        );

    // Слой на своей «глубине»: чем больше depth, тем сильнее смещается.
    Widget layer(ValueNotifier<Offset> tilt, double depth, Widget child) =>
        ValueListenableBuilder<Offset>(
          valueListenable: tilt,
          child: child,
          builder: (_, v, child) =>
              Transform.translate(offset: v * depth, child: child),
        );

    Widget face(ValueNotifier<Offset> tilt) => Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [palette.acc, palette.acc2],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: palette.acc.withOpacity(0.22),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Positioned(
                top: -50, right: -34, child: layer(tilt, 18, sphere(150))),
            Positioned(
                bottom: -46, right: 44, child: layer(tilt, -14, sphere(110))),
            if (_ice)
              IceOverlay(
                palette: palette,
                borderRadius: BorderRadius.circular(20),
                seed: iceSeed('hero|${e.subject}'),
                cracks: 4,
                glow: true,
                lineColor: Colors.white,
              ),
            layer(tilt, 5, Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          kicker,
                          style: TextStyle(
                            color: onAcc.withOpacity(0.78),
                            fontWeight: FontWeight.w900,
                            fontSize: 10.5,
                            letterSpacing: 1.3,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          _pairsPillText(entries),
                          style: TextStyle(
                            color: onAcc,
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: TextStyle(
                      color: onAcc,
                      fontWeight: FontWeight.w900,
                      fontSize: 25,
                      height: 1.1,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    meta,
                    style: TextStyle(
                      color: onAcc.withOpacity(0.82),
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 3),
                  if (upcoming) Text(
                    running
                        ? 'осталось ${fmtDuration(left)}'
                        : 'через ${fmtDuration(inMin)}',
                    style: TextStyle(
                      color: onAcc,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                  if (running) ...[
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: ((minute - e.start!) / (e.end! - e.start!))
                            .clamp(0.0, 1.0),
                        minHeight: 6,
                        backgroundColor: Colors.black.withOpacity(0.15),
                        valueColor: AlwaysStoppedAnimation<Color>(onAcc),
                      ),
                    ),
                  ],
                ],
              ),
            )),
          ],
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Tilt3D(builder: (_, tilt) => face(tilt)),
    );
  }

  Widget _sectionLabel(ThemePalette palette, String text) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 0, 2, 10),
        child: Row(
          children: [
            Text(
              text,
              style: TextStyle(
                color: palette.acc,
                fontWeight: FontWeight.w900,
                fontSize: 11,
                letterSpacing: 1.6,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                height: 1,
                color: palette.mute.withOpacity(0.25),
              ),
            ),
          ],
        ),
      );

  // ---------- Экран ----------

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.journal,
      builder: (context, _) {
        final cs = Theme.of(context).colorScheme;
        final palette = resolveActivePalette(
            widget.journal.themeId, widget.journal.themeBrightness);
        final group = widget.journal.group;
        final entries = _entriesFor(group, _selectedDate);
        final period = widget.schedule.periodOn(group, _selectedDate);
        final payReminder = widget.journal.activePaymentReminder();
        final width = MediaQuery.sizeOf(context).width;
        final horizontalPad = width >= 700 ? 28.0 : 16.0;
        final me = widget.journal.currentUser;
        final myMark =
            me != null ? widget.journal.getMark(_selectedDate, me) : null;
        final hero = _heroTarget(entries);
        final dayLabel = relativeDay(_selectedDate, _now);
        final onAcc = _onAcc(palette);

        Widget card(int i, {bool dim = false}) => Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: LessonCard(
                entry: entries[i],
                palette: palette,
                dayLabel: dayLabel,
                stylePack: widget.journal.stylePack,
                ice: _ice && widget.journal.stylePack == 'auto',
                progress: _progress(entries[i]),
                dimmed: dim,
                userMarkCode: entries[i].isExam
                    ? ''
                    : _markForIndex(myMark, entries[i].number, i),
              ),
            );

        final children = <Widget>[];
        if (period != null) children.add(_PeriodBanner(period: period));

        if (entries.isNotEmpty) {
          final idx = hero?.$1;
          children.add(
              _buildHero(palette, entries, idx, hero?.$2 ?? false));
          // Вопросы к паре из верхней карточки: в списке ниже её нет.
          if (idx != null && !entries[idx].isExam && !entries[idx].isAssessment) {
            children.add(MaterialBar(
              subject: entries[idx].subject,
              kind: entries[idx].kind,
              detail: entries[idx].teacher,
              palette: palette,
            ));
          }
          if (idx != null) {
            if (idx < entries.length - 1) {
              children.add(_sectionLabel(palette, 'ДАЛЬШЕ'));
              for (int i = idx + 1; i < entries.length; i++) {
                children.add(card(i));
              }
            }
            if (idx > 0) {
              children.add(_sectionLabel(palette, 'БЫЛО'));
              for (int i = 0; i < idx; i++) {
                children.add(card(i, dim: true));
              }
            }
          } else {
            children.add(
                _sectionLabel(palette, _isToday ? 'БЫЛО' : 'РАСПИСАНИЕ ДНЯ'));
            for (int i = 0; i < entries.length; i++) {
              children.add(card(i, dim: _isToday));
            }
          }
        }

        // Ключ содержит день: при перелистывании карточки появляются заново.
        final dayKey = '$group-${_selectedDate.toIso8601String()}';
        final animated = <Widget>[
          for (int i = 0; i < children.length; i++)
            FlipIn(key: ValueKey('$dayKey-$i'), index: i, child: children[i]),
        ];

        final Widget body = (entries.isEmpty && period == null)
            ? _EmptyDay(
                key: ValueKey('${_selectedDate.toIso8601String()}-empty'),
                date: _selectedDate,
              )
            : ListView(
                key: ValueKey(dayKey),
                padding:
                    EdgeInsets.fromLTRB(horizontalPad, 16, horizontalPad, 110),
                children: animated,
              );

        return Stack(
          children: [
            Column(
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: _buildHeader(context, palette, entries, period, me),
                  ),
                ),

                // Напоминание об оплате обучения (если подходит срок)
                if (payReminder != null)
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                            horizontalPad, 12, horizontalPad, 0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: cs.primaryContainer.withOpacity(0.55),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const Text('💳 ',
                                  style: TextStyle(fontSize: 18)),
                              Expanded(
                                child: Text(
                                  'Оплата за 3 курс: ${payReminder.pct}% — ${payReminder.sumByn} руб. (до ${payReminder.to.split('-').reversed.join('.')})',
                                  style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700),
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
                    ),
                  ),

                // Отметка текущего пользователя на выбранный день
                if (me != null && !widget.journal.journalOff)
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                            horizontalPad, 12, horizontalPad, 0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 9),
                          decoration: BoxDecoration(
                            color: palette.card.withOpacity(0.7),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: palette.mute.withOpacity(0.22)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.person_outline_rounded,
                                  size: 18, color: palette.acc),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '$me: ${myMark!.describe()}',
                                  style: TextStyle(
                                    color: palette.ink,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                // Карточки со свайпом по дням
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onHorizontalDragEnd: (details) {
                          final velocity = details.primaryVelocity ?? 0;
                          if (velocity.abs() > 180) {
                            _moveDay(velocity < 0 ? 1 : -1);
                          }
                        },
                        child: AnimatedSwitcher(
                          duration:
                              MediaQuery.of(context).disableAnimations
                                  ? Duration.zero
                                  : const Duration(milliseconds: 380),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          transitionBuilder: (child, anim) {
                            final incoming = child.key == body.key;
                            final side = (incoming ? 1 : -1) * _dir;
                            return AnimatedBuilder(
                              animation: anim,
                              child: child,
                              builder: (_, child) {
                                final rest = 1 - anim.value;
                                return FadeTransition(
                                  opacity: anim,
                                  child: FractionalTranslation(
                                    translation: Offset(0.45 * side * rest, 0),
                                    child: Transform(
                                      alignment: Alignment.center,
                                      transform: perspective3d(
                                          ry: -1.1 * side * rest),
                                      child: child,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                          child: body,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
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


class _DayPill extends StatelessWidget {
  const _DayPill({
    required this.date,
    required this.palette,
    required this.onAcc,
    required this.selected,
    required this.isToday,
    required this.hasExam,
    required this.onTap,
    this.ice = false,
  });

  final DateTime date;
  final ThemePalette palette;
  final Color onAcc;
  final bool selected;
  final bool isToday;
  final bool hasExam;
  final VoidCallback onTap;
  final bool ice;

  @override
  Widget build(BuildContext context) {
    final label = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '${date.day}',
          style: TextStyle(
            color: selected ? onAcc : palette.ink,
            fontWeight: FontWeight.w800,
            fontSize: 14.5,
            height: 1.1,
          ),
        ),
        Text(
          weekdayShortUpper[date.weekday - 1],
          style: TextStyle(
            color: selected
                ? onAcc.withOpacity(0.75)
                : (ice ? palette.mute : palette.acc2.withOpacity(0.9)),
            fontWeight: FontWeight.w700,
            fontSize: 9,
            letterSpacing: 0.4,
            height: 1.1,
          ),
        ),
      ],
    );

    final still = MediaQuery.of(context).disableAnimations;
    return GestureDetector(
      onTap: onTap,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: selected ? 1.0 : 0.0),
        duration: still ? Duration.zero : const Duration(milliseconds: 420),
        curve: Curves.easeInOutCubic,
        builder: (_, v, child) {
          // Полный оборот вокруг оси Y с небольшим «подскоком».
          final lift = math.sin(v * math.pi);
          return Transform.translate(
            offset: Offset(0, -5 * lift),
            child: Transform(
              alignment: Alignment.center,
              transform: perspective3d(ry: selected ? (1 - v) * 2 * math.pi : 0),
              child: child,
            ),
          );
        },
        child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (ice)
            SizedBox(
              height: 40,
              child: IceSurface(
                palette: palette,
                borderRadius: BorderRadius.circular(14),
                seed: 31 + date.day * 13 + date.month,
                cracks: selected ? 2 : 1,
                tint: selected ? palette.acc : null,
                glow: selected,
                outline: (!selected && isToday) ? palette.acc : null,
                shadow: selected,
                child: Center(child: label),
              ),
            )
          else
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? palette.acc
                    : palette.soft.withOpacity(0.45),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected
                      ? Colors.transparent
                      : isToday
                          ? palette.acc
                          : palette.mute.withOpacity(0.22),
                ),
              ),
              child: label,
            ),
          if (hasExam)
            Positioned(
              top: -3,
              right: -2,
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5484D),
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: Colors.white.withOpacity(0.7), width: 1),
                ),
              ),
            ),
        ],
      ),
      ),
    );
  }
}

class _PeriodBanner extends StatelessWidget {
  const _PeriodBanner({required this.period});
  final AcademicPeriod period;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
