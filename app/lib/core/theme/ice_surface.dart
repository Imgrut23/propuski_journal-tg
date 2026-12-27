import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../app_settings.dart';
import 'theme_registry.dart';

/// Темы категории «Лёд и мороз» — для них карточки и вкладки «замерзают».
const Set<String> iceThemeIds = {
  'ice',
  'frozen',
  'frost',
  'glacier',
  'snowqueen',
};

bool isIceTheme(String themeId) => iceThemeIds.contains(themeId);

/// Стабильное зерно из строки (String.hashCode между запусками не гарантирован).
int iceSeed(String s) {
  var h = 17;
  for (final c in s.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return h;
}

bool _iceAnimated(BuildContext context) =>
    !MediaQuery.of(context).disableAnimations &&
    AppSettings.instance.perf != 'low';

/// Общие часы для всех ледяных поверхностей: один Ticker на всё приложение,
/// работает только пока на экране есть хотя бы одна ледяная плитка (~30 к/с).
class _IceClock extends ChangeNotifier {
  _IceClock._();
  static final _IceClock instance = _IceClock._();

  Ticker? _ticker;
  double seconds = 0;
  int _lastMs = -100;

  @override
  void addListener(VoidCallback listener) {
    super.addListener(listener);
    _ticker ??= Ticker(_tick)..start();
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    if (!hasListeners) {
      _ticker?.dispose();
      _ticker = null;
    }
  }

  void _tick(Duration d) {
    final ms = d.inMilliseconds;
    if (ms - _lastMs < 33) return;
    _lastMs = ms;
    seconds = ms / 1000.0;
    notifyListeners();
  }
}

// ---------------------------------------------------------------------------
// Геометрия трещин (в пикселях конкретной плитки)
// ---------------------------------------------------------------------------

class _Poly {
  _Poly(this.pts, this.t0, this.t1);
  final List<Offset> pts;
  final double t0;
  final double t1;
}

class _Crack {
  _Crack(this.polys);
  final List<_Poly> polys;
}

class _Geo {
  _Geo(this.cracks, this.frost);
  final List<_Crack> cracks;
  final List<List<Offset>> frost;
}

final Map<String, _Geo> _geoCache = {};

void _grow(List<_Poly> out, math.Random r, Offset p, double ang, double len,
    double t0, double t1, int depth) {
  final n = 6 + r.nextInt(3);
  final pts = <Offset>[p];
  var cur = p;
  var a = ang;
  for (var i = 0; i < n; i++) {
    a += (r.nextDouble() - 0.5) * 0.9;
    cur = cur + Offset(math.cos(a), math.sin(a)) * (len / n);
    pts.add(cur);
  }
  out.add(_Poly(pts, t0, t1));
  if (depth > 0) {
    for (var i = 2; i < n; i++) {
      if (r.nextDouble() < 0.36) {
        final tb = t0 + (t1 - t0) * (i / n);
        final side = r.nextBool() ? 1 : -1;
        _grow(
          out,
          r,
          pts[i],
          a + side * (0.5 + r.nextDouble() * 0.8),
          len * (0.30 + r.nextDouble() * 0.28),
          tb,
          math.min(1.0, tb + (t1 - t0) * 0.7),
          depth - 1,
        );
      }
    }
  }
}

_Geo _buildGeo(Size s, int seed, int count) {
  final key = '${s.width.round()}x${s.height.round()}|$seed|$count';
  final hit = _geoCache[key];
  if (hit != null) return hit;
  if (_geoCache.length > 80) _geoCache.clear();

  final r = math.Random(seed * 7919 + 13);
  final w = s.width, h = s.height;
  final base = math.min(w * 0.45, h * 1.25);

  final cracks = <_Crack>[];
  for (var k = 0; k < count; k++) {
    final edge = r.nextInt(4);
    final t = 0.12 + r.nextDouble() * 0.76;
    late Offset p;
    late double ang;
    switch (edge) {
      case 0: // сверху, вниз
        p = Offset(w * t, 0);
        ang = math.pi / 2;
        break;
      case 1: // справа, влево
        p = Offset(w, h * t);
        ang = math.pi;
        break;
      case 2: // снизу, вверх
        p = Offset(w * t, h);
        ang = -math.pi / 2;
        break;
      default: // слева, вправо
        p = Offset(0, h * t);
        ang = 0;
    }
    ang += (r.nextDouble() - 0.5) * 1.1;
    final polys = <_Poly>[];
    _grow(polys, r, p, ang, base * (0.75 + r.nextDouble() * 0.55), 0, 0.75, 2);
    cracks.add(_Crack(polys));
  }

  // Иней: «ёлочки» в двух противоположных углах.
  final frost = <List<Offset>>[];
  final fl = math.min(34.0, h * 0.62);
  void corner(Offset o, double mid) {
    for (var k = 0; k < 3; k++) {
      final a = mid + (k - 1) * 0.46;
      final len = fl * (0.7 + r.nextDouble() * 0.3);
      final dir = Offset(math.cos(a), math.sin(a));
      frost.add([o, o + dir * len]);
      for (final f in const [0.45, 0.75]) {
        final b = o + dir * (len * f);
        final sl = len * (0.34 - f * 0.18);
        for (final side in const [1, -1]) {
          final a2 = a + side * 1.0;
          frost.add([b, b + Offset(math.cos(a2), math.sin(a2)) * sl]);
        }
      }
    }
  }

  corner(Offset(w, 0), 3 * math.pi / 4);
  corner(Offset(0, h), -math.pi / 4);

  final g = _Geo(cracks, frost);
  _geoCache[key] = g;
  return g;
}

// ---------------------------------------------------------------------------
// Оверлей: блик, кромка, иней и трещины. Кладётся поверх любого содержимого.
// ---------------------------------------------------------------------------

class IceOverlay extends StatelessWidget {
  const IceOverlay({
    super.key,
    required this.palette,
    this.borderRadius = const BorderRadius.all(Radius.circular(18)),
    this.seed = 1,
    this.cracks = 2,
    this.glow = false,
    this.lineColor,
  });

  final ThemePalette palette;
  final BorderRadius borderRadius;
  final int seed;
  final int cracks;

  /// Подсвеченная плитка (выбранная вкладка, идущая пара) — трещины ярче.
  final bool glow;

  /// Цвет линий трещин; по умолчанию белый в тёмной и акцентный в светлой теме.
  final Color? lineColor;

  @override
  Widget build(BuildContext context) {
    final animate = _iceAnimated(context);
    final clock = _IceClock.instance;
    return Positioned.fill(
      child: IgnorePointer(
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _PanePainter(
              clock: animate ? clock : null,
              animate: animate,
              palette: palette,
              radius: borderRadius,
              seed: seed,
              count: cracks,
              glow: glow,
              lineColor: lineColor,
            ),
          ),
        ),
      ),
    );
  }
}

