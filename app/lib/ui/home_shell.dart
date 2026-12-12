import 'app_extras.dart';
import 'package:flutter/material.dart';
import '../data/schedule.dart';
import '../services/journal_service.dart';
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

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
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

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [palette.bg1, palette.bg2, palette.bg3],
            ),
          ),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: IndexedStack(
              index: current,
              children: pages,
            ),
            floatingActionButton: FloatingActionButton(
              heroTag: 'menuFab',
              tooltip: 'Меню',
              backgroundColor: palette.acc,
              foregroundColor:
                  palette.acc.computeLuminance() > 0.5 ? Colors.black : Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              onPressed: () {
                tapVibration();
                showMenuSheet(
                  context,
                  journal: widget.journal,
                  onGoTab: (i) => setState(() => _index = i),
                );
              },
              child: const Icon(Icons.menu_rounded),
            ),
            bottomNavigationBar: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              child: Container(
                decoration: BoxDecoration(
                  color: palette.card.withOpacity(0.94),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: palette.mute.withOpacity(0.22)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(palette.isDark ? 0.35 : 0.08),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: NavigationBar(
                    height: 64,
                    selectedIndex: visible.indexOf(current),
                    labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                    onDestinationSelected: (i) {
                      tapVibration();
                      setState(() => _index = visible[i]);
                    },
                    destinations: [
                      for (final i in visible) const [
                      NavigationDestination(
                        icon: Icon(Icons.calendar_today_outlined),
                        selectedIcon: Icon(Icons.calendar_today_rounded),
                        label: 'Дневник',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.fact_check_outlined),
                        selectedIcon: Icon(Icons.fact_check_rounded),
                        label: 'Журнал',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.gavel_outlined),
                        selectedIcon: Icon(Icons.gavel_rounded),
                        label: 'Кодексы',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.school_outlined),
                        selectedIcon: Icon(Icons.school_rounded),
                        label: 'Практикум',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.bar_chart_outlined),
                        selectedIcon: Icon(Icons.bar_chart_rounded),
                        label: 'Часы',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.tune_outlined),
                        selectedIcon: Icon(Icons.tune_rounded),
                        label: 'Ещё',
                      ),
                    ][i],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
