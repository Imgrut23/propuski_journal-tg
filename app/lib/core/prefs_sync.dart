import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'app_settings.dart';
import 'journal_service.dart';
import 'theme/theme_registry.dart';

/// Общие настройки сайта и приложения.
/// Хранятся в Firebase по адресу /prefs/<имя>.json, в том же виде, что на сайте
/// (js/core/settings-sync.js): set:theme, set:tp, set:style, set:vib,
/// set:oled, set:diaryonly. Чужие ключи сайта при записи не трогаются.
/// Биометрия и «Плавность» остаются только на устройстве, как и на сайте.
class PrefsSync {
  PrefsSync._();
  static final PrefsSync instance = PrefsSync._();

  static const String _root =
      'https://propuski-791e4-default-rtdb.europe-west1.firebasedatabase.app';
  static const String _tKey = 'set:_syncT';
  static const List<String> _managed = [
    'set:theme',
    'set:tp',
    'set:style',
    'set:vib',
    'set:oled',
    'set:diaryonly',
  ];

  JournalController? _j;
  String _user = '';
  bool _applying = false;
  Timer? _timer;
  String _lastSnap = '';

  void attach(JournalController journal) {
    _j = journal;
    journal.addListener(_onChange);
    AppSettings.instance.addListener(_onChange);
  }

  /// Подтянуть настройки с сервера (при запуске, входе и возврате в приложение).
  Future<void> refresh() async {
    _user = _userKey();
    if (_user.isNotEmpty) await _pull();
  }

  String _userKey() {
    final j = _j;
    if (j == null || j.isGuest || !j.isAuthenticated) return '';
    final u = j.currentUser?.trim() ?? '';
    if (u.isEmpty || u == 'Гость') return '';
    return u
        .toLowerCase()
        .replaceAll('ё', 'е')
        .replaceAll(RegExp(r'[.$#\[\]/\s]+'), '_');
  }

  Uri get _uri =>
      Uri.parse('$_root/prefs/${Uri.encodeComponent(_user)}.json');

  bool _isWebTheme(String id) =>
      id == 'sky' ||
      (id != 'lime' && id != 'espresso' && appThemes.any((t) => t.id == id));

  Map<String, String> _snapshot() {
    final j = _j!;
    final s = AppSettings.instance;
    final m = <String, String>{};
    if (j.themeBrightness == 'light' || j.themeBrightness == 'dark') {
      m['set:theme'] = j.themeBrightness;
    }
    if (_isWebTheme(j.themeId)) m['set:tp'] = j.themeId;
    if (j.stylePack != 'auto') m['set:style'] = j.stylePack;
    if (!s.vib) m['set:vib'] = '0';
    if (s.oled) m['set:oled'] = '1';
    if (j.diaryOnly) m['set:diaryonly'] = '1';
    return m;
  }

  void _onChange() {
    if (_applying || _j == null) return;
    final uk = _userKey();
    if (uk != _user) {
      _user = uk;
      if (uk.isNotEmpty) _pull();
      return;
    }
    if (uk.isEmpty) return;
    if (jsonEncode(_snapshot()) == _lastSnap) return;
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 600), _push);
  }

  Future<void> _pull() async {
    final user = _user;
    try {
      final r = await http.get(_uri).timeout(const Duration(seconds: 10));
      if (r.statusCode != 200 || user != _user) return;
      final j = jsonDecode(r.body);
      final p = await SharedPreferences.getInstance();
      final localT = int.tryParse(p.getString(_tKey) ?? '') ?? 0;
      if (j is! Map || j['d'] is! Map || j['_t'] is! num) {
        if (_snapshot().isNotEmpty) {
          await _push();
        } else {
          _lastSnap = jsonEncode(_snapshot());
        }
        return;
      }
      final t = (j['_t'] as num).toInt();
      if (t > localT) {
        await _apply(Map<String, dynamic>.from(j['d'] as Map), t);
      } else if (localT > t) {
        await _push();
      } else {
        _lastSnap = jsonEncode(_snapshot());
      }
    } catch (_) {}
  }

  Future<void> _apply(Map<String, dynamic> d, int t) async {
    final j = _j!;
    final s = AppSettings.instance;
    _applying = true;
    try {
      final theme = d['set:theme']?.toString();
      final mode = (theme == 'light' || theme == 'dark') ? theme! : 'auto';
      if (mode != j.themeBrightness) await j.setThemeBrightness(mode);

      final vib = d['set:vib']?.toString() != '0';
      if (vib != s.vib) await s.setVib(vib);

      final oled = d['set:oled']?.toString() == '1';
      if (oled != s.oled) await s.setOled(oled);

      final only = d['set:diaryonly']?.toString() == '1';
      if (only != j.diaryOnly) await j.setDiaryOnly(only);

      final style = d['set:style']?.toString() ?? 'auto';
      final styleOk = stylePackOptions.any((o) => o.id == style);
      final newStyle = styleOk ? style : 'auto';
      if (newStyle != j.stylePack) await j.setStylePack(newStyle);

      final tp = d['set:tp']?.toString();
      if (tp != null && _isWebTheme(tp)) {
        if (tp != j.themeId) await j.setTheme(tp);
      } else if (_isWebTheme(j.themeId)) {
        await j.setTheme('lime'); // на сайте тема сброшена на стандартную
      }

      (await SharedPreferences.getInstance()).setString(_tKey, '$t');
    } finally {
      _lastSnap = jsonEncode(_snapshot());
      _applying = false;
    }
  }

  Future<void> _push() async {
    if (_user.isEmpty || _j == null) return;
    try {
      // Берём текущие данные с сервера, чтобы не стереть ключи, которых нет в приложении.
      final cur = await http.get(_uri).timeout(const Duration(seconds: 10));
      final merged = <String, dynamic>{};
      if (cur.statusCode == 200) {
        final j = jsonDecode(cur.body);
        if (j is Map && j['d'] is Map) {
          merged.addAll(Map<String, dynamic>.from(j['d'] as Map));
        }
      }
      for (final k in _managed) {
        merged.remove(k);
      }
      final snap = _snapshot();
      merged.addAll(snap);
      final now = DateTime.now().millisecondsSinceEpoch;
      final r = await http
          .put(_uri,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({'_t': now, 'd': merged}))
          .timeout(const Duration(seconds: 10));
      if (r.statusCode == 200) {
        (await SharedPreferences.getInstance()).setString(_tKey, '$now');
        _lastSnap = jsonEncode(snap);
      }
    } catch (_) {}
  }
}
