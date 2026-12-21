import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/app_settings.dart';
import '../../core/journal_service.dart';
import '../../core/theme/theme_registry.dart';
import '../../core/update_service.dart';
import '../../core/whats_new.dart';
import 'app_extras.dart';
import 'theme_picker.dart';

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
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black45,
    builder: (_) => _SettingsSheet(journal: journal, actions: actions),
  );
}

class _Opt {
  const _Opt(this.value, this.label);
  final String value;
  final String label;
}

class _SettingsSheet extends StatefulWidget {
  const _SettingsSheet({required this.journal, this.actions = const []});
  final JournalController journal;
  final List<SettingsAction> actions;

  @override
  State<_SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<_SettingsSheet> {
  String _msg = '';

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppSettings.instance;
    return AnimatedBuilder(
      animation: Listenable.merge([widget.journal, s]),
      builder: (context, _) {
        final pal = resolveActivePalette(
            widget.journal.themeId, widget.journal.themeBrightness);
        final accInk = pal.onAcc;
        final line = pal.line;
        final wide = MediaQuery.of(context).size.width >= 700;

        Widget seg(List<_Opt> opts, String current, ValueChanged<String> onTap,
            {bool enabled = true}) {
          return Row(
            children: [
              for (var i = 0; i < opts.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: _SegButton(
                    label: opts[i].label,
                    pressed: opts[i].value == current,
                    enabled: enabled,
                    pal: pal,
                    accInk: accInk,
                    line: line,
                    onTap: () {
                      tapVibration();
                      onTap(opts[i].value);
                    },
                  ),
                ),
              ],
            ],
          );
        }

        final j = widget.journal;
        // «Только дневник» — тем же, кому и на сайте: админу и не старосте.
        final canDiaryOnly = j.isSuperAdmin || !j.isHead;

        Widget caption(String t) => Padding(
              padding: const EdgeInsets.fromLTRB(6, 14, 6, 8),
              child: Text(t,
                  style: TextStyle(
                      color: pal.mute,
                      fontWeight: FontWeight.w700,
                      fontSize: 13)),
            );

        Widget quick(String icon, String label, bool active, VoidCallback onTap,
            {bool enabled = true}) {
          return Expanded(
            child: Opacity(
              opacity: enabled ? 1 : 0.45,
              child: Semantics(
                button: true,
                toggled: active,
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: enabled
                      ? () {
                          tapVibration();
                          onTap();
                        }
                      : null,
                  child: Column(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: active ? pal.acc : pal.soft,
                          shape: BoxShape.circle,
                        ),
                        child:
                            Text(icon, style: const TextStyle(fontSize: 26)),
                      ),
                      const SizedBox(height: 6),
                      Text(label,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: pal.ink, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        void open(Widget page) => Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => page));

        final styleName = stylePackOptions
            .firstWhere((o) => o.id == j.stylePack,
                orElse: () => stylePackOptions.first)
            .name;

        final content = Container(
          constraints: const BoxConstraints(maxWidth: 520),
          decoration: BoxDecoration(
            color: pal.card,
            borderRadius: wide
                ? BorderRadius.circular(24)
                : const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: const [
              BoxShadow(color: Colors.black26, blurRadius: 40),
            ],
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.88),
            child: Material(
              type: MaterialType.transparency,
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(16, 14, 16,
                    18 + MediaQuery.of(context).viewPadding.bottom),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const SizedBox(width: 72),
                        Expanded(
                          child: Text('Настройки',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: pal.ink,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800)),
                        ),
                        SizedBox(
                          width: 72,
                          child: TextButton(
                            style: TextButton.styleFrom(
                                foregroundColor: pal.ink,
                                padding: EdgeInsets.zero),
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Готово'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        quick('📳', 'Вибрация', s.vib, () => s.setVib(!s.vib)),
                        quick('🌑', 'OLED', s.oled, () => s.setOled(!s.oled)),
                        if (canDiaryOnly)
                          quick('📖', 'Только дневник', j.diaryOnly,
                              () => j.setDiaryOnly(!j.diaryOnly)),
                      ],
                    ),
                    if (_msg.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(6, 8, 6, 0),
                        child: Text(_msg,
                            style: TextStyle(color: pal.mute, fontSize: 12.5)),
                      ),
                    caption('Тема'),
                    seg(const [
                      _Opt('auto', 'Авто'),
                      _Opt('light', 'Светлая'),
                      _Opt('dark', 'Тёмная'),
                    ], j.themeBrightness, j.setThemeBrightness),
                    caption('Плавность'),
                    seg(const [
                      _Opt('auto', 'Авто'),
                      _Opt('high', 'Плавный'),
                      _Opt('low', 'Экономный'),
                    ], s.perf, s.setPerf),
                    caption('Ещё'),
                    _Group(pal: pal, children: [
                      _Item('🎨', 'Цветовая тема',
                          onTap: () => open(ThemePickerPage(journal: j))),
                      _Item('🎭', 'Стиль карточек',
                          value: styleName,
                          onTap: () => open(_StylePage(journal: j))),
                      for (final a in widget.actions)
                        _Item(a.icon, a.label, danger: a.danger, onTap: () {
                          Navigator.of(context).pop();
                          a.onTap();
                        }),
                      _Item('ℹ️', 'О дневнике',
                          onTap: () => open(_AboutPage(journal: j))),
                    ]),
                  ],
                ),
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
}

/// Кнопка-сегмент как `.st-seg button` на сайте: серая, выбранная залита акцентом.
class _SegButton extends StatelessWidget {
  const _SegButton({
    required this.label,
    required this.pressed,
    required this.enabled,
    required this.pal,
    required this.accInk,
    required this.line,
    required this.onTap,
  });

  final String label;
  final bool pressed;
  final bool enabled;
  final ThemePalette pal;
  final Color accInk;
  final Color line;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Material(
        color: pressed ? pal.acc : pal.soft,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: enabled ? onTap : null,
          child: Container(
            height: 40,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: pressed ? Colors.transparent : line),
            ),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: pressed ? accInk : pal.ink,
                fontSize: 13,
                fontWeight: pressed ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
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

class _StylePage extends StatelessWidget {
  const _StylePage({required this.journal});
  final JournalController journal;

  @override
  Widget build(BuildContext context) {
    return _SubPage(
      journal: journal,
      title: 'Стиль карточек',
      items: (context) => [
        for (final o in stylePackOptions)
          _Item(o.icon, o.name,
              checked: journal.stylePack == o.id,
              onTap: () => journal.setStylePack(o.id)),
      ],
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
