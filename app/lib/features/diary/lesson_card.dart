import 'package:flutter/material.dart';
import '../../core/theme/ice_surface.dart';
import '../../core/theme/theme_registry.dart';
import 'diary_format.dart';
import 'material_bar.dart';
import 'progress_ring.dart';
import '../../core/theme/claude_snow.dart';
import '../../core/theme/snow_card.dart';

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
    this.ice = false,
  });

  final DayEntry entry;
  final ThemePalette palette;
  final String dayLabel;
  final String stylePack;
  final double? progress;
  final String userMarkCode;
  final bool dimmed;

  /// Ледяная тема: карточка вморожена в лёд и покрыта трещинами.
  final bool ice;

  @override
  Widget build(BuildContext context) {
    final card = _card(context);
    // У «Новогодней ночи» свой снег с трещинами и стряхиванием.
    if (NewYearScope.of(context)) return SnowCard(child: card);
    return SnowCap(seed: entry.subject.hashCode % 97, child: card);
  }

  Widget _card(BuildContext context) {
    final isNow = progress != null;
    final deco = palette.cardDecoration(stylePack, highlighted: isNow);
    final radius =
        (deco.borderRadius as BorderRadius?) ?? BorderRadius.circular(18);

    final chips = <Widget>[];
    if (entry.kind.isNotEmpty) {
      chips.add(_Chip(
        palette: palette,
        text: entry.kind,
        dot: true,
      ));
    }
    if (entry.room.isNotEmpty) {
      chips.add(_Chip(palette: palette, text: entry.room));
    }

    final content = Padding(
              padding: const EdgeInsets.fromLTRB(9, 8, 10, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: palette.soft.withOpacity(0.75),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      entry.startLabel,
                      style: TextStyle(
                        color: palette.acc,
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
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
                                  fontSize: 13.5,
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
                          const SizedBox(height: 3),
                          Wrap(spacing: 6, runSpacing: 4, children: chips),
                        ],
                        if (entry.teacher.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            entry.teacher,
                            style: TextStyle(
                              color: palette.mute,
                              fontSize: 11.5,
                              height: 1.25,
                            ),
                          ),
                        ],
                        if (!entry.isExam && !entry.isAssessment)
                          MaterialBar(
                            subject: entry.subject,
                            kind: entry.kind,
                            detail: entry.teacher,
                            palette: palette,
                          ),
                        if (entry.unconfirmed)
                          const Text(
                            'дата требует подтверждения',
                            style: TextStyle(color: _warnColor, fontSize: 11),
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
            );

    if (ice) {
      return Opacity(
        opacity: dimmed ? 0.55 : 1,
        child: IceSurface(
          palette: palette,
          borderRadius: BorderRadius.circular(18),
          seed: iceSeed('${entry.subject}|${entry.startLabel}'),
          cracks: isNow ? 3 : 2,
          glow: isNow,
          outline: isNow ? palette.acc.withOpacity(0.75) : null,
          child: content,
        ),
      );
    }

    return Opacity(
      opacity: dimmed ? 0.55 : 1,
      child: Container(
        decoration: deco,
        child: ClipRRect(
          borderRadius: radius,
          child: content,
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
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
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
                color: palette.acc,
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
