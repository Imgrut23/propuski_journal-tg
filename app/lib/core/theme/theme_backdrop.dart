import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_settings.dart';
import 'aurora_fx.dart';
import 'claude_snow.dart';
import 'new_year_fx.dart';
import 'snow_card.dart';
import 'theme_registry.dart';

/// Фон журнала — перенос слоя `#tpBg` с сайта (css/main.css + themes/engine.js):
/// градиент 165° с подмешанным акцентом, три цветных блика, солнце/луна,
/// положение которых зависит от времени суток, звёзды ночью и
/// особые полярные/космические сияния у тем aurora, cosmos и neon.
class ThemeBackdrop extends StatefulWidget {
  const ThemeBackdrop({
    super.key,
    required this.palette,
    required this.themeId,
    required this.child,
  });

  final ThemePalette palette;
  final String themeId;
  final Widget child;

  @override
  State<ThemeBackdrop> createState() => _ThemeBackdropState();
}

class _ThemeBackdropState extends State<ThemeBackdrop> {
  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Солнце и луна двигаются медленно — раз в пять минут достаточно.
    _timer = Timer.periodic(const Duration(minutes: 5), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ThemeBackdrop old) {
    super.didUpdateWidget(old);
    _now = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final noMotion = MediaQuery.of(context).disableAnimations;
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _BackdropPainter(
                palette: widget.palette,
                themeId: widget.themeId,
                hour: _now.hour + _now.minute / 60,
                dimOrb: noMotion,
              ),
            ),
          ),
        ),
        // Живое северное сияние — за интерфейсом, поверх градиента.
        Positioned.fill(
          child: AuroraFx(
            dark: widget.palette.isDark,
            accent: widget.palette.acc,
          ),
        ),
        if (widget.themeId == 'newyear_live')
          const Positioned.fill(child: NewYearFx()),
        // Ключ сохраняет состояние приложения при смене темы.
        KeyedSubtree(
          key: const ValueKey('app'),
          child: NewYearScope(
              enabled: widget.themeId == 'newyear_live', child: widget.child),
        ),
        if (widget.themeId == 'newyear_live')
          const Positioned.fill(child: NewYearFx(front: true))
        else if (AppSettings.instance.snow && !noMotion)
          Positioned.fill(child: SnowFall(dark: widget.palette.isDark)),
      ],
    );
  }
}

class _BackdropPainter extends CustomPainter {
  _BackdropPainter({
    required this.palette,
    required this.themeId,
    required this.hour,
    required this.dimOrb,
  });

  final ThemePalette palette;
  final String themeId;
  final double hour;
  final bool dimOrb;

  // Звёзды из `#tpBg .s`: x%, y%, радиус px.
  static const _stars = <List<double>>[
    [8, 14, 1.3], [17, 38, 1.0], [26, 9, 1.6], [34, 27, 1.0], [45, 16, 1.4],
    [53, 41, 1.0], [62, 8, 1.5], [71, 30, 1.0], [79, 18, 1.3], [88, 44, 1.0],
    [93, 11, 1.6], [12, 62, 1.0], [41, 72, 1.2], [67, 66, 1.0], [84, 78, 1.3],
    [22, 86, 1.0], [57, 91, 1.4],
  ];

  /// Положение солнца/луны в процентах — `orbPos()` из engine.js.
  Offset _orbPos(double hf, bool dark) {
    final t = (dark ? ((hf - 20 + 24) % 24) / 10 : (hf - 6) / 14)
        .clamp(0.0, 1.0)
        .toDouble();
    return Offset(8 + 84 * t, 34 - math.sin(t * math.pi) * 24);
  }

