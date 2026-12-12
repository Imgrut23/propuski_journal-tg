import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Вибрация при нажатиях, по умолчанию включена, как на сайте.
Future<void> tapVibration() async {
  final p = await SharedPreferences.getInstance();
  if (p.getBool('set:vib') ?? true) await HapticFeedback.selectionClick();
}

/// «Вибрация», «О дневнике» и отчёт об ошибке.
class AppExtras extends StatefulWidget {
  const AppExtras({super.key, required this.group});
  final String group;

  @override
  State<AppExtras> createState() => _AppExtrasState();
}

class _AppExtrasState extends State<AppExtras> {
  bool _vib = true;
  bool _bio = false;
  String _version = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() {
      _vib = p.getBool('set:vib') ?? true;
      _bio = p.getBool('set:bio') ?? false;
      _version = '${info.version}+${info.buildNumber}';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SwitchListTile(
          title: const Text('Вибрация'),
          value: _vib,
          onChanged: (v) async {
            setState(() => _vib = v);
            (await SharedPreferences.getInstance()).setBool('set:vib', v);
          },
        ),
        SwitchListTile(
          title: const Text('Вход по биометрии'),
          value: _bio,
          onChanged: (v) async {
            final messenger = ScaffoldMessenger.of(context);
            var ok = false;
            try {
              // И включение, и выключение подтверждаются отпечатком или кодом.
              ok = await LocalAuthentication()
                  .authenticate(localizedReason: 'Подтвердите, что это вы');
            } catch (_) {}
            if (!ok) {
              messenger.showSnackBar(const SnackBar(
                  content: Text('Не получилось. Проверьте блокировку телефона')));
              return;
            }
            (await SharedPreferences.getInstance()).setBool('set:bio', v);
            if (mounted) setState(() => _bio = v);
          },
        ),
        ListTile(
          title: const Text('О дневнике'),
          subtitle: Text('Журнал пропусков, версия $_version'),
        ),
        ListTile(
          title: const Text('Скопировать отчёт об ошибке'),
          onTap: () async {
            final messenger = ScaffoldMessenger.of(context);
            await Clipboard.setData(ClipboardData(
                text: 'Версия: $_version\nГруппа: ${widget.group}\n'
                    'Система: ${Platform.operatingSystem} '
                    '${Platform.operatingSystemVersion}'));
            messenger.showSnackBar(
                const SnackBar(content: Text('Отчёт скопирован')));
          },
        ),
      ],
    );
  }
}
