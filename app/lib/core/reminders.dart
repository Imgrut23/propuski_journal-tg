import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../data/schedule.dart';
import '../features/diary/diary_format.dart';
import 'journal_service.dart';

/// Напоминания о парах и зачётах: локальные уведомления без интернета.
/// Расписание берётся из приложения и планируется на ближайшие 14 дней,
/// при каждом запуске и смене настроек или группы планируется заново.
class Reminders extends ChangeNotifier {
  Reminders._();
  static final Reminders instance = Reminders._();

  static const int _daysAhead = 14;
  static const int _maxNotifications = 120;

  bool on = false;

  /// За сколько минут до начала пары.
  int lead = 15;

  /// Напоминать о зачётах и экзаменах.
  bool exams = true;

  /// Вечером накануне (в 20:00) сообщать о завтрашних парах.
  bool evening = false;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;
  Schedule? _schedule;
  JournalController? _journal;
  String _lastGroup = '';

  bool get supported => Platform.isAndroid;

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    on = p.getBool('rem:on') ?? false;
    lead = p.getInt('rem:lead') ?? 15;
    exams = p.getBool('rem:exams') ?? true;
    evening = p.getBool('rem:eve') ?? false;
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('rem:on', on);
    await p.setInt('rem:lead', lead);
    await p.setBool('rem:exams', exams);
    await p.setBool('rem:eve', evening);
  }

  Future<void> _init() async {
    if (_ready || !supported) return;
    tzdata.initializeTimeZones();
    await _plugin.initialize(const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ));
    _ready = true;
  }

  /// Вызывается при запуске: запоминает расписание и следит за сменой группы.
  Future<void> attach(Schedule schedule, JournalController journal) async {
    _schedule = schedule;
    if (_journal == null) {
      _journal = journal;
      _lastGroup = journal.group;
      journal.addListener(() {
        if (journal.group != _lastGroup) {
          _lastGroup = journal.group;
          reschedule();
        }
      });
    }
    try {
      await _load();
      notifyListeners();
      await reschedule();
    } catch (_) {}
  }

  Future<bool> _requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final ok = await android?.requestNotificationsPermission();
    return ok ?? true;
  }

  /// Включает или выключает напоминания. Возвращает false, если нет разрешения.
  Future<bool> setOn(bool v) async {
    if (!supported) return false;
    try {
      await _init();
      if (v && !await _requestPermission()) return false;
      on = v;
      await _save();
      notifyListeners();
      await reschedule();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> setLead(int v) async {
    lead = v;
    await _save();
    notifyListeners();
    await reschedule();
  }

  Future<void> setExams(bool v) async {
    exams = v;
    await _save();
    notifyListeners();
    await reschedule();
  }

  Future<void> setEvening(bool v) async {
    evening = v;
    await _save();
    notifyListeners();
    await reschedule();
  }

  NotificationDetails get _details => const NotificationDetails(
        android: AndroidNotificationDetails(
          'lessons',
          'Пары и зачёты',
          channelDescription: 'Напоминания о парах, зачётах и экзаменах',
          importance: Importance.high,
          priority: Priority.high,
        ),
      );

  Future<void> _plan(int id, DateTime at, String title, String body) async {
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(at, tz.UTC),
      _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Пересоздаёт все уведомления на ближайшие дни.
  Future<void> reschedule() async {
    if (!supported) return;
    try {
      await _init();
      await _plugin.cancelAll();
      final schedule = _schedule;
      final journal = _journal;
      if (!on || schedule == null || journal == null) return;
      final group = journal.group;
      final now = DateTime.now();
      var id = 1;
      for (var i = 0; i <= _daysAhead; i++) {
        if (id > _maxNotifications) break;
        final day = DateTime(now.year, now.month, now.day + i);
        final entries = buildDayEntries(schedule, group, day);
        for (final e in entries) {
          if (id > _maxNotifications) break;
          final start = e.start;
          if (start == null) continue;
          if (e.isExam && !exams) continue;
          final begin = DateTime(day.year, day.month, day.day, start ~/ 60,
              start % 60);
          final at = begin.subtract(Duration(minutes: lead));
          if (!at.isAfter(now)) continue;
          final room = e.room.isNotEmpty ? ' · ${e.room}' : '';
          final title = e.isExam || e.kind == 'Зачёт' || e.kind == 'Экзамен'
              ? '${e.kind.isNotEmpty ? e.kind : 'Зачёт'} через $lead мин'
              : 'Через $lead мин';
          await _plan(id++, at, title,
              '${e.subject}$room · начало в ${fmtMin(start)}');
        }
        if (evening && id <= _maxNotifications) {
          final next = DateTime(day.year, day.month, day.day + 1);
          final tomorrow = buildDayEntries(schedule, group, next);
          final at = DateTime(day.year, day.month, day.day, 20, 0);
          if (tomorrow.isNotEmpty && at.isAfter(now)) {
            final first = tomorrow.first;
            final hasExam = tomorrow.any((e) => e.isExam);
            await _plan(
              id++,
              at,
              hasExam ? 'Завтра зачёт или экзамен' : 'Завтра ${tomorrow.length} ${_pairs(tomorrow.length)}',
              'Первая: ${first.subject}, начало в ${first.startLabel}',
            );
          }
        }
      }
    } catch (_) {}
  }

  String _pairs(int n) {
    final m = n % 10, h = n % 100;
    if (m == 1 && h != 11) return 'пара';
    if (m >= 2 && m <= 4 && (h < 12 || h > 14)) return 'пары';
    return 'пар';
  }
}

/// Окно настроек напоминаний.
Future<void> showRemindersSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => const _RemindersSheet(),
  );
}

class _RemindersSheet extends StatelessWidget {
  const _RemindersSheet();

  @override
  Widget build(BuildContext context) {
    final r = Reminders.instance;
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return AnimatedBuilder(
      animation: r,
      builder: (context, _) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [cs.primary, cs.tertiary],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.notifications_active_outlined,
                        color: cs.onPrimary),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text('Напоминания',
                        style: text.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (!r.supported)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'Напоминания работают в Android-версии приложения.',
                    style: text.bodyMedium,
                  ),
                )
              else ...[
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Напоминать о парах'),
                  subtitle: const Text('Уведомление придёт, даже если приложение закрыто'),
                  value: r.on,
                  onChanged: (v) async {
                    final ok = await r.setOn(v);
                    if (!ok && v && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text(
                              'Разрешите уведомления в настройках телефона')));
                    }
                  },
                ),
                if (r.on) ...[
                  const SizedBox(height: 4),
                  Text('За сколько минут',
                      style: text.bodySmall
                          ?.copyWith(color: cs.onSurfaceVariant)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final m in const [5, 15, 30, 60])
                        ChoiceChip(
                          label: Text('$m'),
                          selected: r.lead == m,
                          onSelected: (_) => r.setLead(m),
                        ),
                    ],
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('О зачётах и экзаменах'),
                    value: r.exams,
                    onChanged: r.setExams,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Накануне вечером'),
                    subtitle: const Text('В 20:00 о завтрашних парах'),
                    value: r.evening,
                    onChanged: r.setEvening,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Телефон может показать уведомление с небольшой задержкой: так экономится заряд.',
                      style: text.bodySmall
                          ?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
