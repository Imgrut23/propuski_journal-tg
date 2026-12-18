import 'dart:io' show Platform;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../data/schedule.dart';
import '../ui/diary_format.dart';
import 'app_settings.dart';

/// Напоминания о начале пар. Планируются на ближайшие дни вперёд и
/// пересоздаются при запуске, возвращении в приложение и смене настроек.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const int _daysAhead = 10;
  static const int _maxCount = 60;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;
  String _lastSig = '';

  Future<void> init() async {
    if (_ready || !Platform.isAndroid) return;
    tzdata.initializeTimeZones();
    // Время пар задано по минскому времени независимо от часового пояса телефона.
    try {
      tz.setLocalLocation(tz.getLocation('Europe/Minsk'));
    } catch (_) {}
    await _plugin.initialize(const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ));
    _ready = true;
  }

  Future<void> _askPermission() async {
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    } catch (_) {}
  }

  /// Пересоздаёт напоминания. [force] игнорирует «ничего не изменилось».
  Future<void> reschedule(Schedule schedule, String group,
      {bool force = false}) async {
    if (!Platform.isAndroid) return;
    try {
      await init();
      if (!_ready || group.isEmpty) return;
      final s = AppSettings.instance;
      final now = tz.TZDateTime.now(tz.local);
      final sig = '$group|${s.notify}|${s.notifyLead}|'
          '${now.year}-${now.month}-${now.day}';
      if (!force && sig == _lastSig) return;
      _lastSig = sig;

      await _plugin.cancelAll();
      if (!s.notify) return;
      await _askPermission();

      final lead = int.tryParse(s.notifyLead) ?? 10;
      var count = 0;
      for (var d = 0; d < _daysAhead && count < _maxCount; d++) {
        final day = DateTime(now.year, now.month, now.day + d);
        final entries = buildDayEntries(schedule, group, day);
        for (var i = 0; i < entries.length && count < _maxCount; i++) {
          final e = entries[i];
          final start = e.start;
          if (start == null) continue;
          final at = tz.TZDateTime(tz.local, day.year, day.month, day.day,
                  start ~/ 60, start % 60)
              .subtract(Duration(minutes: lead));
          if (!at.isAfter(now)) continue;
          await _plugin.zonedSchedule(
            d * 100 + i,
            e.subject,
            notificationBody(e, lead),
            at,
            const NotificationDetails(
              android: AndroidNotificationDetails(
                'lessons',
                'Пары',
                channelDescription: 'Напоминания о начале пар',
                importance: Importance.high,
                priority: Priority.high,
              ),
            ),
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
          );
          count++;
        }
      }
    } catch (_) {
      // Уведомления не критичны: ошибка не должна ломать приложение.
    }
  }
}

/// Текст уведомления: «Через 10 мин · 8:30–9:50 · ауд. 3-403 · Дешук А. В.».
String notificationBody(DayEntry e, int lead) {
  final parts = <String>[
    'Через $lead мин',
    e.rangeLabel,
    if (e.room.isNotEmpty) e.room,
    if (e.teacher.isNotEmpty) e.teacher,
  ];
  var text = parts.join(' · ');
  if (e.isExam && e.unconfirmed) text += ' (время не подтверждено)';
  return text;
}
