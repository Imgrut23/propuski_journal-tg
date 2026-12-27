import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Живое северное сияние позади всего приложения: несколько «занавесов»,
/// которые медленно колышутся и переливаются.
///
/// Рисуется треугольной сеткой с цветами в вершинах (без blur), поэтому дёшево
/// даже на слабых телефонах. При отключённых анимациях — неподвижный кадр.
class AuroraFx extends StatefulWidget {
  const AuroraFx({super.key, required this.dark, required this.accent});

  final bool dark;
  final Color accent;

  @override
  State<AuroraFx> createState() => _AuroraFxState();
}

class _AuroraFxState extends State<AuroraFx> with WidgetsBindingObserver {
  // Таймер вместо Ticker: кадр запрашивается только когда фон меняется,
  // а не на каждом обновлении экрана (60–120 раз в секунду).
  static const _step = Duration(milliseconds: 50);
  final _time = ValueNotifier<double>(0);
  Timer? _timer;
  bool _motion = false;
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  void _sync() {
    if (_motion && _visible) {
      _timer ??= Timer.periodic(
        _step,
        (_) => _time.value += _step.inMilliseconds / 1000,
      );
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _visible = state == AppLifecycleState.resumed;
    _sync();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motion = !MediaQuery.of(context).disableAnimations;
    _sync();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.infinite,
            painter: _AuroraPainter(_time, widget.dark, widget.accent),
          ),
        ),
      );
}

class _Curtain {
  const _Curtain(this.color, this.y, this.height, this.amp, this.speed,
      this.phase, this.alpha);
  final Color color;
  final double y; // нижняя кромка, доля высоты экрана
  final double height; // высота лучей, доля высоты экрана
  final double amp; // размах волны, доля высоты экрана
  final double speed;
  final double phase;
  final double alpha;
}

class _AuroraPainter extends CustomPainter {
  _AuroraPainter(this.time, this.dark, this.accent) : super(repaint: time);

  final ValueNotifier<double> time;
  final bool dark;
  final Color accent;

  static const _columns = 64;

  List<_Curtain> get _curtains {
    // На светлом фоне цвета насыщеннее, иначе сияние теряется.
    final green = dark ? const Color(0xFF3DFFB4) : const Color(0xFF00C98D);
    final cyan = dark ? const Color(0xFF35C8FF) : const Color(0xFF0098E0);
    final violet = dark ? const Color(0xFFA46BFF) : const Color(0xFF7A4DF0);
    final k = dark ? 1.0 : 0.85;
    return [
      _Curtain(violet, .36, .34, .055, .23, 0.0, .46 * k),
      _Curtain(green, .50, .40, .070, .31, 2.1, .52 * k),
      _Curtain(cyan, .72, .36, .060, .19, 4.0, .40 * k),
      _Curtain(Color.lerp(green, accent, .5)!, 1.00, .34, .050, .27, 1.3,
          .34 * k),
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    for (final c in _curtains) {
      _drawCurtain(canvas, size, c, t);
    }
  }

  void _drawCurtain(Canvas canvas, Size size, _Curtain c, double t) {
    const rows = 4;
    final positions = Float32List((_columns + 1) * rows * 2);
    final colors = Int32List((_columns + 1) * rows);
    final w = t * c.speed;

    for (var i = 0; i <= _columns; i++) {
      final u = i / _columns;
      final x = u * size.width;
      final wave = math.sin(u * 5.2 + w * 2.0 + c.phase) * .65 +
          math.sin(u * 11.0 - w * 1.3 + c.phase * 2) * .35;
      final bottom = size.height * (c.y + c.amp * wave);
      // Вертикальные «лучи»: яркость и высота бегут вдоль занавеса.
      final ray = .5 +
          .3 * math.sin(u * 23 + w * 3.1 + c.phase) +
          .2 * math.sin(u * 47 - w * 4.7);
      final breathe = .78 + .22 * math.sin(u * 3 - w * 1.7 + c.phase);
      final h = size.height * c.height * (.7 + .5 * ray);
      final a = (c.alpha * breathe * (.45 + .55 * ray)).clamp(0.0, 1.0);

      final ys = [bottom - h, bottom - h * .42, bottom, bottom + h * .12];
      final alphas = [0.0, a * .55, a, 0.0];
      for (var r = 0; r < rows; r++) {
        final n = i * rows + r;
        positions[n * 2] = x;
        positions[n * 2 + 1] = ys[r];
        colors[n] = c.color.withOpacity(alphas[r]).value;
      }
    }

    final indices = Uint16List(_columns * (rows - 1) * 6);
    var k = 0;
    for (var i = 0; i < _columns; i++) {
      for (var r = 0; r < rows - 1; r++) {
        final a = i * rows + r;
        final b = a + rows;
        indices[k++] = a;
        indices[k++] = b;
        indices[k++] = a + 1;
        indices[k++] = b;
        indices[k++] = b + 1;
        indices[k++] = a + 1;
      }
    }

    final vertices = ui.Vertices.raw(
      ui.VertexMode.triangles,
      positions,
      colors: colors,
      indices: indices,
    );
    canvas.drawVertices(
      vertices,
      BlendMode.dst, // берём цвета вершин
      Paint()..blendMode = dark ? BlendMode.plus : BlendMode.srcOver,
    );
    vertices.dispose();
  }

  @override
  bool shouldRepaint(covariant _AuroraPainter old) =>
      old.dark != dark || old.accent != accent;
}
