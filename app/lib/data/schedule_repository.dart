import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

import 'schedule.dart';

/// Откуда берётся расписание: копия с сервера на телефоне, а если её нет —
/// то, что вшито в приложение. Свежая версия подтягивается с сайта в фоне.
class ScheduleRepository {
  ScheduleRepository._();
  static final ScheduleRepository instance = ScheduleRepository._();

  static const _base = 'https://imgrut23.github.io/propuski_journal-tg/data';
  static const _minInterval = Duration(hours: 1);

  /// Увеличивается, когда расписание обновилось: экраны перечитывают данные.
  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  Schedule? _schedule;
  String? _current;
  DateTime? _checkedAt;
  bool _busy = false;

  Future<Schedule> load() async {
    Schedule? schedule;
    try {
      final file = await _cacheFile();
      if (await file.exists()) {
        final m = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
        // После обновления приложения вшитые данные могут быть новее копии.
        if (m['app'] == await _appVersion()) {
          final s = m['schedule'] as String;
          final c = m['calendar'] as String;
          schedule = Schedule.parse(s, c);
          _current = '$s\n$c';
        }
      }
    } catch (_) {
      // Испорченная копия не должна мешать запуску.
    }
    if (schedule == null) {
      final s = await rootBundle.loadString('assets/schedule.json');
      final c = await rootBundle.loadString('assets/calendar.json');
      schedule = Schedule.parse(s, c);
      _current = '$s\n$c';
    }
    return _schedule = schedule;
  }

  /// Проверяет сервер. Без сети или при ошибке остаётся прежнее расписание.
  Future<void> refresh({bool force = false}) async {
    final schedule = _schedule;
    if (schedule == null || _busy) return;
    final last = _checkedAt;
    if (!force &&
        last != null &&
        DateTime.now().difference(last) < _minInterval) {
      return;
    }
    _busy = true;
    try {
      final s = await _get('schedule.json');
      final c = await _get('calendar.json');
      _checkedAt = DateTime.now();
      if ('$s\n$c' == _current) return;
      final fresh = Schedule.parse(s, c);
      if (fresh.isEmpty) return;
      schedule.replaceWith(fresh);
      _current = '$s\n$c';
      revision.value++;
      await _save(s, c);
    } catch (_) {
      // Нет сети, 404 или неверный формат — попробуем в следующий раз.
    } finally {
      _busy = false;
    }
  }

  Future<String> _get(String name) async {
    final r = await http
        .get(Uri.parse('$_base/$name'))
        .timeout(const Duration(seconds: 15));
    if (r.statusCode != 200) throw HttpException('HTTP ${r.statusCode}');
    // GitHub Pages не всегда указывает кодировку, поэтому разбираем сами.
    return utf8.decode(r.bodyBytes);
  }

  Future<File> _cacheFile() async => File(
    '${(await getApplicationSupportDirectory()).path}/schedule_cache.json',
  );

  Future<String> _appVersion() async {
    final info = await PackageInfo.fromPlatform();
    return '${info.version}+${info.buildNumber}';
  }

  Future<void> _save(String s, String c) async {
    final file = await _cacheFile();
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsString(
      jsonEncode({'app': await _appVersion(), 'schedule': s, 'calendar': c}),
      flush: true,
    );
    await tmp.rename(file.path);
  }
}
