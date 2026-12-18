import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../services/app_settings.dart';
import '../services/journal_service.dart';

/// Вибрация при нажатиях, по умолчанию включена, как на сайте.
Future<void> tapVibration() async {
  if (AppSettings.instance.vib) await HapticFeedback.selectionClick();
}

/// Технический отчёт без отметок и имён (кнопка «Скопировать отчёт»).
Future<String> buildErrorReport(JournalController journal) async {
  final info = await PackageInfo.fromPlatform();
  final s = AppSettings.instance;
  return 'Версия: ${prettyVersion(info.version)} (сборка ${info.buildNumber})\n'
      'Группа: ${journal.group}\n'
      'Система: ${Platform.operatingSystem} ${Platform.operatingSystemVersion}\n'
      'Тема: ${journal.themeId} / ${journal.themeBrightness} / ${journal.stylePack}\n'
      'Плавность: ${s.perf}, OLED: ${s.oled ? "вкл" : "выкл"}, '
      'вибрация: ${s.vib ? "вкл" : "выкл"}, биометрия: ${s.bio ? "вкл" : "выкл"}';
}

/// Команды из меню в экран дневника: 'date' (выбрать дату), 'exams' (зачёты и экзамены).
final ValueNotifier<String?> diaryCommand = ValueNotifier<String?>(null);
