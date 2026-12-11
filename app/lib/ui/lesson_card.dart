import 'package:flutter/material.dart';
import '../data/schedule.dart';
import 'progress_ring.dart';

class LessonCard extends StatelessWidget {
  const LessonCard({super.key, required this.lesson, this.progress});

  final Lesson lesson;

  /// null — пара не идёт сейчас; 0..1 — идёт, доля прошедшего времени.
  final double? progress;

  Color _accent(ColorScheme cs) {
    final t = lesson.type.toLowerCase();
    if (t.startsWith('лекц')) return cs.primary;
    if (t.startsWith('семин')) return cs.tertiary;
    return cs.secondary;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final accent = _accent(cs);
    final now = progress != null;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: now ? Color.alphaBlend(accent.withOpacity(.10), cs.surfaceContainerHigh) : cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: now ? accent : Colors.transparent, width: 1.5),
      ),
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            width: 6,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(20)),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${lesson.number} · ${lesson.time}', style: tt.labelMedium?.copyWith(color: cs.onSurfaceVariant)),
                const SizedBox(height: 4),
                Text(lesson.subject, style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                if (lesson.detail.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(lesson.detail, style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                ],
                const SizedBox(height: 8),
                _Chip(text: lesson.type, color: accent),
              ]),
            ),
          ),
          if (now)
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Center(child: ProgressRing(value: progress!)),
            ),
        ]),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(color: color.withOpacity(.14), borderRadius: BorderRadius.circular(999)),
        child: Text(text, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.w600)),
      );
}
