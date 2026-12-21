import 'package:flutter/material.dart';
import '../../core/journal_service.dart';
import '../../core/theme/theme_registry.dart';
import '../../core/whats_new.dart';
import '../hours/hours_screen.dart';
import '../lectures/lectures_screen.dart';
import '../settings/settings_sheet.dart';

/// Меню с плитками, как кнопка-меню на сайте.
Future<void> showMenuSheet(
  BuildContext context, {
  required JournalController journal,
  required void Function(int tab) onGoTab,
  VoidCallback? onDiaryActions,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black45,
    builder: (sheetCtx) {
      final pal =
          resolveActivePalette(journal.themeId, journal.themeBrightness);
      final line = pal.mute.withOpacity(0.28);
      final off = journal.journalOff && !journal.isGuest;

      // Сначала закрываем меню, потом открываем нужное окно.
      void run(void Function() action) {
        Navigator.of(sheetCtx).pop();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) action();
        });
      }

      final tiles = <_Tile>[
        if (journal.isSuperAdmin)
          _Tile('🛠', 'Сервис', () => run(() => onGoTab(5))),
        _Tile('ℹ️', 'Инфо и лог',
            () => run(() => showInfoSheet(context, journal))),
        _Tile('⚙️', 'Настройки',
            () => run(() => showSettingsSheet(context, journal))),
        _Tile('📅', 'Дневник', () => run(() => onGoTab(0))),
        if (onDiaryActions != null)
          _Tile('🗓', 'Дата, PDF, календарь',
              () => run(() {
                    onGoTab(0);
                    onDiaryActions();
                  })),
        if (!off) _Tile('✅', 'Журнал', () => run(() => onGoTab(1))),
        _Tile('🎓', 'Практикум', () => run(() => onGoTab(3))),
        _Tile(
            '📖',
            'Лекции',
            () => run(() => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => LecturesScreen(journal: journal))))),
        if (!off) _Tile('📊', 'Часы', () => run(() => onGoTab(4))),
        if (!off && journal.isHead)
          _Tile(
              '⏱',
              'Внести часы',
              () => run(() => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => HoursScreen(journal: journal))))),
        if (!off)
          _Tile('🙋', 'Отсутствующие сегодня',
              () => run(() => showAbsentToday(context, journal))),
        _Tile('❓', 'Обозначения', () => run(() => showLegend(context))),
        _Tile('📚', 'Кодексы', () => run(() => onGoTab(2))),
      ];

      Widget tile(_Tile t) => Material(
            color: pal.soft,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: t.onTap,
              child: Container(
                height: 78,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: line),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(t.icon, style: const TextStyle(fontSize: 24)),
                    const SizedBox(height: 4),
                    Text(
                      t.label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: pal.ink, fontSize: 12.5, height: 1.15),
                    ),
                  ],
                ),
              ),
            ),
          );

      return Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 520),
          decoration: BoxDecoration(
            color: pal.card,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 40)],
          ),
          padding: EdgeInsets.fromLTRB(
              14, 16, 14, 16 + MediaQuery.of(context).viewPadding.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(2, 0, 2, 10),
                child: Text('Журнал пропусков',
                    style: TextStyle(
                        color: pal.ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w800)),
              ),
              GridView.count(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.15,
                children: [for (final t in tiles) tile(t)],
              ),
              const SizedBox(height: 8),
              Material(
                color: pal.soft,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => run(journal.logout),
                  child: Container(
                    height: 50,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: line),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('🚪', style: TextStyle(fontSize: 18)),
                        const SizedBox(width: 10),
                        Text(journal.isGuest ? 'Войти' : 'Выйти',
                            style: TextStyle(
                                color: Colors.red.shade400,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _Tile {
  const _Tile(this.icon, this.label, this.onTap);
  final String icon;
  final String label;
  final VoidCallback onTap;
}

/// «Обозначения»: расшифровка кодов отметок, те же, что на сайте.
Future<void> showLegend(BuildContext context) {
  const items = [
    ['Б', 'болезнь'],
    ['УП', 'уважительная, по заявлению'],
    ['ПН', 'неизвестна, прогул'],
    ['Н', 'меня не будет, не в часы'],
    ['СБ', 'спортивные сборы'],
    ['ОМ', 'общественные мероприятия'],
    ['Ц', 'ЦКВР (только уполномоченные)'],
    ['ПР', 'присутствовал, не пропуск'],
  ];
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Обозначения'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final i in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Text.rich(TextSpan(children: [
                TextSpan(
                    text: '${i[0]}  ',
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                TextSpan(text: i[1]),
              ])),
            ),
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Закрыть')),
      ],
    ),
  );
}

/// «Отсутствующие сегодня»: у кого на рабочую дату есть отметка, кроме «ПР».
Future<void> showAbsentToday(BuildContext context, JournalController journal) {
  final date = JournalController.workDateTime();
  final rows = <MapEntry<String, String>>[];
  for (final s in journal.students) {
    final codes = journal
        .getMark(date, s)
        .pairs
        .where((p) => p.isNotEmpty && p != 'ПР')
        .toSet()
        .toList();
    if (codes.isNotEmpty) rows.add(MapEntry(s, codes.join(', ')));
  }
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Отсутствующие сегодня'),
      content: SizedBox(
        width: double.maxFinite,
        child: rows.isEmpty
            ? const Text('Сегодня отметок нет.')
            : ListView(
                shrinkWrap: true,
                children: [
                  for (final r in rows)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(r.key),
                      trailing: Text(r.value,
                          style:
                              const TextStyle(fontWeight: FontWeight.w800)),
                    ),
                ],
              ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Закрыть')),
      ],
    ),
  );
}

/// «Инфо и лог»: вкладки «Лог» (для старост) и «Что нового».
Future<void> showInfoSheet(BuildContext context, JournalController journal) {
  final canLog = journal.isHead && !journal.journalOff;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      var tab = canLog ? 'log' : 'new';
      return StatefulBuilder(
        builder: (ctx, setSt) {
          final logs = journal.logs;
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.72,
            maxChildSize: 0.92,
            builder: (_, scroll) => ListView(
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
              children: [
                if (canLog)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'log', label: Text('Лог')),
                        ButtonSegment(value: 'new', label: Text('Что нового')),
                      ],
                      selected: {tab},
                      onSelectionChanged: (s) => setSt(() => tab = s.first),
                    ),
                  ),
                if (tab == 'log') ...[
                  if (logs.isEmpty) const Text('Лог действий пуст'),
                  for (final item in logs)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text('${item.who} ${item.action}'),
                      subtitle: Text(_logTime(item)),
                    ),
                ] else
                  for (final e in kWhatsNew) ...[
                    Text(e.title,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    for (final i in e.items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text('• $i'),
                      ),
                    const SizedBox(height: 12),
                  ],
              ],
            ),
          );
        },
      );
    },
  );
}

String _logTime(LogEntry item) {
  final dt = DateTime.fromMillisecondsSinceEpoch(item.timestamp);
  String two(int n) => n.toString().padLeft(2, '0');
  final t = '${two(dt.day)}.${two(dt.month)} ${two(dt.hour)}:${two(dt.minute)}';
  return item.target.isNotEmpty ? '$t · для ${item.target}' : t;
}
