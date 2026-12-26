import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/app_settings.dart';
import '../../core/journal_service.dart';
import '../../core/reminders.dart';
import '../../core/theme/theme_registry.dart';
import '../../core/update_service.dart';
import '../../core/whats_new.dart';
import '../../data/schedule.dart';
import '../diary/export_sheets.dart';
import 'app_extras.dart';

/// Дополнительное действие внутри «Настроек» (раньше лежало в меню).
class SettingsAction {
  const SettingsAction(this.icon, this.label, this.onTap, {this.danger = false});
  final String icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;
}

/// Окно «⚙️ Настройки», как на сайте: быстрые кнопки, тема, плавность и список «Ещё».
Future<void> showSettingsSheet(
  BuildContext context,
  JournalController journal, {
  List<SettingsAction> actions = const [],
  Schedule? schedule,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black45,
    builder: (_) => _SettingsSheet(
        journal: journal, actions: actions, schedule: schedule),
  );
}

ThemePalette _paletteOf(JournalController j) =>
    resolveActivePalette(j.themeId, j.themeBrightness);

Color _sheetColor(ThemePalette p) =>
    Color.alphaBlend(p.soft.withOpacity(0.35), p.card);

const _violet = Color(0xFF8A57D1);
const _orange = Color(0xFFD97F0B);
const _blue = Color(0xFF2477D4);
const _green = Color(0xFF2F8F1E);
const _slate = Color(0xFF3B4A6B);
const _grey = Color(0xFF6B7A66);
const _red = Color(0xFFC2491D);