class _PanePainter extends CustomPainter {
  _PanePainter({
    required this.clock,
    required this.animate,
    required this.palette,
    required this.radius,
    required this.seed,
    required this.count,
    required this.glow,
    required this.lineColor,
  }) : super(repaint: clock);

  final _IceClock? clock;
  final bool animate;
  final ThemePalette palette;
  final BorderRadius radius;
  final int seed;
  final int count;
  final bool glow;
  final Color? lineColor;

  static const double _cycle = 15.0; // секунд на полный цикл
  static const double _growSpan = 0.07; // доля цикла, пока трещина бежит

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final dark = palette.isDark;
    final rect = Offset.zero & size;
    final rr = radius.toRRect(rect);
    final geo = _buildGeo(size, seed, count);

    canvas.save();
    canvas.clipRRect(rr);

    // Толщина льда: светлая «кромка» у нижнего края.
    canvas.drawRect(
      Rect.fromLTWH(0, size.height - 8, size.width, 8),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            palette.acc2.withOpacity(0),
            palette.acc2.withOpacity(dark ? 0.16 : 0.30),
          ],
        ).createShader(Rect.fromLTWH(0, size.height - 8, size.width, 8)),
    );

    // Диагональный блик — как свет на гладком льду.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.transparent,
            Colors.white.withOpacity(dark ? 0.07 : 0.30),
            Colors.transparent,
          ],
          stops: const [0.18, 0.30, 0.46],
        ).createShader(rect),
    );

    // Иней в углах.
    final frost = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 0.8
      ..color = dark
          ? Colors.white.withOpacity(0.36)
          : palette.acc.withOpacity(0.26);
    for (final l in geo.frost) {
      canvas.drawLine(l[0], l[1], frost);
    }

    // Трещины.
    final line = lineColor ?? (dark ? Colors.white : palette.acc);
    final t = animate ? (clock?.seconds ?? 0) : 0.0;
    final phase0 = (seed % 997) / 997.0;
    final n = 0; // трещины льда отключены
    for (var i = 0; i < n; i++) {
      final double age;
      if (animate) {
        age = ((t / _cycle) - ((phase0 + i / n) % 1.0)) % 1.0;
      } else {
        age = 0.5; // без анимации: трещины просто видны
      }
      final growing = age < _growSpan;
      final p = growing ? age / _growSpan : 1.0;
      final base = glow ? 0.80 : 0.58;
      final alpha = growing
          ? 0.95
          : (base - 0.34 * ((age - _growSpan) / (1 - _growSpan)))
              .clamp(0.24, base)
              .toDouble();

      Offset? tip;
      final path = Path();
      for (final poly in geo.cracks[i].polys) {
        final span = poly.t1 - poly.t0;
        final local =
            ((p - poly.t0) / (span <= 0 ? 1 : span)).clamp(0.0, 1.0).toDouble();
        if (local <= 0) continue;
        final segs = poly.pts.length - 1;
        final f = local * segs;
        final full = f.floor();
        path.moveTo(poly.pts[0].dx, poly.pts[0].dy);
        for (var k = 1; k <= full && k <= segs; k++) {
          path.lineTo(poly.pts[k].dx, poly.pts[k].dy);
        }
        if (full < segs) {
          final q = Offset.lerp(poly.pts[full], poly.pts[full + 1], f - full)!;
          path.lineTo(q.dx, q.dy);
          tip = q;
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2
          ..strokeJoin = StrokeJoin.round
          ..color = palette.acc2.withOpacity(alpha * 0.30),
      );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..color = line.withOpacity(alpha),
      );
      if (growing && tip != null) {
        canvas.drawCircle(
          tip,
          2.6,
          Paint()..color = Colors.white.withOpacity(0.9 * (1 - age / _growSpan)),
        );
      }
    }

    canvas.restore();

    // Кромка: яркая сверху-слева, голубая снизу-справа.
    canvas.drawRRect(
      rr.deflate(0.7),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = glow ? 1.6 : 1.2
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(dark ? 0.50 : 0.95),
            Colors.white.withOpacity(0.10),
            palette.acc2.withOpacity(dark ? 0.60 : 0.80),
          ],
          stops: const [0, 0.5, 1],
        ).createShader(rect),
    );
    // Скол на верхней грани.
    canvas.drawLine(
      Offset(radius.topLeft.x + 4, 2.2),
      Offset(size.width * 0.5, 2.2),
      Paint()
        ..strokeWidth = 1
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withOpacity(dark ? 0.30 : 0.65),
    );
  }

  @override
  bool shouldRepaint(covariant _PanePainter old) =>
      old.animate != animate ||
      old.seed != seed ||
      old.count != count ||
      old.glow != glow ||
      old.radius != radius ||
      old.lineColor != lineColor ||
      old.palette.acc != palette.acc ||
      old.palette.acc2 != palette.acc2 ||
      old.palette.card != palette.card ||
      old.palette.isDark != palette.isDark;
}

