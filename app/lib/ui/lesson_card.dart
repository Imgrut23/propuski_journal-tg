import 'package:flutter/material.dart';
import '../data/schedule.dart';
import 'progress_ring.dart';

class LessonCard extends StatelessWidget {
  const LessonCard({super.key, required this.lesson, this.progress});
  final Lesson lesson;
  final double? progress;

  Color _accent(ColorScheme cs) {
    final type = lesson.type.toLowerCase();
    if (type.startsWith('лекц')) return cs.primary;
    if (type.startsWith('семин')) return cs.tertiary;
    if (type.startsWith('практ')) return cs.secondary;
    return cs.outline;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final accent = _accent(cs);
    final isNow = progress != null;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: BoxDecoration(
        color: isNow ? Color.alphaBlend(accent.withOpacity(.09), cs.surfaceContainerHigh) : cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isNow ? accent.withOpacity(.75) : cs.outlineVariant.withOpacity(.45), width: isNow ? 1.5 : 1),
        boxShadow: [BoxShadow(color: cs.shadow.withOpacity(.035), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(width: 5, color: accent),
          Expanded(child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 11, 10, 11),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(Icons.access_time_rounded, size: 14, color: cs.onSurfaceVariant),
                const SizedBox(width: 5),
                Text(lesson.time.replaceAll('\n', ' '), style: tt.labelMedium?.copyWith(color: cs.onSurfaceVariant, fontWeight: FontWeight.w700)),
                const SizedBox(width: 8),
                Text(lesson.number, style: tt.labelSmall?.copyWith(color: cs.outline)),
              ]),
              const SizedBox(height: 7),
              Expanded(child: Align(alignment: Alignment.topLeft, child: Text(lesson.subject, maxLines: 2, overflow: TextOverflow.ellipsis, style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700, height: 1.15)))),
              Row(children: [
                Flexible(child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(color: accent.withOpacity(.13), borderRadius: BorderRadius.circular(99)),
                  child: Text(lesson.type.isEmpty ? 'Занятие' : lesson.type, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: tt.labelSmall?.copyWith(color: accent, fontWeight: FontWeight.w700)),
                )),
                if (lesson.detail.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Expanded(child: Text(lesson.detail.replaceAll('\n', ' · '), maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant))),
                ],
              ]),
            ]),
          )),
          if (isNow) Padding(padding: const EdgeInsets.only(right: 12), child: Center(child: ProgressRing(value: progress!, size: 38))),
        ]),
      ),
    );
  }
}
