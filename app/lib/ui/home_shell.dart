import 'app_extras.dart';
import 'package:flutter/material.dart';
import '../data/schedule.dart';
import '../services/journal_service.dart';
import '../services/theme_registry.dart';
import '../services/whats_new.dart';
import 'codes_screen.dart';
import 'diary_screen.dart';
import 'hours_screen.dart';
import 'lectures_screen.dart';
import 'settings_sheet.dart';
import 'journal_screen.dart';
import 'menu_sheet.dart';
import 'practice_screen.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.schedule,
    required this.journal,
    required this.onCheckUpdates,
  });

  final Schedule schedule;
  final JournalController journal;
  final Future<void> Function(BuildContext) onCheckUpdates;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  bool _menuOpen = false;
  final _diaryKey = GlobalKey<DiaryScreenState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await WhatsNew.showIfNeeded(context);
      if (!mounted) return;
      widget.onCheckUpdates(context);
    });
  }


  void _closeMenu() {
    if (_menuOpen) setState(() => _menuOpen = false);
  }

  /// Выполнить действие и закрыть меню.
  VoidCallback _act(VoidCallback a) => () {
        tapVibration();
        setState(() => _menuOpen = false);
        a();
      };

  void _go(int i) => setState(() => _index = i);

  List<_Pill> _items(BuildContext context) {
    final j = widget.journal;
    return [
      _Pill('⚙️', 'Настройки', _act(() => showSettingsSheet(context, j))),
      _Pill('📚', 'Материалы', _act(() => _showMaterials(context))),
      _Pill('🚪', j.isGuest ? 'Войти' : 'Выйти', _act(j.logout),
          danger: true),
    ];
  }

  /// «Ещё»: всё, что не поместилось в нижнюю панель.
  Future<void> _showMore(BuildContext context) {
    final j = widget.journal;
    final off = j.journalOff && !j.isGuest;
    Widget row(String icon, String label, VoidCallback f) => ListTile(
          leading: Text(icon, style: const TextStyle(fontSize: 22)),
          title: Text(label),
          onTap: () {
            Navigator.of(context).pop();
            f();
          },
        );
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (j.isSuperAdmin) row('🛠', 'Сервис', () => _go(5)),
              row('ℹ️', 'Инфо и лог', () => showInfoSheet(context, j)),
              row('🗓', 'Дата, PDF, календарь', () {
                _go(0);
                WidgetsBinding.instance.addPostFrameCallback(
                    (_) => _diaryKey.currentState?.openActions());
              }),
              if (!off && j.isHead)
                row('⏱', 'Внести часы', () {
                  Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => HoursScreen(journal: j)));
                }),
              if (!off)
                row('🙋', 'Отсутствующие сегодня',
                    () => showAbsentToday(context, j)),
              row('❓', 'Обозначения', () => showLegend(context)),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showMaterials(BuildContext context) {
    final j = widget.journal;
    Widget row(String icon, String label, VoidCallback f) => ListTile(
          leading: Text(icon, style: const TextStyle(fontSize: 22)),
          title: Text(label),
          onTap: () {
            Navigator.of(context).pop();
            f();
          },
        );
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            row('📖', 'Лекции', () {
              Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => LecturesScreen(journal: j)));
            }),
            row('🎓', 'Практикум', () => _go(3)),
            row('📚', 'Кодексы', () => _go(2)),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _pill(_Pill it, ThemePalette pal, Color line) {
    final bg = it.danger
        ? Color.alphaBlend(Colors.red.withOpacity(0.16), pal.card)
        : pal.card;
    final fg = it.danger ? const Color(0xFFFF9A8A) : pal.ink;
    return Material(
      color: bg,
      shape: StadiumBorder(side: BorderSide(color: line)),
      elevation: 6,
      shadowColor: Colors.black54,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: it.onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 13, 18, 13),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(it.label,
                  style: TextStyle(
                      color: fg, fontWeight: FontWeight.w800, fontSize: 14)),
              const SizedBox(width: 12),
              Text(it.icon, style: const TextStyle(fontSize: 20)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.journal,
      builder: (context, _) {
        final palette = resolveActivePalette(
            widget.journal.themeId, widget.journal.themeBrightness);

        final pages = [
          DiaryScreen(
              key: _diaryKey,
              schedule: widget.schedule,
              journal: widget.journal),
          JournalScreen(journal: widget.journal),
          const CodesScreen(),
          const PracticeScreen(),
          StatsScreen(journal: widget.journal),
          SettingsScreen(schedule: widget.schedule, journal: widget.journal),
        ];

        final visible = widget.journal.journalOff
            ? const [0, 2, 3, 5]
            : const [0, 1, 2, 3, 4, 5];
        final current = visible.contains(_index) ? _index : 0;

        // Фон (градиент, блики, солнце/луна) рисует ThemeBackdrop в main.dart.
        final line = palette.mute.withOpacity(0.28);
        final items = _items(context);
        const navLabels = {0: 'Дневник', 1: 'Журнал', 4: 'Часы'};
        const navIcons = {0: '📅', 1: '✅', 4: '📊'};
        final navTabs = widget.journal.journalOff
            ? const [0]
            : const [0, 1, 4];

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: Stack(
            children: [
              IndexedStack(index: current, children: pages),
              // Затемнение: тап вне меню закрывает его.
              Positioned.fill(
                child: IgnorePointer(
                  ignoring: !_menuOpen,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _closeMenu,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 180),
                      opacity: _menuOpen ? 1 : 0,
                      child: const ColoredBox(color: Color(0x73000000)),
                    ),
                  ),
                ),
              ),
              // Плавающие «пилюли», как на сайте: над кнопкой, справа.
              Positioned(
                right: 16,
                left: 16,
                top: 0,
                bottom: 16 + 56 + 12,
                child: SafeArea(
                  child: IgnorePointer(
                    ignoring: !_menuOpen,
                    child: Align(
                      alignment: Alignment.bottomRight,
                      child: SingleChildScrollView(
                        reverse: true,
                        child: AnimatedSlide(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOutCubic,
                          offset: _menuOpen ? Offset.zero : const Offset(0, 0.15),
                          child: AnimatedOpacity(
                            duration: const Duration(milliseconds: 180),
                            opacity: _menuOpen ? 1 : 0,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                for (final it in items)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 10),
                                    child: _pill(it, palette, line),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            backgroundColor: palette.card,
            indicatorColor: palette.acc.withOpacity(0.2),
            selectedIndex: () {
              final k = navTabs.indexOf(current);
              return k >= 0 ? k : navTabs.length;
            }(),
            onDestinationSelected: (k) {
              tapVibration();
              _closeMenu();
              if (k < navTabs.length) {
                _go(navTabs[k]);
              } else {
                _showMore(context);
              }
            },
            destinations: [
              for (final t in navTabs)
                NavigationDestination(
                  icon: Text(navIcons[t]!, style: const TextStyle(fontSize: 20)),
                  label: navLabels[t]!,
                ),
              const NavigationDestination(
                  icon: Icon(Icons.more_horiz_rounded), label: 'Ещё'),
            ],
          ),
          floatingActionButton: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _menuOpen
                      ? palette.acc.withOpacity(0.45)
                      : Colors.black.withOpacity(palette.isDark ? 0.28 : 0.14),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: FloatingActionButton(
              heroTag: 'menuFab',
              tooltip: 'Меню',
              elevation: 0,
              focusElevation: 0,
              hoverElevation: 0,
              highlightElevation: 0,
              backgroundColor: _menuOpen ? palette.acc : palette.card,
              foregroundColor: _menuOpen ? palette.card : palette.ink,
              shape: CircleBorder(
                  side: BorderSide(color: palette.acc.withOpacity(0.22))),
              onPressed: () {
                tapVibration();
                setState(() => _menuOpen = !_menuOpen);
              },
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: Icon(
                    _menuOpen ? Icons.close_rounded : Icons.menu_rounded,
                    key: ValueKey(_menuOpen)),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Pill {
  const _Pill(this.icon, this.label, this.onTap, {this.danger = false});
  final String icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;
}