void _openPage(BuildContext context, Widget page) => Navigator.of(context)
    .push(MaterialPageRoute<void>(builder: (_) => page));

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet(
      {required this.journal, this.actions = const [], this.schedule});
  final JournalController journal;
  final List<SettingsAction> actions;
  final Schedule? schedule;

  @override
  Widget build(BuildContext context) {
    final s = AppSettings.instance;
    return AnimatedBuilder(
      animation:
          Listenable.merge([journal, s, Reminders.instance]),
      builder: (context, _) {
        final pal = _paletteOf(journal);
        final wide = MediaQuery.of(context).size.width >= 700;
        final sch = schedule;
        final content = Container(
          constraints: BoxConstraints(
              maxWidth: 520,
              maxHeight: MediaQuery.of(context).size.height * 0.92),
          decoration: BoxDecoration(
            color: _sheetColor(pal),
            borderRadius: wide
                ? BorderRadius.circular(28)
                : const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                  16, 12, 16, 16 + MediaQuery.of(context).viewPadding.bottom),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text('Настройки',
                            style: TextStyle(
                                color: pal.ink,
                                fontSize: 28,
                                fontWeight: FontWeight.w800)),
                      ),
                      TextButton(
                        style:
                            TextButton.styleFrom(foregroundColor: pal.acc),
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Готово',
                            style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _hero(context, pal),
                  const SizedBox(height: 12),
                  _Card(pal: pal, children: [
                    _Row(pal,
                        icon: Icons.palette_outlined,
                        color: _violet,
                        title: 'Оформление',
                        sub: 'Тема, карточки, плавность',
                        onTap: () => _openPage(
                            context, _LookPage(journal: journal))),
                    _Row(pal,
                        icon: Icons.notifications_outlined,
                        color: _orange,
                        title: 'Напоминания',
                        sub: Reminders.instance.on ? 'Включены' : 'Выключены',
                        onTap: () => _openPage(
                            context, _RemindPage(journal: journal))),
                    if (sch != null)
                      _Row(pal,
                          icon: Icons.ios_share_rounded,
                          color: _blue,
                          title: 'Экспорт',
                          sub: journal.journalOff
                              ? 'Расписание в календарь'
                              : 'PDF и календарь',
                          onTap: () => _openPage(context,
                              _ExportPage(journal: journal, schedule: sch))),
                  ]),
                  const SizedBox(height: 12),
                  _Card(pal: pal, children: [
                    _Row(pal,
                        icon: Icons.vibration_rounded,
                        color: _green,
                        title: 'Вибрация',
                        value: s.vib,
                        onChanged: s.setVib),
                  ]),
                  const SizedBox(height: 12),
                  _Card(pal: pal, children: [
                    for (final a in actions)
                      _Row(pal,
                          emoji: a.icon,
                          color: a.danger ? _red : _slate,
                          title: a.label, onTap: () {
                        Navigator.of(context).pop();
                        a.onTap();
                      }),
                    _Row(pal,
                        icon: Icons.info_outline_rounded,
                        color: _grey,
                        title: 'О дневнике',
                        onTap: () => _openPage(
                            context, _AboutPage(journal: journal))),
                  ]),
                ],
              ),
            ),
          ),
        );
        return Align(
          alignment: wide ? Alignment.center : Alignment.bottomCenter,
          child: content,
        );
      },
    );
  }

  Widget _hero(BuildContext context, ThemePalette pal) {
    Widget button(String t) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: pal.onAcc.withOpacity(0.18),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(t,
              style: TextStyle(
                  color: pal.onAcc,
                  fontSize: 12,
                  fontWeight: FontWeight.w700)),
        );
    final sch = schedule;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [pal.acc, pal.acc2]),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Группа ${journal.group}',
              style: TextStyle(
                  color: pal.onAcc,
                  fontSize: 12,
                  fontWeight: FontWeight.w700)),
          Text('Мой дневник',
              style: TextStyle(
                  color: pal.onAcc,
                  fontSize: 24,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (sch != null)
                PopupMenuButton<String>(
                  onSelected: journal.setGroup,
                  itemBuilder: (_) => [
                    for (final g in sch.groups)
                      PopupMenuItem<String>(value: g, child: Text(g)),
                  ],
                  child: button('Сменить группу'),
                ),
              GestureDetector(
                onTap: () => WhatsNew.show(context),
                child: button('Что нового'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Карточка со строками.
class _Card extends StatelessWidget {
  const _Card({required this.pal, required this.children});
  final ThemePalette pal;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
        color: pal.card,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      );
}

/// Строка: цветной значок, подпись и стрелка или переключатель.
class _Row extends StatelessWidget {
  const _Row(this.pal,
      {required this.color,
      required this.title,
      this.icon,
      this.emoji,
      this.sub,
      this.value,
      this.onChanged,
      this.onTap});
  final ThemePalette pal;
  final Color color;
  final String title;
  final IconData? icon;
  final String? emoji;
  final String? sub;
  final bool? value;
  final ValueChanged<bool>? onChanged;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final v = value;
    return InkWell(
      onTap: () {
        tapVibration();
        if (v != null) {
          onChanged?.call(!v);
        } else {
          onTap?.call();
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(11),
              ),
              child: icon != null
                  ? Icon(icon, color: Colors.white, size: 20)
                  : Text(emoji ?? '', style: const TextStyle(fontSize: 18)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          color: pal.ink,
                          fontSize: 15,
                          fontWeight: FontWeight.w700)),
                  if (sub != null)
                    Text(sub!,
                        style: TextStyle(color: pal.mute, fontSize: 12)),
                ],
              ),
            ),
            if (v != null)
              Switch(
                value: v,
                activeColor: pal.onAcc,
                activeTrackColor: pal.acc,
                onChanged: (x) {
                  tapVibration();
                  onChanged?.call(x);
                },
              )
            else
              Icon(Icons.chevron_right_rounded, color: pal.mute),
          ],
        ),
      ),
    );
  }
}

/// Варианты-«чипы», переносятся на новую строку.
class _Chips<T> extends StatelessWidget {
  const _Chips(this.pal, this.options, this.current, this.onTap);
  final ThemePalette pal;
  final Map<T, String> options;
  final T current;
  final ValueChanged<T> onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(12),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final o in options.entries)
              Material(
                color: o.key == current ? pal.acc : pal.soft,
                borderRadius: BorderRadius.circular(13),
                child: InkWell(
                  borderRadius: BorderRadius.circular(13),
                  onTap: () {
                    tapVibration();
                    onTap(o.key);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Text(o.value,
                        style: TextStyle(
                            color: o.key == current ? pal.onAcc : pal.ink,
                            fontSize: 13,
                            fontWeight: FontWeight.w700)),
                  ),
                ),
              ),
          ],
        ),
      );
}

