import 'package:flutter/material.dart';
import '../../core/app_settings.dart';
import '../../core/journal_service.dart';
import '../../core/theme/theme_registry.dart';
import 'app_extras.dart';

/// Название выбранной темы для строки в настройках.
String themeTitle(String id) {
  if (id == 'sky') return 'Небо';
  if (id == 'season') return 'Сезон';
  return appThemes
      .firstWhere((t) => t.id == id, orElse: () => appThemes.first)
      .name;
}

/// Всё оформление на одном экране: режим, OLED, стиль карточек и цветовая тема.
/// Сверху образец, на котором сразу видно результат.
class AppearanceScreen extends StatefulWidget {
  const AppearanceScreen({super.key, required this.journal});
  final JournalController journal;

  @override
  State<AppearanceScreen> createState() => _AppearanceScreenState();
}

class _AppearanceScreenState extends State<AppearanceScreen> {
  String _cat = 'all';

  @override
  Widget build(BuildContext context) {
    final j = widget.journal;
    final s = AppSettings.instance;
    return AnimatedBuilder(
      animation: Listenable.merge([j, s]),
      builder: (context, _) {
        final pal = resolveActivePalette(j.themeId, j.themeBrightness);
        final dark = themeModeIsDark(j.themeBrightness);
        final themes = _cat == 'all'
            ? appThemes
            : appThemes.where((t) => t.category == _cat).toList();

        return Scaffold(
          appBar: AppBar(title: const Text('Оформление')),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      child: _Preview(pal: pal, style: j.stylePack),
                    ),
                    Expanded(
                      child: CustomScrollView(
                        slivers: [
                          SliverPadding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            sliver: SliverList(
                              delegate: SliverChildListDelegate([
                                _title(context, 'Режим'),
                                SegmentedButton<String>(
                                  segments: const [
                                    ButtonSegment(
                                        value: 'auto', label: Text('Авто')),
                                    ButtonSegment(
                                        value: 'light',
                                        label: Text('Светлая')),
                                    ButtonSegment(
                                        value: 'dark', label: Text('Тёмная')),
                                  ],
                                  selected: {j.themeBrightness},
                                  onSelectionChanged: (v) =>
                                      j.setThemeBrightness(v.first),
                                ),
                                SwitchListTile(
                                  contentPadding:
                                      const EdgeInsets.symmetric(horizontal: 4),
                                  title: const Text('OLED-чёрный'),
                                  subtitle: const Text(
                                      'Чисто чёрный фон в тёмной теме'),
                                  value: s.oled,
                                  onChanged: s.setOled,
                                ),
                                SwitchListTile(
                                  contentPadding:
                                      const EdgeInsets.symmetric(horizontal: 4),
                                  title: const Text('❄️ Снег'),
                                  subtitle: const Text(
                                      'Снежинки и сугробы на карточках'),
                                  value: s.snow,
                                  onChanged: s.setSnow,
                                ),
                                _title(context, 'Стиль карточек'),
                                _styles(context, pal),
                                _title(context, 'Цветовая тема'),
                                _categories(),
                                const SizedBox(height: 10),
                              ]),
                            ),
                          ),
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                            sliver: SliverGrid(
                              gridDelegate:
                                  const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 240,
                                mainAxisExtent: 72,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                              ),
                              delegate: SliverChildListDelegate([
                                if (_cat == 'all') ...[
                                  _themeTile(
                                    'season',
                                    '🗓',
                                    'Сезон',
                                    'меняется по датам',
                                    _seasonPalette(dark),
                                  ),
                                  _themeTile(
                                    'sky',
                                    '🌤',
                                    'Небо',
                                    'меняется за сутки',
                                    resolveSkyPalette(DateTime.now().hour),
                                  ),
                                ],
                                for (final t in themes)
                                  _themeTile(t.id, t.icon, t.name, t.subtitle,
                                      dark ? t.dark : t.light),
                              ]),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  ThemePalette _seasonPalette(bool dark) {
    final id = resolveSeasonThemeId(DateTime.now());
    final t = appThemes.firstWhere((t) => t.id == id,
        orElse: () => appThemes.first);
    return dark ? t.dark : t.light;
  }

  Widget _title(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
        child: Text(text,
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w800,
                fontSize: 13)),
      );

  Widget _styles(BuildContext context, ThemePalette pal) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        itemCount: stylePackOptions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (_, i) {
          final o = stylePackOptions[i];
          final selected = widget.journal.stylePack == o.id;
          return Semantics(
            button: true,
            selected: selected,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                tapVibration();
                widget.journal.setStylePack(o.id);
              },
              child: SizedBox(
                width: 76,
                child: Column(
                  children: [
                    Container(
                      width: 68,
                      height: 52,
                      alignment: Alignment.center,
                      decoration: pal.cardDecoration(o.id),
                      child: Text(o.icon,
                          style: TextStyle(fontSize: 20, color: pal.ink)),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      o.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight:
                            selected ? FontWeight.w800 : FontWeight.w500,
                        color: selected ? cs.primary : cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _categories() {
    Widget chip(String id, String name) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            label: Text(name),
            selected: _cat == id,
            onSelected: (_) => setState(() => _cat = id),
          ),
        );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          chip('all', 'Все'),
          for (final c in themeCategories)
            if (c.id != 'auto') chip(c.id, c.name),
        ],
      ),
    );
  }

  Widget _themeTile(
      String id, String icon, String name, String sub, ThemePalette p) {
    final selected = widget.journal.themeId == id;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          tapVibration();
          widget.journal.setTheme(id);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? p.acc : p.mute.withOpacity(0.28),
              width: selected ? 2.2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [p.acc, p.acc2],
                  ),
                ),
                child: Text(icon, style: const TextStyle(fontSize: 16)),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: p.ink,
                            fontWeight: FontWeight.w800,
                            fontSize: 13.5)),
                    Text(sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: p.mute, fontSize: 11)),
                  ],
                ),
              ),
              if (selected)
                Icon(Icons.check_circle_rounded, color: p.acc, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

/// Образец карточки пары в выбранных цветах и стиле.
class _Preview extends StatelessWidget {
  const _Preview({required this.pal, required this.style});
  final ThemePalette pal;
  final String style;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [pal.bg1, pal.bg2, pal.bg3],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: pal.line),
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: pal.cardDecoration(style),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: pal.soft,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text('10:00',
                  style: TextStyle(
                      color: pal.accText,
                      fontWeight: FontWeight.w800,
                      fontSize: 11)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Так выглядит пара',
                      style: TextStyle(
                          color: pal.ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 14)),
                  Text('Семинар · ауд. 3-403',
                      style: TextStyle(color: pal.mute, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
