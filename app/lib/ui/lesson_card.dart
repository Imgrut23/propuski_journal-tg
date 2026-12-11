import 'package:flutter/material.dart';
import '../data/schedule.dart';
import 'progress_ring.dart';

class LessonCard extends StatelessWidget {
  const LessonCard({
    super.key,
    required this.lesson,
    this.progress,
    this.userMarkCode = '',
  });

  final Lesson lesson;
  final double? progress;
  final String userMarkCode;

  Color _accent(ColorScheme cs) {
    final type = lesson.type.toLowerCase();
    if (type.startsWith('лекц')) return const Color(0xFF8AB4F8);
    if (type.startsWith('семин')) return const Color(0xFFE5C17B);
    if (type.startsWith('практ')) return const Color(0xFFE0A9A0);
    return cs.outline;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final accent = _accent(cs);
    final isNow = progress != null;
    final cleanTime = lesson.time.replaceAll('\n', ' ').trim();
    final cleanDetail = lesson.detail.replaceAll('\n', ' ').trim();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: BoxDecoration(
        color: isNow
            ? Color.alphaBlend(accent.withOpacity(.10), cs.surfaceContainer)
            : cs.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isNow ? accent.withOpacity(.75) : cs.outlineVariant,
          width: isNow ? 1.5 : 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4.5, color: accent),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              lesson.number.isNotEmpty
                                  ? '${lesson.number} · $cleanTime'
                                  : cleanTime,
                              style: tt.labelMedium?.copyWith(
                                color: cs.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          if (userMarkCode.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 9, vertical: 3),
                              decoration: BoxDecoration(
                                color: userMarkCode == 'ПН'
                                    ? cs.error.withOpacity(0.22)
                                    : cs.primary.withOpacity(0.22),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                userMarkCode,
                                style: tt.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: userMarkCode == 'ПН'
                                      ? cs.error
                                      : cs.primary,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        lesson.subject,
                        style: tt.titleMedium?.copyWith(
                          color: cs.onSurface,
                          fontWeight: FontWeight.w700,
                          fontSize: 17.5,
                          height: 1.25,
                        ),
                      ),
                      if (cleanDetail.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          cleanDetail,
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                            fontSize: 13.5,
                            height: 1.35,
                          ),
                        ),
                      ],
                      const SizedBox(height: 11),
                      if (lesson.type.trim().isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: accent.withOpacity(0.16),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            lesson.type.trim(),
                            style: tt.labelMedium?.copyWith(
                              color: accent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      else
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHigh,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (isNow)
                Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: Center(
                    child: ProgressRing(value: progress!, size: 40),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
