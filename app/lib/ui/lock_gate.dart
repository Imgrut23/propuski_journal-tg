import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Вход по биометрии или коду телефона: при запуске и после сворачивания.
class LockGate extends StatefulWidget {
  const LockGate({super.key, required this.child});
  final Widget child;

  @override
  State<LockGate> createState() => _LockGateState();
}

class _LockGateState extends State<LockGate> with WidgetsBindingObserver {
  bool? _locked;
  bool _asking = false;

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
    if (state == AppLifecycleState.paused && !_asking) _check(ask: false);
  }

  Future<void> _check({bool ask = true}) async {
    final p = await SharedPreferences.getInstance();
    final on = p.getBool('set:bio') ?? false;
    if (!mounted) return;
    setState(() => _locked = on);
    if (on && ask) _unlock();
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
            localizedReason: 'Откройте журнал',
            options: const AuthenticationOptions(stickyAuth: true),
          );
    } catch (_) {}
    _asking = false;
    if (ok && mounted) setState(() => _locked = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_locked == null) return const Scaffold();
    return Stack(
      children: [
        widget.child,
        if (_locked!)
          Positioned.fill(
            child: Scaffold(
              body: Center(
                child: FilledButton.icon(
                  onPressed: _unlock,
                  icon: const Icon(Icons.fingerprint),
                  label: const Text('Разблокировать'),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
