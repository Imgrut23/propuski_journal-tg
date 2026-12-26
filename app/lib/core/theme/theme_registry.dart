import 'package:flutter/material.dart';

class ThemeCategory {
  final String id;
  final String name;
  const ThemeCategory(this.id, this.name);
}

const List<ThemeCategory> themeCategories = [
  ThemeCategory('auto', 'Авто'),
  ThemeCategory('season', 'Сезонные'),
  ThemeCategory('nature', 'Природа'),
  ThemeCategory('neon', 'Неон и ретро'),
  ThemeCategory('calm', 'Спокойные'),
  ThemeCategory('brand', 'Известные'),
  ThemeCategory('gem', 'Камни и металлы'),
  ThemeCategory('food', 'Вкусные'),
  ThemeCategory('place', 'Места и города'),
  ThemeCategory('mood', 'Настроение'),
];

class StylePackOption {
  final String id;
  final String name;
  final String icon;
  const StylePackOption(this.id, this.name, this.icon);
}

const List<StylePackOption> stylePackOptions = [
  StylePackOption('auto', 'Как в теме', '🎨'),
  StylePackOption('neo', 'Неоморфизм', '⚪'),
  StylePackOption('gradient', 'Градиент', '🌈'),
  StylePackOption('flat', 'Плоский', '▭'),
  StylePackOption('outline', 'Контур', '⭕'),
  StylePackOption('paper', 'Бумага', '📄'),
  StylePackOption('bubble', 'Пузыри', '🫧'),
  StylePackOption('retro', 'Ретро', '🕹'),
  StylePackOption('neon', 'Неон', '💡'),
  StylePackOption('sharp', 'Строгий', '📐'),
  StylePackOption('soft', 'Мягкий', '☁️'),
];

class ThemePalette {
  final Color page;
  final Color card;
  final Color soft;
  final Color ink;
  final Color mute;
  final Color acc;
  final Color acc2;
  final Color bg1;
  final Color bg2;
  final Color bg3;

  /// Цвет текста/иконок на акценте и цвет солнца/луны (поля `on` и `orb`
  /// из themes/registry.js). Если не заданы — считаются.
  final Color? on;
  final Color? orb;

  const ThemePalette({
    required this.page,
    required this.card,
    required this.soft,
    required this.ink,
    required this.mute,
    required this.acc,
    required this.acc2,
    required this.bg1,
    required this.bg2,
    required this.bg3,
    this.on,
    this.orb,
  });

  /// Текст на акценте (кнопки, активный день, FAB).
  Color get onAcc =>
      on ?? (acc.computeLuminance() > 0.45 ? const Color(0xFF10131C) : Colors.white);

  /// Цвет солнца/луны на фоне.
  Color get orbColor => orb ?? Color.lerp(acc2, Colors.white, isDark ? 0.55 : 0.7)!;

  /// Цвет линий: ink с прозрачностью 12% (день) / 14% (ночь), как `--tp-line`.
  Color get line => ink.withOpacity(isDark ? 0.14 : 0.12);

  /// Акцент для текста: сдвигается к ink, пока контраст с карточкой, плашкой
  /// и фоном (в т.ч. с подмешанным акцентом) не станет ≥ 4.8 — `accText()` в engine.js.
  Color get accText {
    double ratio(Color a, Color b) {
      final x = a.computeLuminance(), y = b.computeLuminance();
      return (x > y ? x + 0.05 : y + 0.05) / (x > y ? y + 0.05 : x + 0.05);
    }

    final bgs = [
      card,
      soft,
      page,
      Color.lerp(card, acc, 0.2)!,
      Color.lerp(soft, acc, 0.2)!,
      Color.lerp(page, acc, 0.2)!,
    ];
    for (var i = 0; i <= 25; i++) {
      final c = Color.lerp(acc, ink, i * 0.04)!;
      if (bgs.every((b) => ratio(c, b) >= 4.8)) return c;
    }
    return ink;
  }

  /// Как на сайте: карточки и плашки чуть окрашены акцентом
  /// (`--card` = 82% card + 18% acc, `--soft` = 70% soft + 30% acc).
  ThemePalette tinted() => ThemePalette(
        page: page,
        card: Color.lerp(card, acc, 0.18)!,
        soft: Color.lerp(soft, acc, 0.30)!,
        ink: ink,
        mute: mute,
        acc: acc,
        acc2: acc2,
        bg1: bg1,
        bg2: bg2,
        bg3: bg3,
        on: on,
        orb: orb,
      );

  bool get isDark => page.computeLuminance() < 0.35;

  /// «OLED-чёрный»: чисто чёрный фон в тёмной теме.
  ThemePalette oled() => ThemePalette(
        page: Colors.black,
        card: Color.lerp(card, Colors.black, 0.55)!,
        soft: Color.lerp(soft, Colors.black, 0.5)!,
        ink: ink,
        mute: mute,
        acc: acc,
        acc2: acc2,
        bg1: Colors.black,
        bg2: Colors.black,
        bg3: Colors.black,
        on: on,
        orb: orb,
      );

  BoxDecoration cardDecoration(String styleId, {bool highlighted = false, Color? accentColor}) {
    final dark = isDark;
    final ac = accentColor ?? acc;
    switch (styleId) {
      case 'flat':
        return BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: highlighted ? ac : mute.withOpacity(0.28), width: highlighted ? 1.5 : 1),
        );
      case 'neo':
        return BoxDecoration(
          color: page,
          borderRadius: BorderRadius.circular(22),
          border: highlighted ? Border.all(color: ac.withOpacity(0.65), width: 1.5) : null,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(dark ? 0.45 : 0.12), offset: const Offset(6, 6), blurRadius: 14),
            BoxShadow(color: (dark ? soft : Colors.white).withOpacity(dark ? 0.35 : 0.85), offset: const Offset(-5, -5), blurRadius: 12),
          ],
        );
      case 'outline':
        return BoxDecoration(
          color: card.withOpacity(0.35),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ac, width: 1.6),
        );
      case 'paper':
        return BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: ink.withOpacity(0.75), width: 1.8),
          boxShadow: [BoxShadow(color: ink.withOpacity(0.22), offset: const Offset(3, 3), blurRadius: 0)],
        );
      case 'gradient':
        return BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [card, Color.alphaBlend(ac.withOpacity(0.14), soft)],
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: highlighted ? ac : ac.withOpacity(0.28)),
        );
      case 'bubble':
        return BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: highlighted ? ac : mute.withOpacity(0.22)),
          boxShadow: [BoxShadow(color: ac.withOpacity(0.08), blurRadius: 14, offset: const Offset(0, 5))],
        );
      case 'retro':
        return BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: ac, width: 2),
          boxShadow: [BoxShadow(color: ac.withOpacity(0.45), offset: const Offset(4, 4), blurRadius: 0)],
        );
      case 'neon':
        return BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: ac, width: 1.5),
          boxShadow: [BoxShadow(color: ac.withOpacity(0.32), blurRadius: 16, spreadRadius: 0)],
        );
      case 'sharp':
        return BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: highlighted ? ac : mute.withOpacity(0.32)),
        );
      case 'soft':
        return BoxDecoration(
          color: soft.withOpacity(0.65),
          borderRadius: BorderRadius.circular(24),
        );
      default:
        return BoxDecoration(
          color: highlighted ? Color.alphaBlend(ac.withOpacity(0.10), card) : card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: highlighted ? ac.withOpacity(0.75) : mute.withOpacity(0.24), width: highlighted ? 1.5 : 1),
        );
    }
  }

  ThemeData toThemeData() {
    final dark = isDark;
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter',
      brightness: dark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: Colors.transparent,
      colorScheme: ColorScheme(
        brightness: dark ? Brightness.dark : Brightness.light,
        primary: acc,
        onPrimary: onAcc,
        primaryContainer: soft,
        onPrimaryContainer: ink,
        secondary: acc2,
        onSecondary: onAcc,
        secondaryContainer: soft,
        onSecondaryContainer: ink,
        tertiary: acc2,
        onTertiary: onAcc,
        error: const Color(0xFFE57373),
        onError: Colors.white,
        surface: page,
        onSurface: ink,
        onSurfaceVariant: mute,
        surfaceContainerLow: card,
        surfaceContainer: card,
        surfaceContainerHigh: soft,
        outline: mute.withOpacity(0.55),
        outlineVariant: line,
      ),
      dividerColor: line,
      dividerTheme: DividerThemeData(color: line, space: 1, thickness: 1),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: accText),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: accText,
          side: BorderSide(color: line),
        ),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: mute.withOpacity(0.20)),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
        indicatorColor: acc.withOpacity(0.16),
        indicatorShape: const StadiumBorder(),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final active = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: active ? FontWeight.w800 : FontWeight.w500,
            color: active ? accText : mute,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final active = states.contains(WidgetState.selected);
          return IconThemeData(color: active ? accText : mute, size: 22);
        }),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
      }),
    );
  }
}

class AppThemePreset {
  final String id;
  final String name;
  final String icon;
  final String subtitle;
  final String category;
  final ThemePalette light;
  final ThemePalette dark;

  const AppThemePreset({
    required this.id,
    required this.name,
    required this.icon,
    required this.subtitle,
    required this.category,
    required this.light,
    required this.dark,
  });
}

