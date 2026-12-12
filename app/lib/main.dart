import 'ui/lock_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data/schedule.dart';
import 'services/journal_service.dart';
import 'services/theme_registry.dart';
import 'services/update_service.dart';
import 'ui/home_shell.dart';
import 'ui/login_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ZhurnalApp());
}

class ZhurnalApp extends StatefulWidget {
  const ZhurnalApp({super.key});

  @override
  State<ZhurnalApp> createState() => _ZhurnalAppState();
}

class _ZhurnalAppState extends State<ZhurnalApp> {
  final JournalController _journal = JournalController();
  late Future<Schedule> _scheduleFuture;

  @override
  void initState() {
    super.initState();
    _scheduleFuture = Schedule.load();
    _journal.init();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _journal,
      builder: (context, _) {
        final palette =
            resolveActivePalette(_journal.themeId, _journal.themeBrightness);
        final isDark = palette.isDark;
        SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          systemNavigationBarColor: palette.card,
          systemNavigationBarIconBrightness:
              isDark ? Brightness.light : Brightness.dark,
        ));

        return MaterialApp(
          title: 'Журнал пропусков',
          debugShowCheckedModeBanner: false,
          theme: palette.toThemeData(),
          home: FutureBuilder<Schedule>(
            future: _scheduleFuture,
            builder: (_, snap) {
              if (snap.hasError) {
                return Scaffold(
                  backgroundColor: palette.page,
                  body: Center(child: Text('Не удалось загрузить данные: ${snap.error}')),
                );
              }
              if (!snap.hasData) {
                return Scaffold(
                  backgroundColor: palette.page,
                  body: const Center(child: CircularProgressIndicator()),
                );
              }
              if (!_journal.isAuthenticated) {
                return LoginScreen(
                  schedule: snap.data!,
                  journal: _journal,
                );
              }
              return LockGate(
                child: HomeShell(
                  schedule: snap.data!,
                  journal: _journal,
                  onCheckUpdates: (ctx) =>
                      UpdateService.showUpdateDialogIfAvailable(ctx),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
