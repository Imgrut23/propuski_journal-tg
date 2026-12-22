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
  WhatsNewEntry('Версия 28 — оформление, календарь и отчёт', [
    'Темы, цвета и стиль карточек собраны на одном экране «Оформление» с образцом.',
    'Новый выбор даты: точки по дням с парами, зачёты выделены красным.',
    'PDF-отчёт: выбор периода, столбцы по кодам отметок и итоги.',
    'В календарь телефона: выбор периода, пар или зачётов и напоминание.',
    'Версия теперь называется просто «28», без номера сборки в конце.',
    'Окно обновления и «Что нового» стали красивее: цветная шапка и карточки.',
    'Вместо крутящегося кружка при загрузке теперь мерцающие заглушки, а пустые разделы объясняют, что делать.',
    'При первом запуске показывается короткое приветствие.',
    'В шапке дневника появился таймер до ближайшего зачёта или экзамена.',
    'Напоминания о парах и зачётах: «Ещё» → «Напоминания». Уведомление приходит за 5, 15, 30 или 60 минут до начала, даже если приложение закрыто.',
  ]),
  WhatsNewEntry('Версия 27.4 — защита базы и исправления', [
    'Приложение подключается к базе с анонимным токеном Firebase, база закрыта от посторонних.',
    'Зачёт больше не дублируется в дневнике: пара и зачёт показываются одной карточкой.',
    'Windows-версия собрана на последнем стабильном Flutter.',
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
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        final text = Theme.of(ctx).textTheme;
        return Dialog(
          clipBehavior: Clip.antiAlias,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440, maxHeight: 620),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(24, 22, 24, 18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [cs.primary, cs.tertiary],
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: cs.onPrimary.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(Icons.auto_awesome, color: cs.onPrimary),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Что нового',
                              style: text.titleLarge?.copyWith(
                                color: cs.onPrimary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (label.isNotEmpty)
                              Text(
                                'Версия $label',
                                style: text.bodyMedium?.copyWith(
                                  color: cs.onPrimary.withOpacity(0.85),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    children: [
                      for (var i = 0; i < entries.length; i++)
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                          decoration: BoxDecoration(
                            color: i == 0
                                ? cs.primaryContainer.withOpacity(0.55)
                                : cs.surfaceContainerHighest
                                    .withOpacity(0.5),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entries[i].title,
                                style: text.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 8),
                              for (final item in entries[i].items)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.only(
                                            top: 2, right: 10),
                                        child: Icon(Icons.check_circle,
                                            size: 16, color: cs.primary),
                                      ),
                                      Expanded(
                                        child: Text(item,
                                            style: text.bodyMedium
                                                ?.copyWith(height: 1.35)),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('Понятно'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
