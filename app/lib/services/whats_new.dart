import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_settings.dart';

/// Одна запись «Что нового». Новые записи добавляй В НАЧАЛО списка.
class WhatsNewEntry {
  const WhatsNewEntry(this.title, this.items);
  final String title;
  final List<String> items;
}

const List<WhatsNewEntry> kWhatsNew = [
  WhatsNewEntry('Версия 27.5 — напоминания о парах', [
    'Перед началом каждой пары приходит уведомление: название, время, аудитория.',
    'В «Настройках» можно включить или выключить напоминания и выбрать, за сколько минут (5, 10, 15, 30).',
    'Зачёты и экзамены тоже напоминаются. Время в уведомлениях по Минску.',
  ]),
  WhatsNewEntry('Версия 27.4 — нижняя панель и новое меню', [
    'Внизу появилась панель вкладок с одной кнопкой-меню справа, как на сайте.',
    'Меню переделано: плитки в две колонки, имя пользователя, кнопка «✕».',
    'Все пары дня остаются в списке по порядку; приглушаются только закончившиеся.',
    'Убрана лишняя круглая кнопка «+» в дневнике: дата, зачёты и экзамены, отчёт PDF и календарь теперь в меню.',
  ]),
  WhatsNewEntry('Версия 27.3 — настройки и меню как на сайте', [
    'Кнопка-меню с плитками: настройки, обозначения, отсутствующие сегодня, инфо и лог.',
    'Окно «Настройки»: биометрия с задержкой блокировки, тема Авто/Светлая/Тёмная, плавность, вибрация, OLED-чёрный, отчёт, сброс.',
    'Темы и вид карточек вынесены на отдельную страницу.',
    'Тема, вид карточек, вибрация, OLED и «Только дневник» общие с сайтом: меняете в одном месте, в другом применяется само.',
  ]),
  WhatsNewEntry('Версия 0.20 — биометрия и список студентов', [
    'В «Ещё» появился вход по биометрии.',
    'Админ может менять список студентов и обнулять пропуски одного.',
  ]),
  WhatsNewEntry('Версия 0.19 — временный староста', [
    'Админ может назначить временного старосту на 2, 8, 24 или 72 часа.',
  ]),
  WhatsNewEntry('Версия 0.18 — вибрация и «О дневнике»', [
    'В «Ещё» появились вибрация, версия и отчёт об ошибке.',
  ]),
  WhatsNewEntry('Версия 0.17 — настройки админа', [
    'В «Ещё» появились лимит отметок в день и права ЦКВР.',
  ]),
  WhatsNewEntry('Версия 0.16 — выключение журнала', [
    'Если журнал выключен, вкладки «Журнал» и «Часы» скрыты, как на сайте.',
    'В «Ещё» появилась настройка «Только дневник».',
  ]),
  WhatsNewEntry('Версия 0.15 — отчёт в PDF', [
    'В меню дневника появился отчёт по пропускам в PDF.',
  ]),
  WhatsNewEntry('Версия 0.14 — расписание в календарь', [
    'В меню дневника появилось «Расписание в календарь».',
  ]),
  WhatsNewEntry('Версия 0.13 — перекличка', [
    'В «Журнале» у старосты появилась кнопка переклички.',
  ]),
  WhatsNewEntry('Версия 0.12 — шапка как на сайте', [
    'Шапка дневника стала компактной карточкой с лентой дней.',
    'Выбор даты: долгое нажатие на «Сегодня».',
  ]),
  WhatsNewEntry('Версия 0.11 — материалы к парам', [
    'Под парами появились полоски с планом лекции и вопросами.',
    'Нажмите на полоску, чтобы открыть список.',
  ]),
  WhatsNewEntry('Версия 0.10 — дневник как на сайте', [
    'Большая карточка дня теперь есть на любой день с парами.',
    'Карточки пар стали компактнее.',
    'Прошедшие пары показываются ниже, в разделе «Было».',
  ]),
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
      label = prettyVersion(info.version);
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
