import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// Матрица с перспективой для 3D-поворотов.
Matrix4 perspective3d({double rx = 0, double ry = 0}) => Matrix4.identity()
  ..setEntry(3, 2, 0.0012)
  ..rotateX(rx)
  ..rotateY(ry);

/// «Живая» 3D-карточка: плавно парит, наклоняется за пальцем и за телефоном.
///
/// [builder] получает наклон в пределах −1…1, чтобы слои внутри карточки
/// смещались с разной глубиной (параллакс).
class Tilt3D extends StatefulWidget {
  const Tilt3D({super.key, required this.builder});

  final Widget Function(BuildContext context, ValueNotifier<Offset> tilt)
      builder;

  @override
  State<Tilt3D> createState() => _Tilt3DState();
}

class _Tilt3DState extends State<Tilt3D> with SingleTickerProviderStateMixin {
  final _tilt = ValueNotifier<Offset>(Offset.zero);
  late final Ticker _ticker = createTicker(_tick);
  StreamSubscription<AccelerometerEvent>? _sensor;

  Offset? _touch; // куда нажали, −1…1
  Offset _phone = Offset.zero; // наклон телефона относительно привычного
  Offset? _rest; // «привычное» положение телефона, медленно подстраивается
  double _last = 0;

  void _tick(Duration d) {
    final t = d.inMicroseconds / 1e6;
    final dt = (t - _last).clamp(0.0, 0.1);
    _last = t;
    final target = _touch ?? _phone;
    // Плавное «пружинное» приближение, не зависящее от частоты кадров.
    _tilt.value =
        Offset.lerp(_tilt.value, target, 1 - math.exp(-dt * 9))!;
    // Доехали до цели — кадры больше не нужны.
    if (dt > 0 && (_tilt.value - target).distance < 0.003) _ticker.stop();
  }

  void _wake() {
    if (_ticker.isActive || MediaQuery.of(context).disableAnimations) return;
    _last = 0;
    _ticker.start();
  }

  void _onSensor(AccelerometerEvent e) {
    final now = Offset(e.x, e.y);
    final rest = _rest ?? now;
    _rest = Offset.lerp(rest, now, 0.02);
    final diff = (now - _rest!) / 3.0;
    _phone = Offset(
      (-diff.dx).clamp(-1.0, 1.0),
      diff.dy.clamp(-1.0, 1.0),
    );
    // Дрожание датчика не должно будить анимацию.
    if (_touch == null && (_phone - _tilt.value).distance > 0.03) _wake();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final on = !MediaQuery.of(context).disableAnimations;
    if (on && _sensor == null) {
      if (Platform.isAndroid || Platform.isIOS) {
        _sensor = accelerometerEventStream(
          samplingPeriod: SensorInterval.uiInterval,
        ).listen(_onSensor, onError: (_) {});
      }
    } else if (!on) {
      _ticker.stop();
      _sensor?.cancel();
      _sensor = null;
      _tilt.value = Offset.zero;
    }
  }

  @override
  void dispose() {
    _sensor?.cancel();
    _ticker.dispose();
    _tilt.dispose();
    super.dispose();
  }

  void _press(Offset local) {
    final size = context.size;
    if (size == null || size.isEmpty) return;
    _touch = Offset(
      (local.dx / size.width * 2 - 1).clamp(-1.0, 1.0),
      (local.dy / size.height * 2 - 1).clamp(-1.0, 1.0),
    );
    _wake();
  }

  void _release() {
    _touch = null;
    _wake();
  }

  @override
  Widget build(BuildContext context) {
    final child = RepaintBoundary(child: widget.builder(context, _tilt));
    return Listener(
      onPointerDown: (e) => _press(e.localPosition),
      onPointerMove: (e) => _press(e.localPosition),
      onPointerUp: (_) => _release(),
      onPointerCancel: (_) => _release(),
      child: ValueListenableBuilder<Offset>(
        valueListenable: _tilt,
        child: child,
        builder: (_, v, child) => Transform(
          alignment: Alignment.center,
          transform: perspective3d(rx: v.dy * 0.11, ry: -v.dx * 0.13),
          child: child,
        ),
      ),
    );
  }
}

/// Появление карточки: «откидывается» из глубины, по очереди с соседними.
class FlipIn extends StatefulWidget {
  const FlipIn({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<FlipIn> createState() => _FlipInState();
}

class _FlipInState extends State<FlipIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  Timer? _delay;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _delay?.cancel();
      _c.value = 1;
    } else if (!_started) {
      _delay = Timer(
        Duration(milliseconds: 70 * widget.index.clamp(0, 6)),
        _c.forward,
      );
    }
    _started = true;
  }

  @override
  void dispose() {
    _delay?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        child: widget.child,
        builder: (_, child) {
          final v = Curves.easeOutBack.transform(_c.value);
          return Opacity(
            opacity: (_c.value * 1.6).clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, 36 * (1 - v)),
              child: Transform(
                alignment: Alignment.topCenter,
                transform: perspective3d(rx: -0.9 * (1 - v)),
                child: child,
              ),
            ),
          );
        },
      );
}
