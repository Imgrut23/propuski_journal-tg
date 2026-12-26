import '../settings/app_extras.dart';

import 'package:flutter/material.dart';

import '../../data/schedule.dart';
import '../../core/journal_service.dart';
import '../../core/theme/claude_snow.dart';
import '../../core/theme/ice_surface.dart';
import '../../core/theme/snow_card.dart';
import '../../core/theme/theme_registry.dart';
import '../../core/reminders.dart';
import '../../core/whats_new.dart';
import '../../shared/ui_kit.dart';
import '../codes/codes_screen.dart';
import '../diary/diary_screen.dart';
import '../hours/hours_screen.dart';
import '../lectures/lectures_screen.dart';
import '../settings/settings_sheet.dart';
import '../journal/journal_screen.dart';
import '../practice/practice_screen.dart';
import '../settings/settings_screen.dart';
import '../journal/stats_screen.dart';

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
  bool _matOpen = false; // раскрыты «Материалы»
  final _diaryKey = GlobalKey<DiaryScreenState>();

  // Страницы создаются один раз: каждая сама слушает журнал, поэтому
  // пересоздавать их при каждом уведомлении не нужно.
  late final List<Widget> _pages = [
    DiaryScreen(
      key: _diaryKey,
      schedule: widget.schedule,
      journal: widget.journal,
    ),
    JournalScreen(journal: widget.journal),
    StatsScreen(journal: widget.journal),
    SettingsScreen(schedule: widget.schedule, journal: widget.journal),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      Reminders.instance.attach(widget.schedule, widget.journal);
      await Onboarding.showIfNeeded(context);
      if (!mounted) return;
      await WhatsNew.showIfNeeded(context);
      if (!mounted) return;
      widget.onCheckUpdates(context);
    });
  }

  void _closeMenu() {
    if (_menuOpen) {
      setState(() {
        _menuOpen = false;
        _matOpen = false;
      });
    }
  }

  /// Выполнить действие и закрыть меню.
  VoidCallback _act(VoidCallback a) => () {
    tapVibration();
    setState(() {
      _menuOpen = false;
      _matOpen = false;
    });
    a();
  };

  void _go(int i) => setState(() => _index = i);

  /// Остальные действия: раньше были в меню, теперь лежат в «Настройках».
  List<SettingsAction> _moreActions(BuildContext context) {
    final j = widget.journal;
    final off = j.journalOff && !j.isGuest;
    return [
      if (j.isSuperAdmin) SettingsAction('🛠', 'Сервис', () => _go(3)),
      SettingsAction('🗓', 'Даты и экзамены', () {
        _go(0);
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _diaryKey.currentState?.openActions(),
        );
      }),
      if (!off && j.isHead)
        SettingsAction('⏱', 'Внести часы', () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => HoursScreen(journal: j)),
          );
        }),
    ];
  }

  List<_Pill> _items(BuildContext context) {
    final j = widget.journal;
    return [
      _Pill(
        '⚙️',
        'Настройки',
        _act(() => showSettingsSheet(context, j,
            actions: _moreActions(context), schedule: widget.schedule)),
      ),
      _Pill(
        '📚',
        'Материалы',
        () {
          tapVibration();
          setState(() => _matOpen = !_matOpen);
        },
        subs: _matOpen
            ? [
                _Pill(
                  '⚖️',
                  'Кодексы',
                  _act(() {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => CodesScreen(journal: j),
                      ),
                    );
                  }),
                  round: true,
                ),
                _Pill(
                  '📝',
                  'Практикумы',
                  _act(() {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => PracticeScreen(journal: j),
                      ),
                    );
                  }),
                  round: true,
                ),
                _Pill(
                  '📊',
                  'Лекции',
                  _act(() {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => LecturesScreen(journal: j),
                      ),
                    );
                  }),
                  round: true,
                ),
              ]
            : null,
      ),
    ];
  }

  Widget _pill(_Pill it, ThemePalette pal, Color line) {
    final subs = it.subs;
    if (subs == null) return _pillBody(it, pal, line);
    // Подпилюли раскрываются слева от «Материалы», как на сайте.
    return Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < subs.length; i++)
          TweenAnimationBuilder<double>(
            key: ValueKey('sub$i${subs[i].label}'),
            tween: Tween(begin: 0, end: 1),
            duration: Duration(milliseconds: 160 + 50 * i),
            curve: Curves.easeOutCubic,
            builder: (_, v, child) => Opacity(
              opacity: v,
              child: Transform.translate(
                offset: Offset(18 * (1 - v), 0),
                child: child,
              ),
            ),
            child: _pillBody(subs[i], pal, line),
          ),
        _pillBody(it, pal, line),
      ],
    );
  }

  Widget _pillBody(_Pill it, ThemePalette pal, Color line) {
    if (it.round) {
      return Tooltip(
        message: it.label,
        child: Material(
          color: pal.card,
          shape: CircleBorder(side: BorderSide(color: line)),
          elevation: 6,
          shadowColor: Colors.black54,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: it.onTap,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: Text(it.icon, style: const TextStyle(fontSize: 22)),
              ),
            ),
          ),
        ),
      );
    }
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
              Text(
                it.label,
                style: TextStyle(
                  color: fg,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 12),
              Text(it.icon, style: const TextStyle(fontSize: 20)),
            ],
          ),
        ),
      ),
    );
  }

  /// Сугроб на нижней панели (кроме темы со своим снегом).
  Widget _snowOnBar(BuildContext context, Widget bar) =>
      NewYearScope.of(context)
          ? bar
          : SnowCap(seed: 7, inset: 4, child: bar);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.journal,
      builder: (context, _) {
        final palette = resolveActivePalette(
          widget.journal.themeId,
          widget.journal.themeBrightness,
        );

        final pages = _pages;

        final visible = widget.journal.journalOff
            ? const [0, 3]
            : const [0, 1, 2, 3];
        final current = visible.contains(_index) ? _index : 0;

        // Фон (градиент, блики, солнце/луна) рисует ThemeBackdrop в main.dart.
        final line = palette.mute.withOpacity(0.28);
        final items = _items(context);
        const navLabels = {0: 'Дневник', 1: 'Журнал', 2: 'Часы'};
        const navIcons = {0: '📅', 1: '✅', 2: '📊'};
        final navTabs = widget.journal.journalOff
            ? const <int>[]
            : const [0, 1, 2];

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
                          offset: _menuOpen
                              ? Offset.zero
                              : const Offset(0, 0.15),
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
          bottomNavigationBar: navTabs.isEmpty
              ? null
              : _snowOnBar(
                  context,
                  isIceTheme(widget.journal.themeId)
                  ? IceTabBar(
                      palette: palette,
                      tabs: [
                        for (final t in navTabs)
                          IceTab(navIcons[t]!, navLabels[t]!),
                      ],
                      selected: () {
                        final k = navTabs.indexOf(current);
                        return k >= 0 ? k : 0;
                      }(),
                      onSelected: (k) {
                        tapVibration();
                        _closeMenu();
                        _go(navTabs[k]);
                      },
                    )
                  : NavigationBar(
                  backgroundColor: palette.card,
                  indicatorColor: palette.acc.withOpacity(0.2),
                  selectedIndex: () {
                    final k = navTabs.indexOf(current);
                    return k >= 0 ? k : 0;
                  }(),
                  onDestinationSelected: (k) {
                    tapVibration();
                    _closeMenu();
                    _go(navTabs[k]);
                  },
                  destinations: [
                    for (final t in navTabs)
                      NavigationDestination(
                        icon: Text(
                          navIcons[t]!,
                          style: const TextStyle(fontSize: 20),
                        ),
                        label: navLabels[t]!,
                      ),
                  ],
                )),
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
                side: BorderSide(color: palette.acc.withOpacity(0.22)),
              ),
              onPressed: () {
                tapVibration();
                setState(() => _menuOpen = !_menuOpen);
              },
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: Icon(
                  _menuOpen ? Icons.close_rounded : Icons.menu_rounded,
                  key: ValueKey(_menuOpen),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Pill {
  const _Pill(
    this.icon,
    this.label,
    this.onTap, {
    this.danger = false,
    this.subs,
    this.round = false,
  });
  final String icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;
  final List<_Pill>? subs;
  final bool round;
}
