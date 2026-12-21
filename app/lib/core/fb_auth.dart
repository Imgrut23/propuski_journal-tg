import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Анонимный вход в Firebase и подстановка ?auth=<токен> во все запросы к Realtime Database.
/// Подключается один раз в main.dart через http.runWithClient, код сервисов менять не нужно.
class FbAuth {
  /// Web API Key: Firebase Console → Настройки проекта → Общие. Не секретный.
  /// Можно не вписывать в код, а передать: --dart-define=FIREBASE_API_KEY=...
  static const String apiKey =
      String.fromEnvironment('FIREBASE_API_KEY', defaultValue: 'AIzaSyBfozHTn2b83IuxHiYGaaozm-dfFM1Zrmc');
  static const String dbHost =
      'propuski-791e4-default-rtdb.europe-west1.firebasedatabase.app';
  static const String _prefKey = 'fb:anon:refresh';

  static String? _idToken;
  static String? _refresh;
  static int _expMs = 0;
  static Future<String?>? _pending;

  static Future<String?> token({bool force = false}) {
    if (!force &&
        _idToken != null &&
        DateTime.now().millisecondsSinceEpoch < _expMs - 60000) {
      return Future.value(_idToken);
    }
    return _pending ??= _obtain().whenComplete(() => _pending = null);
  }

  static void _store(String id, String refresh, String expiresIn) {
    _idToken = id;
    _refresh = refresh;
    _expMs = DateTime.now().millisecondsSinceEpoch +
        (int.tryParse(expiresIn) ?? 3600) * 1000;
  }

  static Future<String?> _obtain() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _refresh ??= prefs.getString(_prefKey);
      if (_refresh != null) {
        final r = await http.post(
          Uri.parse('https://securetoken.googleapis.com/v1/token?key=$apiKey'),
          body: {'grant_type': 'refresh_token', 'refresh_token': _refresh!},
        ).timeout(const Duration(seconds: 10));
        if (r.statusCode == 200) {
          final j = jsonDecode(r.body) as Map<String, dynamic>;
          _store(j['id_token'] as String, j['refresh_token'] as String,
              '${j['expires_in']}');
          await prefs.setString(_prefKey, _refresh!);
          return _idToken;
        }
      }
      final r = await http
          .post(
            Uri.parse(
                'https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=$apiKey'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'returnSecureToken': true}),
          )
          .timeout(const Duration(seconds: 10));
      if (r.statusCode != 200) return null;
      final j = jsonDecode(r.body) as Map<String, dynamic>;
      _store(j['idToken'] as String, j['refreshToken'] as String,
          '${j['expiresIn']}');
      await prefs.setString(_prefKey, _refresh!);
      return _idToken;
    } catch (_) {
      return null;
    }
  }
}

/// HTTP-клиент: запросы к базе идут с токеном, остальные — без изменений.
class FbAuthClient extends http.BaseClient {
  final http.Client _inner = IOClient();

  http.Request _build(http.Request src, List<int> bytes, String? t) {
    var url = src.url;
    if (t != null) {
      url = url.replace(queryParameters: {...url.queryParameters, 'auth': t});
    }
    return http.Request(src.method, url)
      ..headers.addAll(src.headers)
      ..bodyBytes = bytes;
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (request.url.host != FbAuth.dbHost) return _inner.send(request);
    final bytes = await request.finalize().toBytes();
    final src = http.Request(request.method, request.url)
      ..headers.addAll(request.headers);
    var res = await _inner.send(_build(src, bytes, await FbAuth.token()));
    if (res.statusCode == 401) {
      final t = await FbAuth.token(force: true);
      if (t != null) res = await _inner.send(_build(src, bytes, t));
    }
    return res;
  }

  @override
  void close() => _inner.close();
}
