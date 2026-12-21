import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:sensors_plus/sensors_plus.dart';

class NewYearScope extends InheritedWidget {
  const NewYearScope({super.key, required this.enabled, required super.child});
  final bool enabled;

  static bool of(BuildContext c) =>
      c.dependOnInheritedWidgetOfExactType<NewYearScope>()?.enabled ?? false;

  @override
  bool updateShouldNotify(NewYearScope old) => old.enabled != enabled;
}

/// Карточка с оседающим снегом и редкими трещинами.
/// Наклон телефона вбок (около 20° и больше) стряхивает снег.
class SnowCard extends StatefulWidget {
  const SnowCard({super.key, required this.child});
  final Widget child;

  @override
  State<SnowCard> createState() => _SnowCardState();
}

class _SnowCardState extends State<SnowCard>
    with SingleTickerProviderStateMixin {
  final _rnd = math.Random();
  final _frame = ValueNotifier<int>(0);
  late final Ticker _ticker = createTicker(_tick);
  StreamSubscription<AccelerometerEvent>? _tilt;
  double _x = 0, _last = 0, _depth = 0, _age = 99;
  late double _nextCrack = 2 + _rnd.nextDouble() * 8;
  List<List<Offset>> _cracks = []; // координаты в долях карточки

  void _tick(Duration d) {
    final t = d.inMicroseconds / 1e6;
    final dt = (t - _last).clamp(0.0, 0.1);
    _last = t;
    // Наклон стряхивает, иначе снег копится примерно 15 секунд.
    final rate = _x.abs() > 3.5 ? -1.2 : 1 / 15;
    _depth = (_depth + rate * dt).clamp(0.0, 1.0);
    _age += dt;
    if (t > _nextCrack) {
      _nextCrack = t + 6 + _rnd.nextDouble() * 8;
      _crack();
    }
    _frame.value++;
  }

  void _crack() {
    _age = 0;
    final start = Offset(.2 + _rnd.nextDouble() * .6, _rnd.nextDouble());
    _cracks = List.generate(5, (k) {
      var p = start;
      var a = k * 1.26 + _rnd.nextDouble();
      return [
        p,
        for (var i = 0; i < 5; i++)
          p += Offset(math.cos(a += _rnd.nextDouble() - .5) * .06,
              math.sin(a) * .16),
      ];
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final on =
        NewYearScope.of(context) && !MediaQuery.of(context).disableAnimations;
    if (on && !_ticker.isActive) {
      _last = 0;
      _nextCrack = 2 + _rnd.nextDouble() * 8;
      _ticker.start();
      _tilt = accelerometerEventStream()
          .listen((e) => _x = e.x, onError: (_) {});
    } else if (!on && _ticker.isActive) {
      _ticker.stop();
      _tilt?.cancel();
      _depth = 0;
      _age = 99;
    }
  }

  @override
  void dispose() {
    _tilt?.cancel();
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
        foregroundPainter:
            NewYearScope.of(context) ? _SnowPainter(this) : null,
        child: widget.child,
      );
}

class _SnowPainter extends CustomPainter {
  _SnowPainter(this.s) : super(repaint: s._frame);
  final _SnowCardState s;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.save();
    canvas.clipRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(18)));
    if (s._age < 4) {
      final grow = (s._age / .3).clamp(0.0, 1.0);
      final fade = ((4 - s._age) / 2).clamp(0.0, 1.0);
      final path = Path();
      for (final l in s._cracks) {
        path.moveTo(l.first.dx * w, l.first.dy * h);
        for (var i = 1; i <= (grow * (l.length - 1)).ceil(); i++) {
          path.lineTo(l[i].dx * w, l[i].dy * h);
        }
      }
      canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1
            ..color = const Color(0xFFD5F1FF).withOpacity(.8 * fade));
    }
    canvas.restore();

    if (s._depth <= 0) return;
    // Сугроб на верхней кромке; при наклоне съезжает в нижнюю сторону.
    final slide = s._x.abs() > 3.5 ? -s._x * 4 : 0.0;
    final heap = Path()..moveTo(12, 3);
    for (var x = 12.0; x <= w - 12; x += 8) {
      final bump = 6 + 4 * math.sin(x / 23) + 2 * math.sin(x / 7);
      heap.lineTo(x + slide, 3 - bump * s._depth);
    }
    heap
      ..lineTo(w - 12 + slide, 3)
      ..close();
    canvas.drawPath(heap, Paint()..color = const Color(0xFFF0F8FF));
    if (slide != 0) {
      final flake = Paint()..color = Colors.white;
      for (var i = 0; i < 14; i++) {
        final fall = (s._last * 90 + i * 37) % h;
        canvas.drawCircle(
            Offset((i * 71 % w) + slide, fall), 2.2 * s._depth, flake);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SnowPainter old) => true;
}
