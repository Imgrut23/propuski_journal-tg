import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Вход по биометрии или коду телефона: при запуске и после сворачивания.
/// Задержка блокировки берётся из настройки «Блокировать после сворачивания».
class LockGate extends StatefulWidget {
  const LockGate({super.key, required this.child});
  final Widget child;

  @override
  State<LockGate> createState() => _LockGateState();
}

class _LockGateState extends State<LockGate> with WidgetsBindingObserver {
  bool? _locked;
  bool _asking = false;
  DateTime? _pausedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      if (!_asking) _pausedAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      final at = _pausedAt;
      _pausedAt = null;
      if (at != null && !_asking) _lockAfterPause(at);
    }
  }

  Future<void> _lockAfterPause(DateTime at) async {
    final p = await SharedPreferences.getInstance();
    if (!(p.getBool('set:bio') ?? false)) return;
    final minutes = int.tryParse(p.getString('bio:delay') ?? '2') ?? 2;
    // Как на сайте: «Сразу» всё же даёт 5 секунд на возврат из другого окна.
    final wait = minutes == 0
        ? const Duration(seconds: 5)
        : Duration(minutes: minutes);
    if (DateTime.now().difference(at) < wait || !mounted) return;
    setState(() => _locked = true);
    _unlock();
  }

  Future<void> _check() async {
    final p = await SharedPreferences.getInstance();
    final on = p.getBool('set:bio') ?? false;
    if (!mounted) return;
    setState(() => _locked = on);
    if (on) _unlock();
  }

  Future<void> _unlock() async {
    if (_asking) return;
    _asking = true;
    var ok = false;
    try {
      final auth = LocalAuthentication();
      // Если на телефоне убрали блокировку, не запираем приложение навсегда.
      ok = !await auth.isDeviceSupported() ||
          await auth.authenticate(
            localizedReason: 'Подтвердите вход отпечатком, лицом или кодом телефона',
            options: const AuthenticationOptions(stickyAuth: true),
          );
    } catch (_) {}
    _asking = false;
    if (ok && mounted) setState(() => _locked = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_locked == null) return const Scaffold();
    final cs = Theme.of(context).colorScheme;
    return Stack(
      children: [
        widget.child,
        if (_locked!)
          Positioned.fill(
            child: Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('🔐', style: TextStyle(fontSize: 54)),
                      const SizedBox(height: 12),
                      const Text('Журнал заблокирован',
                          style: TextStyle(
                              fontSize: 22, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      Text(
                        'Подтвердите вход отпечатком пальца, лицом или кодом телефона',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: cs.onSurfaceVariant),
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        style: FilledButton.styleFrom(
                            minimumSize: const Size(220, 48)),
                        onPressed: _unlock,
                        child: const Text('Разблокировать'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
