import 'dart:async';
import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import '../../core/theme/theme_registry.dart';
import '../../data/schedule.dart';

/// Ближайший будущий зачёт или экзамен (консультации не считаются).
(ExamItem, DateTime)? nextExam(List<ExamItem> exams, DateTime now) {
  (ExamItem, DateTime)? best;
  for (final e in exams) {
    if (e.kind == 'Консультация') continue;
    final d = e.date.split('-');
    if (d.length != 3) continue;
    final t = RegExp(r'(\d{1,2})[.:](\d{2})').firstMatch(e.time);
    final y = int.tryParse(d[0]);
    final m = int.tryParse(d[1]);
    final day = int.tryParse(d[2]);
    if (y == null || m == null || day == null) continue;
    final at = DateTime(
      y,
      m,
      day,
      t == null ? 9 : int.parse(t.group(1)!),
      t == null ? 0 : int.parse(t.group(2)!),
    );
    if (!at.isAfter(now)) continue;
    if (best == null || at.isBefore(best.$2)) best = (e, at);
  }
  return best;
}

/// Обратный отсчёт до ближайшего зачёта, как на сайте.
class ExamCountdown extends StatefulWidget {
  const ExamCountdown({
    super.key,
    required this.exams,
    required this.palette,
  });

  final List<ExamItem> exams;
  final ThemePalette palette;

  @override
  State<ExamCountdown> createState() => _ExamCountdownState();
}

class _ExamCountdownState extends State<ExamCountdown> {
  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _two(int v) => v.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final next = nextExam(widget.exams, _now);
    if (next == null) return const SizedBox.shrink();
    final pal = widget.palette;
    final exam = next.$1;
    final left = next.$2.difference(_now);
    final days = left.inDays;
    final h = left.inHours % 24;
    final m = left.inMinutes % 60;
    final s = left.inSeconds % 60;
    final soon = left.inHours < 24;
    final clock = '${_two(h)}:${_two(m)}:${_two(s)}';
    final timeLabel = RegExp(r'\d{1,2}[.:]\d{2}').stringMatch(exam.time) ?? '';
    final what = exam.kind == 'Экзамен' ? 'экзамена' : 'зачёта';
    final color = soon ? const Color(0xFFD9573A) : pal.acc;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.timer_outlined, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'До $what · $timeLabel',
                  style: TextStyle(
                    color: pal.mute,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  exam.subject,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: pal.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            days > 0 ? '$days д $clock' : clock,
            style: TextStyle(
              color: color,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