// ---------------------------------------------------------------------------
// Плитка льда: матовая заливка + оверлей. Оборачивает любое содержимое.
// ---------------------------------------------------------------------------

class IceSurface extends StatelessWidget {
  const IceSurface({
    super.key,
    required this.palette,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(18)),
    this.seed = 1,
    this.cracks = 2,
    this.tint,
    this.outline,
    this.glow = false,
    this.shadow = true,
  });

  final ThemePalette palette;
  final Widget child;
  final BorderRadius borderRadius;
  final int seed;
  final int cracks;

  /// Если задан — лёд окрашен в этот цвет (выбранная вкладка, выбранный день).
  final Color? tint;

  /// Дополнительный контур (например, «сегодня»).
  final Color? outline;

  final bool glow;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final dark = palette.isDark;
    final List<Color> fill = tint != null
        ? [tint!, Color.lerp(tint, palette.acc2, 0.38)!]
        : dark
            ? [
                Color.lerp(palette.card, palette.acc2, 0.10)!,
                palette.card,
                Color.lerp(palette.card, palette.acc, 0.16)!,
              ]
            : [
                Color.lerp(palette.card, Colors.white, 0.4)!,
                Color.lerp(palette.card, palette.acc2, 0.22)!,
                Color.lerp(palette.card, palette.acc, 0.10)!,
              ];

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: fill,
        ),
        borderRadius: borderRadius,
        boxShadow: shadow
            ? [
                BoxShadow(
                  color: palette.acc.withOpacity(glow ? 0.34 : 0.16),
                  blurRadius: glow ? 18 : 12,
                  offset: const Offset(0, 5),
                ),
              ]
            : null,
      ),
      child: Stack(
        children: [
          ClipRRect(borderRadius: borderRadius, child: child),
          IceOverlay(
            palette: palette,
            borderRadius: borderRadius,
            seed: seed,
            cracks: cracks,
            glow: glow || tint != null,
            lineColor: tint != null ? Colors.white : null,
          ),
          if (outline != null)
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: borderRadius,
                    border: Border.all(color: outline!, width: 1.5),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Нижние вкладки: каждая — отдельная ледяная плитка со своими трещинами.
// ---------------------------------------------------------------------------

class IceTab {
  const IceTab(this.icon, this.label);
  final String icon;
  final String label;
}

class IceTabBar extends StatelessWidget {
  const IceTabBar({
    super.key,
    required this.palette,
    required this.tabs,
    required this.selected,
    required this.onSelected,
  });

  final ThemePalette palette;
  final List<IceTab> tabs;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
        child: Row(
          children: [
            for (var i = 0; i < tabs.length; i++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onSelected(i),
                    child: IceSurface(
                      palette: palette,
                      borderRadius: BorderRadius.circular(18),
                      seed: 11 + i * 29,
                      cracks: i == selected ? 3 : 2,
                      tint: i == selected ? palette.acc : null,
                      glow: i == selected,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(tabs[i].icon,
                                style: const TextStyle(fontSize: 20)),
                            const SizedBox(height: 1),
                            Text(
                              tabs[i].label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: i == selected
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: i == selected
                                    ? palette.onAcc
                                    : palette.mute,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
