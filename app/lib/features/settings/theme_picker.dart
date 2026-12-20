import 'package:flutter/material.dart';
import '../../core/journal_service.dart';
import '../../core/theme/theme_registry.dart';

/// Полный выбор оформления: вид карточек, авто-темы «Сезон» и «Небо», все темы.
class ThemePickerPage extends StatefulWidget {
  const ThemePickerPage({super.key, required this.journal});
  final JournalController journal;

  @override
  State<ThemePickerPage> createState() => _ThemePickerPageState();
}

class _ThemePickerPageState extends State<ThemePickerPage> {
  String _selectedCat = 'all';

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.journal,
      builder: (context, _) {
        final cs = Theme.of(context).colorScheme;
        final isDarkPref = themeModeIsDark(widget.journal.themeBrightness);
        final visibleThemes = _selectedCat == 'all'
            ? appThemes
            : appThemes.where((t) => t.category == _selectedCat).toList();
        return Scaffold(
          appBar: AppBar(title: const Text('Темы оформления')),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
                  children: [
                  // Вид карточек (все 11 стилей из stylepack.js)
                  Text('Вид карточек (стиль)',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: cs.onSurfaceVariant)),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final sp in stylePackOptions)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text('${sp.icon} ${sp.name}'),
                              selected: widget.journal.stylePack == sp.id,
                              onSelected: (_) =>
                                  widget.journal.setStylePack(sp.id),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Темы оформления (все 47 тем + «Небо» + «Сезон» + режим День/Ночь)
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Тема оформления (${appThemes.length + 1})',
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: cs.onSurfaceVariant),
                        ),
                      ),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(
                            value: 'auto',
                            label: Text('Авто'),
                          ),
                          ButtonSegment(
                            value: 'light',
                            icon: Icon(Icons.light_mode_rounded, size: 16),
                            label: Text('День'),
                          ),
                          ButtonSegment(
                            value: 'dark',
                            icon: Icon(Icons.dark_mode_rounded, size: 16),
                            label: Text('Ночь'),
                          ),
                        ],
                        selected: {widget.journal.themeBrightness},
                        onSelectionChanged: (sel) =>
                            widget.journal.setThemeBrightness(sel.first),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Категории тем
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: const Text('Все'),
                            selected: _selectedCat == 'all',
                            onSelected: (_) =>
                                setState(() => _selectedCat = 'all'),
                          ),
                        ),
                        for (final cat in themeCategories)
                          if (cat.id != 'auto')
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: Text(cat.name),
                                selected: _selectedCat == cat.id,
                                onSelected: (_) =>
                                    setState(() => _selectedCat = cat.id),
                              ),
                            ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Авто-тема «Сезон» (меняется по датам)
                  if (_selectedCat == 'all')
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => widget.journal.setTheme('season'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainer,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: widget.journal.themeId == 'season'
                                  ? cs.primary
                                  : cs.outlineVariant,
                              width:
                                  widget.journal.themeId == 'season' ? 1.6 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Text('🗓', style: TextStyle(fontSize: 24)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Сезон (Авто)',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w800)),
                                    Text(
                                      'Меняется сама по датам: Зима, Весна, Лето, Осень, Новый год, Хэллоуин',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                              color: cs.onSurfaceVariant),
                                    ),
                                  ],
                                ),
                              ),
                              if (widget.journal.themeId == 'season')
                                Icon(Icons.check_circle_rounded,
                                    color: cs.primary),
                            ],
                          ),
                        ),
                      ),
                    ),

                  // Авто-тема «Небо» (7 фаз суток)
                  if (_selectedCat == 'all')
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => widget.journal.setTheme('sky'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainer,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: widget.journal.themeId == 'sky'
                                  ? cs.primary
                                  : cs.outlineVariant,
                              width:
                                  widget.journal.themeId == 'sky' ? 1.6 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Text('🌤', style: TextStyle(fontSize: 24)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Небо (Авто)',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w800)),
                                    Text(
                                      '7 фаз за сутки: рассвет, утро, день, закат, ночь',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                              color: cs.onSurfaceVariant),
                                    ),
                                  ],
                                ),
                              ),
                              if (widget.journal.themeId == 'sky')
                                Icon(Icons.check_circle_rounded,
                                    color: cs.primary),
                            ],
                          ),
                        ),
                      ),
                    ),

                  // Сетка всех 40 тем в 2 колонки (как в веб-версии)
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisExtent: 82,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: visibleThemes.length,
                    itemBuilder: (_, i) {
                      final t = visibleThemes[i];
                      final pal = isDarkPref ? t.dark : t.light;
                      final selected = widget.journal.themeId == t.id;

                      return InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => widget.journal.setTheme(t.id),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: pal.card,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: selected
                                  ? pal.acc
                                  : pal.mute.withOpacity(0.28),
                              width: selected ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: pal.page,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: pal.acc, width: 2),
                                ),
                                child: Text(t.icon,
                                    style: const TextStyle(fontSize: 15)),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      t.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: pal.ink,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    Text(
                                      t.subtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: pal.mute,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (selected)
                                Icon(Icons.check_circle_rounded,
                                    color: pal.acc, size: 18),
                            ],
                          ),
                        ),
                      );
                    },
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
}
