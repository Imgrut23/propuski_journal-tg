import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class TgAuthStepResult {
  final bool success;
  final String? name;
  final String? username;
  final bool needClaim;
  final String? ticket;
  final List<String> freeNames;
  final String? error;

  const TgAuthStepResult({
    this.success = false,
    this.name,
    this.username,
    this.needClaim = false,
    this.ticket,
    this.freeNames = const [],
    this.error,
  });
}

class TelegramAuthService {
  static const String tgBot = 'proverkassa_bot';
  static const String tgApi = 'https://propuski.lelelaal7.workers.dev/';
  static const String dbRoot =
      'https://propuski-791e4-default-rtdb.europe-west1.firebasedatabase.app';

  Timer? _pollTimer;
  bool _pollingBusy = false;

  String generateToken() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  Future<void> openTelegramBot(String token) async {
    final tgDeepLink = Uri.parse('tg://resolve?domain=$tgBot&start=$token');
    final webLink = Uri.parse('https://t.me/$tgBot?start=$token');
    try {
      final launched =
          await launchUrl(tgDeepLink, mode: LaunchMode.externalApplication);
      if (!launched) {
        await launchUrl(webLink, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      await launchUrl(webLink, mode: LaunchMode.externalApplication);
    }
  }

  void startPolling({
    required String token,
    required String group,
    required void Function(TgAuthStepResult result) onResult,
    void Function(String status)? onStatus,
  }) {
    stopPolling();
    final startedAt = DateTime.now();

    Future<void> tick() async {
      if (_pollingBusy) return;
      if (DateTime.now().difference(startedAt) > const Duration(minutes: 5)) {
        stopPolling();
        onResult(const TgAuthStepResult(
          error: 'Время ожидания подтверждения в боте вышло. Нажмите кнопку ещё раз.',
        ));
        return;
      }
      _pollingBusy = true;
      try {
        final pollUri = Uri.parse('${tgApi}auth/poll?token=$token');
        final res =
            await http.get(pollUri).timeout(const Duration(seconds: 10));
        if (res.statusCode == 200) {
          final j = jsonDecode(res.body);
          if (j is Map && j['ok'] == true && j['user'] is Map) {
            stopPolling();
            onStatus?.call('Проверяю привязку аккаунта…');
            final verifyRes = await verifyTelegramUser(
              tgUser: Map<String, dynamic>.from(j['user'] as Map),
              group: group,
            );
            onResult(verifyRes);
          }
        }
      } catch (_) {
        // Игнорируем сетевой сбой на отдельном тике
      } finally {
        _pollingBusy = false;
      }
    }

    _pollTimer = Timer.periodic(const Duration(seconds: 2), (_) => tick());
    tick();
  }

  void stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  Future<TgAuthStepResult> verifyTelegramUser({
    required Map<String, dynamic> tgUser,
    required String group,
    Map<String, String>? claim,
  }) async {
    try {
      final body = <String, dynamic>{
        'tg': tgUser,
        'group': group,
        if (claim != null) 'claim': claim,
      };
      final res = await http
          .post(
            Uri.parse(tgApi),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      final j = jsonDecode(res.body);
      if (j is! Map) {
        return const TgAuthStepResult(error: 'Некорректный ответ сервера входа.');
      }

      if (res.statusCode == 200 && j['name'] != null) {
        return TgAuthStepResult(
          success: true,
          name: j['name'].toString(),
          username: (j['username'] ?? '').toString(),
        );
      }

      if (j['needClaim'] == true) {
        final free = (j['free'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList();
        return TgAuthStepResult(
          needClaim: true,
          ticket: j['ticket']?.toString(),
          username: (j['username'] ?? '').toString(),
          freeNames: free,
        );
      }

      return TgAuthStepResult(
        error: (j['error'] ?? 'Не удалось войти через Telegram.').toString(),
      );
    } catch (_) {
      return const TgAuthStepResult(
        error: 'Нет связи с сервером входа Telegram.',
      );
    }
  }

  /// Вход по персональной QR-ссылке или 32-символьному QR-коду (как qrRedeem в веб-версии)
  Future<({String? name, String? group, String? rawCode, String? error})>
      redeemQrCode(String input) async {
    var clean = input.trim();
    final match = RegExp(r'([a-fA-F0-9]{32})').firstMatch(clean);
    if (match == null) {
      return (
        name: null,
        group: null,
        rawCode: null,
        error: 'Вставьте ссылку входа (#qr=...) или 32-символьный QR-код.'
      );
    }
    final rawCode = match.group(1)!.toLowerCase();
    final hash = sha256.convert(utf8.encode(rawCode)).toString();
    try {
      final res = await http
          .get(Uri.parse('$dbRoot/qrlogin/$hash.json'))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200 || res.body == 'null') {
        return (
          name: null,
          group: null,
          rawCode: null,
          error: 'Ссылка входа недействительна или отозвана старостой.'
        );
      }
      final data = jsonDecode(res.body);
      if (data is! Map || data['n'] == null) {
        return (
          name: null,
          group: null,
          rawCode: null,
          error: 'Неверные данные QR-входа.'
        );
      }
      final exp = int.tryParse(data['exp']?.toString() ?? '0') ?? 0;
      if (exp > 0 && exp < DateTime.now().millisecondsSinceEpoch) {
        return (
          name: null,
          group: null,
          rawCode: null,
          error: 'Срок действия QR-ссылки истёк.'
        );
      }
      return (
        name: data['n'].toString(),
        group: (data['g'] ?? '4501').toString(),
        rawCode: rawCode,
        error: null
      );
    } catch (_) {
      return (
        name: null,
        group: null,
        rawCode: null,
        error: 'Нет связи с сервером при проверке QR.'
      );
    }
  }

  Future<bool> verifySavedQr(String rawCode, String expectedName) async {
    final res = await redeemQrCode(rawCode);
    return res.error == null &&
        res.name != null &&
        res.name!.trim().toLowerCase() == expectedName.trim().toLowerCase();
  }
}
