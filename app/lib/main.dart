import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;
import 'core/fb_auth.dart';
import 'data/schedule.dart';
import 'data/schedule_repository.dart';
import 'features/diary/widget_sync.dart';
import 'core/reminders.dart';
import 'core/app_settings.dart';
import 'core/journal_service.dart';
import 'core/prefs_sync.dart';
import 'core/theme/theme_registry.dart';
import 'core/update_service.dart';
import 'features/home/home_shell.dart';
import 'core/theme/theme_backdrop.dart';
import 'shared/ui_kit.dart';

void main() {
  // Все http-запросы к базе получают анонимный токен Firebase (см. core/fb_auth.dart)
  http.runWithClient(() {
    WidgetsFlutterBinding.ensureInitialized();
    runApp(const ZhurnalApp());
  }, () => FbAuthClient());
}

class ZhurnalApp extends StatefulWidget {
  const ZhurnalApp({super.key});

  @override
  State<ZhurnalApp> createState() => _ZhurnalAppState();
}

class _ZhurnalAppState extends State<ZhurnalApp> with WidgetsBindingObserver {
  final JournalController _journal = JournalController();
  late Future<Schedule> _scheduleFuture;

  @override
  void initState() {
    super.initState();
    _scheduleFuture = ScheduleRepository.instance.load();
    ScheduleRepository.instance.revision.addListener(_onScheduleChanged);
    _journal.addListener(_onJournalChanged);
    _journal.init().then((_) => _startSchedule());
    AppSettings.instance.load();
    PrefsSync.instance.attach(_journal);
    WidgetsBinding.instance.addObserver(this);
  }

  // При возвращении в приложение подтягиваем настройки, изменённые на сайте.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      PrefsSync.instance.refresh();
      ScheduleRepository.instance.refresh();
      _syncWidget();
    }
  }

  Schedule? _schedule;
  String? _widgetGroup;

  Future<void> _startSchedule() async {
    try {
      _schedule = await _scheduleFuture;
    } catch (_) {
      return; // ошибку загрузки показывает FutureBuilder
    }
    _syncWidget();
    ScheduleRepository.instance.refresh();
  }

  void _syncWidget() {
    final schedule = _schedule;
    if (schedule == null) return;
    _widgetGroup = _journal.group;
    updateHomeWidget(schedule, _journal.group);
  }

  void _onJournalChanged() {
    if (_journal.group != _widgetGroup) _syncWidget();
  }

  void _onScheduleChanged() {
    _syncWidget();
    Reminders.instance.reschedule();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    ScheduleRepository.instance.revision.removeListener(_onScheduleChanged);
    _journal.removeListener(_onJournalChanged);
    super.dispose();
  }

  // Режим темы «Авто» следует за системной светлой/тёмной темой.
  @override
  void didChangePlatformBrightness() {
    if (_journal.themeBrightness == 'auto') setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_journal, AppSettings.instance]),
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

        // «Плавность: Экономный» отключает анимации.
        final lowPerf = AppSettings.instance.perf == 'low';
        return MaterialApp(
          title: 'Журнал пропусков',
          debugShowCheckedModeBanner: false,
          locale: const Locale('ru'),
          supportedLocales: const [Locale('ru')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: palette.toThemeData(),
          themeAnimationDuration:
              lowPerf ? Duration.zero : const Duration(milliseconds: 200),
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            return MediaQuery(
              data: mq.copyWith(
                  disableAnimations: lowPerf || mq.disableAnimations),
              child: ThemeBackdrop(
                palette: palette,
                themeId: _journal.themeId,
                // На ПК держим «телефонную» ширину по центру, чтобы вёрстка не растягивалась.
                child: (Platform.isWindows || Platform.isLinux || Platform.isMacOS)
                    ? Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 560),
                          child: child ?? const SizedBox.shrink(),
                        ),
                      )
                    : (child ?? const SizedBox.shrink()),
              ),
            );
          },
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
                  body: SkeletonList(base: palette.card),
                );
              }
              return HomeShell(
                  schedule: snap.data!,
                  journal: _journal,
                  onCheckUpdates: (ctx) =>
                      UpdateService.showUpdateDialogIfAvailable(ctx),
                );
            },
          ),
        );
      },
    );
  }
}
