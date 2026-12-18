import 'app_extras.dart';
import 'package:flutter/material.dart';
import '../data/schedule.dart';
import '../services/app_settings.dart';
import '../services/journal_service.dart';
import '../services/notification_service.dart';
import '../services/theme_registry.dart';
import '../services/whats_new.dart';
import 'codes_screen.dart';
import 'diary_screen.dart';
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

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  int _index = 0;

  void _rescheduleNotifications() => NotificationService.instance
      .reschedule(widget.schedule, widget.journal.group);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _rescheduleNotifications();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    AppSettings.instance.removeListener(_rescheduleNotifications);
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    AppSettings.instance.addListener(_rescheduleNotifications);
    _rescheduleNotifications();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await WhatsNew.showIfNeeded(context);
      if (!mounted) return;
      widget.onCheckUpdates(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.journal,
      builder: (context, _) {
        final palette = resolveActivePalette(
            widget.journal.themeId, widget.journal.themeBrightness);

        final pages = [
          DiaryScreen(schedule: widget.schedule, journal: widget.journal),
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
        return Scaffold(
            backgroundColor: Colors.transparent,
            body: IndexedStack(
              index: current,
              children: pages,
            ),
            bottomNavigationBar: _Dock(
              palette: palette,
              current: current,
              tabs: [
                const _DockTab(0, Icons.calendar_today_rounded, 'Дневник'),
                if (!widget.journal.journalOff)
                  const _DockTab(1, Icons.fact_check_rounded, 'Журнал'),
                const _DockTab(3, Icons.school_rounded, 'Практикум'),
                if (!widget.journal.journalOff)
                  const _DockTab(4, Icons.bar_chart_rounded, 'Часы'),
              ],
              onTab: (i) {
                tapVibration();
                setState(() => _index = i);
              },
              onMenu: () {
                tapVibration();
                showMenuSheet(
                  context,
                  journal: widget.journal,
                  schedule: widget.schedule,
                  onGoTab: (i) => setState(() => _index = i),
                );
              },
            ),
        );
      },
    );
  }
}

class _DockTab {
  const _DockTab(this.index, this.icon, this.label);
  final int index;
  final IconData icon;
  final String label;
}

/// Нижняя панель как на сайте: вкладки в «пилюле» и одна кнопка-меню справа.
class _Dock extends StatelessWidget {
  const _Dock({
    required this.palette,
    required this.current,
    required this.tabs,
    required this.onTab,
    required this.onMenu,
  });

  final ThemePalette palette;
  final int current;
  final List<_DockTab> tabs;
  final ValueChanged<int> onTab;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewPadding.bottom;
    final line = palette.acc.withOpacity(0.18);

    Widget tabBtn(_DockTab t) {
      final on = t.index == current;
      return Expanded(
        child: Semantics(
          button: true,
          selected: on,
          label: t.label,
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () => onTab(t.index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              height: 46,
              decoration: BoxDecoration(
                color: on ? palette.acc : Colors.transparent,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Icon(t.icon,
                  size: 24, color: on ? palette.onAcc : palette.mute),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(12, 0, 12, 10 + bottom),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Container(
            height: 58,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: palette.card,
              borderRadius: BorderRadius.circular(29),
              border: Border.all(color: line),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(palette.isDark ? 0.32 : 0.14),
                  blurRadius: 18,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                for (final t in tabs) tabBtn(t),
                const SizedBox(width: 4),
                Tooltip(
                  message: 'Меню',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: onMenu,
                    child: Container(
                      width: 52,
                      height: 46,
                      decoration: BoxDecoration(
                        color: palette.acc.withOpacity(0.11),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Icon(Icons.menu_rounded,
                          size: 26, color: palette.ink),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
