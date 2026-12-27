import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../app_settings.dart';

/// Лёгкий снегопад поверх всего интерфейса.
class SnowFall extends StatefulWidget {
  const SnowFall({super.key, required this.dark});
  final bool dark;

  @override
  State<SnowFall> createState() => _SnowFallState();
}

class _SnowFallState extends State<SnowFall>
    with SingleTickerProviderStateMixin {
  final _time = ValueNotifier<double>(0);
  late final Ticker _ticker =
      createTicker((d) => _time.value = d.inMicroseconds / 1e6);

  @override
  void initState() {
    super.initState();
    _ticker.start();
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
            painter: _FallPainter(_time, widget.dark),
          ),
        ),
      );
}

/// Постоянное «случайное» число 0..1 по номеру.
double _rnd(int i) => (math.sin(i * 127.1) * 43758.5453) % 1.0;

class _FallPainter extends CustomPainter {
  _FallPainter(this.time, this.dark) : super(repaint: time);
  final ValueNotifier<double> time;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = time.value;
    final paint = Paint();
    for (var i = 0; i < 55; i++) {
      final r = 0.8 + _rnd(i + 300) * 1.8;
      final speed = 12 + r * 11; // крупные падают быстрее
      final y = (_rnd(i + 100) * size.height + t * speed) % (size.height + 12);
      final x = (_rnd(i + 200) * size.width +
              math.sin(t * (.3 + _rnd(i) * .5) + i) * 14) %
          size.width;
      // На светлых темах белый снег не виден — берём серо-голубой.
      paint.color = (dark ? Colors.white : const Color(0xFF7F9FBF))
          .withOpacity(.35 + _rnd(i + 400) * .4);
      canvas.drawCircle(Offset(x, y - 6), r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _FallPainter old) => old.dark != dark;
}

/// Сугроб на верхней кромке виджета: нарастает за 25 секунд и лежит.
/// В теме «Новогодняя ночь» и при выключенном снеге не рисуется.
class SnowCap extends StatefulWidget {
  const SnowCap({
    super.key,
    required this.child,
    this.seed = 1,
    this.inset = 10,
  });

  final Widget child;
  final int seed;

  /// Отступ сугроба от боковых краёв.
  final double inset;

  @override
  State<SnowCap> createState() => _SnowCapState();
}

class _SnowCapState extends State<SnowCap> with SingleTickerProviderStateMixin {
  late final AnimationController _grow =
      AnimationController(vsync: this, duration: const Duration(seconds: 25));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _grow.value = 1;
    } else if (!_grow.isAnimating && !_grow.isCompleted) {
      _grow.forward();
    }
  }

  @override
  void dispose() {
    _grow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: AppSettings.instance,
        child: widget.child,
        builder: (context, child) {
          final theme = Theme.of(context);
          return CustomPaint(
            foregroundPainter: AppSettings.instance.snow
                ? _CapPainter(_grow, widget.seed, widget.inset,
                    theme.brightness == Brightness.dark)
                : null,
            child: child,
          );
        },
      );
}

class _CapPainter extends CustomPainter {
  _CapPainter(this.grow, this.seed, this.inset, this.dark)
      : super(repaint: grow);
  final Animation<double> grow;
  final int seed;
  final double inset;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final d = Curves.easeOut.transform(grow.value);
    final left = inset, right = size.width - inset;
    if (d < .05 || right - left < 24) return;

    // Неровный верх: опорные точки через ~22 px, соединённые плавными дугами.
    final n = math.max(2, ((right - left) / 22).round());
    final step = (right - left) / n;
    double top(int i) => -(3 + 7 * _rnd(seed * 31 + i)) * d;

    final path = Path()
      ..moveTo(left, 3)
      ..quadraticBezierTo(left - 3, top(0) * .4, left + 7, top(0) * .8);
    for (var i = 1; i < n; i++) {
      final x = left + step * i;
      path.quadraticBezierTo(
          x - step / 2, top(i) - 2.5 * d, x, (top(i) + top(i + 1)) / 2);
    }
    path
      ..quadraticBezierTo(right - 6, top(n) - d, right - 3, top(n) * .3)
      ..quadraticBezierTo(right + 3, 1, right - 4, 4)
      // Нижний край чуть подтаявший, волной.
      ..quadraticBezierTo(size.width * .7, 4 + 3 * d, size.width * .5, 3)
      ..quadraticBezierTo(size.width * .25, 2 + 2 * d, left, 3)
      ..close();

    canvas.drawPath(
      path.shift(const Offset(0, 1.5)),
      Paint()
        ..color = const Color(0xFF5A7C99).withOpacity(dark ? .35 : .28),
    );
    canvas.drawPath(
      path,
      Paint()..color = dark ? const Color(0xFFE9EEF3) : Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _CapPainter old) =>
      old.seed != seed || old.inset != inset || old.dark != dark;
}
