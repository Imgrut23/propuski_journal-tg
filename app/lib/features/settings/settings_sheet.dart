import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import '../../core/app_settings.dart';
import '../../core/journal_service.dart';
import '../../core/theme/theme_registry.dart';
import 'app_extras.dart';
import 'theme_picker.dart';

/// Окно «⚙️ Настройки», как на сайте: биометрия, тема, плавность,
/// вибрация, OLED-чёрный, отчёт об ошибке, «Сбросить» и «Готово».
/// Дополнительное действие внутри «Настроек» (раньше лежало в меню).
class SettingsAction {
  const SettingsAction(this.icon, this.label, this.onTap, {this.danger = false});
  final String icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;
}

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
  bool _bioAvailable = true;

  @override
  void initState() {
    super.initState();
    _checkBio();
  }

  Future<void> _checkBio() async {
    var ok = false;
    try {
      ok = await LocalAuthentication().isDeviceSupported();
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _bioAvailable = ok;
      if (!ok) {
        _msg = 'На этом устройстве не настроена биометрия или экран-блокировка.';
      }
    });
  }

  Future<void> _toggleBio() async {
    final s = AppSettings.instance;
    setState(() => _msg = '');
    if (s.bio) {
      await s.setBio(false);
      if (mounted) setState(() => _msg = 'Биометрия выключена.');
      return;
    }
    var ok = false;
    String? error;
    try {
      ok = await LocalAuthentication().authenticate(
        localizedReason: 'Подтвердите, что это вы',
        options: const AuthenticationOptions(stickyAuth: true),
      );
    } catch (e) {
      error = e.toString();
    }
    if (!mounted) return;
    if (ok) {
      await s.setBio(true);
      if (mounted) {
        setState(() => _msg =
            'Включено. При следующем открытии потребуется подтверждение.');
      }
    } else {
      setState(() =>
          _msg = error == null ? 'Отменено.' : 'Не удалось включить: $error');
    }
  }

  Future<void> _copyReport() async {
    final text = await buildErrorReport(widget.journal);
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) setState(() => _msg = 'Отчёт скопирован.');
  }

  Future<void> _reset() async {
    await widget.journal.setThemeBrightness('auto');
    await widget.journal.setTheme('lime');
    await AppSettings.instance.resetDefaults();
    if (mounted) {
      setState(() => _msg = 'Настройки сброшены (биометрия не изменена).');
    }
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

        Widget block(String title, List<Widget> children,
            {bool first = false}) {
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              border: first ? null : Border(top: BorderSide(color: line)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        color: pal.ink,
                        fontWeight: FontWeight.w700,
                        fontSize: 15)),
                const SizedBox(height: 6),
                ...children,
              ],
            ),
          );
        }

        Widget desc(String t) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(t,
                  style:
                      TextStyle(color: pal.mute, fontSize: 12.5, height: 1.3)),
            );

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
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16, 18, 16,
                  18 + MediaQuery.of(context).viewPadding.bottom),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('⚙️ Настройки',
                      style: TextStyle(
                          color: pal.ink,
                          fontSize: 20,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  block('🔐 Вход по биометрии', [
                    desc(
                        'Отпечаток, Face ID или код телефона при открытии журнала. Работает как замок на этом устройстве.'),
                    _SegButton(
                      label: 'Вкл / выкл',
                      pressed: s.bio,
                      enabled: _bioAvailable,
                      pal: pal,
                      accInk: accInk,
                      line: line,
                      onTap: _toggleBio,
                    ),
                    const SizedBox(height: 10),
                    desc('Блокировать после сворачивания:'),
                    seg(const [
                      _Opt('0', 'Сразу'),
                      _Opt('2', '2 мин'),
                      _Opt('10', '10 мин'),
                    ], s.bioDelay, s.setBioDelay),
                    if (_msg.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(_msg,
                            style: TextStyle(color: pal.mute, fontSize: 12.5)),
                      ),
                  ], first: true),
                  block('🎨 Тема', [
                    seg(const [
                      _Opt('auto', 'Авто'),
                      _Opt('light', 'Светлая'),
                      _Opt('dark', 'Тёмная'),
                    ], widget.journal.themeBrightness,
                        widget.journal.setThemeBrightness),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(44),
                          foregroundColor: pal.ink,
                          side: BorderSide(color: line),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                ThemePickerPage(journal: widget.journal),
                          ),
                        ),
                        child: const Text('Темы и вид карточек'),
                      ),
                    ),
                  ]),
                  block('⚡ Плавность', [
                    desc(
                        '«Авто» подбирает режим под ваш телефон. «Экономный» упрощает эффекты, если тормозит.'),
                    seg(const [
                      _Opt('auto', 'Авто'),
                      _Opt('high', 'Плавный'),
                      _Opt('low', 'Экономный'),
                    ], s.perf, s.setPerf),
                  ]),
                  block('📳 Вибрация', [
                    seg(const [
                      _Opt('1', 'Включена'),
                      _Opt('0', 'Выключена'),
                    ], s.vib ? '1' : '0', (v) => s.setVib(v == '1')),
                  ]),
                  block('🌑 OLED-чёрный', [
                    desc(
                        'Чисто чёрный фон в тёмной теме — экономит заряд на OLED-экранах.'),
                    seg(const [
                      _Opt('0', 'Выкл'),
                      _Opt('1', 'Вкл'),
                    ], s.oled ? '1' : '0', (v) => s.setOled(v == '1')),
                  ]),
                  block('🛠 Что-то не работает?', [
                    desc(
                        'Скопирует технический отчёт без отметок и имён. Отправьте его старосте или разработчику.'),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(44),
                          foregroundColor: pal.ink,
                          side: BorderSide(color: line),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: _copyReport,
                        child: const Text('Скопировать отчёт'),
                      ),
                    ),
                  ]),
                  if (widget.actions.isNotEmpty)
                    block('📋 Ещё', [
                      for (final a in widget.actions)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(44),
                                alignment: Alignment.centerLeft,
                                foregroundColor: a.danger
                                    ? const Color(0xFFD9534F)
                                    : pal.ink,
                                side: BorderSide(color: line),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: () {
                                tapVibration();
                                Navigator.of(context).pop();
                                a.onTap();
                              },
                              child: Text('${a.icon}  ${a.label}'),
                            ),
                          ),
                        ),
                    ]),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(46),
                            foregroundColor: pal.ink,
                            side: BorderSide(color: line),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          onPressed: _reset,
                          child: const Text('Сбросить'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(46),
                            backgroundColor: pal.acc,
                            foregroundColor: accInk,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Готово'),
                        ),
                      ),
                    ],
                  ),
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