String resolveSeasonThemeId(DateTime d) {
  final m = d.month;
  final day = d.day;
  if ((m == 12 && day >= 15) || (m == 1 && day <= 10)) return 'newyear';
  if ((m == 10 && day >= 24) || (m == 11 && day <= 2)) return 'halloween';
  if (m == 12 || m == 1 || m == 2) return 'winter';
  if (m >= 3 && m <= 5) return 'spring';
  if (m >= 6 && m <= 8) return 'summer';
  return 'autumn';
}

ThemePalette resolveSkyPalette(int hour) {
  if (hour >= 4 && hour < 7) return ThemePalette(page: Color(0xFF1B1426), card: Color(0xFF281D36), soft: Color(0xFF342746), ink: Color(0xFFFBEEE8), mute: Color(0xFFC3ADBD), acc: Color(0xFFFF9A7A), acc2: Color(0xFFFFCF8A), bg1: Color(0xFF1A1230), bg2: Color(0xFF3A2146), bg3: Color(0xFF5C3146), on: Color(0xFF10131C), orb: Color(0xFFFF9A7A));
  if (hour >= 7 && hour < 11) return ThemePalette(page: Color(0xFFE8F3FB), card: Color(0xFFFFFFFF), soft: Color(0xFFD9EAF6), ink: Color(0xFF14283A), mute: Color(0xFF4C667C), acc: Color(0xFF156FAD), acc2: Color(0xFF5CC8FF), bg1: Color(0xFFD9EEFB), bg2: Color(0xFFF1F8FF), bg3: Color(0xFFFFF3DF), on: Color(0xFFFFFFFF), orb: Color(0xFFFFE08A));
  if (hour >= 11 && hour < 16) return ThemePalette(page: Color(0xFFF1F6FD), card: Color(0xFFFFFFFF), soft: Color(0xFFE2ECF8), ink: Color(0xFF17243A), mute: Color(0xFF53647F), acc: Color(0xFF2563EB), acc2: Color(0xFF38BDF8), bg1: Color(0xFFDFEEFF), bg2: Color(0xFFF5F9FF), bg3: Color(0xFFE6F4FF), on: Color(0xFFFFFFFF), orb: Color(0xFFFFF3B0));
  if (hour >= 16 && hour < 19) return ThemePalette(page: Color(0xFFFBEFDC), card: Color(0xFFFFFAF1), soft: Color(0xFFF4E2C7), ink: Color(0xFF3A2612), mute: Color(0xFF775C3D), acc: Color(0xFFA1530B), acc2: Color(0xFFF2A93B), bg1: Color(0xFFFDE6BD), bg2: Color(0xFFFBDCBB), bg3: Color(0xFFF7DBC7), on: Color(0xFFFFFFFF), orb: Color(0xFFFFB347));
  if (hour >= 19 && hour < 21) return ThemePalette(page: Color(0xFF1E1530), card: Color(0xFF2A1E42), soft: Color(0xFF37284F), ink: Color(0xFFF7EAF5), mute: Color(0xFFBDA7C8), acc: Color(0xFFFF7A9C), acc2: Color(0xFFFFB36B), bg1: Color(0xFF24163D), bg2: Color(0xFF4A2552), bg3: Color(0xFF652C49), on: Color(0xFF10131C), orb: Color(0xFFFF6F91));
  if (hour >= 21 && hour < 24) return ThemePalette(page: Color(0xFF0A1022), card: Color(0xFF121A33), soft: Color(0xFF1B2544), ink: Color(0xFFE9EEFC), mute: Color(0xFF9AA7C9), acc: Color(0xFF6EA8FF), acc2: Color(0xFF9D8CFF), bg1: Color(0xFF070C1C), bg2: Color(0xFF0E1736), bg3: Color(0xFF16224A), on: Color(0xFF10131C), orb: Color(0xFFCFD8FF));
  if (hour >= 0 && hour < 4) return ThemePalette(page: Color(0xFF070B1A), card: Color(0xFF0F1630), soft: Color(0xFF18213F), ink: Color(0xFFE8EDFF), mute: Color(0xFF9EAAD2), acc: Color(0xFF8AA4FF), acc2: Color(0xFFC08BFF), bg1: Color(0xFF050816), bg2: Color(0xFF0A1030), bg3: Color(0xFF101A44), on: Color(0xFF10131C), orb: Color(0xFFB8C4FF));
  return ThemePalette(page: Color(0xFF0A1022), card: Color(0xFF121A33), soft: Color(0xFF1B2544), ink: Color(0xFFE9EEFC), mute: Color(0xFF9AA7C9), acc: Color(0xFF6EA8FF), acc2: Color(0xFF9D8CFF), bg1: Color(0xFF070C1C), bg2: Color(0xFF0E1736), bg3: Color(0xFF16224A), on: Color(0xFF10131C), orb: Color(0xFFCFD8FF));
}

