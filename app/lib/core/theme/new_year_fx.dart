import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Анимации темы «Новогодняя ночь».
/// [front] — слой поверх интерфейса (редкий крупный снег),
/// иначе — фон (снег, салюты, Санта, ёлки, сугробы).
class NewYearFx extends StatefulWidget {
  const NewYearFx({super.key, this.front = false});
  final bool front;

  @override
  State<NewYearFx> createState() => _NewYearFxState();
}

class _NewYearFxState extends State<NewYearFx>
    with SingleTickerProviderStateMixin {
  final _time = ValueNotifier<double>(0);
  late final Ticker _ticker =
      createTicker((d) => _time.value = d.inMicroseconds / 1e6);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.of(context).disableAnimations;
    if (still && _ticker.isActive) _ticker.stop();
    if (!still && !_ticker.isActive) _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.infinite,
            painter: _NewYearPainter(_time, widget.front),
          ),
        ),
      );
}

class _NewYearPainter extends CustomPainter {
  _NewYearPainter(this.time, this.front) : super(repaint: time);
  final ValueNotifier<double> time;
  final bool front;

  static const _lights = [
    Color(0xFFFF4D5E),
    Color(0xFFFFD54A),
    Color(0xFF4DE38A),
    Color(0xFF52B7FF),
    Color(0xFFD77BFF),
  ];

  /// Постоянное «случайное» число 0..1 по номеру.
  double _rnd(int i) => (math.sin(i * 127.1) * 43758.5453) % 1.0;

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    if (front) {
      _snow(canvas, size, t, 14, 2.5, 500);
      return;
    }
    _fireworks(canvas, size, t);
    _santa(canvas, size, t);
    _snow(canvas, size, t, 110, 1.0, 0);
    _ground(canvas, size, t);
  }

  void _snow(
      Canvas canvas, Size size, double t, int n, double scale, int seed) {
    final paint = Paint()..color = Colors.white.withOpacity(front ? .45 : .7);
    for (var i = seed; i < seed + n; i++) {
      final speed = 20 + _rnd(i) * 45;
      final y = (_rnd(i + 1000) * size.height + t * speed) % (size.height + 20);
      final x = _rnd(i + 2000) * size.width +
          math.sin(t * (.5 + _rnd(i)) + i) * 18;
      canvas.drawCircle(
          Offset(x, y - 10), (.8 + _rnd(i + 3000) * 1.8) * scale, paint);
    }
  }

  void _fireworks(Canvas canvas, Size size, double t) {
    for (var f = 0; f < 3; f++) {
      final local = t + f * 1.3;
      final shot = local ~/ 4;
      final age = local % 4;
      if (age > 1.8) continue;
      final seed = shot * 3 + f;
      final c = Offset(size.width * (.12 + .76 * _rnd(seed)),
          size.height * (.08 + .34 * _rnd(seed + 500)));
      final r = 90.0 * (1 - math.pow(1 - age / 1.8, 3).toDouble());
      final paint = Paint()
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..color = _lights[seed % _lights.length].withOpacity(1 - age / 1.8);
      for (var k = 0; k < 28; k++) {
        final a = k * math.pi / 14;
        final dir = Offset(math.cos(a), math.sin(a)) * (k.isEven ? 1 : .65);
        final fall = Offset(0, 18 * age * age);
        canvas.drawLine(c + dir * (r * .82) + fall, c + dir * r + fall, paint);
      }
    }
  }

  void _emoji(Canvas canvas, String s, Offset at, double fontSize) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: TextStyle(fontSize: fontSize)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, at);
    tp.dispose();
  }

  void _santa(Canvas canvas, Size size, double t) {
    final u = (t % 14) / 7;
    if (u > 1) return;
    final x = size.width + 40 - u * (size.width + 200);
    final y = size.height * .16 + math.sin(u * math.pi * 4) * 14;
    _emoji(canvas, '🦌🦌🛷🎅', Offset(x, y), 26);
    for (var i = 0; i < 16; i++) {
      canvas.drawCircle(
          Offset(x + 120 + i * 9, y + 18 + math.sin(t * 9 + i) * 6),
          2.5 * (1 - i / 16),
          Paint()..color = const Color(0xFFFFE08A).withOpacity(1 - i / 16));
    }
  }

  void _ground(Canvas canvas, Size size, double t) {
    final h = size.height;
    for (var n = 0; n < 5; n++) {
      final x = size.width * (.04 + n * .23);
      final tall = 70 + 45 * _rnd(n + 7);
      final green = Paint()..color = const Color(0xFF14503A);
      for (var k = 0; k < 3; k++) {
        final top = h - tall - 14 + k * tall * .24;
        final half = 14.0 + k * 8;
        canvas.drawPath(
            Path()
              ..moveTo(x, top)
              ..lineTo(x + half, top + tall * .42)
              ..lineTo(x - half, top + tall * .42)
              ..close(),
            green);
      }
      for (var k = 0; k < 7; k++) {
        final on = math.sin(t * 4 + n * 2 + k * 2.3) > 0;
        canvas.drawCircle(
            Offset(x + (_rnd(n * 9 + k) - .5) * 30,
                h - tall + 14 + k * tall * .1),
            2.6,
            Paint()
              ..color = _lights[(n + k) % 5].withOpacity(on ? 1 : .25));
      }
      _emoji(canvas, '⭐', Offset(x - 8, h - tall - 26), 13);
    }
    final drift = Path()..moveTo(0, h);
    for (var x = 0.0; x <= size.width + 20; x += 20) {
      drift.lineTo(x, h - 20 - math.sin(x / 55) * 9);
    }
    drift
      ..lineTo(size.width, h)
      ..close();
    canvas.drawPath(drift, Paint()..color = const Color(0xDDEAF4FF));
  }

  @override
  bool shouldRepaint(covariant _NewYearPainter old) => old.front != front;
}
