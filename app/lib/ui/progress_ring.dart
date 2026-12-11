import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Кольцо прогресса текущей пары — рисуется напрямую на холсте (GPU, без виджетов-обёрток).
class ProgressRing extends StatelessWidget {
  const ProgressRing({super.key, required this.value, this.size = 44});

  final double value; // 0..1
  final double size;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.clamp(0, 1)),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (_, v, __) => CustomPaint(
        size: Size.square(size),
        painter: _RingPainter(v, cs.primary, cs.primary.withOpacity(.16)),
        child: SizedBox(
          width: size,
          height: size,
          child: Center(child: Text('${(v * 100).round()}%', style: Theme.of(context).textTheme.labelSmall)),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.v, this.color, this.track);

  final double v;
  final Color color, track;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTWH(3, 3, size.width - 6, size.height - 6);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(r, 0, math.pi * 2, false, base..color = track);
    canvas.drawArc(r, -math.pi / 2, math.pi * 2 * v, false, base..color = color);
  }

  @override
  bool shouldRepaint(_RingPainter o) => o.v != v || o.color != color;
}