/// Каркас внутреннего экрана настроек.
class _Page extends StatelessWidget {
  const _Page(
      {required this.journal, required this.title, required this.children});
  final JournalController journal;
  final String title;
  final List<Widget> Function(BuildContext context, ThemePalette pal) children;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge(
          [journal, AppSettings.instance, Reminders.instance]),
      builder: (context, _) {
        final pal = _paletteOf(journal);
        return Scaffold(
          backgroundColor: _sheetColor(pal),
          appBar: AppBar(
            backgroundColor: _sheetColor(pal),
            foregroundColor: pal.ink,
            title: Text(title,
                style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Builder(
                  builder: (context) => ListView(
                    padding: const EdgeInsets.all(16),
                    children: children(context, pal),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

Widget _caption(ThemePalette pal, String t) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Text(t,
          style: TextStyle(
              color: pal.mute, fontSize: 13, fontWeight: FontWeight.w800)),
    );

class _LookPage extends StatelessWidget {
  const _LookPage({required this.journal});
  final JournalController journal;

  Widget _preview(ThemePalette pal, String mode, String label,
      List<Color> colors) {
    final on = journal.themeBrightness == mode;
    Widget bar(double h, Color c) => Container(
          height: h,
          margin: const EdgeInsets.only(bottom: 7),
          decoration:
              BoxDecoration(color: c, borderRadius: BorderRadius.circular(7)),
        );
    return Expanded(
      child: GestureDetector(
        onTap: () {
          tapVibration();
          journal.setThemeBrightness(mode);
        },
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                    colors: colors, stops: const [0.5, 0.5]),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                    width: 3, color: on ? pal.acc : Colors.transparent),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  bar(34, pal.acc),
                  for (var i = 0; i < 3; i++)
                    bar(14, const Color(0x668FA886)),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(label,
                style: TextStyle(
                    color: pal.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const light = Color(0xFFF1F6EE), dark = Color(0xFF18201A);
    final s = AppSettings.instance;
    return _Page(
      journal: journal,
      title: 'Оформление',
      children: (context, pal) => [
        _caption(pal, 'Тема'),
        Row(
          children: [
            _preview(pal, 'auto', 'Авто', const [light, dark]),
            const SizedBox(width: 10),
            _preview(pal, 'light', 'Светлая', const [light, light]),
            const SizedBox(width: 10),
            _preview(pal, 'dark', 'Тёмная', const [dark, dark]),
          ],
        ),
        const SizedBox(height: 12),
        _Card(pal: pal, children: [
          _Row(pal,
              icon: Icons.dark_mode_outlined,
              color: _slate,
              title: 'Чистый чёрный',
              sub: 'для OLED-экранов',
              value: s.oled,
              onChanged: s.setOled),
        ]),
        _caption(pal, 'Карточки'),
        _Card(pal: pal, children: [
          _Chips<String>(
              pal,
              {for (final o in stylePackOptions) o.id: o.name},
              journal.stylePack,
              journal.setStylePack),
        ]),
        _caption(pal, 'Плавность'),
        _Card(pal: pal, children: [
          _Chips<String>(
              pal,
              const {'auto': 'Авто', 'high': 'Плавный', 'low': 'Экономный'},
              s.perf,
              s.setPerf),
        ]),
      ],
    );
  }
}

class _RemindPage extends StatelessWidget {
  const _RemindPage({required this.journal});
  final JournalController journal;

  @override
  Widget build(BuildContext context) {
    final r = Reminders.instance;
    return _Page(
      journal: journal,
      title: 'Напоминания',
      children: (context, pal) => [
        if (!r.supported)
          Text('Напоминания работают в Android-версии приложения.',
              style: TextStyle(color: pal.ink))
        else ...[
          _Card(pal: pal, children: [
            _Row(pal,
                icon: Icons.notifications_outlined,
                color: _orange,
                title: 'Напоминать о парах',
                value: r.on, onChanged: (v) async {
              final ok = await r.setOn(v);
              if (!ok && v && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content:
                        Text('Разрешите уведомления в настройках телефона')));
              }
            }),
          ]),
          if (r.on) ...[
            _caption(pal, 'За сколько до пары'),
            _Card(pal: pal, children: [
              _Chips<int>(
                  pal,
                  const {5: '5 мин', 15: '15 мин', 30: '30 мин', 60: '1 час'},
                  r.lead,
                  r.setLead),
            ]),
            _caption(pal, 'О чём напоминать'),
            _Card(pal: pal, children: [
              _Row(pal,
                  icon: Icons.school_outlined,
                  color: _red,
                  title: 'Зачёты и экзамены',
                  value: r.exams,
                  onChanged: r.setExams),
              _Row(pal,
                  icon: Icons.nightlight_outlined,
                  color: _slate,
                  title: 'Накануне вечером',
                  sub: 'в 20:00 о завтрашних парах',
                  value: r.evening,
                  onChanged: r.setEvening),
            ]),
          ],
        ],
      ],
    );
  }
}

class _ExportPage extends StatelessWidget {
  const _ExportPage({required this.journal, required this.schedule});
  final JournalController journal;
  final Schedule schedule;

  @override
  Widget build(BuildContext context) => _Page(
        journal: journal,
        title: 'Экспорт',
        children: (context, pal) => [
          _Card(pal: pal, children: [
            _Row(pal,
                icon: Icons.event_available_outlined,
                color: _blue,
                title: 'В календарь',
                sub: 'расписание группы ${journal.group}',
                onTap: () =>
                    showCalendarSheet(context, schedule, journal.group)),
            if (!journal.isGuest && !journal.journalOff)
              _Row(pal,
                  icon: Icons.picture_as_pdf_outlined,
                  color: _red,
                  title: 'Отчёт по пропускам',
                  sub: 'файл PDF',
                  onTap: () => showReportSheet(context, journal)),
          ]),
        ],
      );
}

class _Item {
  const _Item(this.icon, this.label,
      {required this.onTap,
      this.value = '',
      this.checked = false,
      this.danger = false});
  final String icon;
  final String label;
  final String value;
  final bool checked;
  final bool danger;
  final VoidCallback onTap;
}

/// Скруглённый список строк, как «Ещё» на сайте.
class _Group extends StatelessWidget {
  const _Group({required this.pal, required this.children});
  final ThemePalette pal;
  final List<_Item> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: pal.soft,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, color: pal.line),
            InkWell(
              onTap: () {
                tapVibration();
                children[i].onTap();
              },
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                child: Row(
                  children: [
                    Text(children[i].icon,
                        style: const TextStyle(fontSize: 18)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(children[i].label,
                          style: TextStyle(
                              color: children[i].danger
                                  ? const Color(0xFFD9534F)
                                  : pal.ink,
                              fontSize: 14,
                              fontWeight: FontWeight.w500)),
                    ),
                    if (children[i].value.isNotEmpty)
                      Text(children[i].value,
                          style: TextStyle(color: pal.mute, fontSize: 13)),
                    const SizedBox(width: 6),
                    Text(children[i].checked ? '✓' : '›',
                        style: TextStyle(color: pal.mute, fontSize: 16)),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Каркас внутренних экранов настроек: «назад», заголовок и список.
class _SubPage extends StatelessWidget {
  const _SubPage({
    required this.journal,
    required this.title,
    required this.items,
  });
  final JournalController journal;
  final String title;
  final List<_Item> Function(BuildContext context) items;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: journal,
      builder: (context, _) {
        final pal =
            resolveActivePalette(journal.themeId, journal.themeBrightness);
        return Scaffold(
          backgroundColor: pal.card,
          appBar: AppBar(
            backgroundColor: pal.card,
            foregroundColor: pal.ink,
            centerTitle: true,
            title: Text(title),
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Builder(
                  builder: (context) => ListView(
                    padding: const EdgeInsets.all(16),
                    children: [_Group(pal: pal, children: items(context))],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AboutPage extends StatelessWidget {
  const _AboutPage({required this.journal});
  final JournalController journal;

  void _say(BuildContext context, String text) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _checkUpdate(BuildContext context) async {
    _say(context, 'Проверяю обновления…');
    final res = await UpdateService.checkDetailed();
    if (!context.mounted) return;
    if (res.error != null) {
      _say(context, res.error!);
    } else if (res.update == null) {
      _say(context, 'Установлена актуальная версия приложения');
    } else {
      await UpdateService.showUpdateDialogIfAvailable(context);
    }
  }

  Future<void> _copyReport(BuildContext context) async {
    final text = await buildErrorReport(journal);
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) _say(context, 'Отчёт скопирован.');
  }

  Future<void> _reset(BuildContext context) async {
    await journal.setThemeBrightness('auto');
    await journal.setTheme('lime');
    await AppSettings.instance.resetDefaults();
    if (context.mounted) {
      _say(context, 'Настройки сброшены.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return _SubPage(
      journal: journal,
      title: 'О дневнике',
      items: (context) => [
        _Item('✨', 'Что нового', onTap: () => WhatsNew.show(context)),
        _Item('⬇️', 'Проверить обновление',
            onTap: () => _checkUpdate(context)),
        _Item('📋', 'Скопировать отчёт об ошибке',
            onTap: () => _copyReport(context)),
        _Item('♻️', 'Сбросить настройки', onTap: () => _reset(context)),
      ],
    );
  }
}