const List<AppThemePreset> appThemes = [
  AppThemePreset(
    id: 'newyear_live',
    name: 'Новогодняя ночь',
    icon: '🎆',
    subtitle: 'салюты, Санта и лёд',
    category: 'season',
    // Праздничная ночь: одна тёмная палитра для обоих режимов.
    light: ThemePalette(page: Color(0xFF07102B), card: Color(0xFF101B3D), soft: Color(0xFF1B2950), ink: Color(0xFFF4F7FF), mute: Color(0xFFAFBCDD), acc: Color(0xFFFF5263), acc2: Color(0xFF4DE38A), bg1: Color(0xFF040A1F), bg2: Color(0xFF0B1840), bg3: Color(0xFF1A2F63), on: Color(0xFF10131C), orb: Color(0xFFE6EEFF)),
    dark: ThemePalette(page: Color(0xFF07102B), card: Color(0xFF101B3D), soft: Color(0xFF1B2950), ink: Color(0xFFF4F7FF), mute: Color(0xFFAFBCDD), acc: Color(0xFFFF5263), acc2: Color(0xFF4DE38A), bg1: Color(0xFF040A1F), bg2: Color(0xFF0B1840), bg3: Color(0xFF1A2F63), on: Color(0xFF10131C), orb: Color(0xFFE6EEFF)),
  ),
  AppThemePreset(
    id: 'espresso',
    name: 'Классика (Дневник)',
    icon: '📔',
    subtitle: 'тёплый тёмный / светлый',
    category: 'calm',
    light: ThemePalette(page: Color(0xFFF6EFEA), card: Color(0xFFFFFBF8), soft: Color(0xFFEADCD3), ink: Color(0xFF2B1E1A), mute: Color(0xFF725B54), acc: Color(0xFF8C3B32), acc2: Color(0xFFB87A3D), bg1: Color(0xFFF2E6DE), bg2: Color(0xFFFAF4F0), bg3: Color(0xFFEFE0D6)),
    dark: ThemePalette(page: Color(0xFF19110F), card: Color(0xFF261D1B), soft: Color(0xFF3A2B28), ink: Color(0xFFF1DFDC), mute: Color(0xFFD8C2BE), acc: Color(0xFFFFB4A9), acc2: Color(0xFFE1C38C), bg1: Color(0xFF150D0B), bg2: Color(0xFF211614), bg3: Color(0xFF2B1C19)),
  ),
  AppThemePreset(
    id: 'winter',
    name: 'Зима',
    icon: '❄️',
    subtitle: 'снег и иней',
    category: 'season',
    light: ThemePalette(page: Color(0xFFEAF2FA), card: Color(0xFFFFFFFF), soft: Color(0xFFD8E6F3), ink: Color(0xFF14263A), mute: Color(0xFF4C637A), acc: Color(0xFF2B6CB0), acc2: Color(0xFF7CC4EE), bg1: Color(0xFFDBE9F7), bg2: Color(0xFFEEF5FC), bg3: Color(0xFFE3EEF9), on: Color(0xFFFFFFFF), orb: Color(0xFFFFF7D6)),
    dark: ThemePalette(page: Color(0xFF0A1420), card: Color(0xFF111F30), soft: Color(0xFF1A2B42), ink: Color(0xFFE6F1FC), mute: Color(0xFF91A8C2), acc: Color(0xFF7CC4EE), acc2: Color(0xFFB6DCFF), bg1: Color(0xFF07101A), bg2: Color(0xFF0C1B2C), bg3: Color(0xFF12283F), on: Color(0xFF10131C), orb: Color(0xFFDBEAFF)),
  ),
  AppThemePreset(
    id: 'spring',
    name: 'Весна',
    icon: '🌷',
    subtitle: 'цветение и свежесть',
    category: 'season',
    light: ThemePalette(page: Color(0xFFF1F8EC), card: Color(0xFFFFFFFF), soft: Color(0xFFE0EFD6), ink: Color(0xFF1D2E1A), mute: Color(0xFF546C4C), acc: Color(0xFF318034), acc2: Color(0xFFF08CB4), bg1: Color(0xFFE1F2D6), bg2: Color(0xFFF4FAEE), bg3: Color(0xFFF9E9F0), on: Color(0xFFFFFFFF), orb: Color(0xFFFFF0A8)),
    dark: ThemePalette(page: Color(0xFF0B140C), card: Color(0xFF122017), soft: Color(0xFF1A3022), ink: Color(0xFFE8F6E4), mute: Color(0xFF98B894), acc: Color(0xFF7ED67F), acc2: Color(0xFFFF9CC4), bg1: Color(0xFF08110A), bg2: Color(0xFF0E2012), bg3: Color(0xFF16301C), on: Color(0xFF10131C), orb: Color(0xFFD5ECD0)),
  ),
  AppThemePreset(
    id: 'summer',
    name: 'Лето',
    icon: '☀️',
    subtitle: 'солнце и тёплый вечер',
    category: 'season',
    light: ThemePalette(page: Color(0xFFFFF7E0), card: Color(0xFFFFFDF5), soft: Color(0xFFFBEABB), ink: Color(0xFF3A2A05), mute: Color(0xFF7A6530), acc: Color(0xFFA05F08), acc2: Color(0xFF14B8C6), bg1: Color(0xFFFFEBAF), bg2: Color(0xFFFFF6D6), bg3: Color(0xFFD5F2EE), on: Color(0xFFFFFFFF), orb: Color(0xFFFFD84A)),
    dark: ThemePalette(page: Color(0xFF141008), card: Color(0xFF1F180C), soft: Color(0xFF2C2212), ink: Color(0xFFFFF1D0), mute: Color(0xFFCDB98A), acc: Color(0xFFFFB534), acc2: Color(0xFF3FD3DD), bg1: Color(0xFF100C05), bg2: Color(0xFF231A0A), bg3: Color(0xFF33240C), on: Color(0xFF10131C), orb: Color(0xFFFFE29A)),
  ),
  AppThemePreset(
    id: 'autumn',
    name: 'Осень',
    icon: '🍂',
    subtitle: 'листопад',
    category: 'season',
    light: ThemePalette(page: Color(0xFFF8EDDC), card: Color(0xFFFFFAF1), soft: Color(0xFFEFDCBE), ink: Color(0xFF35210F), mute: Color(0xFF765B3B), acc: Color(0xFFB5470E), acc2: Color(0xFFD99A1D), bg1: Color(0xFFF3DCB5), bg2: Color(0xFFFAEED8), bg3: Color(0xFFF4DCC0), on: Color(0xFFFFFFFF), orb: Color(0xFFF7C36B)),
    dark: ThemePalette(page: Color(0xFF160D08), card: Color(0xFF22150D), soft: Color(0xFF321F12), ink: Color(0xFFF8E6D0), mute: Color(0xFFC4A27D), acc: Color(0xFFF08A3C), acc2: Color(0xFFE6B84A), bg1: Color(0xFF120A06), bg2: Color(0xFF25140A), bg3: Color(0xFF3A1F0D), on: Color(0xFF10131C), orb: Color(0xFFE6C28F)),
  ),
  AppThemePreset(
    id: 'newyear',
    name: 'Новый год',
    icon: '🎄',
    subtitle: 'ёлка, снег и гирлянды',
    category: 'season',
    light: ThemePalette(page: Color(0xFFF3F7F1), card: Color(0xFFFFFFFF), soft: Color(0xFFE1EBDC), ink: Color(0xFF12281A), mute: Color(0xFF4F6B57), acc: Color(0xFFC0262D), acc2: Color(0xFF1F8A4C), bg1: Color(0xFFE4EEE0), bg2: Color(0xFFF6FAF4), bg3: Color(0xFFF7E3E3), on: Color(0xFFFFFFFF), orb: Color(0xFFFFF0B0)),
    dark: ThemePalette(page: Color(0xFF07140E), card: Color(0xFF0E2118), soft: Color(0xFF163226), ink: Color(0xFFEAF6EC), mute: Color(0xFF94B8A0), acc: Color(0xFFFF5A5F), acc2: Color(0xFFFFCF4A), bg1: Color(0xFF050F0A), bg2: Color(0xFF0A2016), bg3: Color(0xFF16301F), on: Color(0xFF10131C), orb: Color(0xFFFFE9A0)),
  ),
  AppThemePreset(
    id: 'halloween',
    name: 'Хэллоуин',
    icon: '🎃',
    subtitle: 'тыква и тьма',
    category: 'season',
    light: ThemePalette(page: Color(0xFFFBEEDF), card: Color(0xFFFFFAF3), soft: Color(0xFFF4DCC3), ink: Color(0xFF2B1408), mute: Color(0xFF74502D), acc: Color(0xFFB64705), acc2: Color(0xFF7A3FC2), bg1: Color(0xFFF7E0C6), bg2: Color(0xFFFCF1E4), bg3: Color(0xFFF2D7BD), on: Color(0xFFFFFFFF), orb: Color(0xFFECD1A5)),
    dark: ThemePalette(page: Color(0xFF0D0710), card: Color(0xFF170D1C), soft: Color(0xFF231528), ink: Color(0xFFFFE9D0), mute: Color(0xFFC9A585), acc: Color(0xFFFF7A1A), acc2: Color(0xFFA35CFF), bg1: Color(0xFF08040B), bg2: Color(0xFF150A1C), bg3: Color(0xFF241033), on: Color(0xFF10131C), orb: Color(0xFFD4D3FF)),
  ),
  AppThemePreset(
    id: 'ocean',
    name: 'Океан',
    icon: '🌊',
    subtitle: 'бирюза и глубина',
    category: 'nature',
    light: ThemePalette(page: Color(0xFFE6F4F7), card: Color(0xFFFFFFFF), soft: Color(0xFFD3EAEF), ink: Color(0xFF0E2A35), mute: Color(0xFF46697A), acc: Color(0xFF0D758A), acc2: Color(0xFF27B8C9), bg1: Color(0xFFD7EFF5), bg2: Color(0xFFEAF8FA), bg3: Color(0xFFE0F2F1), on: Color(0xFFFFFFFF), orb: Color(0xFFE1E2A6)),
    dark: ThemePalette(page: Color(0xFF06161D), card: Color(0xFF0C242E), soft: Color(0xFF123340), ink: Color(0xFFDEF3F7), mute: Color(0xFF93B8C4), acc: Color(0xFF3CC4DD), acc2: Color(0xFF62E0C9), bg1: Color(0xFF04121A), bg2: Color(0xFF07202B), bg3: Color(0xFF0A2C36), on: Color(0xFF10131C), orb: Color(0xFFCCE3F9)),
  ),
  AppThemePreset(
    id: 'lime',
    name: 'Лайм',
    icon: '🍏',
    subtitle: 'сочный зелёный',
    category: 'nature',
    light: ThemePalette(page: Color(0xFFEAF6DF), card: Color(0xFFFFFFFF), soft: Color(0xFFD5ECC2), ink: Color(0xFF14240F), mute: Color(0xFF506B44), acc: Color(0xFF3E9B1F), acc2: Color(0xFF76D14F), bg1: Color(0xFFD7F0BF), bg2: Color(0xFFF1FAE8), bg3: Color(0xFFE2F4D2)),
    dark: ThemePalette(page: Color(0xFF2B4A28), card: Color(0xFF2E4A24), soft: Color(0xFF3F6330), ink: Color(0xFFF4FBEF), mute: Color(0xFFA6C096), acc: Color(0xFF8CF56A), acc2: Color(0xFF6FE79B), bg1: Color(0xFF4E8F34), bg2: Color(0xFF2C4A29), bg3: Color(0xFF43793A)),
  ),
  AppThemePreset(
    id: 'forest',
    name: 'Лес',
    icon: '🌲',
    subtitle: 'мох и хвоя',
    category: 'nature',
    light: ThemePalette(page: Color(0xFFEEF3E8), card: Color(0xFFFBFDF8), soft: Color(0xFFE0EAD6), ink: Color(0xFF1B2A1A), mute: Color(0xFF52684E), acc: Color(0xFF2F7D32), acc2: Color(0xFF8BC34A), bg1: Color(0xFFE2EFD6), bg2: Color(0xFFF2F7EA), bg3: Color(0xFFE8F2E0), on: Color(0xFFFFFFFF), orb: Color(0xFFEFE494)),
    dark: ThemePalette(page: Color(0xFF0B140D), card: Color(0xFF131F15), soft: Color(0xFF1C2C1F), ink: Color(0xFFE3F0E0), mute: Color(0xFF9FBA9F), acc: Color(0xFF6FCF6F), acc2: Color(0xFFB4E06A), bg1: Color(0xFF08110A), bg2: Color(0xFF0E1C10), bg3: Color(0xFF14281A), on: Color(0xFF10131C), orb: Color(0xFFD6E3ED)),
  ),
  AppThemePreset(
    id: 'sakura',
    name: 'Сакура',
    icon: '🌸',
    subtitle: 'нежно-розовая',
    category: 'nature',
    light: ThemePalette(page: Color(0xFFFCECF1), card: Color(0xFFFFF9FB), soft: Color(0xFFF8DCE6), ink: Color(0xFF3A1F2B), mute: Color(0xFF805667), acc: Color(0xFFC0376D), acc2: Color(0xFFFF8FB8), bg1: Color(0xFFFFE3EC), bg2: Color(0xFFFFF1F5), bg3: Color(0xFFFDE8F0), on: Color(0xFFFFFFFF), orb: Color(0xFFFFDCA3)),
    dark: ThemePalette(page: Color(0xFF1A0E15), card: Color(0xFF261620), soft: Color(0xFF33202C), ink: Color(0xFFFDE7F0), mute: Color(0xFFBF98AB), acc: Color(0xFFFF8FB8), acc2: Color(0xFFFFB3D0), bg1: Color(0xFF150A10), bg2: Color(0xFF22121B), bg3: Color(0xFF2E1826), on: Color(0xFF10131C), orb: Color(0xFFDFDDF9)),
  ),
  AppThemePreset(
    id: 'desert',
    name: 'Пустыня',
    icon: '🏜',
    subtitle: 'песок и закат',
    category: 'nature',
    light: ThemePalette(page: Color(0xFFF6ECDC), card: Color(0xFFFFFAF0), soft: Color(0xFFEDDCC2), ink: Color(0xFF36250F), mute: Color(0xFF72583B), acc: Color(0xFFAD4B15), acc2: Color(0xFFE8A33D), bg1: Color(0xFFF3E2C3), bg2: Color(0xFFF8EFDC), bg3: Color(0xFFF4DCC0), on: Color(0xFFFFFFFF), orb: Color(0xFFFCDF92)),
    dark: ThemePalette(page: Color(0xFF17100A), card: Color(0xFF221811), soft: Color(0xFF2F2218), ink: Color(0xFFF3E6D3), mute: Color(0xFFB9A286), acc: Color(0xFFF08C3A), acc2: Color(0xFFFFC26B), bg1: Color(0xFF120C07), bg2: Color(0xFF1D140C), bg3: Color(0xFF2A1B10), on: Color(0xFF10131C), orb: Color(0xFFDFDFED)),
  ),
  AppThemePreset(
    id: 'aurora',
    name: 'Сияние',
    icon: '🌌',
    subtitle: 'северное небо',
    category: 'nature',
    light: ThemePalette(page: Color(0xFFE8F6F3), card: Color(0xFFFFFFFF), soft: Color(0xFFD6EFE9), ink: Color(0xFF0F2A2E), mute: Color(0xFF446B69), acc: Color(0xFF087868), acc2: Color(0xFF7B6CF6), bg1: Color(0xFFDFF5EF), bg2: Color(0xFFECE9FB), bg3: Color(0xFFE3F4F8), on: Color(0xFFFFFFFF), orb: Color(0xFFEDD8AC)),
    dark: ThemePalette(page: Color(0xFF060D16), card: Color(0xFF0C1624), soft: Color(0xFF14223A), ink: Color(0xFFE3F3F0), mute: Color(0xFF92BAB9), acc: Color(0xFF3DE0B4), acc2: Color(0xFF9A7CFF), bg1: Color(0xFF040A12), bg2: Color(0xFF0A1A2A), bg3: Color(0xFF102A36), on: Color(0xFF10131C), orb: Color(0xFFD3D7FF)),
  ),
  AppThemePreset(
    id: 'volcano',
    name: 'Вулкан',
    icon: '🌋',
    subtitle: 'лава и пепел',
    category: 'nature',
    light: ThemePalette(page: Color(0xFFF8ECE6), card: Color(0xFFFFFAF7), soft: Color(0xFFF0D9CE), ink: Color(0xFF2D120A), mute: Color(0xFF7C4A39), acc: Color(0xFFB82D0C), acc2: Color(0xFFD97A14), bg1: Color(0xFFF6DCCF), bg2: Color(0xFFFBEEE6), bg3: Color(0xFFF5D2C0), on: Color(0xFFFFFFFF), orb: Color(0xFFFAD98C)),
    dark: ThemePalette(page: Color(0xFF120604), card: Color(0xFF1E0C08), soft: Color(0xFF2C140D), ink: Color(0xFFFFE9DE), mute: Color(0xFFCF9D8F), acc: Color(0xFFFF5A2B), acc2: Color(0xFFFFB23D), bg1: Color(0xFF0D0402), bg2: Color(0xFF1F0A05), bg3: Color(0xFF33110A), on: Color(0xFF10131C), orb: Color(0xFFDFDDE8)),
  ),
  AppThemePreset(
    id: 'mint',
    name: 'Мята',
    icon: '🍃',
    subtitle: 'свежая и лёгкая',
    category: 'nature',
    light: ThemePalette(page: Color(0xFFE9F8F2), card: Color(0xFFFFFFFF), soft: Color(0xFFD2F0E5), ink: Color(0xFF0F2D26), mute: Color(0xFF416C66), acc: Color(0xFF0E7F63), acc2: Color(0xFF5AD1B3), bg1: Color(0xFFD4F3E8), bg2: Color(0xFFEEFAF6), bg3: Color(0xFFDCF5EF), on: Color(0xFFFFFFFF), orb: Color(0xFFF1EE9D)),
    dark: ThemePalette(page: Color(0xFF061715), card: Color(0xFF0C2523), soft: Color(0xFF12332F), ink: Color(0xFFDEF7EF), mute: Color(0xFF8FBDB2), acc: Color(0xFF4FE0B8), acc2: Color(0xFF8DF0D8), bg1: Color(0xFF041210), bg2: Color(0xFF082220), bg3: Color(0xFF0D322E), on: Color(0xFF10131C), orb: Color(0xFFBFF0E2)),
  ),
  AppThemePreset(
    id: 'arctic',
    name: 'Арктика',
    icon: '🐧',
    subtitle: 'лёд и тишина',
    category: 'nature',
    light: ThemePalette(page: Color(0xFFE9F7FB), card: Color(0xFFFFFFFF), soft: Color(0xFFD0EEF6), ink: Color(0xFF0B2A35), mute: Color(0xFF426A78), acc: Color(0xFF087692), acc2: Color(0xFF6FE0F0), bg1: Color(0xFFD3F1F8), bg2: Color(0xFFEEFAFD), bg3: Color(0xFFDFF4F6), on: Color(0xFFFFFFFF), orb: Color(0xFFFFFFFF)),
    dark: ThemePalette(page: Color(0xFF04141A), card: Color(0xFF0A222B), soft: Color(0xFF103340), ink: Color(0xFFE0F7FC), mute: Color(0xFF90BFCB), acc: Color(0xFF5FD8F0), acc2: Color(0xFFA8F0FF), bg1: Color(0xFF03101A), bg2: Color(0xFF07202C), bg3: Color(0xFF0D3342), on: Color(0xFF10131C), orb: Color(0xFFBDEFFB)),
  ),
  AppThemePreset(
    id: 'emerald',
    name: 'Изумруд',
    icon: '💚',
    subtitle: 'лесной камень',
    category: 'nature',
    light: ThemePalette(page: Color(0xFFE6F6EE), card: Color(0xFFFFFFFF), soft: Color(0xFFCDEEDD), ink: Color(0xFF072A1A), mute: Color(0xFF3C6C54), acc: Color(0xFF087E4B), acc2: Color(0xFF3FD18C), bg1: Color(0xFFCDF0DE), bg2: Color(0xFFECFAF3), bg3: Color(0xFFD8F3E6), on: Color(0xFFFFFFFF), orb: Color(0xFFF3EFA8)),
    dark: ThemePalette(page: Color(0xFF04140D), card: Color(0xFF0A2218), soft: Color(0xFF103325), ink: Color(0xFFDCF8E8), mute: Color(0xFF86BFA2), acc: Color(0xFF2FE090), acc2: Color(0xFF8AF0BF), bg1: Color(0xFF030F09), bg2: Color(0xFF072016), bg3: Color(0xFF0C3224), on: Color(0xFF10131C), orb: Color(0xFF9BE8C0)),
  ),
  AppThemePreset(
    id: 'rainy',
    name: 'Дождь',
    icon: '🌧',
    subtitle: 'серо-голубой ливень',
    category: 'nature',
    light: ThemePalette(page: Color(0xFFE8EDF2), card: Color(0xFFFFFFFF), soft: Color(0xFFD5DDE6), ink: Color(0xFF1A2430), mute: Color(0xFF516070), acc: Color(0xFF3F6A8F), acc2: Color(0xFF7AA6C8), bg1: Color(0xFFD6DEE8), bg2: Color(0xFFEBF0F5), bg3: Color(0xFFDDE6EE), on: Color(0xFFFFFFFF), orb: Color(0xFFE8ECF2)),
    dark: ThemePalette(page: Color(0xFF0C1117), card: Color(0xFF141B23), soft: Color(0xFF1D2630), ink: Color(0xFFE4EBF2), mute: Color(0xFF92A1B2), acc: Color(0xFF7FB0D6), acc2: Color(0xFFA9CBE6), bg1: Color(0xFF090D12), bg2: Color(0xFF10171E), bg3: Color(0xFF17212B), on: Color(0xFF10131C), orb: Color(0xFF8C9AAB)),
  ),
  AppThemePreset(
    id: 'gta6',
    name: 'GTA VI',
    icon: '🌴',
    subtitle: 'закат Вайс-Сити',
    category: 'neon',
    light: ThemePalette(page: Color(0xFFFFEEDE), card: Color(0xFFFFFAF5), soft: Color(0xFFFFDCC9), ink: Color(0xFF3A1233), mute: Color(0xFF7D4A66), acc: Color(0xFFC92068), acc2: Color(0xFF0097A8), bg1: Color(0xFFFFD9A8), bg2: Color(0xFFFFCAB8), bg3: Color(0xFFFFC9D2), on: Color(0xFFFFFFFF), orb: Color(0xFFDBDEA1)),
    dark: ThemePalette(page: Color(0xFF14072A), card: Color(0xFF20103D), soft: Color(0xFF2D1851), ink: Color(0xFFFFF0F8), mute: Color(0xFFCFB0DE), acc: Color(0xFFFF4F9A), acc2: Color(0xFFFFB347), bg1: Color(0xFF1A0B3B), bg2: Color(0xFF4A1A78), bg3: Color(0xFF761E64), on: Color(0xFF10131C), orb: Color(0xFFDFDDE9)),
  ),
  AppThemePreset(
    id: 'cosmos',
    name: 'Космос',
    icon: '🪐',
    subtitle: 'туманность',
    category: 'neon',
    light: ThemePalette(page: Color(0xFFECEAF8), card: Color(0xFFFFFFFF), soft: Color(0xFFDEDCF0), ink: Color(0xFF1C1840), mute: Color(0xFF5B5788), acc: Color(0xFF5B3FD1), acc2: Color(0xFFE0409A), bg1: Color(0xFFE4E0FA), bg2: Color(0xFFF2E8FA), bg3: Color(0xFFE8ECFB), on: Color(0xFFFFFFFF), orb: Color(0xFFFBD19F)),
    dark: ThemePalette(page: Color(0xFF05030F), card: Color(0xFF0D0A22), soft: Color(0xFF171238), ink: Color(0xFFECE9FF), mute: Color(0xFFA29CD5), acc: Color(0xFF8F7BFF), acc2: Color(0xFFFF5FB8), bg1: Color(0xFF03020A), bg2: Color(0xFF0B0620), bg3: Color(0xFF1A0B3A), on: Color(0xFF10131C), orb: Color(0xFFDFD3F6)),
  ),
  AppThemePreset(
    id: 'neon',
    name: 'Неон',
    icon: '⚡',
    subtitle: 'киберпанк',
    category: 'neon',
    light: ThemePalette(page: Color(0xFFF3F4F8), card: Color(0xFFFFFFFF), soft: Color(0xFFE6E8F0), ink: Color(0xFF14161F), mute: Color(0xFF555A6D), acc: Color(0xFFC4128F), acc2: Color(0xFF00A8C6), bg1: Color(0xFFF0F1F7), bg2: Color(0xFFFBF3FA), bg3: Color(0xFFEEF7FB), on: Color(0xFFFFFFFF), orb: Color(0xFFDBE0A5)),
    dark: ThemePalette(page: Color(0xFF07070D), card: Color(0xFF0F0F1A), soft: Color(0xFF181828), ink: Color(0xFFF2F3FF), mute: Color(0xFFA0A2C6), acc: Color(0xFFFF3DF0), acc2: Color(0xFF00E5FF), bg1: Color(0xFF05050A), bg2: Color(0xFF0B0716), bg3: Color(0xFF07141C), on: Color(0xFF10131C), orb: Color(0xFFC1E3FF)),
  ),
  AppThemePreset(
    id: 'synthwave',
    name: 'Синтвейв',
    icon: '🕹',
    subtitle: 'ретро-неон 80-х',
    category: 'neon',
    light: ThemePalette(page: Color(0xFFF5EAFC), card: Color(0xFFFFFFFF), soft: Color(0xFFE8D6F6), ink: Color(0xFF2A1245), mute: Color(0xFF68478C), acc: Color(0xFFB114C9), acc2: Color(0xFF0A8FB3), bg1: Color(0xFFF1DDFF), bg2: Color(0xFFFBE3F5), bg3: Color(0xFFDCECFF), on: Color(0xFFFFFFFF), orb: Color(0xFFDDDCA3)),
    dark: ThemePalette(page: Color(0xFF0D0221), card: Color(0xFF170A35), soft: Color(0xFF231049), ink: Color(0xFFF4E8FF), mute: Color(0xFFBBA3E2), acc: Color(0xFFFF2BD6), acc2: Color(0xFF29D9FF), bg1: Color(0xFF0A0118), bg2: Color(0xFF1C0A3D), bg3: Color(0xFF2D0F55), on: Color(0xFF10131C), orb: Color(0xFFC6E2FF)),
  ),
  AppThemePreset(
    id: 'matrix',
    name: 'Матрица',
    icon: '💻',
    subtitle: 'зелёный терминал',
    category: 'neon',
    light: ThemePalette(page: Color(0xFFEAF5EA), card: Color(0xFFFFFFFF), soft: Color(0xFFD5EAD5), ink: Color(0xFF0D2410), mute: Color(0xFF3F6A46), acc: Color(0xFF11772A), acc2: Color(0xFF4FA631), bg1: Color(0xFFDCEFDC), bg2: Color(0xFFF1F8F1), bg3: Color(0xFFE2F1E0), on: Color(0xFFFFFFFF), orb: Color(0xFFE6E090)),
    dark: ThemePalette(page: Color(0xFF020A04), card: Color(0xFF07140A), soft: Color(0xFF0D2212), ink: Color(0xFFC9FFD5), mute: Color(0xFF80C790), acc: Color(0xFF2BFF6A), acc2: Color(0xFF9DFF7A), bg1: Color(0xFF010603), bg2: Color(0xFF04120A), bg3: Color(0xFF071D0F), on: Color(0xFF10131C), orb: Color(0xFFD4E6EF)),
  ),
  AppThemePreset(
    id: 'tokyo',
    name: 'Токио',
    icon: '🏯',
    subtitle: 'неоновые улицы',
    category: 'neon',
    light: ThemePalette(page: Color(0xFFEEF0FB), card: Color(0xFFFFFFFF), soft: Color(0xFFDDE1F5), ink: Color(0xFF181A3A), mute: Color(0xFF565B8E), acc: Color(0xFFD4145A), acc2: Color(0xFF3F5BD9), bg1: Color(0xFFE2E6FB), bg2: Color(0xFFF3E6F5), bg3: Color(0xFFE0EAFC), on: Color(0xFFFFFFFF), orb: Color(0xFFE4D5A8)),
    dark: ThemePalette(page: Color(0xFF090A1C), card: Color(0xFF12142D), soft: Color(0xFF1B1E40), ink: Color(0xFFEEF0FF), mute: Color(0xFFA7ACDB), acc: Color(0xFFFF3D81), acc2: Color(0xFF5B8CFF), bg1: Color(0xFF060713), bg2: Color(0xFF0F1030), bg3: Color(0xFF1A1448), on: Color(0xFF10131C), orb: Color(0xFFCCD9FF)),
  ),
  AppThemePreset(
    id: 'candy',
    name: 'Леденец',
    icon: '🍭',
    subtitle: 'сладкая вата',
    category: 'neon',
    light: ThemePalette(page: Color(0xFFFFF0F7), card: Color(0xFFFFFFFF), soft: Color(0xFFFFDCEC), ink: Color(0xFF4A1B3A), mute: Color(0xFF8B4D74), acc: Color(0xFFCC227D), acc2: Color(0xFF2FA89B), bg1: Color(0xFFFFE0F0), bg2: Color(0xFFFFF3D9), bg3: Color(0xFFDDF7F3), on: Color(0xFFFFFFFF), orb: Color(0xFFE2E09F)),
    dark: ThemePalette(page: Color(0xFF1D0D1C), card: Color(0xFF2A1429), soft: Color(0xFF3A1D38), ink: Color(0xFFFFE9F6), mute: Color(0xFFD6A6C8), acc: Color(0xFFFF6FB5), acc2: Color(0xFF6FE3D6), bg1: Color(0xFF170A16), bg2: Color(0xFF2A1228), bg3: Color(0xFF341A3A), on: Color(0xFF10131C), orb: Color(0xFFCEE3FA)),
  ),
  AppThemePreset(
    id: 'lavender',
    name: 'Лаванда',
    icon: '💜',
    subtitle: 'сиреневый покой',
    category: 'calm',
    light: ThemePalette(page: Color(0xFFF1EDFB), card: Color(0xFFFFFFFF), soft: Color(0xFFE5DEF6), ink: Color(0xFF271D42), mute: Color(0xFF625888), acc: Color(0xFF6646F0), acc2: Color(0xFFB388FF), bg1: Color(0xFFE9E1FF), bg2: Color(0xFFF5F1FF), bg3: Color(0xFFEFE6FB), on: Color(0xFFFFFFFF), orb: Color(0xFFF4DBAD)),
    dark: ThemePalette(page: Color(0xFF110C1F), card: Color(0xFF1A1330), soft: Color(0xFF261C44), ink: Color(0xFFECE6FF), mute: Color(0xFFAEA3D6), acc: Color(0xFFA98BFF), acc2: Color(0xFFD4A5FF), bg1: Color(0xFF0D0919), bg2: Color(0xFF171030), bg3: Color(0xFF20153F), on: Color(0xFF10131C), orb: Color(0xFFDADCFF)),
  ),
  AppThemePreset(
    id: 'gold',
    name: 'Золото',
    icon: '👑',
    subtitle: 'чёрный и золотой',
    category: 'calm',
    light: ThemePalette(page: Color(0xFFF6F0E0), card: Color(0xFFFFFDF6), soft: Color(0xFFECE1C3), ink: Color(0xFF2A210B), mute: Color(0xFF6E5F2D), acc: Color(0xFF866106), acc2: Color(0xFFC29A2E), bg1: Color(0xFFEFE5C8), bg2: Color(0xFFF8F3E2), bg3: Color(0xFFEFE1B8), on: Color(0xFFFFFFFF), orb: Color(0xFFF6DE90)),
    dark: ThemePalette(page: Color(0xFF0B0905), card: Color(0xFF15110A), soft: Color(0xFF201A0E), ink: Color(0xFFF6ECD2), mute: Color(0xFFBDAD80), acc: Color(0xFFE6B422), acc2: Color(0xFFFFD978), bg1: Color(0xFF070502), bg2: Color(0xFF14100A), bg3: Color(0xFF211A0D), on: Color(0xFF10131C), orb: Color(0xFFDFE2EF)),
  ),
  AppThemePreset(
    id: 'sunset',
    name: 'Закат',
    icon: '🌇',
    subtitle: 'от розового к оранжевому',
    category: 'calm',
    light: ThemePalette(page: Color(0xFFFFF0E8), card: Color(0xFFFFFAF6), soft: Color(0xFFFFD9CC), ink: Color(0xFF3B1830), mute: Color(0xFF7F4F63), acc: Color(0xFFC63851), acc2: Color(0xFFFF9A4A), bg1: Color(0xFFFFD5B8), bg2: Color(0xFFFFEEE4), bg3: Color(0xFFFBD3DA), on: Color(0xFFFFFFFF), orb: Color(0xFFFFB26B)),
    dark: ThemePalette(page: Color(0xFF1B0F1F), card: Color(0xFF281529), soft: Color(0xFF38203A), ink: Color(0xFFFFF0EA), mute: Color(0xFFCFA9BB), acc: Color(0xFFFF7A6B), acc2: Color(0xFFFFB25C), bg1: Color(0xFF150A1A), bg2: Color(0xFF32142E), bg3: Color(0xFF5A2237), on: Color(0xFF10131C), orb: Color(0xFFFF8A5C)),
  ),
  AppThemePreset(
    id: 'midnight',
    name: 'Полночь',
    icon: '🌙',
    subtitle: 'глубокий синий',
    category: 'calm',
    light: ThemePalette(page: Color(0xFFEEF1FA), card: Color(0xFFFFFFFF), soft: Color(0xFFDDE3F3), ink: Color(0xFF141B36), mute: Color(0xFF54608A), acc: Color(0xFF3A4FD6), acc2: Color(0xFF8A7BFF), bg1: Color(0xFFDFE5F8), bg2: Color(0xFFF1F4FC), bg3: Color(0xFFE6E3FA), on: Color(0xFFFFFFFF), orb: Color(0xFFFBE7A1)),
    dark: ThemePalette(page: Color(0xFF060814), card: Color(0xFF0D1124), soft: Color(0xFF151A35), ink: Color(0xFFE6E9FB), mute: Color(0xFF8E98C4), acc: Color(0xFF7B8CFF), acc2: Color(0xFFB497FF), bg1: Color(0xFF04050E), bg2: Color(0xFF090C20), bg3: Color(0xFF0F1535), on: Color(0xFF10131C), orb: Color(0xFFAAB6FF)),
  ),
  AppThemePreset(
    id: 'coffee',
    name: 'Кофе',
    icon: '☕',
    subtitle: 'латте и эспрессо',
    category: 'calm',
    light: ThemePalette(page: Color(0xFFF3EADF), card: Color(0xFFFFFAF3), soft: Color(0xFFE6D6C3), ink: Color(0xFF33241A), mute: Color(0xFF6A5746), acc: Color(0xFF8B5A3C), acc2: Color(0xFFC49A6C), bg1: Color(0xFFEADBC7), bg2: Color(0xFFF6EEE3), bg3: Color(0xFFE7D5BF), on: Color(0xFFFFFFFF), orb: Color(0xFFF1D3A7)),
    dark: ThemePalette(page: Color(0xFF14100D), card: Color(0xFF201915), soft: Color(0xFF2E251F), ink: Color(0xFFF2E6D8), mute: Color(0xFFB8A28C), acc: Color(0xFFC8956B), acc2: Color(0xFFE8C39A), bg1: Color(0xFF100C09), bg2: Color(0xFF1C1510), bg3: Color(0xFF2A1F17), on: Color(0xFF10131C), orb: Color(0xFFC9A47C)),
  ),
  AppThemePreset(
    id: 'rose',
    name: 'Роза',
    icon: '🌹',
    subtitle: 'бордо и пудра',
    category: 'calm',
    light: ThemePalette(page: Color(0xFFFDEEF0), card: Color(0xFFFFFAFA), soft: Color(0xFFF8D9DE), ink: Color(0xFF3A1119), mute: Color(0xFF85505A), acc: Color(0xFFB5173B), acc2: Color(0xFFE8738C), bg1: Color(0xFFF9D6DC), bg2: Color(0xFFFEF3F4), bg3: Color(0xFFF9D7DE), on: Color(0xFFFFFFFF), orb: Color(0xFFFFD9C2)),
    dark: ThemePalette(page: Color(0xFF170709), card: Color(0xFF240D11), soft: Color(0xFF341519), ink: Color(0xFFFDE8EC), mute: Color(0xFFCBA0AA), acc: Color(0xFFFF5D7E), acc2: Color(0xFFFFA3B6), bg1: Color(0xFF12050A), bg2: Color(0xFF27090F), bg3: Color(0xFF3D1019), on: Color(0xFF10131C), orb: Color(0xFFE8909F)),
  ),
  AppThemePreset(
    id: 'graphite',
    name: 'Графит',
    icon: '⚫',
    subtitle: 'строгий монохром',
    category: 'calm',
    light: ThemePalette(page: Color(0xFFF1F1F2), card: Color(0xFFFFFFFF), soft: Color(0xFFE2E2E5), ink: Color(0xFF1B1B1F), mute: Color(0xFF5E5E65), acc: Color(0xFF2F3036), acc2: Color(0xFF8D8F99), bg1: Color(0xFFE6E6E9), bg2: Color(0xFFF4F4F5), bg3: Color(0xFFEBEBEE), on: Color(0xFFFFFFFF), orb: Color(0xFFECECF1)),
    dark: ThemePalette(page: Color(0xFF0E0E10), card: Color(0xFF17171A), soft: Color(0xFF232327), ink: Color(0xFFECECEF), mute: Color(0xFF9A9AA3), acc: Color(0xFFD8D8DE), acc2: Color(0xFF8D8F99), bg1: Color(0xFF0A0A0C), bg2: Color(0xFF131316), bg3: Color(0xFF1B1B20), on: Color(0xFF10131C), orb: Color(0xFF5A5A66)),
  ),
  AppThemePreset(
    id: 'amber',
    name: 'Янтарь',
    icon: '🟠',
    subtitle: 'мёд и смола',
    category: 'calm',
    light: ThemePalette(page: Color(0xFFFDF3DC), card: Color(0xFFFFFBEE), soft: Color(0xFFF7E4B4), ink: Color(0xFF3A2800), mute: Color(0xFF795E23), acc: Color(0xFFA35E00), acc2: Color(0xFFF2B32A), bg1: Color(0xFFFBE8B8), bg2: Color(0xFFFFF6E2), bg3: Color(0xFFF8E1A7), on: Color(0xFFFFFFFF), orb: Color(0xFFFFD45C)),
    dark: ThemePalette(page: Color(0xFF130D02), card: Color(0xFF201602), soft: Color(0xFF2F2204), ink: Color(0xFFFDEEC8), mute: Color(0xFFCDB072), acc: Color(0xFFFFB81F), acc2: Color(0xFFFFD978), bg1: Color(0xFF0F0A01), bg2: Color(0xFF1F1503), bg3: Color(0xFF332305), on: Color(0xFF10131C), orb: Color(0xFFE6C06A)),
  ),
  AppThemePreset(
    id: 'paper',
    name: 'Бумага',
    icon: '📜',
    subtitle: 'сепия, как в книге',
    category: 'calm',
    light: ThemePalette(page: Color(0xFFF5ECD9), card: Color(0xFFFBF5E6), soft: Color(0xFFEADFC4), ink: Color(0xFF2E2618), mute: Color(0xFF695D43), acc: Color(0xFF8C4A2F), acc2: Color(0xFFB08A4F), bg1: Color(0xFFEEE2C6), bg2: Color(0xFFF7EFDC), bg3: Color(0xFFEBDFC1), on: Color(0xFFFFFFFF), orb: Color(0xFFF5E3B5)),
    dark: ThemePalette(page: Color(0xFF1A160F), card: Color(0xFF251F15), soft: Color(0xFF322A1D), ink: Color(0xFFE8DCC2), mute: Color(0xFFAB9D7C), acc: Color(0xFFD0905A), acc2: Color(0xFFC9B068), bg1: Color(0xFF15110B), bg2: Color(0xFF201A11), bg3: Color(0xFF2B2317), on: Color(0xFF10131C), orb: Color(0xFF8F7A52)),
  ),
  AppThemePreset(
    id: 'claude',
    name: 'Claude',
    icon: '✴️',
    subtitle: 'тёплая бумага и терракота',
    category: 'brand',
    light: ThemePalette(page: Color(0xFFF4F3EE), card: Color(0xFFFBFAF7), soft: Color(0xFFE9E6DC), ink: Color(0xFF28261F), mute: Color(0xFF676356), acc: Color(0xFFAA5435), acc2: Color(0xFFD4A27F), bg1: Color(0xFFEFECE3), bg2: Color(0xFFF6F4EE), bg3: Color(0xFFF1E6DC), on: Color(0xFFFFFFFF), orb: Color(0xFFF0CFB4)),
    dark: ThemePalette(page: Color(0xFF1F1E1D), card: Color(0xFF2A2927), soft: Color(0xFF353330), ink: Color(0xFFEDE9E0), mute: Color(0xFFA8A396), acc: Color(0xFFD97757), acc2: Color(0xFFD4A27F), bg1: Color(0xFF1A1918), bg2: Color(0xFF232220), bg3: Color(0xFF2C2825), on: Color(0xFF10131C), orb: Color(0xFF8A5A44)),
  ),
  AppThemePreset(
    id: 'nord',
    name: 'Нордик',
    icon: '🏔',
    subtitle: 'холодная палитра севера',
    category: 'brand',
    light: ThemePalette(page: Color(0xFFECEFF4), card: Color(0xFFFFFFFF), soft: Color(0xFFDDE3EC), ink: Color(0xFF2E3440), mute: Color(0xFF586275), acc: Color(0xFF4E6B8F), acc2: Color(0xFF88C0D0), bg1: Color(0xFFE5E9F0), bg2: Color(0xFFEEF1F6), bg3: Color(0xFFE1E8F0), on: Color(0xFFFFFFFF), orb: Color(0xFFEBCB8B)),
    dark: ThemePalette(page: Color(0xFF2E3440), card: Color(0xFF3B4252), soft: Color(0xFF434C5E), ink: Color(0xFFECEFF4), mute: Color(0xFFB8C1D1), acc: Color(0xFF88C0D0), acc2: Color(0xFF81A1C1), bg1: Color(0xFF2A303B), bg2: Color(0xFF323A48), bg3: Color(0xFF3B4456), on: Color(0xFF10131C), orb: Color(0xFFB5C4DD)),
  ),
  AppThemePreset(
    id: 'dracula',
    name: 'Дракула',
    icon: '🧛',
    subtitle: 'тёмная классика редакторов',
    category: 'brand',
    light: ThemePalette(page: Color(0xFFF6F4FB), card: Color(0xFFFFFFFF), soft: Color(0xFFE8E3F5), ink: Color(0xFF282A36), mute: Color(0xFF5C6280), acc: Color(0xFF7C4DCC), acc2: Color(0xFFD6469A), bg1: Color(0xFFECE7F8), bg2: Color(0xFFF8F6FC), bg3: Color(0xFFF6E6F0), on: Color(0xFFFFFFFF), orb: Color(0xFFF6DBA5)),
    dark: ThemePalette(page: Color(0xFF21222C), card: Color(0xFF282A36), soft: Color(0xFF343746), ink: Color(0xFFF8F8F2), mute: Color(0xFFA3A8C3), acc: Color(0xFFBD93F9), acc2: Color(0xFFFF79C6), bg1: Color(0xFF1C1D26), bg2: Color(0xFF262836), bg3: Color(0xFF322F48), on: Color(0xFF10131C), orb: Color(0xFFCDB8F7)),
  ),
  AppThemePreset(
    id: 'gruvbox',
    name: 'Груввокс',
    icon: '🪵',
    subtitle: 'тёплый ретро-терминал',
    category: 'brand',
    light: ThemePalette(page: Color(0xFFFBF1C7), card: Color(0xFFFDF6D8), soft: Color(0xFFEBDBB2), ink: Color(0xFF3C3836), mute: Color(0xFF655C54), acc: Color(0xFFAF3A03), acc2: Color(0xFF79740E), bg1: Color(0xFFF2E5B5), bg2: Color(0xFFFBF1C7), bg3: Color(0xFFEBDBB2), on: Color(0xFFFFFFFF), orb: Color(0xFFFABD2F)),
    dark: ThemePalette(page: Color(0xFF282828), card: Color(0xFF32302F), soft: Color(0xFF3C3836), ink: Color(0xFFEBDBB2), mute: Color(0xFFB4A48C), acc: Color(0xFFFE8019), acc2: Color(0xFFB8BB26), bg1: Color(0xFF1D2021), bg2: Color(0xFF282828), bg3: Color(0xFF32302F), on: Color(0xFF10131C), orb: Color(0xFFD79921)),
  ),
  AppThemePreset(
    id: 'solarized',
    name: 'Соларизед',
    icon: '🌗',
    subtitle: 'мягкий контраст',
    category: 'brand',
    light: ThemePalette(page: Color(0xFFFDF6E3), card: Color(0xFFFFFBEE), soft: Color(0xFFEEE8D5), ink: Color(0xFF073642), mute: Color(0xFF4E686F), acc: Color(0xFF2074AE), acc2: Color(0xFF2AA198), bg1: Color(0xFFF5EED8), bg2: Color(0xFFFDF6E3), bg3: Color(0xFFEEE8D5), on: Color(0xFFFFFFFF), orb: Color(0xFFF0D98A)),
    dark: ThemePalette(page: Color(0xFF002B36), card: Color(0xFF073642), soft: Color(0xFF0D4553), ink: Color(0xFFEEE8D5), mute: Color(0xFFA7B1AD), acc: Color(0xFF43ACA4), acc2: Color(0xFFB58900), bg1: Color(0xFF00252F), bg2: Color(0xFF002B36), bg3: Color(0xFF073642), on: Color(0xFF10131C), orb: Color(0xFF6D8C93)),
  ),
  AppThemePreset(
    id: 'ruby',
    name: 'Рубин',
    icon: '♦️',
    subtitle: 'глубокий красный',
    category: 'gem',
    light: ThemePalette(page: Color(0xFFF8E7EA), card: Color(0xFFFDF9FA), soft: Color(0xFFEED3D7), ink: Color(0xFF310C12), mute: Color(0xFF77464E), acc: Color(0xFFA3142C), acc2: Color(0xFFD95C26), bg1: Color(0xFFF4D2D8), bg2: Color(0xFFFBEFF1), bg3: Color(0xFFF5DDDB), on: Color(0xFFFFFFFF), orb: Color(0xFFB8EAD1)),
    dark: ThemePalette(page: Color(0xFF16090B), card: Color(0xFF241114), soft: Color(0xFF331C20), ink: Color(0xFFF9E2E5), mute: Color(0xFFBF9299), acc: Color(0xFFF55C75), acc2: Color(0xFFF49F7B), bg1: Color(0xFF0F0507), bg2: Color(0xFF1F0C0F), bg3: Color(0xFF2E1414), on: Color(0xFF10131C), orb: Color(0xFFF0D1D6)),
  ),
  AppThemePreset(
    id: 'matcha',
    name: 'Матча',
    icon: '🍵',
    subtitle: 'японский чай',
    category: 'food',
    light: ThemePalette(page: Color(0xFFEFF6EA), card: Color(0xFFFBFDFA), soft: Color(0xFFE0EAD7), ink: Color(0xFF1E2C11), mute: Color(0xFF556945), acc: Color(0xFF357F10), acc2: Color(0xFF26D962), bg1: Color(0xFFE2EFD7), bg2: Color(0xFFF5F9F1), bg3: Color(0xFFE3F1DF), on: Color(0xFFFFFFFF), orb: Color(0xFFC2B8EA)),
    dark: ThemePalette(page: Color(0xFF0F140B), card: Color(0xFF1A2214), soft: Color(0xFF27301F), ink: Color(0xFFEDF6E4), mute: Color(0xFFA7BA97), acc: Color(0xFF8FF55C), acc2: Color(0xFF7BF4A3), bg1: Color(0xFF0A0E07), bg2: Color(0xFF151D0F), bg3: Color(0xFF1D2A18), on: Color(0xFF10131C), orb: Color(0xFFDFF0D1)),
  ),
  AppThemePreset(
    id: 'kyoto',
    name: 'Киото',
    icon: '⛩',
    subtitle: 'красные ворота',
    category: 'place',
    light: ThemePalette(page: Color(0xFFF3ECED), card: Color(0xFFFCFAFA), soft: Color(0xFFE6DBDC), ink: Color(0xFF281517), mute: Color(0xFF6C5153), acc: Color(0xFFA3141E), acc2: Color(0xFF26D956), bg1: Color(0xFFEADCDD), bg2: Color(0xFFF7F2F3), bg3: Color(0xFFEDE5E3), on: Color(0xFFFFFFFF), orb: Color(0xFFB8EAD5)),
    dark: ThemePalette(page: Color(0xFF120D0D), card: Color(0xFF1F1718), soft: Color(0xFF2C2324), ink: Color(0xFFF3E7E8), mute: Color(0xFFB49C9E), acc: Color(0xFFF55C66), acc2: Color(0xFF7BF49B), bg1: Color(0xFF0C0808), bg2: Color(0xFF1A1212), bg3: Color(0xFF261D1C), on: Color(0xFF10131C), orb: Color(0xFFF0D1D4)),
  ),
  AppThemePreset(
    id: 'newyork',
    name: 'Нью-Йорк',
    icon: '🗽',
    subtitle: 'жёлтое такси',
    category: 'place',
    light: ThemePalette(page: Color(0xFFEEEFF1), card: Color(0xFFFBFBFC), soft: Color(0xFFDEDFE3), ink: Color(0xFF181C25), mute: Color(0xFF555A68), acc: Color(0xFF735926), acc2: Color(0xFF2671D9), bg1: Color(0xFFE0E1E6), bg2: Color(0xFFF4F4F6), bg3: Color(0xFFE6E6EB), on: Color(0xFFFFFFFF), orb: Color(0xFFEACDB8)),
    dark: ThemePalette(page: Color(0xFF0E0F11), card: Color(0xFF191A1D), soft: Color(0xFF25262A), ink: Color(0xFFE9EBF1), mute: Color(0xFFA0A4B1), acc: Color(0xFFF5C25C), acc2: Color(0xFF7BADF4), bg1: Color(0xFF090A0B), bg2: Color(0xFF141518), bg3: Color(0xFF1E1F24), on: Color(0xFF10131C), orb: Color(0xFFD1D9F0)),
  ),
  AppThemePreset(
    id: 'cozy',
    name: 'Уют',
    icon: '🕯',
    subtitle: 'плед и свечи',
    category: 'mood',
    light: ThemePalette(page: Color(0xFFF5F0EB), card: Color(0xFFFDFBFA), soft: Color(0xFFE9E0D8), ink: Color(0xFF2B1F12), mute: Color(0xFF6F5E4D), acc: Color(0xFFA34D14), acc2: Color(0xFFD9A926), bg1: Color(0xFFEDE3D9), bg2: Color(0xFFF8F5F1), bg3: Color(0xFFF0ECE0), on: Color(0xFFFFFFFF), orb: Color(0xFFB8E2EA)),
    dark: ThemePalette(page: Color(0xFF130F0B), card: Color(0xFF211B15), soft: Color(0xFF2F2820), ink: Color(0xFFF5EDE5), mute: Color(0xFFB8A899), acc: Color(0xFFF5995C), acc2: Color(0xFFF4D47B), bg1: Color(0xFF0D0A07), bg2: Color(0xFF1C1610), bg3: Color(0xFF292419), on: Color(0xFF10131C), orb: Color(0xFFF0E0D1)),
  ),
  AppThemePreset(
    id: 'sage',
    name: 'Шалфей',
    icon: '🌿',
    subtitle: 'спокойная зелень',
    category: 'mood',
    light: ThemePalette(page: Color(0xFFEDF2ED), card: Color(0xFFFBFCFB), soft: Color(0xFFDDE4DD), ink: Color(0xFF172617), mute: Color(0xFF4F654F), acc: Color(0xFF287A3D), acc2: Color(0xFF80D926), bg1: Color(0xFFDEE8DE), bg2: Color(0xFFF3F7F3), bg3: Color(0xFFE5ECE6), on: Color(0xFFFFFFFF), orb: Color(0xFFDAB8EA)),
    dark: ThemePalette(page: Color(0xFF0E110E), card: Color(0xFF181D18), soft: Color(0xFF242B24), ink: Color(0xFFE9F2E9), mute: Color(0xFF9EB29E), acc: Color(0xFF5CF582), acc2: Color(0xFFB8F47B), bg1: Color(0xFF090C09), bg2: Color(0xFF131813), bg3: Color(0xFF1D251F), on: Color(0xFF10131C), orb: Color(0xFFD1F0D1)),
  ),
  AppThemePreset(
    id: 'sunrise',
    name: 'Рассвет',
    icon: '🌅',
    subtitle: 'персик и золото',
    category: 'mood',
    light: ThemePalette(page: Color(0xFFF7ECE8), card: Color(0xFFFDFAF9), soft: Color(0xFFEDDAD4), ink: Color(0xFF2F160E), mute: Color(0xFF755348), acc: Color(0xFFA32C14), acc2: Color(0xFFD99D26), bg1: Color(0xFFF2DBD4), bg2: Color(0xFFFAF2EF), bg3: Color(0xFFF3E8DD), on: Color(0xFFFFFFFF), orb: Color(0xFFB8EAE6)),
    dark: ThemePalette(page: Color(0xFF150C0A), card: Color(0xFF231612), soft: Color(0xFF32221D), ink: Color(0xFFF8E8E3), mute: Color(0xFFBD9E93), acc: Color(0xFFF5755C), acc2: Color(0xFFF4CC7B), bg1: Color(0xFF0F0806), bg2: Color(0xFF1E110D), bg3: Color(0xFF2D1F15), on: Color(0xFF10131C), orb: Color(0xFFF0D9D1)),
  ),
  AppThemePreset(
    id: 'twilight',
    name: 'Сумерки',
    icon: '🌆',
    subtitle: 'сиреневый вечер',
    category: 'mood',
    light: ThemePalette(page: Color(0xFFEEE9F6), card: Color(0xFFFBF9FD), soft: Color(0xFFDDD5EB), ink: Color(0xFF1B0F2E), mute: Color(0xFF594A73), acc: Color(0xFF4D14A3), acc2: Color(0xFFD92680), bg1: Color(0xFFDFD5F0), bg2: Color(0xFFF3F0FA), bg3: Color(0xFFEADEF2), on: Color(0xFFFFFFFF), orb: Color(0xFFE9EAB8)),
    dark: ThemePalette(page: Color(0xFF0E0A14), card: Color(0xFF191322), soft: Color(0xFF251E31), ink: Color(0xFFEBE4F7), mute: Color(0xFFA395BB), acc: Color(0xFF9F66F6), acc2: Color(0xFFF47BB8), bg1: Color(0xFF09060E), bg2: Color(0xFF140E1D), bg3: Color(0xFF22172C), on: Color(0xFF10131C), orb: Color(0xFFDCD1F0)),
  ),
  AppThemePreset(
    id: 'fog',
    name: 'Туман',
    icon: '🌫',
    subtitle: 'мягкий и тихий',
    category: 'mood',
    light: ThemePalette(page: Color(0xFFEFF0F1), card: Color(0xFFFBFBFB), soft: Color(0xFFDFE1E2), ink: Color(0xFF1A2023), mute: Color(0xFF566166), acc: Color(0xFF2E6B8A), acc2: Color(0xFF263ED9), bg1: Color(0xFFE1E4E5), bg2: Color(0xFFF4F5F6), bg3: Color(0xFFE7E8EA), on: Color(0xFFFFFFFF), orb: Color(0xFFEAB8B8)),
    dark: ThemePalette(page: Color(0xFF0F1010), card: Color(0xFF1A1B1C), soft: Color(0xFF262829), ink: Color(0xFFEAEEF0), mute: Color(0xFFA1ABB0), acc: Color(0xFF5CC2F5), acc2: Color(0xFF7B8BF4), bg1: Color(0xFF0A0A0B), bg2: Color(0xFF151617), bg3: Color(0xFF202123), on: Color(0xFF10131C), orb: Color(0xFFD1E5F0)),
  ),
  AppThemePreset(
    id: 'oled',
    name: 'Чистый чёрный',
    icon: '🕳',
    subtitle: 'OLED без бликов',
    category: 'calm',
    light: ThemePalette(page: Color(0xFFF4F4F6), card: Color(0xFFFFFFFF), soft: Color(0xFFE6E6EA), ink: Color(0xFF111114), mute: Color(0xFF606067), acc: Color(0xFF2C66E2), acc2: Color(0xFF7AA2FF), bg1: Color(0xFFEEEEF2), bg2: Color(0xFFF7F7F9), bg3: Color(0xFFF0F0F4), on: Color(0xFFFFFFFF), orb: Color(0xFFF3E6B8)),
    dark: ThemePalette(page: Color(0xFF000000), card: Color(0xFF0B0B0D), soft: Color(0xFF151518), ink: Color(0xFFF2F2F5), mute: Color(0xFF8E8E98), acc: Color(0xFF6EA0FF), acc2: Color(0xFFA9C3FF), bg1: Color(0xFF000000), bg2: Color(0xFF000000), bg3: Color(0xFF050507), on: Color(0xFF10131C), orb: Color(0xFFD8DCEE)),
  ),
];

/// Включается в «Настройках», как «OLED-чёрный» на сайте.
bool kOledBlack = false;

/// Режим темы: «auto» следует за системой, «light» и «dark» заданы вручную.
bool themeModeIsDark(String pref) {
  if (pref == 'light') return false;
  if (pref == 'dark') return true;
  return WidgetsBinding.instance.platformDispatcher.platformBrightness ==
      Brightness.dark;
}

ThemePalette resolveActivePalette(String themeId, String themeModePref) {
  final base = _resolveBasePalette(themeId, themeModePref);
  final tinted = base.tinted();
  return (kOledBlack && base.isDark) ? tinted.oled() : tinted;
}

ThemePalette _resolveBasePalette(String themeId, String themeModePref) {
  if (themeId == 'sky') {
    return resolveSkyPalette(DateTime.now().hour);
  }
  final effectiveId = themeId == 'season' ? resolveSeasonThemeId(DateTime.now()) : themeId;
  final preset = appThemes.firstWhere((t) => t.id == effectiveId, orElse: () => appThemes.first);
  return themeModeIsDark(themeModePref) ? preset.dark : preset.light;
}
