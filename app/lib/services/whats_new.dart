import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Одна запись «Что нового». Новые записи добавляй В НАЧАЛО списка.
class WhatsNewEntry {
  const WhatsNewEntry(this.title, this.items);
  final String title;
  final List<String> items;
}

const List<WhatsNewEntry> kWhatsNew = [
  WhatsNewEntry('Версия 0.9 — убраны лишние плашки', [
    'Внизу дневника больше нет плашки «Всё отправлено ✓».',
    'После каждого обновления показывается это окно «Что нового».',
    'Открыть его снова можно в «Ещё» → «Что нового».',
  ]),
];

class WhatsNew {
  static const String _key = 'whatsnew:seen';

  /// Показывает окно один раз после установки новой сборки.
  static Future<void> showIfNeeded(BuildContext context) async {
    try {
      final info = await PackageInfo.fromPlatform();
      final current = '${info.version}+${info.buildNumber}';
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getString(_key) == current) return;
      await prefs.setString(_key, current);
      if (!context.mounted) return;
      await show(context, onlyLatest: true);
    } catch (_) {}
  }

  static Future<void> show(BuildContext context,
      {bool onlyLatest = false}) async {
    String label = '';
    try {
      final info = await PackageInfo.fromPlatform();
      label = 'v${info.version}+${info.buildNumber}';
    } catch (_) {}
    if (!context.mounted) return;
    final entries = onlyLatest ? kWhatsNew.take(1).toList() : kWhatsNew;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Что нового'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (label.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    'Установлена сборка $label',
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                ),
              for (final e in entries) ...[
                Text(
                  e.title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                for (final item in e.items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('• $item'),
                  ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Понятно'),
          ),
        ],
      ),
    );
  }
}
