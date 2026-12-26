import 'package:flutter/material.dart';

import '../../../core/theme/theme_registry.dart';
import '../../../data/schedule.dart';
import '../../../data/schedule_repository.dart';
import '../diary_format.dart';
import 'share_image.dart';
import 'view_common.dart';

/// Вся неделя на одном экране. Возвращает дату, если день открыли в дневнике.
class WeekScreen extends StatefulWidget {
  const WeekScreen({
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
  State<WeekScreen> createState() => _WeekScreenState();
}

class _WeekScreenState extends State<WeekScreen> {
  late DateTime _monday = mondayOf(widget.initial);

  void _move(int weeks) => setState(
    () => _monday = DateTime(
      _monday.year,
      _monday.month,
      _monday.day + 7 * weeks,
    ),
  );

  List<DateTime> get _dates => [
    for (var i = 0; i < 6; i++)
      DateTime(_monday.year, _monday.month, _monday.day + i),
  ];

  String get _range {
    final a = _dates.first;
    final b = _dates.last;
    final left = a.month == b.month
        ? '${a.day}'
        : '${a.day} ${monthsGenitive[a.month - 1]}';
    return '$left – ${b.day} ${monthsGenitive[b.month - 1]}';
  }

  Widget _day(DateTime date) {
    final p = widget.palette;
    final entries = buildDayEntries(widget.schedule, widget.group, date);
    final period = widget.schedule.periodOn(widget.group, date);
    final today = date == dayOnly(DateTime.now());
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.pop(context, date),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: viewCard(p, highlighted: today),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${weekdayShortUpper[date.weekday - 1]} ${date.day} '
                '${monthsGenitive[date.month - 1]}${today ? ' · сегодня' : ''}',
                style: TextStyle(
                  color: p.acc,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              if (entries.isEmpty)
                Text(
                  period?.label ?? 'Пар нет',
                  style: TextStyle(color: p.mute, fontSize: 13),
                ),
              for (final e in entries)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 44,
                        child: Text(
                          e.startLabel,
                          style: TextStyle(
                            color: p.mute,
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          [
                            e.subject,
                            if (e.kind.isNotEmpty) e.kind,
                            if (e.room.isNotEmpty) e.room,
                          ].join(' · '),
                          style: TextStyle(
                            color: p.ink,
                            fontWeight: e.isExam || e.isAssessment
                                ? FontWeight.w800
                                : FontWeight.w500,
                            fontSize: 12.5,
                          ),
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

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: ScheduleRepository.instance.revision,
      builder: (context, _, __) => DiaryViewScaffold(
        palette: widget.palette,
        title: _range,
        actions: [
          IconButton(
            tooltip: 'Предыдущая неделя',
            icon: const Icon(Icons.chevron_left_rounded),
            onPressed: () => _move(-1),
          ),
          IconButton(
            tooltip: 'Следующая неделя',
            icon: const Icon(Icons.chevron_right_rounded),
            onPressed: () => _move(1),
          ),
          IconButton(
            tooltip: 'Поделиться неделей',
            icon: const Icon(Icons.share_outlined),
            onPressed: () => shareSchedule(
              context,
              schedule: widget.schedule,
              group: widget.group,
              palette: widget.palette,
              dates: _dates,
              title: '${widget.group} · $_range',
            ),
          ),
        ],
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragEnd: (d) {
            final v = d.primaryVelocity ?? 0;
            if (v.abs() > 180) _move(v < 0 ? 1 : -1);
          },
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [for (final d in _dates) _day(d)],
          ),
        ),
      ),
    );
  }
}
