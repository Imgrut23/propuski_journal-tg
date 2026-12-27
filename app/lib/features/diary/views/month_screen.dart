import 'package:flutter/material.dart';

import '../../../core/theme/theme_registry.dart';
import '../../../data/schedule.dart';
import '../../../data/schedule_repository.dart';
import '../diary_format.dart';
import 'view_common.dart';

const _examColor = Color(0xFFE5484D);
const _consultColor = Color(0xFFF2A23C);
const _vacationColor = Color(0xFF3DA66A);

/// Календарь на месяц. Возвращает дату, если день открыли в дневнике.
class MonthScreen extends StatefulWidget {
  const MonthScreen({
    super.key,
    required this.schedule,
    required this.group,
    required this.palette,
    required this.initial,
  });

  final Schedule schedule;
  final String group;
  final ThemePalette palette;
  final DateTime initial;

  @override
  State<MonthScreen> createState() => _MonthScreenState();
}

class _MonthScreenState extends State<MonthScreen> {
  late DateTime _month = DateTime(widget.initial.year, widget.initial.month);
  late DateTime _selected = dayOnly(widget.initial);

  void _move(int n) => setState(() {
    _month = DateTime(_month.year, _month.month + n);
    _selected = _month;
  });

  Widget _cell(DateTime d) {
    final p = widget.palette;
    final entries = buildDayEntries(widget.schedule, widget.group, d);
    final period = widget.schedule.periodOn(widget.group, d);
    final consult = entries.any((e) => e.kind == 'Консультация');
    final exam = entries.any((e) => e.isAssessment && e.kind != 'Консультация');
    final selected = d == _selected;
    final today = d == dayOnly(DateTime.now());
    final Color? fill = exam
        ? _examColor
        : consult
        ? _consultColor
        : period?.type == 'vacation'
        ? _vacationColor
        : entries.isNotEmpty
        ? p.acc
        : null;
    return Padding(
      padding: const EdgeInsets.all(2),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => _selected = d),
        child: Container(
          height: 46,
          decoration: BoxDecoration(
            color: fill?.withOpacity(0.18),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? p.acc
                  : today
                  ? p.ink.withOpacity(0.6)
                  : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${d.day}',
                style: TextStyle(
                  color: p.ink,
                  fontWeight: today ? FontWeight.w900 : FontWeight.w600,
                ),
              ),
              // Точки — по числу занятий: цвет не единственный признак.
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < entries.length && i < 4; i++)
                    Container(
                      width: 4,
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        color: fill,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _legend(Color color, String text) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 4),
      Text(text, style: TextStyle(color: widget.palette.mute, fontSize: 12)),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return ValueListenableBuilder<int>(
      valueListenable: ScheduleRepository.instance.revision,
      builder: (context, _, __) {
        final lead = _month.weekday - 1;
        final count = DateTime(_month.year, _month.month + 1, 0).day;
        final rows = ((lead + count) / 7).ceil();
        final entries = buildDayEntries(
          widget.schedule,
          widget.group,
          _selected,
        );
        final period = widget.schedule.periodOn(widget.group, _selected);
        return DiaryViewScaffold(
          palette: p,
          title: '${monthsNominative[_month.month - 1]} ${_month.year}',
          actions: [
            IconButton(
              tooltip: 'Предыдущий месяц',
              icon: const Icon(Icons.chevron_left_rounded),
              onPressed: () => _move(-1),
            ),
            IconButton(
              tooltip: 'Следующий месяц',
              icon: const Icon(Icons.chevron_right_rounded),
              onPressed: () => _move(1),
            ),
          ],
          body: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              GestureDetector(
                onHorizontalDragEnd: (d) {
                  final v = d.primaryVelocity ?? 0;
                  if (v.abs() > 180) _move(v < 0 ? 1 : -1);
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: viewCard(p),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          for (final w in weekdayShortUpper)
                            Expanded(
                              child: Center(
                                child: Text(
                                  w,
                                  style: TextStyle(
                                    color: p.mute,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      for (var r = 0; r < rows; r++)
                        Row(
                          children: [
                            for (var c = 0; c < 7; c++)
                              Expanded(
                                child:
                                    (r * 7 + c - lead >= 0 &&
                                        r * 7 + c - lead < count)
                                    ? _cell(
                                        DateTime(
                                          _month.year,
                                          _month.month,
                                          r * 7 + c - lead + 1,
                                        ),
                                      )
                                    : const SizedBox(height: 50),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 14,
                runSpacing: 4,
                children: [
                  _legend(p.acc, 'пары'),
                  _legend(_consultColor, 'консультация'),
                  _legend(_examColor, 'зачёт, экзамен'),
                  _legend(_vacationColor, 'каникулы'),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: viewCard(p),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_selected.day} ${monthsGenitive[_selected.month - 1]}'
                      '${period == null ? '' : ' · ${period.label}'}',
                      style: TextStyle(
                        color: p.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (entries.isEmpty)
                      Text('Пар нет', style: TextStyle(color: p.mute)),
                    for (final e in entries)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          [
                            e.startLabel,
                            e.subject,
                            if (e.kind.isNotEmpty) e.kind,
                            if (e.room.isNotEmpty) e.room,
                          ].join(' · '),
                          style: TextStyle(color: p.ink, fontSize: 13),
                        ),
                      ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => Navigator.pop(context, _selected),
                        child: const Text('Открыть в дневнике'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
