import 'package:flutter/material.dart';

import '../../../core/theme/theme_registry.dart';
import '../../../data/schedule.dart';
import '../../../data/schedule_repository.dart';
import '../diary_format.dart';
import 'session_plan.dart';
import 'view_common.dart';

/// Режим сессии: ближайший экзамен крупно, дальше — остальные.
/// Возвращает дату, если день открыли в дневнике.
class SessionScreen extends StatelessWidget {
  const SessionScreen({
    super.key,
    required this.schedule,
    required this.group,
    required this.palette,
  });

  final Schedule schedule;
  final String group;
  final ThemePalette palette;

  String _date(String ymd) {
    final d = DateTime.parse(ymd);
    return '${d.day} ${monthsGenitive[d.month - 1]}, '
        '${weekdayShortLower[d.weekday - 1]}';
  }

  Widget _card(BuildContext context, SessionItem item, bool first) {
    final p = palette;
    final e = item.exam;
    final c = item.consultation;
    final date = DateTime.parse(e.date);
    final parts = splitDetail(e.detail);
    final mute = TextStyle(color: p.mute, fontSize: 13);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.pop(context, date),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: viewCard(p, highlighted: first),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${e.kind.toUpperCase()} · ${relativeDay(date, DateTime.now())}',
                style: TextStyle(
                  color: p.acc,
                  fontWeight: FontWeight.w900,
                  fontSize: first ? 13 : 11,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                e.subject,
                style: TextStyle(
                  color: p.ink,
                  fontWeight: FontWeight.w900,
                  fontSize: first ? 24 : 16,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${_date(e.date)} · ${e.time}',
                style: TextStyle(
                  color: p.ink,
                  fontWeight: FontWeight.w700,
                  fontSize: first ? 15 : 13,
                ),
              ),
              if (parts.room.isNotEmpty)
                Text(
                  parts.room,
                  style: TextStyle(
                    color: p.ink,
                    fontWeight: FontWeight.w700,
                    fontSize: first ? 17 : 13,
                  ),
                ),
              if (parts.teacher.isNotEmpty) Text(parts.teacher, style: mute),
              if (c != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Консультация: ${_date(c.date)} · ${c.time}'
                  '${splitDetail(c.detail).room.isEmpty ? '' : ' · ${splitDetail(c.detail).room}'}',
                  style: mute,
                ),
              ],
              if (e.unconfirmed)
                const Text(
                  'дата требует подтверждения',
                  style: TextStyle(color: Color(0xFFF2A23C), fontSize: 12),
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
      builder: (context, _, __) {
        final items = upcomingSession(schedule.allExams(group), DateTime.now());
        return DiaryViewScaffold(
          palette: palette,
          title: 'Сессия · $group',
          body: items.isEmpty
              ? Center(
                  child: Text(
                    'Предстоящих зачётов и экзаменов нет',
                    style: TextStyle(color: palette.mute),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    for (var i = 0; i < items.length; i++)
                      _card(context, items[i], i == 0),
                  ],
                ),
        );
      },
    );
  }
}
