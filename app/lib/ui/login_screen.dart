import 'package:flutter/material.dart';
import '../data/schedule.dart';
import '../services/journal_service.dart';
import '../services/telegram_auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.schedule,
    required this.journal,
  });

  final Schedule schedule;
  final JournalController journal;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TelegramAuthService _tgAuth = TelegramAuthService();
  final TextEditingController _groupCodeCtrl = TextEditingController();
  final TextEditingController _qrCtrl = TextEditingController();

  String _selectedGroup = '4501';
  bool _waitingBot = false;
  bool _busy = false;
  String? _statusMsg;
  String? _errorMsg;

  // Состояние первой привязки (когда @username ещё не привязан в базе)
  bool _needClaim = false;
  Map<String, dynamic>? _pendingTgUser;
  List<String> _freeNames = [];
  String? _selectedClaimName;

  bool _showQrBox = false;

  @override
  void initState() {
    super.initState();
    _selectedGroup = widget.journal.group;
  }

  @override
  void dispose() {
    _tgAuth.stopPolling();
    _groupCodeCtrl.dispose();
    _qrCtrl.dispose();
    super.dispose();
  }

  Future<void> _startTelegramLogin() async {
    setState(() {
      _errorMsg = null;
      _statusMsg = 'Открываю Telegram-бота (@proverkassa_bot)…';
      _waitingBot = true;
      _needClaim = false;
    });

    final token = _tgAuth.generateToken();
    _tgAuth.startPolling(
      token: token,
      group: _selectedGroup,
      onStatus: (s) {
        if (mounted) setState(() => _statusMsg = s);
      },
      onResult: (res) async {
        if (!mounted) return;
        if (res.success && res.name != null) {
          setState(() {
            _waitingBot = false;
            _statusMsg = 'Вход выполнен: ${res.name}';
          });
          await widget.journal.completeTelegramLogin(
            name: res.name!,
            group: _selectedGroup,
            username: res.username,
          );
          return;
        }

        if (res.needClaim) {
          setState(() {
            _waitingBot = false;
            _needClaim = true;
            _statusMsg = null;
            _freeNames = res.freeNames;
            _selectedClaimName =
                res.freeNames.isNotEmpty ? res.freeNames.first : null;
            _pendingTgUser = res.ticket != null
                ? {'ticket': res.ticket, 'username': res.username ?? ''}
                : {'username': res.username ?? ''};
          });
          return;
        }

        setState(() {
          _waitingBot = false;
          _statusMsg = null;
          _errorMsg = res.error ?? 'Не удалось войти через Telegram.';
        });
      },
    );

    await _tgAuth.openTelegramBot(token);
  }

  Future<void> _submitClaim() async {
    if (_pendingTgUser == null ||
        _selectedClaimName == null ||
        _groupCodeCtrl.text.trim().isEmpty) {
      setState(() => _errorMsg = 'Выберите себя и введите код группы.');
      return;
    }

    setState(() {
      _busy = true;
      _errorMsg = null;
    });

    final res = await _tgAuth.verifyTelegramUser(
      tgUser: _pendingTgUser!,
      group: _selectedGroup,
      claim: {
        'name': _selectedClaimName!,
        'code': _groupCodeCtrl.text.trim(),
      },
    );

    if (!mounted) return;
    setState(() => _busy = false);

    if (res.success && res.name != null) {
      await widget.journal.completeTelegramLogin(
        name: res.name!,
        group: _selectedGroup,
        username: res.username,
      );
    } else {
      setState(() => _errorMsg = res.error ?? 'Ошибка привязки аккаунта.');
    }
  }

  Future<void> _submitQrLogin() async {
    final text = _qrCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _busy = true;
      _errorMsg = null;
    });

    final res = await _tgAuth.redeemQrCode(text);
    if (!mounted) return;
    setState(() => _busy = false);

    if (res.error != null || res.name == null || res.rawCode == null) {
      setState(() => _errorMsg = res.error ?? 'Неверный QR-код.');
      return;
    }

    await widget.journal.completeQrLogin(
      name: res.name!,
      group: res.group ?? _selectedGroup,
      rawCode: res.rawCode!,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final groups = widget.schedule.groups.isNotEmpty
        ? widget.schedule.groups
        : ['4501', '4502', '4503'];

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: cs.surfaceContainer,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: cs.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Icon(Icons.menu_book_rounded,
                              color: cs.onPrimaryContainer, size: 26),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Журнал пропусков',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              Text(
                                'Группа $_selectedGroup · дневник и отметки',
                                style: TextStyle(
                                    color: cs.onSurfaceVariant, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Выбор группы перед входом
                    Text('Группа',
                        style: TextStyle(
                            color: cs.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                            fontSize: 13)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final g in groups)
                          ChoiceChip(
                            label: Text(g),
                            selected: _selectedGroup == g,
                            onSelected: (_) =>
                                setState(() => _selectedGroup = g),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Основная кнопка входа через Telegram
                    FilledButton.icon(
                      onPressed: _busy ? null : _startTelegramLogin,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: const Icon(Icons.send_rounded, size: 20),
                      label: Text(
                        _waitingBot
                            ? 'Ожидаю подтверждения в боте…'
                            : 'Войти через Telegram',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                    ),

                    if (_waitingBot) ...[
                      const SizedBox(height: 10),
                      Text(
                        'Нажмите «Start» / «Войти» в открывшемся Telegram-боте @proverkassa_bot и вернитесь в приложение.',
                        textAlign: TextAlign.center,
                        style:
                            TextStyle(color: cs.onSurfaceVariant, fontSize: 12.5),
                      ),
                    ],

                    if (_statusMsg != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _statusMsg!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: cs.primary, fontWeight: FontWeight.w600),
                      ),
                    ],

                    // Блок первой привязки аккаунта (выбор ФИО + код группы)
                    if (_needClaim) ...[
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Первая привязка Telegram',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Выберите своё имя в списке группы и введите код группы:',
                              style: TextStyle(
                                  color: cs.onSurfaceVariant, fontSize: 12.5),
                            ),
                            const SizedBox(height: 10),
                            DropdownButtonFormField<String>(
                              value: _selectedClaimName,
                              isExpanded: true,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: cs.surfaceContainer,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              items: _freeNames
                                  .map((n) => DropdownMenuItem(
                                      value: n, child: Text(n)))
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _selectedClaimName = v),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _groupCodeCtrl,
                              decoration: InputDecoration(
                                labelText: 'Код группы (например, 4501)',
                                filled: true,
                                fillColor: cs.surfaceContainer,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            FilledButton(
                              onPressed: _busy ? null : _submitClaim,
                              child: const Text('Привязать и войти'),
                            ),
                          ],
                        ),
                      ),
                    ],

                    if (_errorMsg != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _errorMsg!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: cs.error, fontWeight: FontWeight.w600),
                      ),
                    ],

                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 8),

                    // Вход по QR-ссылке от старосты
                    TextButton.icon(
                      onPressed: () =>
                          setState(() => _showQrBox = !_showQrBox),
                      icon: const Icon(Icons.qr_code_rounded, size: 18),
                      label: const Text('Войти по QR-ссылке от старосты'),
                    ),

                    if (_showQrBox) ...[
                      const SizedBox(height: 8),
                      TextField(
                        controller: _qrCtrl,
                        decoration: InputDecoration(
                          hintText: 'Вставьте ссылку #qr=... или код',
                          filled: true,
                          fillColor: cs.surfaceContainerHigh,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      FilledButton.tonal(
                        onPressed: _busy ? null : _submitQrLogin,
                        child: const Text('Войти по ссылке'),
                      ),
                    ],

                    const SizedBox(height: 4),
                    // Гостевой режим (только просмотр)
                    OutlinedButton(
                      onPressed: () =>
                          widget.journal.loginAsGuest(group: _selectedGroup),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('Продолжить как гость (просмотр)'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
