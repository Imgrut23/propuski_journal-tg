import 'package:flutter/material.dart';
import '../services/theme_registry.dart';
import 'diary_format.dart';
import 'progress_ring.dart';

const _warnColor = Color(0xFFF2A23C);

class LessonCard extends StatelessWidget {
  const LessonCard({
    super.key,
    required this.entry,
    required this.palette,
    required this.dayLabel,
    this.stylePack = 'auto',
    this.progress,
    this.userMarkCode = '',
    this.dimmed = false,
  });

  final DayEntry entry;
  final ThemePalette palette;
  final String dayLabel;
  final String stylePack;
  final double? progress;
  final String userMarkCode;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final isNow = progress != null;
    final deco = palette.cardDecoration(stylePack, highlighted: isNow);
    final radius =
        (deco.borderRadius as BorderRadius?) ?? BorderRadius.circular(18);

    final chips = <Widget>[];
    if (entry.kind.isNotEmpty) {
      chips.add(_Chip(
        palette: palette,
        text: entry.kind,
        dot: entry.isAssessment,
      ));
    }
    if (entry.room.isNotEmpty) {
      chips.add(_Chip(palette: palette, text: entry.room));
    }

    return Opacity(
      opacity: dimmed ? 0.55 : 1,
      child: Container(
        decoration: deco,
        child: ClipRRect(
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: palette.soft.withOpacity(0.75),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    entry.startLabel,
                    style: TextStyle(
                      color: palette.acc,
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              entry.subject,
                              style: TextStyle(
                                color: palette.ink,
                                fontWeight: FontWeight.w800,
                                fontSize: 15.5,
                                height: 1.2,
                              ),
                            ),
                          ),
                          if (userMarkCode.isNotEmpty)
                            Container(
                              margin: const EdgeInsets.only(left: 8),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: userMarkCode == 'ПН'
                                    ? const Color(0xFFE57373).withOpacity(0.22)
                                    : palette.acc.withOpacity(0.22),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                userMarkCode,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: userMarkCode == 'ПН'
                                      ? const Color(0xFFE57373)
                                      : palette.acc,
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (chips.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Wrap(spacing: 6, runSpacing: 4, children: chips),
                      ],
                      if (entry.teacher.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          entry.teacher,
                          style: TextStyle(
                            color: palette.mute,
                            fontSize: 12.5,
                            height: 1.3,
                          ),
                        ),
                      ],
                      const SizedBox(height: 5),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 10,
                        children: [
                          Text(
                            dayLabel,
                            style: TextStyle(
                              color: palette.ink,
                              fontWeight: FontWeight.w800,
                              fontSize: 11.5,
                            ),
                          ),
                          if (entry.unconfirmed)
                            const Text(
                              'дата требует подтверждения',
                              style: TextStyle(
                                color: _warnColor,
                                fontSize: 11.5,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isNow)
                  Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: ProgressRing(value: progress!, size: 38),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.palette, required this.text, this.dot = false});

  final ThemePalette palette;
  final String text;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: palette.soft.withOpacity(0.7),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: palette.mute,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            text,
            style: TextStyle(
              color: palette.mute,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
