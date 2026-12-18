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
        return Scaffold(
            backgroundColor: Colors.transparent,
            body: IndexedStack(
              index: current,
              children: pages,
            ),
            floatingActionButton: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(palette.isDark ? 0.28 : 0.14),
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
              backgroundColor: palette.card,
              foregroundColor: palette.ink,
              shape: CircleBorder(
                  side: BorderSide(color: palette.acc.withOpacity(0.22))),
              onPressed: () {
                tapVibration();
                showMenuSheet(
                  context,
                  journal: widget.journal,
                  onGoTab: (i) => setState(() => _index = i),
                  onDiaryActions: () => _diaryKey.currentState?.openActions(),
                );
              },
              child: const Icon(Icons.menu_rounded),
              ),
            ),
        );
      },
    );
  }
}
