import 'package:flutter/material.dart';
import '../../core/journal_service.dart';
import '../../core/theme/theme_registry.dart';
import '../../data/schedule.dart';
import '../../shared/date_sheet.dart';
import 'calendar_export.dart';
import 'report_pdf.dart';

/// Окно «Отчёт PDF»: период и кого включать.
Future<void> showReportSheet(BuildContext context, JournalController journal) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _ReportSheet(journal: journal),
    );

/// Окно «В календарь»: период, что выгружать и напоминание.
Future<void> showCalendarSheet(
        BuildContext context, Schedule schedule, String group) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _CalendarSheet(schedule: schedule, group: group),
    );

class _Frame extends StatelessWidget {
  const _Frame({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800)),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      );
}

Widget _caption(BuildContext context, String text) => Padding(
      padding: const EdgeInsets.fromLTRB(2, 14, 2, 6),
      child: Text(text,
          style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
              fontSize: 13)),
    );

enum _Period { semester, month, previous, custom }

class _ReportSheet extends StatefulWidget {
  const _ReportSheet({required this.journal});
  final JournalController journal;

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  _Period _period = _Period.semester;
  late final DateTime _today = () {
    final n = DateTime.now();
    final d = DateTime(n.year, n.month, n.day);
    return d.isBefore(reportStart) ? reportStart : d;
  }();
  late DateTime _from = reportStart;
  late DateTime _to = _today;
  bool _onlyAbsent = false;
  bool _busy = false;
  String _error = '';

  DateTime _notBeforeStart(DateTime d) =>
      d.isBefore(reportStart) ? reportStart : d;

  void _setPeriod(_Period p) {
    setState(() {
      _period = p;
      switch (p) {
        case _Period.semester:
          _from = reportStart;
          _to = _today;
        case _Period.month:
          _from = _notBeforeStart(DateTime(_today.year, _today.month));
          _to = _today;
        case _Period.previous:
          _from = _notBeforeStart(DateTime(_today.year, _today.month - 1));
          _to = DateTime(_today.year, _today.month, 0);
        case _Period.custom:
          break;
      }
    });
  }

  Future<void> _pick(bool start) async {
    final picked = await showDateSheet(
      context,
      title: start ? 'Начало периода' : 'Конец периода',
      initial: start ? _from : _to,
      first: start ? reportStart : _from,
      last: start ? _to : _today,
      infoOf: (_) => const DayInfo(),
    );
    if (picked == null || !mounted) return;
    setState(() => start ? _from = picked : _to = picked);
  }

  Future<void> _create() async {
    setState(() {
      _busy = true;
      _error = '';
    });
    final j = widget.journal;
    // Для печати берём акцент светлой темы и при необходимости затемняем,
    // чтобы белый текст в шапке таблицы читался.
    var accent = resolveActivePalette(j.themeId, 'light').acc;
    while (accent.computeLuminance() > 0.2) {
      accent = Color.lerp(accent, Colors.black, 0.15)!;
    }
    var ok = false;
    try {
      ok = await exportAbsenceReport(j,
          from: _from,
          to: _to,
          accentArgb: accent.value,
          onlyAbsent: _onlyAbsent);
    } catch (_) {}
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      setState(() {
        _busy = false;
        _error = 'Не получилось открыть PDF';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    // Прошлого месяца нет, если учёт начался в текущем.
    final hasPrevious =
        DateTime(_today.year, _today.month).isAfter(reportStart);
    Widget chip(_Period p, String label) => ChoiceChip(
          label: Text(label),
          selected: _period == p,
          onSelected: (_) => _setPeriod(p),
        );
    Widget date(String label, DateTime value, bool start) => Expanded(
          child: OutlinedButton.icon(
            onPressed: _period == _Period.custom ? () => _pick(start) : null,
            icon: const Icon(Icons.calendar_today_outlined, size: 16),
            label: Text('$label ${formatDay(value)}'),
          ),
        );

    return _Frame(
      title: 'Отчёт по пропускам',
      children: [
        _caption(context, 'Период'),
        Wrap(spacing: 8, runSpacing: 4, children: [
          chip(_Period.semester, 'Семестр'),
          chip(_Period.month, 'Этот месяц'),
          if (hasPrevious) chip(_Period.previous, 'Прошлый месяц'),
          chip(_Period.custom, 'Свой'),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          date('с', _from, true),
          const SizedBox(width: 8),
          date('по', _to, false),
        ]),
        if (widget.journal.isHead)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Только студенты с отметками'),
            value: _onlyAbsent,
            onChanged: (v) => setState(() => _onlyAbsent = v),
          )
        else
          const SizedBox(height: 14),
        if (_error.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(_error, style: TextStyle(color: cs.error)),
          ),
        FilledButton.icon(
          onPressed: _busy ? null : _create,
          icon: _busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.picture_as_pdf_outlined),
          label: const Text('Создать PDF'),
        ),
      ],
    );
  }
}

class _CalendarSheet extends StatefulWidget {
  const _CalendarSheet({required this.schedule, required this.group});
  final Schedule schedule;
  final String group;

  @override
  State<_CalendarSheet> createState() => _CalendarSheetState();
}

class _CalendarSheetState extends State<_CalendarSheet> {
  int _days = 200;
  bool _lessons = true;
  bool _exams = true;
  int _remind = 0;
  String _error = '';

  CalendarOptions get _options => CalendarOptions(
        days: _days,
        lessons: _lessons,
        exams: _exams,
        remindMinutes: _remind,
      );

  Future<void> _export() async {
    var ok = false;
    try {
      ok = await exportCalendar(widget.schedule, widget.group, _options);
    } catch (_) {}
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      setState(() => _error = 'Не получилось: нечем открыть файл календаря');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final count =
        calendarEvents(widget.schedule, widget.group, _options).length;
    Widget choice(int value, int current, String label, ValueChanged<int> onPick) =>
        ChoiceChip(
          label: Text(label),
          selected: value == current,
          onSelected: (_) => setState(() => onPick(value)),
        );

    return _Frame(
      title: 'Расписание в календарь',
      children: [
        _caption(context, 'Начиная с сегодня'),
        Wrap(spacing: 8, runSpacing: 4, children: [
          choice(7, _days, 'Неделя', (v) => _days = v),
          choice(14, _days, '2 недели', (v) => _days = v),
          choice(31, _days, 'Месяц', (v) => _days = v),
          choice(200, _days, 'До конца семестра', (v) => _days = v),
        ]),
        _caption(context, 'Что добавить'),
        Wrap(spacing: 8, children: [
          FilterChip(
            label: const Text('Пары'),
            selected: _lessons,
            onSelected: (v) => setState(() => _lessons = v),
          ),
          FilterChip(
            label: const Text('Зачёты и экзамены'),
            selected: _exams,
            onSelected: (v) => setState(() => _exams = v),
          ),
        ]),
        _caption(context, 'Напоминание'),
        Wrap(spacing: 8, runSpacing: 4, children: [
          choice(0, _remind, 'Нет', (v) => _remind = v),
          choice(10, _remind, 'За 10 мин', (v) => _remind = v),
          choice(30, _remind, 'За 30 мин', (v) => _remind = v),
          choice(60, _remind, 'За час', (v) => _remind = v),
        ]),
        const SizedBox(height: 16),
        if (_error.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(_error, style: TextStyle(color: cs.error)),
          ),
        FilledButton.icon(
          onPressed: count == 0 ? null : _export,
          icon: const Icon(Icons.event_available_outlined),
          label: Text(count == 0 ? 'Нечего добавить' : 'Добавить · $count'),
        ),
      ],
    );
  }
}
