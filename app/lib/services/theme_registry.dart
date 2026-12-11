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

class ThemePalette {
  final Color page;
  final Color card;
  final Color soft;
  final Color ink;
  final Color mute;
  final Color acc;
  final Color acc2;

  const ThemePalette({
    required this.page,
    required this.card,
    required this.soft,
    required this.ink,
    required this.mute,
    required this.acc,
    required this.acc2,
  });

  bool get isDark => page.computeLuminance() < 0.35;

  ThemeData toThemeData() {
    final dark = isDark;
    return ThemeData(
      useMaterial3: true,
      brightness: dark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: page,
      colorScheme: ColorScheme(
        brightness: dark ? Brightness.dark : Brightness.light,
        primary: acc,
        onPrimary: dark ? const Color(0xFF10131C) : Colors.white,
        primaryContainer: soft,
        onPrimaryContainer: ink,
        secondary: acc2,
        onSecondary: dark ? const Color(0xFF10131C) : Colors.white,
        secondaryContainer: soft,
        onSecondaryContainer: ink,
        tertiary: acc2,
        onTertiary: dark ? const Color(0xFF10131C) : Colors.white,
        error: const Color(0xFFE57373),
        onError: Colors.white,
        surface: page,
        onSurface: ink,
        onSurfaceVariant: mute,
        surfaceContainerLow: card,
        surfaceContainer: card,
        surfaceContainerHigh: soft,
        outline: mute.withOpacity(0.55),
        outlineVariant: mute.withOpacity(0.24),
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
        backgroundColor: page,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: card,
        indicatorColor: acc.withOpacity(0.20),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final active = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11.5,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? acc : mute,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final active = states.contains(WidgetState.selected);
          return IconThemeData(color: active ? acc : mute, size: 22);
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

ThemePalette resolveSkyPalette(int hour) {
  // Рассвет (4:00 - 7:00)
  if (hour >= 4 && hour < 7) return ThemePalette(page: Color(0xFF1B1426), card: Color(0xFF281D36), soft: Color(0xFF342746), ink: Color(0xFFFBEEE8), mute: Color(0xFFC3ADBD), acc: Color(0xFFFF9A7A), acc2: Color(0xFFFFCF8A));
  // Утро (7:00 - 11:00)
  if (hour >= 7 && hour < 11) return ThemePalette(page: Color(0xFFE8F3FB), card: Color(0xFFFFFFFF), soft: Color(0xFFD9EAF6), ink: Color(0xFF14283A), mute: Color(0xFF4C667C), acc: Color(0xFF156FAD), acc2: Color(0xFF5CC8FF));
  // День (11:00 - 16:00)
  if (hour >= 11 && hour < 16) return ThemePalette(page: Color(0xFFF1F6FD), card: Color(0xFFFFFFFF), soft: Color(0xFFE2ECF8), ink: Color(0xFF17243A), mute: Color(0xFF53647F), acc: Color(0xFF2563EB), acc2: Color(0xFF38BDF8));
  // Золотой час (16:00 - 19:00)
  if (hour >= 16 && hour < 19) return ThemePalette(page: Color(0xFFFBEFDC), card: Color(0xFFFFFAF1), soft: Color(0xFFF4E2C7), ink: Color(0xFF3A2612), mute: Color(0xFF775C3D), acc: Color(0xFFA1530B), acc2: Color(0xFFF2A93B));
  // Закат (19:00 - 21:00)
  if (hour >= 19 && hour < 21) return ThemePalette(page: Color(0xFF1E1530), card: Color(0xFF2A1E42), soft: Color(0xFF37284F), ink: Color(0xFFF7EAF5), mute: Color(0xFFBDA7C8), acc: Color(0xFFFF7A9C), acc2: Color(0xFFFFB36B));
  // Ночь (21:00 - 24:00)
  if (hour >= 21 && hour < 24) return ThemePalette(page: Color(0xFF0A1022), card: Color(0xFF121A33), soft: Color(0xFF1B2544), ink: Color(0xFFE9EEFC), mute: Color(0xFF9AA7C9), acc: Color(0xFF6EA8FF), acc2: Color(0xFF9D8CFF));
  // Глубокая ночь (0:00 - 4:00)
  if (hour >= 0 && hour < 4) return ThemePalette(page: Color(0xFF070B1A), card: Color(0xFF0F1630), soft: Color(0xFF18213F), ink: Color(0xFFE8EDFF), mute: Color(0xFF9EAAD2), acc: Color(0xFF8AA4FF), acc2: Color(0xFFC08BFF));
  return ThemePalette(page: Color(0xFF0A1022), card: Color(0xFF121A33), soft: Color(0xFF1B2544), ink: Color(0xFFE9EEFC), mute: Color(0xFF9AA7C9), acc: Color(0xFF6EA8FF), acc2: Color(0xFF9D8CFF));
}

const List<AppThemePreset> appThemes = [
  AppThemePreset(
    id: 'espresso',
    name: 'Классика (Дневник)',
    icon: '📔',
    subtitle: 'тёплый тёмный / светлый',
    category: 'calm',
    light: ThemePalette(page: Color(0xFFF6EFEA), card: Color(0xFFFFFBF8), soft: Color(0xFFEADCD3), ink: Color(0xFF2B1E1A), mute: Color(0xFF725B54), acc: Color(0xFF8C3B32), acc2: Color(0xFFB87A3D)),
    dark: ThemePalette(page: Color(0xFF19110F), card: Color(0xFF261D1B), soft: Color(0xFF3A2B28), ink: Color(0xFFF1DFDC), mute: Color(0xFFD8C2BE), acc: Color(0xFFFFB4A9), acc2: Color(0xFFE1C38C)),
  ),
  AppThemePreset(
    id: 'winter',
    name: 'Зима',
    icon: '❄️',
    subtitle: 'снег и иней',
    category: 'season',
    light: ThemePalette(page: Color(0xFFEAF2FA), card: Color(0xFFFFFFFF), soft: Color(0xFFD8E6F3), ink: Color(0xFF14263A), mute: Color(0xFF4C637A), acc: Color(0xFF2B6CB0), acc2: Color(0xFF7CC4EE)),
    dark: ThemePalette(page: Color(0xFF0A1420), card: Color(0xFF111F30), soft: Color(0xFF1A2B42), ink: Color(0xFFE6F1FC), mute: Color(0xFF91A8C2), acc: Color(0xFF7CC4EE), acc2: Color(0xFFB6DCFF)),
  ),
  AppThemePreset(
    id: 'spring',
    name: 'Весна',
    icon: '🌷',
    subtitle: 'цветение и свежесть',
    category: 'season',
    light: ThemePalette(page: Color(0xFFF1F8EC), card: Color(0xFFFFFFFF), soft: Color(0xFFE0EFD6), ink: Color(0xFF1D2E1A), mute: Color(0xFF546C4C), acc: Color(0xFF318034), acc2: Color(0xFFF08CB4)),
    dark: ThemePalette(page: Color(0xFF0B140C), card: Color(0xFF122017), soft: Color(0xFF1A3022), ink: Color(0xFFE8F6E4), mute: Color(0xFF98B894), acc: Color(0xFF7ED67F), acc2: Color(0xFFFF9CC4)),
  ),
  AppThemePreset(
    id: 'summer',
    name: 'Лето',
    icon: '☀️',
    subtitle: 'солнце и тёплый вечер',
    category: 'season',
    light: ThemePalette(page: Color(0xFFFFF7E0), card: Color(0xFFFFFDF5), soft: Color(0xFFFBEABB), ink: Color(0xFF3A2A05), mute: Color(0xFF7A6530), acc: Color(0xFFA05F08), acc2: Color(0xFF14B8C6)),
    dark: ThemePalette(page: Color(0xFF141008), card: Color(0xFF1F180C), soft: Color(0xFF2C2212), ink: Color(0xFFFFF1D0), mute: Color(0xFFCDB98A), acc: Color(0xFFFFB534), acc2: Color(0xFF3FD3DD)),
  ),
  AppThemePreset(
    id: 'autumn',
    name: 'Осень',
    icon: '🍂',
    subtitle: 'листопад',
    category: 'season',
    light: ThemePalette(page: Color(0xFFF8EDDC), card: Color(0xFFFFFAF1), soft: Color(0xFFEFDCBE), ink: Color(0xFF35210F), mute: Color(0xFF765B3B), acc: Color(0xFFB5470E), acc2: Color(0xFFD99A1D)),
    dark: ThemePalette(page: Color(0xFF160D08), card: Color(0xFF22150D), soft: Color(0xFF321F12), ink: Color(0xFFF8E6D0), mute: Color(0xFFC4A27D), acc: Color(0xFFF08A3C), acc2: Color(0xFFE6B84A)),
  ),
  AppThemePreset(
    id: 'newyear',
    name: 'Новый год',
    icon: '🎄',
    subtitle: 'ёлка, снег и гирлянды',
    category: 'season',
    light: ThemePalette(page: Color(0xFFF3F7F1), card: Color(0xFFFFFFFF), soft: Color(0xFFE1EBDC), ink: Color(0xFF12281A), mute: Color(0xFF4F6B57), acc: Color(0xFFC0262D), acc2: Color(0xFF1F8A4C)),
    dark: ThemePalette(page: Color(0xFF07140E), card: Color(0xFF0E2118), soft: Color(0xFF163226), ink: Color(0xFFEAF6EC), mute: Color(0xFF94B8A0), acc: Color(0xFFFF5A5F), acc2: Color(0xFFFFCF4A)),
  ),
  AppThemePreset(
    id: 'halloween',
    name: 'Хэллоуин',
    icon: '🎃',
    subtitle: 'тыква и тьма',
    category: 'season',
    light: ThemePalette(page: Color(0xFFFBEEDF), card: Color(0xFFFFFAF3), soft: Color(0xFFF4DCC3), ink: Color(0xFF2B1408), mute: Color(0xFF74502D), acc: Color(0xFFB64705), acc2: Color(0xFF7A3FC2)),
    dark: ThemePalette(page: Color(0xFF0D0710), card: Color(0xFF170D1C), soft: Color(0xFF231528), ink: Color(0xFFFFE9D0), mute: Color(0xFFC9A585), acc: Color(0xFFFF7A1A), acc2: Color(0xFFA35CFF)),
  ),
  AppThemePreset(
    id: 'ocean',
    name: 'Океан',
    icon: '🌊',
    subtitle: 'бирюза и глубина',
    category: 'nature',
    light: ThemePalette(page: Color(0xFFE6F4F7), card: Color(0xFFFFFFFF), soft: Color(0xFFD3EAEF), ink: Color(0xFF0E2A35), mute: Color(0xFF46697A), acc: Color(0xFF0D758A), acc2: Color(0xFF27B8C9)),
    dark: ThemePalette(page: Color(0xFF06161D), card: Color(0xFF0C242E), soft: Color(0xFF123340), ink: Color(0xFFDEF3F7), mute: Color(0xFF93B8C4), acc: Color(0xFF3CC4DD), acc2: Color(0xFF62E0C9)),
  ),
  AppThemePreset(
    id: 'forest',
    name: 'Лес',
    icon: '🌲',
    subtitle: 'мох и хвоя',
    category: 'nature',
    light: ThemePalette(page: Color(0xFFEEF3E8), card: Color(0xFFFBFDF8), soft: Color(0xFFE0EAD6), ink: Color(0xFF1B2A1A), mute: Color(0xFF52684E), acc: Color(0xFF2F7D32), acc2: Color(0xFF8BC34A)),
    dark: ThemePalette(page: Color(0xFF0B140D), card: Color(0xFF131F15), soft: Color(0xFF1C2C1F), ink: Color(0xFFE3F0E0), mute: Color(0xFF9FBA9F), acc: Color(0xFF6FCF6F), acc2: Color(0xFFB4E06A)),
  ),
  AppThemePreset(
    id: 'sakura',
    name: 'Сакура',
    icon: '🌸',
    subtitle: 'нежно-розовая',
    category: 'nature',
    light: ThemePalette(page: Color(0xFFFCECF1), card: Color(0xFFFFF9FB), soft: Color(0xFFF8DCE6), ink: Color(0xFF3A1F2B), mute: Color(0xFF805667), acc: Color(0xFFC0376D), acc2: Color(0xFFFF8FB8)),
    dark: ThemePalette(page: Color(0xFF1A0E15), card: Color(0xFF261620), soft: Color(0xFF33202C), ink: Color(0xFFFDE7F0), mute: Color(0xFFBF98AB), acc: Color(0xFFFF8FB8), acc2: Color(0xFFFFB3D0)),
  ),
  AppThemePreset(
    id: 'desert',
    name: 'Пустыня',
    icon: '🏜',
    subtitle: 'песок и закат',
    category: 'nature',
    light: ThemePalette(page: Color(0xFFF6ECDC), card: Color(0xFFFFFAF0), soft: Color(0xFFEDDCC2), ink: Color(0xFF36250F), mute: Color(0xFF72583B), acc: Color(0xFFAD4B15), acc2: Color(0xFFE8A33D)),
    dark: ThemePalette(page: Color(0xFF17100A), card: Color(0xFF221811), soft: Color(0xFF2F2218), ink: Color(0xFFF3E6D3), mute: Color(0xFFB9A286), acc: Color(0xFFF08C3A), acc2: Color(0xFFFFC26B)),
  ),
  AppThemePreset(
    id: 'aurora',
    name: 'Сияние',
    icon: '🌌',
    subtitle: 'северное небо',
    category: 'nature',
    light: ThemePalette(page: Color(0xFFE8F6F3), card: Color(0xFFFFFFFF), soft: Color(0xFFD6EFE9), ink: Color(0xFF0F2A2E), mute: Color(0xFF446B69), acc: Color(0xFF087868), acc2: Color(0xFF7B6CF6)),
    dark: ThemePalette(page: Color(0xFF060D16), card: Color(0xFF0C1624), soft: Color(0xFF14223A), ink: Color(0xFFE3F3F0), mute: Color(0xFF92BAB9), acc: Color(0xFF3DE0B4), acc2: Color(0xFF9A7CFF)),
  ),
  AppThemePreset(
    id: 'volcano',
    name: 'Вулкан',
    icon: '🌋',
    subtitle: 'лава и пепел',
    category: 'nature',
    light: ThemePalette(page: Color(0xFFF8ECE6), card: Color(0xFFFFFAF7), soft: Color(0xFFF0D9CE), ink: Color(0xFF2D120A), mute: Color(0xFF7C4A39), acc: Color(0xFFB82D0C), acc2: Color(0xFFD97A14)),
    dark: ThemePalette(page: Color(0xFF120604), card: Color(0xFF1E0C08), soft: Color(0xFF2C140D), ink: Color(0xFFFFE9DE), mute: Color(0xFFCF9D8F), acc: Color(0xFFFF5A2B), acc2: Color(0xFFFFB23D)),
  ),
  AppThemePreset(
    id: 'mint',
    name: 'Мята',
    icon: '🍃',
    subtitle: 'свежая и лёгкая',
    category: 'nature',
    light: ThemePalette(page: Color(0xFFE9F8F2), card: Color(0xFFFFFFFF), soft: Color(0xFFD2F0E5), ink: Color(0xFF0F2D26), mute: Color(0xFF416C66), acc: Color(0xFF0E7F63), acc2: Color(0xFF5AD1B3)),
    dark: ThemePalette(page: Color(0xFF061715), card: Color(0xFF0C2523), soft: Color(0xFF12332F), ink: Color(0xFFDEF7EF), mute: Color(0xFF8FBDB2), acc: Color(0xFF4FE0B8), acc2: Color(0xFF8DF0D8)),
  ),
  AppThemePreset(
    id: 'arctic',
    name: 'Арктика',
    icon: '🐧',
    subtitle: 'лёд и тишина',
    category: 'nature',
    light: ThemePalette(page: Color(0xFFE9F7FB), card: Color(0xFFFFFFFF), soft: Color(0xFFD0EEF6), ink: Color(0xFF0B2A35), mute: Color(0xFF426A78), acc: Color(0xFF087692), acc2: Color(0xFF6FE0F0)),
    dark: ThemePalette(page: Color(0xFF04141A), card: Color(0xFF0A222B), soft: Color(0xFF103340), ink: Color(0xFFE0F7FC), mute: Color(0xFF90BFCB), acc: Color(0xFF5FD8F0), acc2: Color(0xFFA8F0FF)),
  ),
  AppThemePreset(
    id: 'emerald',
    name: 'Изумруд',
    icon: '💚',
    subtitle: 'лесной камень',
    category: 'nature',
    light: ThemePalette(page: Color(0xFFE6F6EE), card: Color(0xFFFFFFFF), soft: Color(0xFFCDEEDD), ink: Color(0xFF072A1A), mute: Color(0xFF3C6C54), acc: Color(0xFF087E4B), acc2: Color(0xFF3FD18C)),
    dark: ThemePalette(page: Color(0xFF04140D), card: Color(0xFF0A2218), soft: Color(0xFF103325), ink: Color(0xFFDCF8E8), mute: Color(0xFF86BFA2), acc: Color(0xFF2FE090), acc2: Color(0xFF8AF0BF)),
  ),
  AppThemePreset(
    id: 'rainy',
    name: 'Дождь',
    icon: '🌧',
    subtitle: 'серо-голубой ливень',
    category: 'nature',
    light: ThemePalette(page: Color(0xFFE8EDF2), card: Color(0xFFFFFFFF), soft: Color(0xFFD5DDE6), ink: Color(0xFF1A2430), mute: Color(0xFF516070), acc: Color(0xFF3F6A8F), acc2: Color(0xFF7AA6C8)),
    dark: ThemePalette(page: Color(0xFF0C1117), card: Color(0xFF141B23), soft: Color(0xFF1D2630), ink: Color(0xFFE4EBF2), mute: Color(0xFF92A1B2), acc: Color(0xFF7FB0D6), acc2: Color(0xFFA9CBE6)),
  ),
  AppThemePreset(
    id: 'gta6',
    name: 'GTA VI',
    icon: '🌴',
    subtitle: 'закат Вайс-Сити',
    category: 'neon',
    light: ThemePalette(page: Color(0xFFFFEEDE), card: Color(0xFFFFFAF5), soft: Color(0xFFFFDCC9), ink: Color(0xFF3A1233), mute: Color(0xFF7D4A66), acc: Color(0xFFC92068), acc2: Color(0xFF0097A8)),
    dark: ThemePalette(page: Color(0xFF14072A), card: Color(0xFF20103D), soft: Color(0xFF2D1851), ink: Color(0xFFFFF0F8), mute: Color(0xFFCFB0DE), acc: Color(0xFFFF4F9A), acc2: Color(0xFFFFB347)),
  ),
  AppThemePreset(
    id: 'cosmos',
    name: 'Космос',
    icon: '🪐',
    subtitle: 'туманность',
    category: 'neon',
    light: ThemePalette(page: Color(0xFFECEAF8), card: Color(0xFFFFFFFF), soft: Color(0xFFDEDCF0), ink: Color(0xFF1C1840), mute: Color(0xFF5B5788), acc: Color(0xFF5B3FD1), acc2: Color(0xFFE0409A)),
    dark: ThemePalette(page: Color(0xFF05030F), card: Color(0xFF0D0A22), soft: Color(0xFF171238), ink: Color(0xFFECE9FF), mute: Color(0xFFA29CD5), acc: Color(0xFF8F7BFF), acc2: Color(0xFFFF5FB8)),
  ),
  AppThemePreset(
    id: 'neon',
    name: 'Неон',
    icon: '⚡',
    subtitle: 'киберпанк',
    category: 'neon',
    light: ThemePalette(page: Color(0xFFF3F4F8), card: Color(0xFFFFFFFF), soft: Color(0xFFE6E8F0), ink: Color(0xFF14161F), mute: Color(0xFF555A6D), acc: Color(0xFFC4128F), acc2: Color(0xFF00A8C6)),
    dark: ThemePalette(page: Color(0xFF07070D), card: Color(0xFF0F0F1A), soft: Color(0xFF181828), ink: Color(0xFFF2F3FF), mute: Color(0xFFA0A2C6), acc: Color(0xFFFF3DF0), acc2: Color(0xFF00E5FF)),
  ),
  AppThemePreset(
    id: 'synthwave',
    name: 'Синтвейв',
    icon: '🕹',
    subtitle: 'ретро-неон 80-х',
    category: 'neon',
    light: ThemePalette(page: Color(0xFFF5EAFC), card: Color(0xFFFFFFFF), soft: Color(0xFFE8D6F6), ink: Color(0xFF2A1245), mute: Color(0xFF68478C), acc: Color(0xFFB114C9), acc2: Color(0xFF0A8FB3)),
    dark: ThemePalette(page: Color(0xFF0D0221), card: Color(0xFF170A35), soft: Color(0xFF231049), ink: Color(0xFFF4E8FF), mute: Color(0xFFBBA3E2), acc: Color(0xFFFF2BD6), acc2: Color(0xFF29D9FF)),
  ),
  AppThemePreset(
    id: 'matrix',
    name: 'Матрица',
    icon: '💻',
    subtitle: 'зелёный терминал',
    category: 'neon',
    light: ThemePalette(page: Color(0xFFEAF5EA), card: Color(0xFFFFFFFF), soft: Color(0xFFD5EAD5), ink: Color(0xFF0D2410), mute: Color(0xFF3F6A46), acc: Color(0xFF11772A), acc2: Color(0xFF4FA631)),
    dark: ThemePalette(page: Color(0xFF020A04), card: Color(0xFF07140A), soft: Color(0xFF0D2212), ink: Color(0xFFC9FFD5), mute: Color(0xFF80C790), acc: Color(0xFF2BFF6A), acc2: Color(0xFF9DFF7A)),
  ),
  AppThemePreset(
    id: 'tokyo',
    name: 'Токио',
    icon: '🏯',
    subtitle: 'неоновые улицы',
    category: 'neon',
    light: ThemePalette(page: Color(0xFFEEF0FB), card: Color(0xFFFFFFFF), soft: Color(0xFFDDE1F5), ink: Color(0xFF181A3A), mute: Color(0xFF565B8E), acc: Color(0xFFD4145A), acc2: Color(0xFF3F5BD9)),
    dark: ThemePalette(page: Color(0xFF090A1C), card: Color(0xFF12142D), soft: Color(0xFF1B1E40), ink: Color(0xFFEEF0FF), mute: Color(0xFFA7ACDB), acc: Color(0xFFFF3D81), acc2: Color(0xFF5B8CFF)),
  ),
  AppThemePreset(
    id: 'candy',
    name: 'Леденец',
    icon: '🍭',
    subtitle: 'сладкая вата',
    category: 'neon',
    light: ThemePalette(page: Color(0xFFFFF0F7), card: Color(0xFFFFFFFF), soft: Color(0xFFFFDCEC), ink: Color(0xFF4A1B3A), mute: Color(0xFF8B4D74), acc: Color(0xFFCC227D), acc2: Color(0xFF2FA89B)),
    dark: ThemePalette(page: Color(0xFF1D0D1C), card: Color(0xFF2A1429), soft: Color(0xFF3A1D38), ink: Color(0xFFFFE9F6), mute: Color(0xFFD6A6C8), acc: Color(0xFFFF6FB5), acc2: Color(0xFF6FE3D6)),
  ),
  AppThemePreset(
    id: 'lavender',
    name: 'Лаванда',
    icon: '💜',
    subtitle: 'сиреневый покой',
    category: 'calm',
    light: ThemePalette(page: Color(0xFFF1EDFB), card: Color(0xFFFFFFFF), soft: Color(0xFFE5DEF6), ink: Color(0xFF271D42), mute: Color(0xFF625888), acc: Color(0xFF6646F0), acc2: Color(0xFFB388FF)),
    dark: ThemePalette(page: Color(0xFF110C1F), card: Color(0xFF1A1330), soft: Color(0xFF261C44), ink: Color(0xFFECE6FF), mute: Color(0xFFAEA3D6), acc: Color(0xFFA98BFF), acc2: Color(0xFFD4A5FF)),
  ),
  AppThemePreset(
    id: 'gold',
    name: 'Золото',
    icon: '👑',
    subtitle: 'чёрный и золотой',
    category: 'calm',
    light: ThemePalette(page: Color(0xFFF6F0E0), card: Color(0xFFFFFDF6), soft: Color(0xFFECE1C3), ink: Color(0xFF2A210B), mute: Color(0xFF6E5F2D), acc: Color(0xFF866106), acc2: Color(0xFFC29A2E)),
    dark: ThemePalette(page: Color(0xFF0B0905), card: Color(0xFF15110A), soft: Color(0xFF201A0E), ink: Color(0xFFF6ECD2), mute: Color(0xFFBDAD80), acc: Color(0xFFE6B422), acc2: Color(0xFFFFD978)),
  ),
  AppThemePreset(
    id: 'sunset',
    name: 'Закат',
    icon: '🌇',
    subtitle: 'от розового к оранжевому',
    category: 'calm',
    light: ThemePalette(page: Color(0xFFFFF0E8), card: Color(0xFFFFFAF6), soft: Color(0xFFFFD9CC), ink: Color(0xFF3B1830), mute: Color(0xFF7F4F63), acc: Color(0xFFC63851), acc2: Color(0xFFFF9A4A)),
    dark: ThemePalette(page: Color(0xFF1B0F1F), card: Color(0xFF281529), soft: Color(0xFF38203A), ink: Color(0xFFFFF0EA), mute: Color(0xFFCFA9BB), acc: Color(0xFFFF7A6B), acc2: Color(0xFFFFB25C)),
  ),
  AppThemePreset(
    id: 'midnight',
    name: 'Полночь',
    icon: '🌙',
    subtitle: 'глубокий синий',
    category: 'calm',
    light: ThemePalette(page: Color(0xFFEEF1FA), card: Color(0xFFFFFFFF), soft: Color(0xFFDDE3F3), ink: Color(0xFF141B36), mute: Color(0xFF54608A), acc: Color(0xFF3A4FD6), acc2: Color(0xFF8A7BFF)),
    dark: ThemePalette(page: Color(0xFF060814), card: Color(0xFF0D1124), soft: Color(0xFF151A35), ink: Color(0xFFE6E9FB), mute: Color(0xFF8E98C4), acc: Color(0xFF7B8CFF), acc2: Color(0xFFB497FF)),
  ),
  AppThemePreset(
    id: 'coffee',
    name: 'Кофе',
    icon: '☕',
    subtitle: 'латте и эспрессо',
    category: 'calm',
    light: ThemePalette(page: Color(0xFFF3EADF), card: Color(0xFFFFFAF3), soft: Color(0xFFE6D6C3), ink: Color(0xFF33241A), mute: Color(0xFF6A5746), acc: Color(0xFF8B5A3C), acc2: Color(0xFFC49A6C)),
    dark: ThemePalette(page: Color(0xFF14100D), card: Color(0xFF201915), soft: Color(0xFF2E251F), ink: Color(0xFFF2E6D8), mute: Color(0xFFB8A28C), acc: Color(0xFFC8956B), acc2: Color(0xFFE8C39A)),
  ),
  AppThemePreset(
    id: 'rose',
    name: 'Роза',
    icon: '🌹',
    subtitle: 'бордо и пудра',
    category: 'calm',
    light: ThemePalette(page: Color(0xFFFDEEF0), card: Color(0xFFFFFAFA), soft: Color(0xFFF8D9DE), ink: Color(0xFF3A1119), mute: Color(0xFF85505A), acc: Color(0xFFB5173B), acc2: Color(0xFFE8738C)),
    dark: ThemePalette(page: Color(0xFF170709), card: Color(0xFF240D11), soft: Color(0xFF341519), ink: Color(0xFFFDE8EC), mute: Color(0xFFCBA0AA), acc: Color(0xFFFF5D7E), acc2: Color(0xFFFFA3B6)),
  ),
  AppThemePreset(
    id: 'graphite',
    name: 'Графит',
    icon: '⚫',
    subtitle: 'строгий монохром',
    category: 'calm',
    light: ThemePalette(page: Color(0xFFF1F1F2), card: Color(0xFFFFFFFF), soft: Color(0xFFE2E2E5), ink: Color(0xFF1B1B1F), mute: Color(0xFF5E5E65), acc: Color(0xFF2F3036), acc2: Color(0xFF8D8F99)),
    dark: ThemePalette(page: Color(0xFF0E0E10), card: Color(0xFF17171A), soft: Color(0xFF232327), ink: Color(0xFFECECEF), mute: Color(0xFF9A9AA3), acc: Color(0xFFD8D8DE), acc2: Color(0xFF8D8F99)),
  ),
  AppThemePreset(
    id: 'amber',
    name: 'Янтарь',
    icon: '🟠',
    subtitle: 'мёд и смола',
    category: 'calm',
    light: ThemePalette(page: Color(0xFFFDF3DC), card: Color(0xFFFFFBEE), soft: Color(0xFFF7E4B4), ink: Color(0xFF3A2800), mute: Color(0xFF795E23), acc: Color(0xFFA35E00), acc2: Color(0xFFF2B32A)),
    dark: ThemePalette(page: Color(0xFF130D02), card: Color(0xFF201602), soft: Color(0xFF2F2204), ink: Color(0xFFFDEEC8), mute: Color(0xFFCDB072), acc: Color(0xFFFFB81F), acc2: Color(0xFFFFD978)),
  ),
  AppThemePreset(
    id: 'paper',
    name: 'Бумага',
    icon: '📜',
    subtitle: 'сепия, как в книге',
    category: 'calm',
    light: ThemePalette(page: Color(0xFFF5ECD9), card: Color(0xFFFBF5E6), soft: Color(0xFFEADFC4), ink: Color(0xFF2E2618), mute: Color(0xFF695D43), acc: Color(0xFF8C4A2F), acc2: Color(0xFFB08A4F)),
    dark: ThemePalette(page: Color(0xFF1A160F), card: Color(0xFF251F15), soft: Color(0xFF322A1D), ink: Color(0xFFE8DCC2), mute: Color(0xFFAB9D7C), acc: Color(0xFFD0905A), acc2: Color(0xFFC9B068)),
  ),
  AppThemePreset(
    id: 'claude',
    name: 'Claude',
    icon: '✴️',
    subtitle: 'тёплая бумага и терракота',
    category: 'brand',
    light: ThemePalette(page: Color(0xFFF4F3EE), card: Color(0xFFFBFAF7), soft: Color(0xFFE9E6DC), ink: Color(0xFF28261F), mute: Color(0xFF676356), acc: Color(0xFFAA5435), acc2: Color(0xFFD4A27F)),
    dark: ThemePalette(page: Color(0xFF1F1E1D), card: Color(0xFF2A2927), soft: Color(0xFF353330), ink: Color(0xFFEDE9E0), mute: Color(0xFFA8A396), acc: Color(0xFFD97757), acc2: Color(0xFFD4A27F)),
  ),
  AppThemePreset(
    id: 'nord',
    name: 'Нордик',
    icon: '🏔',
    subtitle: 'холодная палитра севера',
    category: 'brand',
    light: ThemePalette(page: Color(0xFFECEFF4), card: Color(0xFFFFFFFF), soft: Color(0xFFDDE3EC), ink: Color(0xFF2E3440), mute: Color(0xFF586275), acc: Color(0xFF4E6B8F), acc2: Color(0xFF88C0D0)),
    dark: ThemePalette(page: Color(0xFF2E3440), card: Color(0xFF3B4252), soft: Color(0xFF434C5E), ink: Color(0xFFECEFF4), mute: Color(0xFFB8C1D1), acc: Color(0xFF88C0D0), acc2: Color(0xFF81A1C1)),
  ),
  AppThemePreset(
    id: 'dracula',
    name: 'Дракула',
    icon: '🧛',
    subtitle: 'тёмная классика редакторов',
    category: 'brand',
    light: ThemePalette(page: Color(0xFFF6F4FB), card: Color(0xFFFFFFFF), soft: Color(0xFFE8E3F5), ink: Color(0xFF282A36), mute: Color(0xFF5C6280), acc: Color(0xFF7C4DCC), acc2: Color(0xFFD6469A)),
    dark: ThemePalette(page: Color(0xFF21222C), card: Color(0xFF282A36), soft: Color(0xFF343746), ink: Color(0xFFF8F8F2), mute: Color(0xFFA3A8C3), acc: Color(0xFFBD93F9), acc2: Color(0xFFFF79C6)),
  ),
  AppThemePreset(
    id: 'gruvbox',
    name: 'Груввокс',
    icon: '🪵',
    subtitle: 'тёплый ретро-терминал',
    category: 'brand',
    light: ThemePalette(page: Color(0xFFFBF1C7), card: Color(0xFFFDF6D8), soft: Color(0xFFEBDBB2), ink: Color(0xFF3C3836), mute: Color(0xFF655C54), acc: Color(0xFFAF3A03), acc2: Color(0xFF79740E)),
    dark: ThemePalette(page: Color(0xFF282828), card: Color(0xFF32302F), soft: Color(0xFF3C3836), ink: Color(0xFFEBDBB2), mute: Color(0xFFB4A48C), acc: Color(0xFFFE8019), acc2: Color(0xFFB8BB26)),
  ),
  AppThemePreset(
    id: 'solarized',
    name: 'Соларизед',
    icon: '🌗',
    subtitle: 'мягкий контраст',
    category: 'brand',
    light: ThemePalette(page: Color(0xFFFDF6E3), card: Color(0xFFFFFBEE), soft: Color(0xFFEEE8D5), ink: Color(0xFF073642), mute: Color(0xFF4E686F), acc: Color(0xFF2074AE), acc2: Color(0xFF2AA198)),
    dark: ThemePalette(page: Color(0xFF002B36), card: Color(0xFF073642), soft: Color(0xFF0D4553), ink: Color(0xFFEEE8D5), mute: Color(0xFFA7B1AD), acc: Color(0xFF43ACA4), acc2: Color(0xFFB58900)),
  ),
  AppThemePreset(
    id: 'ruby',
    name: 'Рубин',
    icon: '♦️',
    subtitle: 'глубокий красный',
    category: 'gem',
    light: ThemePalette(page: Color(0xFFF8E7EA), card: Color(0xFFFDF9FA), soft: Color(0xFFEED3D7), ink: Color(0xFF310C12), mute: Color(0xFF77464E), acc: Color(0xFFA3142C), acc2: Color(0xFFD95C26)),
    dark: ThemePalette(page: Color(0xFF16090B), card: Color(0xFF241114), soft: Color(0xFF331C20), ink: Color(0xFFF9E2E5), mute: Color(0xFFBF9299), acc: Color(0xFFF55C75), acc2: Color(0xFFF49F7B)),
  ),
  AppThemePreset(
    id: 'matcha',
    name: 'Матча',
    icon: '🍵',
    subtitle: 'японский чай',
    category: 'food',
    light: ThemePalette(page: Color(0xFFEFF6EA), card: Color(0xFFFBFDFA), soft: Color(0xFFE0EAD7), ink: Color(0xFF1E2C11), mute: Color(0xFF556945), acc: Color(0xFF357F10), acc2: Color(0xFF26D962)),
    dark: ThemePalette(page: Color(0xFF0F140B), card: Color(0xFF1A2214), soft: Color(0xFF27301F), ink: Color(0xFFEDF6E4), mute: Color(0xFFA7BA97), acc: Color(0xFF8FF55C), acc2: Color(0xFF7BF4A3)),
  ),
  AppThemePreset(
    id: 'kyoto',
    name: 'Киото',
    icon: '⛩',
    subtitle: 'красные ворота',
    category: 'place',
    light: ThemePalette(page: Color(0xFFF3ECED), card: Color(0xFFFCFAFA), soft: Color(0xFFE6DBDC), ink: Color(0xFF281517), mute: Color(0xFF6C5153), acc: Color(0xFFA3141E), acc2: Color(0xFF26D956)),
    dark: ThemePalette(page: Color(0xFF120D0D), card: Color(0xFF1F1718), soft: Color(0xFF2C2324), ink: Color(0xFFF3E7E8), mute: Color(0xFFB49C9E), acc: Color(0xFFF55C66), acc2: Color(0xFF7BF49B)),
  ),
  AppThemePreset(
    id: 'newyork',
    name: 'Нью-Йорк',
    icon: '🗽',
    subtitle: 'жёлтое такси',
    category: 'place',
    light: ThemePalette(page: Color(0xFFEEEFF1), card: Color(0xFFFBFBFC), soft: Color(0xFFDEDFE3), ink: Color(0xFF181C25), mute: Color(0xFF555A68), acc: Color(0xFF735926), acc2: Color(0xFF2671D9)),
    dark: ThemePalette(page: Color(0xFF0E0F11), card: Color(0xFF191A1D), soft: Color(0xFF25262A), ink: Color(0xFFE9EBF1), mute: Color(0xFFA0A4B1), acc: Color(0xFFF5C25C), acc2: Color(0xFF7BADF4)),
  ),
  AppThemePreset(
    id: 'cozy',
    name: 'Уют',
    icon: '🕯',
    subtitle: 'плед и свечи',
    category: 'mood',
    light: ThemePalette(page: Color(0xFFF5F0EB), card: Color(0xFFFDFBFA), soft: Color(0xFFE9E0D8), ink: Color(0xFF2B1F12), mute: Color(0xFF6F5E4D), acc: Color(0xFFA34D14), acc2: Color(0xFFD9A926)),
    dark: ThemePalette(page: Color(0xFF130F0B), card: Color(0xFF211B15), soft: Color(0xFF2F2820), ink: Color(0xFFF5EDE5), mute: Color(0xFFB8A899), acc: Color(0xFFF5995C), acc2: Color(0xFFF4D47B)),
  ),
  AppThemePreset(
    id: 'sage',
    name: 'Шалфей',
    icon: '🌿',
    subtitle: 'спокойная зелень',
    category: 'mood',
    light: ThemePalette(page: Color(0xFFEDF2ED), card: Color(0xFFFBFCFB), soft: Color(0xFFDDE4DD), ink: Color(0xFF172617), mute: Color(0xFF4F654F), acc: Color(0xFF287A3D), acc2: Color(0xFF80D926)),
    dark: ThemePalette(page: Color(0xFF0E110E), card: Color(0xFF181D18), soft: Color(0xFF242B24), ink: Color(0xFFE9F2E9), mute: Color(0xFF9EB29E), acc: Color(0xFF5CF582), acc2: Color(0xFFB8F47B)),
  ),
  AppThemePreset(
    id: 'sunrise',
    name: 'Рассвет',
    icon: '🌅',
    subtitle: 'персик и золото',
    category: 'mood',
    light: ThemePalette(page: Color(0xFFF7ECE8), card: Color(0xFFFDFAF9), soft: Color(0xFFEDDAD4), ink: Color(0xFF2F160E), mute: Color(0xFF755348), acc: Color(0xFFA32C14), acc2: Color(0xFFD99D26)),
    dark: ThemePalette(page: Color(0xFF150C0A), card: Color(0xFF231612), soft: Color(0xFF32221D), ink: Color(0xFFF8E8E3), mute: Color(0xFFBD9E93), acc: Color(0xFFF5755C), acc2: Color(0xFFF4CC7B)),
  ),
  AppThemePreset(
    id: 'twilight',
    name: 'Сумерки',
    icon: '🌆',
    subtitle: 'сиреневый вечер',
    category: 'mood',
    light: ThemePalette(page: Color(0xFFEEE9F6), card: Color(0xFFFBF9FD), soft: Color(0xFFDDD5EB), ink: Color(0xFF1B0F2E), mute: Color(0xFF594A73), acc: Color(0xFF4D14A3), acc2: Color(0xFFD92680)),
    dark: ThemePalette(page: Color(0xFF0E0A14), card: Color(0xFF191322), soft: Color(0xFF251E31), ink: Color(0xFFEBE4F7), mute: Color(0xFFA395BB), acc: Color(0xFF9F66F6), acc2: Color(0xFFF47BB8)),
  ),
  AppThemePreset(
    id: 'fog',
    name: 'Туман',
    icon: '🌫',
    subtitle: 'мягкий и тихий',
    category: 'mood',
    light: ThemePalette(page: Color(0xFFEFF0F1), card: Color(0xFFFBFBFB), soft: Color(0xFFDFE1E2), ink: Color(0xFF1A2023), mute: Color(0xFF566166), acc: Color(0xFF2E6B8A), acc2: Color(0xFF263ED9)),
    dark: ThemePalette(page: Color(0xFF0F1010), card: Color(0xFF1A1B1C), soft: Color(0xFF262829), ink: Color(0xFFEAEEF0), mute: Color(0xFFA1ABB0), acc: Color(0xFF5CC2F5), acc2: Color(0xFF7B8BF4)),
  ),
  AppThemePreset(
    id: 'oled',
    name: 'Чистый чёрный',
    icon: '🕳',
    subtitle: 'OLED без бликов',
    category: 'calm',
    light: ThemePalette(page: Color(0xFFF4F4F6), card: Color(0xFFFFFFFF), soft: Color(0xFFE6E6EA), ink: Color(0xFF111114), mute: Color(0xFF606067), acc: Color(0xFF2C66E2), acc2: Color(0xFF7AA2FF)),
    dark: ThemePalette(page: Color(0xFF000000), card: Color(0xFF0B0B0D), soft: Color(0xFF151518), ink: Color(0xFFF2F2F5), mute: Color(0xFF8E8E98), acc: Color(0xFF6EA0FF), acc2: Color(0xFFA9C3FF)),
  ),
];

ThemePalette resolveActivePalette(String themeId, String themeModePref) {
  if (themeId == 'sky') {
    return resolveSkyPalette(DateTime.now().hour);
  }
  final preset = appThemes.firstWhere((t) => t.id == themeId, orElse: () => appThemes.first);
  if (themeModePref == 'light') return preset.light;
  return preset.dark;
}