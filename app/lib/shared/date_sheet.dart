import 'package:flutter/material.dart';
import '../features/diary/diary_format.dart';

/// Что показать под числом в календаре.
class DayInfo {
  const DayInfo({this.dots = 0, this.exam = false, this.note = ''});

  /// Сколько точек под числом (не больше четырёх).
  final int dots;

  /// В этот день зачёт или экзамен.
  final bool exam;

  /// Подпись выбранного дня под сеткой.
  final String note;
}

const _examColor = Color(0xFFE5484D);

DateTime _dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

/// Календарь выбора даты: месяц целиком, точки по дням с парами,
/// красным отмечены зачёты и экзамены.
Future<DateTime?> showDateSheet(
  BuildContext context, {
  required DateTime initial,
  required DateTime first,
  required DateTime last,
  required DayInfo Function(DateTime) infoOf,
  DateTime? nextStudy,
  String title = 'Выбор даты',
}) {
  return showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _DateSheet(
      initial: _dayOf(initial),
      first: _dayOf(first),
      last: _dayOf(last),
      infoOf: infoOf,
      nextStudy: nextStudy,
      title: title,
    ),
  );
}

class _DateSheet extends StatefulWidget {
  const _DateSheet({
    required this.initial,
    required this.first,
    required this.last,
    required this.infoOf,
    required this.nextStudy,
    required this.title,
  });

  final DateTime initial;
  final DateTime first;
  final DateTime last;
  final DayInfo Function(DateTime) infoOf;
  final DateTime? nextStudy;
  final String title;

  @override
  State<_DateSheet> createState() => _DateSheetState();
}

class _DateSheetState extends State<_DateSheet> {
  late DateTime _selected = _clamp(widget.initial);
  late DateTime _month = DateTime(_selected.year, _selected.month);

  DateTime _clamp(DateTime d) {
    if (d.isBefore(widget.first)) return widget.first;
    if (d.isAfter(widget.last)) return widget.last;
    return d;
  }

  bool _inRange(DateTime d) =>
      !d.isBefore(widget.first) && !d.isAfter(widget.last);

  bool get _canPrev =>
      _month.isAfter(DateTime(widget.first.year, widget.first.month));

  bool get _canNext =>
      _month.isBefore(DateTime(widget.last.year, widget.last.month));

  void _shift(int months) {
    if (months < 0 && !_canPrev) return;
    if (months > 0 && !_canNext) return;
    setState(() => _month = DateTime(_month.year, _month.month + months));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final today = _dayOf(DateTime.now());
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    final info = widget.infoOf(_selected);

    Widget quick(String label, DateTime d) => ActionChip(
          label: Text(label),
          onPressed: _inRange(d) ? () => Navigator.pop(context, d) : null,
        );

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(widget.title,
                    style: TextStyle(
                        color: cs.onSurfaceVariant,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${monthsNominative[_month.month - 1]} ${_month.year}',
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800),
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Предыдущий месяц',
                      onPressed: _canPrev ? () => _shift(-1) : null,
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    const SizedBox(width: 6),
                    IconButton.filledTonal(
                      tooltip: 'Следующий месяц',
                      onPressed: _canNext ? () => _shift(1) : null,
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (var i = 0; i < 7; i++)
                      Expanded(
                        child: Text(
                          weekdayShortUpper[i],
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: cs.onSurfaceVariant,
                              fontSize: 11,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragEnd: (d) {
                    final v = d.primaryVelocity ?? 0;
                    if (v > 200) _shift(-1);
                    if (v < -200) _shift(1);
                  },
                  child: _grid(cs, today),
                ),
                const SizedBox(height: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_selected.day} ${monthsGenitive[_selected.month - 1]}, '
                        '${weekdayShortLower[_selected.weekday - 1]} · '
                        '${relativeDay(_selected, today)}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      if (info.note.isNotEmpty)
                        Text(info.note,
                            style: TextStyle(
                                color: cs.onSurfaceVariant, fontSize: 13)),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    quick('Сегодня', today),
                    quick('Завтра', tomorrow),
                    if (widget.nextStudy != null)
                      quick('Следующий учебный', widget.nextStudy!),
                  ],
                ),
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: () => Navigator.pop(context, _selected),
                  child: const Text('Выбрать'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Всегда шесть недель, чтобы окно не прыгало при смене месяца.
  Widget _grid(ColorScheme cs, DateTime today) {
    final start =
        DateTime(_month.year, _month.month, 1 - (_month.weekday - 1));
    return Column(
      children: [
        for (var w = 0; w < 6; w++)
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: _cell(
                    cs,
                    DateTime(start.year, start.month, start.day + w * 7 + i),
                    today,
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Widget _cell(ColorScheme cs, DateTime d, DateTime today) {
    if (d.month != _month.month) return const SizedBox(height: 46);
    final enabled = _inRange(d);
    final selected = d == _selected;
    final info = enabled ? widget.infoOf(d) : const DayInfo();
    final fg = selected
        ? cs.onPrimary
        : !enabled
            ? cs.onSurfaceVariant.withOpacity(0.4)
            : d.weekday == DateTime.sunday
                ? cs.onSurfaceVariant
                : cs.onSurface;
    return Semantics(
      button: enabled,
      selected: selected,
      label: '${d.day} ${monthsGenitive[d.month - 1]}'
          '${info.exam ? ', зачёт или экзамен' : ''}',
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: enabled ? () => setState(() => _selected = d) : null,
        child: Container(
          height: 42,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: selected
                ? cs.primary
                : info.exam
                    ? _examColor.withOpacity(0.16)
                    : null,
            borderRadius: BorderRadius.circular(12),
            border: d == today && !selected
                ? Border.all(color: cs.primary, width: 1.5)
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ExcludeSemantics(
                child: Text('${d.day}',
                    style: TextStyle(
                        color: fg,
                        fontSize: 14,
                        fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 2),
              SizedBox(
                height: 4,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < info.dots.clamp(0, 4); i++)
                      Container(
                        width: 4,
                        height: 4,
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        decoration: BoxDecoration(
                          color: selected
                              ? cs.onPrimary
                              : info.exam
                                  ? _examColor
                                  : cs.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