  /// Эллиптический радиальный блик: радиусы rx × ry, прозрачность убывает
  /// от [c] в центре до нуля на отметке [stop] радиуса.
  void _glow(Canvas canvas, Size size, Offset center, double rx, double ry,
      Color c, double stop) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(rx, ry);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [c, c.withOpacity(0)],
        stops: [0, stop],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: 1));
    canvas.drawRect(
      Rect.fromLTRB(
        -center.dx / rx,
        -center.dy / ry,
        (size.width - center.dx) / rx,
        (size.height - center.dy) / ry,
      ),
      paint,
    );
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final p = palette;
    final rect = Offset.zero & size;
    final vmax = math.max(size.width, size.height);
    final vmin = math.min(size.width, size.height);
    final dark = p.isDark;

    canvas.drawRect(rect, Paint()..color = p.page);

    // linear-gradient(165deg, bg1+acc20%, bg2+acc2 18% 55%, bg3+acc 20%)
    const ang = 165 * math.pi / 180;
    final dir = Offset(math.sin(ang), -math.cos(ang));
    final len = (size.width * math.sin(ang)).abs() +
        (size.height * math.cos(ang)).abs();
    final mid = size.center(Offset.zero);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Color.lerp(p.bg1, p.acc, 0.20)!,
            Color.lerp(p.bg2, p.acc2, 0.18)!,
            Color.lerp(p.bg3, p.acc, 0.20)!,
          ],
          stops: const [0, 0.55, 1],
        ).createShader(Rect.fromPoints(
            mid - dir * (len / 2), mid + dir * (len / 2))),
    );

    // Три цветных блика (нижний слой в CSS — последний).
    _glow(canvas, size, Offset(size.width * 0.40, size.height * 1.12),
        70 * vmax / 100, 50 * vmax / 100, p.acc.withOpacity(0.34), 0.66);
    _glow(canvas, size, Offset(size.width * 1.05, size.height * 0.25),
        80 * vmax / 100, 60 * vmax / 100, p.acc2.withOpacity(0.44), 0.64);
    _glow(canvas, size, Offset(0, -size.height * 0.05), 90 * vmax / 100,
        70 * vmax / 100, p.acc.withOpacity(0.52), 0.62);

    // Особые сияния ночью.
    if (dark) _special(canvas, size, vmax);

    // Звёзды: ночью 62%, на рассвете/закате у «Неба» — 30%.
    if (dark) {
      final dim = themeId == 'sky' && (_isDawn(hour) || _isDusk(hour));
      final paint = Paint()..color = Colors.white.withOpacity(dim ? 0.3 : 0.62);
      for (final s in _stars) {
        canvas.drawCircle(
            Offset(size.width * s[0] / 100, size.height * s[1] / 100),
            s[2] * 0.9,
            paint);
      }
    }

    // Солнце / луна.
    var hf = hour;
    // Режим темы выбран вручную и не совпадает со временем суток.
    if (dark != (hf >= 20 || hf < 6)) hf = dark ? 23 : 13;
    final pos = _orbPos(hf, dark);
    final d = (dark ? 34 : 52) * vmin / 100;
    final c = Offset(size.width * pos.dx / 100, size.height * pos.dy / 100);
    final orb = p.orbColor;
    final r = d / 2 * math.sqrt2; // farthest-corner, как у CSS-круга
    final op = (dark ? 0.5 : 0.85) * (dimOrb ? 0.8 : 1.0);
    canvas.drawRect(
      Rect.fromCircle(center: c, radius: r),
      Paint()
        ..shader = RadialGradient(
          colors: [
            orb.withOpacity(op),
            orb.withOpacity(op * 0.38),
            orb.withOpacity(0),
          ],
          stops: const [0, 0.32, 0.68],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
  }

  static bool _isDawn(double h) => h >= 4 && h < 7;
  static bool _isDusk(double h) => h >= 19 && h < 21;

  void _special(Canvas canvas, Size size, double vmax) {
    double v(double x) => x * vmax / 100;
    Offset at(double x, double y) => Offset(size.width * x, size.height * y);
    switch (themeId) {
      case 'aurora':
        _glow(canvas, size, at(.25, .22), v(60), v(22),
            const Color(0xFF3DE0B4).withOpacity(.30), .70);
        _glow(canvas, size, at(.78, .34), v(55), v(20),
            const Color(0xFF9A7CFF).withOpacity(.28), .70);
        _glow(canvas, size, at(.50, .52), v(70), v(16),
            const Color(0xFF3DE0B4).withOpacity(.14), .70);
        break;
      case 'cosmos':
        _glow(canvas, size, at(.20, .20), v(55), v(40),
            const Color(0xFF8F7BFF).withOpacity(.32), .68);
        _glow(canvas, size, at(.85, .70), v(50), v(36),
            const Color(0xFFFF5FB8).withOpacity(.24), .68);
        break;
      case 'neon':
        _glow(canvas, size, at(.10, .90), v(45), v(30),
            const Color(0xFFFF3DF0).withOpacity(.22), .70);
        _glow(canvas, size, at(.92, .08), v(45), v(30),
            const Color(0xFF00E5FF).withOpacity(.20), .70);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _BackdropPainter old) =>
      old.palette.page != palette.page ||
      old.palette.acc != palette.acc ||
      old.palette.acc2 != palette.acc2 ||
      old.palette.bg1 != palette.bg1 ||
      old.palette.bg2 != palette.bg2 ||
      old.palette.bg3 != palette.bg3 ||
      old.palette.orbColor != palette.orbColor ||
      old.themeId != themeId ||
      (old.hour - hour).abs() > 0.05 ||
      old.dimOrb != dimOrb;
}
