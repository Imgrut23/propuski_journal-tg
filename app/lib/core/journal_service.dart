import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class MarkCode {
  final String code;
  final String title;
  final String shortDesc;
  final bool countsAsHours;

  const MarkCode(this.code, this.title, this.shortDesc, {this.countsAsHours = true});
}

const List<MarkCode> absenceCodes = [
  MarkCode('', 'Присутствует', 'Я на паре', countsAsHours: false),
  MarkCode('Б', 'Б — болезнь', 'Весь день по справке'),
  MarkCode('УП', 'УП — по заявлению', 'Уважительная причина'),
  MarkCode('ПН', 'ПН — неизвестна', 'Прогул'),
  MarkCode('Н', 'Н — меня не будет', 'Предупредил заранее', countsAsHours: false),
  MarkCode('СБ', 'СБ — сборы', 'Спортивные сборы'),
  MarkCode('ОМ', 'ОМ — мероприятие', 'Общественные мероприятия'),
  MarkCode('Ц', 'Ц — ЦКВР', 'Центр культурно-воспитательной работы'),
  MarkCode('ПР', 'ПР — не участвовал', 'Присутствовал, не участвовал', countsAsHours: false),
];

class PaymentInstallment {
  final String id;
  final int pct;
  final int sumByn;
  final String from;
  final String to;

  const PaymentInstallment({
    required this.id,
    required this.pct,
    required this.sumByn,
    required this.from,
    required this.to,
  });
}

const List<PaymentInstallment> paymentPlan4501 = [
  PaymentInstallment(id: '2026-09', pct: 30, sumByn: 1443, from: '2026-09-01', to: '2026-09-15'),
  PaymentInstallment(id: '2026-11', pct: 20, sumByn: 962, from: '2026-11-15', to: '2026-11-30'),
  PaymentInstallment(id: '2027-01', pct: 30, sumByn: 1443, from: '2027-01-15', to: '2027-01-31'),
  PaymentInstallment(id: '2027-04', pct: 20, sumByn: 962, from: '2027-04-15', to: '2027-04-30'),
];

class DayMark {
  final List<String> pairs;
  final String? msg;
  final String? by;
  final int count;
  final int? sickH;

  DayMark({
    required this.pairs,
    this.msg,
    this.by,
    this.count = 1,
    this.sickH,
  });

  factory DayMark.empty() => DayMark(pairs: ['', '', '', ''], count: 0);

  factory DayMark.fromJson(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      List<String> list;
      if (raw['p'] is List) {
        list = (raw['p'] as List).map((e) => (e ?? '').toString()).toList();
      } else if (raw['c'] != null) {
        final c = raw['c'].toString();
        list = [c, c, c, c];
      } else {
        list = ['', '', '', ''];
      }
      while (list.length < 4) {
        list.add('');
      }
      return DayMark(
        pairs: list.take(4).toList(),
        msg: raw['msg']?.toString(),
        by: raw['by']?.toString(),
        count: int.tryParse(raw['c']?.toString() ?? '1') ?? 1,
        sickH: raw['sickH'] != null ? int.tryParse(raw['sickH'].toString()) : null,
      );
    }
    return DayMark.empty();
  }

  Map<String, dynamic> toJson() => {
        'p': pairs,
        if (by != null) 'by': by,
        'c': count,
        't': DateTime.now().millisecondsSinceEpoch,
        if (msg != null && msg!.isNotEmpty) 'msg': msg,
        if (sickH != null) 'sickH': sickH,
      };

  bool get isEmpty => pairs.every((e) => e.isEmpty);

  int get missedHours {
    if ((pairs.contains('Б') || pairs.contains('Ц')) && sickH != null) {
      return sickH!;
    }
    return pairs.where((c) => c.isNotEmpty && c != 'ПР' && c != 'Н').length * 2;
  }

  int get unexcusedHours => pairs.where((c) => c == 'ПН').length * 2;

  String describe({bool withReason = false}) {
    if (isEmpty) return 'присутствует';
    String base;
    if (pairs.every((e) => e == pairs.first)) {
      base = '${pairs.first}, весь день';
    } else {
      final grouped = <String, List<int>>{};
      for (int i = 0; i < pairs.length; i++) {
        final code = pairs[i];
        if (code.isNotEmpty) {
          grouped.putIfAbsent(code, () => []).add(i + 1);
        }
      }
      base = grouped.entries
          .map((e) => '${e.key}: ${e.value.join(", ")} п.')
          .join('; ');
    }
    if (withReason && pairs.contains('ПН') && msg != null && msg!.isNotEmpty) {
      base += ' (причина: $msg)';
    }
    return base;
  }
}

class LogEntry {
  final int timestamp;
  final String who;
  final String target;
  final String action;

  LogEntry({
    required this.timestamp,
    required this.who,
    required this.target,
    required this.action,
  });

  factory LogEntry.fromJson(Map<String, dynamic> m) => LogEntry(
        timestamp: int.tryParse(m['t']?.toString() ?? '0') ?? 0,
        who: (m['w'] ?? '?').toString(),
        target: (m['n'] ?? '').toString(),
        action: (m['a'] ?? '').toString(),
      );
}

class StudentStats {
  int total = 0;
  int unexcused = 0;
  final Map<String, int> byCode = {};
}

class JournalController extends ChangeNotifier {
  static const String dbUrl =
      'https://propuski-791e4-default-rtdb.europe-west1.firebasedatabase.app';
  static const String superAdmin = 'Сарычев Арсений';

  static const List<String> defaultStudents4501 = [
    'Алейников Владислав',
    'Аполоник Алина',
    'Буссоль Алексей',
    'Быкова Анастасия',
    'Война Роман',
    'Готин Никита',
    'Грижневич Алёна',
    'Далидович Александра',
    'Евстратовская Дарья',
    'Жигалкович Елизавета',
    'Жолнерович Валерия',
    'Жук Игорь',
    'Зыгмантович Мария',
    'Ивашкевич Яна',
    'Каланцер Дарья',
    'Комаров Павел',
    'Крюк Виктория',
    'Буканова Виктория',
    'Новик Александра',
    'Паско Валентин',
    'Прищик Альбина',
    'Романович Мария',
    'Савилова Анастасия',
    'Сарычев Арсений',
    'Селькова Екатерина',
    'Стамбровская Татьяна',
    'Субоч Александра',
    'Тямчик Лилия',
    'Цеханович Дарья',
    'Щепко Ульяна',
  ];

  static const List<String> defaultHeads4501 = [
    'Алейников Владислав',
    'Далидович Александра',
    'Жигалкович Елизавета',
    'Сарычев Арсений',
  ];

  String _group = '4501';
  String? _currentUser; // null = Гость
  String _themeId = 'lime';
  String _themeBrightness = 'auto';
  String _stylePack = 'auto';
  String _authMethod = 'guest'; // 'tg', 'qr', 'guest', 'none'
  String? _savedQrCode;
  String? _tgUsername;
  Map<String, String> _tgIdMap = {}; // telegramId -> studentName

  String get authMethod => _authMethod;
  bool get isAuthenticated => _authMethod != 'none';
  String? get tgUsername => _tgUsername;
  Map<String, String> get tgIdMap => Map.unmodifiable(_tgIdMap);
  bool _loading = false;
  String? _syncError;

  List<String> _students = List.of(defaultStudents4501);
  List<String> _heads = List.of(defaultHeads4501);
  List<String> _ckvr = [];
  Map<String, String> _tgUsernames = {};
  Map<String, ({int tot, int pn})> _baseHours = {};
  Map<String, Map<String, int>> _manualHours = {};
  // marks[dateYmd][studentName] = DayMark
  final Map<String, Map<String, DayMark>> _marks = {};
  // picks[pickKey][studentName] = {i, s, q}
  Map<String, Map<String, Map<String, dynamic>>> _picks = {};
  List<LogEntry> _logs = [];

  int _dailyLimit = 2;
  bool _santaActive = false;

  // Как на сайте: журнал выключен для всех (cfg/journalOff) или «Только дневник».
  bool _journalOff = false;
  // Ключ расшифровки лекций (cfg/libKey), как getLibKey на сайте.
  String _libKey = '';
  String get libKey => _libKey;
  Future<void> setLibKey(String key) async {
    if (!isSuperAdmin) return;
    // Ключ сначала в базу: если он не сохранится там, шифровать им нельзя.
    final r = await http
        .put(Uri.parse('$dbUrl${_groupPath(_group)}/cfg/libKey.json'),
            body: jsonEncode(key))
        .timeout(const Duration(seconds: 10));
    if (r.statusCode != 200) {
      throw Exception('не удалось сохранить ключ лекций (${r.statusCode})');
    }
    _libKey = key;
    notifyListeners();
    (await SharedPreferences.getInstance()).setString('lib.key', key);
  }
  bool _diaryOnly = false;
  // Переключатель «Только дневник» убран из приложения, поэтому значение,
  // сохранённое раньше или пришедшее с сайта, журнал не прячет.
  // Журнала в приложении больше нет: только дневник.
  bool get journalOff => true;
  bool get journalEnabled => !_journalOff;
  bool get diaryOnly => _diaryOnly;

  Future<void> setDiaryOnly(bool v) async {
    _diaryOnly = v;
    notifyListeners();
    (await SharedPreferences.getInstance()).setBool('set:diaryonly', v);
  }

  Future<void> setJournalEnabled(bool v) async {
    if (!isSuperAdmin) return;
    _journalOff = !v;
    notifyListeners();
    (await SharedPreferences.getInstance()).setBool('cfg:journalOff', !v);
    if (v) {
      await _netDelete('/cfg/journalOff');
    } else {
      await _netPut('/cfg/journalOff', true);
    }
  }
  Map<String, String> _santaMap = {};
  List<String> _lastRandomNames = [];
  String _lastRandomBy = '';
  Set<String> _paidInstallments = {};

  // Undo stack (до 20 снимков marks)
  final List<String> _undoStack = [];

  String get group => _group;
  String? get currentUser => _currentUser;
  bool get isGuest => _authMethod == 'guest' || _currentUser == null || _currentUser!.isEmpty;
  bool get isSuperAdmin => !isGuest && _norm(_currentUser!) == _norm(superAdmin);
  // Временный староста, формат как на сайте: cfg/tempHead {name, n, exp}.
  Map? _tempHead;
  String? get tempHeadName {
    final t = _tempHead;
    if (t == null) return null;
    final exp = int.tryParse('${t['exp']}') ?? 0;
    return DateTime.now().millisecondsSinceEpoch < exp ? '${t['name']}' : null;
  }

  bool get _isTempHead =>
      tempHeadName != null && _tempHead!['n'] == _norm(_currentUser!);

  Future<void> setTempHead(String name, int hours) async {
    if (!isSuperAdmin) return;
    final value = {
      'name': name,
      'n': _norm(name),
      'exp': DateTime.now().millisecondsSinceEpoch + hours * 3600000,
    };
    _tempHead = value;
    notifyListeners();
    await _netPut('/cfg/tempHead', value);
    _logAction('назначил временного старосту', name);
  }

  Future<void> cancelTempHead() async {
    if (!isSuperAdmin) return;
    _tempHead = null;
    notifyListeners();
    await _netDelete('/cfg/tempHead');
  }

  bool get isHead =>
      !isGuest &&
      (isSuperAdmin || _isTempHead || _heads.any((h) => _norm(h) == _norm(_currentUser!)));
  bool get canUseCkvr =>
      isHead ||
      (!isGuest && _ckvr.any((c) => _norm(c) == _norm(_currentUser!)));
  int get dailyLimit => _dailyLimit;
  bool hasCkvr(String name) => _ckvr.any((c) => _norm(c) == _norm(name));

  Future<void> setDailyLimit(int v) async {
    if (!isSuperAdmin) return;
    _dailyLimit = v.clamp(1, 10);
    notifyListeners();
    await _netPut('/cfg/limit', _dailyLimit);
    _logAction('изменил лимит отметок в день: $_dailyLimit', _currentUser!);
  }

  Future<void> setCkvr(String name, bool on) async {
    if (!isSuperAdmin) return;
    _ckvr = [
      ..._ckvr.where((c) => _norm(c) != _norm(name)),
      if (on) name,
    ];
    notifyListeners();
    await _netPut('/cfg/ckvr', _ckvr);
    _logAction(on ? 'выдал права ЦКВР' : 'забрал права ЦКВР', name);
  }
  bool get santaActive => _santaActive;
  String? get mySantaTarget =>
      !isGuest && _santaActive ? _santaMap[_currentUser!] : null;
  List<String> get lastRandomNames => _lastRandomNames;
  String get lastRandomBy => _lastRandomBy;
  String get themeId => 'lime'; // цветовые темы убраны
  String get themeBrightness => _themeBrightness;
  String get stylePack => _stylePack;
  bool get loading => _loading;
  String? get syncError => _syncError;
  bool get canUndo => _undoStack.isNotEmpty;
  List<String> get students => List.unmodifiable(_students);
  List<LogEntry> get logs => List.unmodifiable(_logs);
  Map<String, String> get tgUsernames => Map.unmodifiable(_tgUsernames);

  String _norm(String s) =>
      s.trim().toLowerCase().replaceAll('ё', 'е').replaceAll(RegExp(r'\s+'), ' ');

  String _groupPath(String g) => g == '4501' ? '/journal' : '/journal_$g';

  String _fbKey(String s) => s.replaceAll(RegExp(r'[.$#\[\]/]'), '_');

  static String formatYmd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Рабочая дата с учётом сброса после 20:00 (как в веб-версии RESET_HOUR = 20)
  static DateTime workDateTime() {
    var t = DateTime.now();
    if (t.hour >= 20) t = t.add(const Duration(days: 1));
    if (t.weekday == DateTime.sunday) t = t.add(const Duration(days: 1));
    return DateTime(t.year, t.month, t.day);
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _group = prefs.getString('absence:group') ?? '4501';
    // Окна входа нет: всегда открываем дневник без учётной записи.
    _currentUser = null;
    _authMethod = 'guest';
    _savedQrCode = prefs.getString('absence:qrCode');
    _tgUsername = prefs.getString('absence:tgUsername');
    _themeId = prefs.getString('absence:themeId') ?? 'lime';
    _themeBrightness = prefs.getString('absence:themeBrightness') ?? 'auto';
    _stylePack = prefs.getString('absence:stylePack') ?? 'auto';
    _paidInstallments =
        (prefs.getStringList('absence:paid_list') ?? []).toSet();
    _journalOff = prefs.getBool('cfg:journalOff') ?? false;
    _libKey = prefs.getString('lib.key') ?? '';
    _diaryOnly = prefs.getBool('set:diaryonly') ?? false;
    _loadCache(prefs);
    notifyListeners();
    await refreshFromCloud();
  }

  Future<void> completeTelegramLogin({
    required String name,
    required String group,
    String? username,
  }) async {
    _group = group;
    _currentUser = name;
    _authMethod = 'tg';
    if (username != null && username.isNotEmpty) {
      _tgUsername = username.replaceFirst(RegExp(r'^@+'), '');
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('absence:group', _group);
    await prefs.setString('absence:user', name);
    await prefs.setString('absence:authMethod', 'tg');
    if (_tgUsername != null) {
      await prefs.setString('absence:tgUsername', _tgUsername!);
    }
    notifyListeners();
    await refreshFromCloud();
    if (_tgUsername != null && _tgUsername!.isNotEmpty) {
      await _netPut('/cfg/tg/${Uri.encodeComponent(_fbKey(name))}', _tgUsername);
    }
    _logAction('вошёл через Telegram (Android)', name);
  }

  Future<void> completeQrLogin({
    required String name,
    required String group,
    required String rawCode,
  }) async {
    _group = group;
    _currentUser = name;
    _authMethod = 'qr';
    _savedQrCode = rawCode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('absence:group', _group);
    await prefs.setString('absence:user', name);
    await prefs.setString('absence:authMethod', 'qr');
    await prefs.setString('absence:qrCode', rawCode);
    notifyListeners();
    await refreshFromCloud();
    _logAction('вошёл по QR-коду (Android)', name);
  }

  Future<void> loginAsGuest({String? group}) async {
    if (group != null && group.isNotEmpty) _group = group;
    _currentUser = null;
    _authMethod = 'guest';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('absence:group', _group);
    await prefs.remove('absence:user');
    await prefs.setString('absence:authMethod', 'guest');
    notifyListeners();
    await refreshFromCloud();
  }

  Future<void> logout() async {
    _currentUser = null;
    _authMethod = 'none';
    _savedQrCode = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('absence:user');
    await prefs.remove('absence:qrCode');
    await prefs.setString('absence:authMethod', 'none');
    notifyListeners();
  }

  Future<String?> createQrLoginForStudent(String targetStudent) async {
    if (!isHead) return null;
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    final rawCode = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    final hash = sha256.convert(utf8.encode(rawCode)).toString();
    try {
      final uri = Uri.parse('$dbUrl/qrlogin/$hash.json');
      final res = await http
          .put(
            uri,
            body: jsonEncode({'n': targetStudent, 'g': _group, 'exp': 0}),
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        _logAction('создал QR-вход', targetStudent);
        return 'https://imgrut23.github.io/propuski_journal-tg/#qr=$rawCode';
      }
    } catch (_) {}
    return null;
  }

  Future<bool> unbindTelegramForStudent(String targetStudent) async {
    if (!isHead) return false;
    final idsToRemove = _tgIdMap.entries
        .where((e) => _norm(e.value) == _norm(targetStudent))
        .map((e) => e.key)
        .toList();
    if (idsToRemove.isEmpty) return false;
    for (final id in idsToRemove) {
      _tgIdMap.remove(id);
      await _netDelete('/cfg/tgId/${Uri.encodeComponent(id)}');
    }
    notifyListeners();
    _logAction('отвязал Telegram', targetStudent);
    return true;
  }

  void _loadCache(SharedPreferences prefs) {
    final raw = prefs.getString('absence:cache_$_group');
    if (raw == null) return;
    try {
      _parseDbMap(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {}
  }

  Future<void> _saveCache() async {
    final prefs = await SharedPreferences.getInstance();
    final marksJson = <String, dynamic>{};
    _marks.forEach((date, byStudent) {
      marksJson[date] = byStudent.map((st, mk) => MapEntry(st, mk.toJson()));
    });
    await prefs.setString(
      'absence:cache_$_group',
      jsonEncode({
        'students': _students,
        'marks': marksJson,
        'picks': _picks,
      }),
    );
  }

  void _parseDbMap(Map<String, dynamic> data) {
    final rawStudents = data['students'];
    if (rawStudents is List && rawStudents.isNotEmpty) {
      _students = rawStudents
          .map((e) => e.toString())
          .where((e) => e.isNotEmpty)
          .toList()
        ..sort((a, b) => a.compareTo(b));
    } else if (_group == '4501') {
      _students = List.of(defaultStudents4501);
    } else {
      _students = [];
    }

    final cfg = data['cfg'];
    if (cfg is Map) {
      _journalOff = cfg['journalOff'] == true;
      final lk = cfg['libKey']?.toString() ?? '';
      if (lk.isNotEmpty && lk != _libKey) {
        _libKey = lk;
        SharedPreferences.getInstance().then((p) => p.setString('lib.key', lk));
      }
      _tempHead = cfg['tempHead'] is Map ? cfg['tempHead'] as Map : null;
      SharedPreferences.getInstance()
          .then((p) => p.setBool('cfg:journalOff', _journalOff));
      if (cfg['heads'] is List) {
        _heads = (cfg['heads'] as List).map((e) => e.toString()).toList();
      } else if (_group == '4501') {
        _heads = List.of(defaultHeads4501);
      }
      if (cfg['ckvr'] is List) {
        _ckvr = (cfg['ckvr'] as List).map((e) => e.toString()).toList();
      }
      _dailyLimit = int.tryParse(cfg['limit']?.toString() ?? '2') ?? 2;
      _santaActive = cfg['santa'] == true;
      if (cfg['santaMap'] is Map) {
        _santaMap = (cfg['santaMap'] as Map)
            .map((k, v) => MapEntry(k.toString(), v.toString()));
      } else {
        _santaMap = {};
      }
      if (cfg['tgId'] is Map) {
        _tgIdMap = (cfg['tgId'] as Map).map((k, v) => MapEntry(k.toString(), v.toString()));
      } else {
        _tgIdMap = {};
      }
      if (cfg['tg'] is Map) {
        _tgUsernames = (cfg['tg'] as Map)
            .map((k, v) => MapEntry(k.toString(), v.toString()));
      }
      if (cfg['randAlert'] is Map) {
        final ra = cfg['randAlert'] as Map;
        _lastRandomBy = (ra['by'] ?? '').toString();
        if (ra['names'] is List) {
          _lastRandomNames =
              (ra['names'] as List).map((e) => e.toString()).toList();
        }
      }
    }

    _baseHours = {};
    if (data['base'] is Map) {
      (data['base'] as Map).forEach((stKey, val) {
        if (val is Map) {
          _baseHours[stKey.toString()] = (
            tot: int.tryParse(val['tot']?.toString() ?? '0') ?? 0,
            pn: int.tryParse(val['pn']?.toString() ?? '0') ?? 0,
          );
        }
      });
    }

    _manualHours = {};
    if (data['hrs'] is Map) {
      (data['hrs'] as Map).forEach((stKey, val) {
        if (val is Map) {
          final m = <String, int>{};
          val.forEach((code, hVal) {
            final parsed = int.tryParse(hVal.toString()) ?? 0;
            if (parsed > 0) m[code.toString()] = parsed;
          });
          _manualHours[stKey.toString()] = m;
        }
      });
    }

    _marks.clear();
    final rawMarks = data['marks'];
    if (rawMarks is Map) {
      rawMarks.forEach((dateKey, dayMap) {
        if (dayMap is Map) {
          final parsedDay = <String, DayMark>{};
          dayMap.forEach((stKey, mkVal) {
            final realName = _students.firstWhere(
              (s) => _fbKey(s) == stKey || s == stKey,
              orElse: () => stKey.toString(),
            );
            parsedDay[realName] = DayMark.fromJson(mkVal);
          });
          _marks[dateKey.toString()] = parsedDay;
        }
      });
    }

    _picks = {};
    if (data['picks'] is Map) {
      (data['picks'] as Map).forEach((pkKey, bySt) {
        if (bySt is Map) {
          final stMap = <String, Map<String, dynamic>>{};
          bySt.forEach((stKey, val) {
            if (val is Map) {
              stMap[stKey.toString()] = Map<String, dynamic>.from(val);
            }
          });
          _picks[pkKey.toString()] = stMap;
        }
      });
    }

    _logs = [];
    if (data['log'] is Map) {
      (data['log'] as Map).forEach((_, val) {
        if (val is Map<String, dynamic>) {
          _logs.add(LogEntry.fromJson(val));
        }
      });
      _logs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    }
  }

  Future<void> refreshFromCloud() async {
    _loading = true;
    _syncError = null;
    notifyListeners();
    try {
      final url = Uri.parse('$dbUrl${_groupPath(_group)}.json');
      final res = await http.get(url).timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic>) {
          _parseDbMap(decoded);
          await _saveCache();
        }
      } else {
        _syncError = 'Ошибка сервера: HTTP ${res.statusCode}';
      }
    } catch (_) {
      _syncError = 'Офлайн-режим (данные из кэша)';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> setGroup(String newGroup) async {
    if (_group == newGroup) return;
    _group = newGroup;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('absence:group', newGroup);
    _marks.clear();
    _undoStack.clear();
    _students = newGroup == '4501' ? List.of(defaultStudents4501) : [];
    _loadCache(prefs);
    notifyListeners();
    await refreshFromCloud();
  }

  Future<void> setUser(String? name) async {
    _currentUser = (name == null || name.trim().isEmpty) ? null : name.trim();
    final prefs = await SharedPreferences.getInstance();
    if (_currentUser == null) {
      await prefs.remove('absence:user');
    } else {
      await prefs.setString('absence:user', _currentUser!);
    }
    notifyListeners();
  }

  Future<void> setTheme(String id) async {
    _themeId = id;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('absence:themeId', id);
    notifyListeners();
  }

  Future<void> setThemeBrightness(String mode) async {
    _themeBrightness = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('absence:themeBrightness', mode);
    notifyListeners();
  }

  Future<void> setStylePack(String pack) async {
    _stylePack = pack;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('absence:stylePack', pack);
    notifyListeners();
  }

  // --- Серия дней без прогулов (ПН) ---
  int calculateStreak(String student) {
    if (_marks.isEmpty) return 0;
    final sortedDates = _marks.keys.toList()..sort();
    final firstDate = sortedDates.first;
    var cursor = workDateTime();
    int streak = 0;
    for (int i = 0; i < 400; i++) {
      final ymd = formatYmd(cursor);
      if (ymd.compareTo(firstDate) < 0) break;
      if (cursor.weekday != DateTime.sunday) {
        final mk = getMark(cursor, student);
        if (mk.pairs.contains('ПН')) break;
        streak++;
      }
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  // --- Напоминание об оплате обучения ---
  PaymentInstallment? activePaymentReminder() {
    if (isGuest || _group != '4501') return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    for (final p in paymentPlan4501) {
      final key = '${_norm(_currentUser!)}:${p.id}';
      if (_paidInstallments.contains(key)) continue;
      final from = DateTime.parse(p.from);
      final to = DateTime.parse(p.to);
      final remindFrom = from.subtract(const Duration(days: 10));
      if (!today.isBefore(remindFrom) && !today.isAfter(to)) {
        return p;
      }
    }
    return null;
  }

  Future<void> markInstallmentPaid(String installmentId) async {
    if (isGuest) return;
    final key = '${_norm(_currentUser!)}:$installmentId';
    _paidInstallments.add(key);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('absence:paid_list', _paidInstallments.toList());
    notifyListeners();
  }

  // --- Разбор вопросов на семинар (picks) ---
  List<String> questionPickers(String pickKey, int qIndex) {
    final dayPicks = _picks[pickKey];
    if (dayPicks == null) return const [];
    final res = <String>[];
    for (final st in _students) {
      final entry = dayPicks[_fbKey(st)];
      if (entry != null && entry['i'] == qIndex) {
        res.add(st);
      }
    }
    return res;
  }

  Future<String?> toggleQuestionPick({
    required String pickKey,
    required int qIndex,
    required String subject,
    required String questionText,
  }) async {
    if (isGuest) return 'Войдите под своим именем, чтобы брать вопросы';
    final me = _currentUser!;
    final key = _fbKey(me);
    _picks.putIfAbsent(pickKey, () => {});
    final existing = _picks[pickKey]![key];

    if (existing != null && existing['i'] == qIndex) {
      _picks[pickKey]!.remove(key);
      notifyListeners();
      await _saveCache();
      _netDelete('/picks/$pickKey/${Uri.encodeComponent(key)}');
      _logAction('снял выбор вопроса ${qIndex + 1} ($subject)', me);
      return null;
    }

    final currentPickers = questionPickers(pickKey, qIndex);
    if (currentPickers.length >= 2) {
      return 'Этот вопрос уже взяли 2 человека';
    }

    final payload = {
      'i': qIndex,
      's': subject,
      'q': questionText,
    };
    _picks[pickKey]![key] = payload;
    notifyListeners();
    await _saveCache();
    _netPut('/picks/$pickKey/${Uri.encodeComponent(key)}', payload);
    _logAction('выбрал вопрос ${qIndex + 1} ($subject)', me);
    return null;
  }

  // --- Отметки присутствия и пропусков ---
  DayMark getMark(DateTime date, String student) {
    final d = formatYmd(date);
    return _marks[d]?[student] ?? DayMark.empty();
  }

  bool canEditStudent(String student) {
    if (isGuest) return false;
    if (isHead) return true;
    return _norm(_currentUser!) == _norm(student);
  }

  void _pushUndo() {
    final snapshot = <String, dynamic>{};
    _marks.forEach((d, bySt) {
      snapshot[d] = bySt.map((st, mk) => MapEntry(st, mk.toJson()));
    });
    _undoStack.add(jsonEncode(snapshot));
    if (_undoStack.length > 20) _undoStack.removeAt(0);
  }

  Future<void> undoLast() async {
    if (_undoStack.isEmpty) return;
    final raw = jsonDecode(_undoStack.removeLast()) as Map<String, dynamic>;
    _marks.clear();
    final fbPayload = <String, dynamic>{};
    raw.forEach((d, bySt) {
      if (bySt is Map) {
        final dayMap = <String, DayMark>{};
        final fbDay = <String, dynamic>{};
        bySt.forEach((st, mk) {
          final parsed = DayMark.fromJson(mk);
          dayMap[st.toString()] = parsed;
          fbDay[_fbKey(st.toString())] = parsed.toJson();
        });
        _marks[d] = dayMap;
        fbPayload[d] = fbDay;
      }
    });
    notifyListeners();
    await _saveCache();
    _netPut('/marks', fbPayload);
    _logAction('отменил последнее изменение', _currentUser ?? '');
  }

  Future<void> addStudent(String name) async {
    final n = name.trim();
    if (!isSuperAdmin || n.isEmpty) return;
    if (_students.any((s) => _norm(s) == _norm(n))) return;
    _students = [..._students, n]..sort();
    notifyListeners();
    await _saveCache();
    await _netPut('/students', _students);
    _logAction('добавил в список', n);
  }

  Future<void> removeStudent(String name) async {
    if (!isSuperAdmin || _norm(name) == _norm(superAdmin)) return;
    _students = _students.where((s) => s != name).toList();
    notifyListeners();
    await _saveCache();
    await _netPut('/students', _students);
    _logAction('удалил из списка', name);
  }

  Future<void> resetStudentMarks(String name) async {
    if (!isSuperAdmin) return;
    _pushUndo();
    final dates = [
      for (final e in _marks.entries)
        if (e.value.containsKey(name)) e.key
    ];
    for (final d in dates) {
      _marks[d]!.remove(name);
    }
    notifyListeners();
    await _saveCache();
    for (final d in dates) {
      await _netDelete('/marks/$d/${Uri.encodeComponent(_fbKey(name))}');
    }
    _logAction('обнулил пропуски', name);
  }

  Future<void> setStudentPairMark({
    required DateTime date,
    required String student,
    required int pairIndex,
    required String code,
    String? msg,
    int? sickH,
  }) async {
    _pushUndo();
    final d = formatYmd(date);
    final current = getMark(date, student);
    List<String> updatedPairs;
    if (code == 'Б' || code == 'Ц') {
      updatedPairs = [code, code, code, code];
    } else {
      updatedPairs = List<String>.of(current.pairs);
      updatedPairs[pairIndex] = code;
    }

    final newMark = DayMark(
      pairs: updatedPairs,
      msg: msg ?? current.msg,
      by: isHead ? 'h' : 's',
      count: current.count + 1,
      sickH: sickH ?? current.sickH,
    );
    _marks.putIfAbsent(d, () => {});
    if (newMark.isEmpty) {
      _marks[d]!.remove(student);
    } else {
      _marks[d]![student] = newMark;
    }
    notifyListeners();
    await _saveCache();

    final fbPath = '/marks/$d/${Uri.encodeComponent(_fbKey(student))}';
    if (newMark.isEmpty) {
      await _netDelete(fbPath);
      _logAction('снял отметку за $d', student);
    } else {
      await _netPut(fbPath, newMark.toJson());
      _logAction('за $d: ${newMark.describe(withReason: true)}', student);
    }
  }

  Future<void> setStudentWholeDay({
    required DateTime date,
    required String student,
    required String code,
    String? msg,
    int? sickH,
  }) async {
    _pushUndo();
    final d = formatYmd(date);
    final current = getMark(date, student);
    final newMark = code.isEmpty
        ? DayMark.empty()
        : DayMark(
            pairs: [code, code, code, code],
            msg: msg,
            by: isHead ? 'h' : 's',
            count: current.count + 1,
            sickH: sickH,
          );
    _marks.putIfAbsent(d, () => {});
    if (newMark.isEmpty) {
      _marks[d]!.remove(student);
    } else {
      _marks[d]![student] = newMark;
    }
    notifyListeners();
    await _saveCache();

    final fbPath = '/marks/$d/${Uri.encodeComponent(_fbKey(student))}';
    if (newMark.isEmpty) {
      await _netDelete(fbPath);
      _logAction('снял отметку за $d', student);
    } else {
      await _netPut(fbPath, newMark.toJson());
      _logAction('за $d: ${newMark.describe(withReason: true)}', student);
    }
  }

  Future<void> bulkSetWholeDay({
    required DateTime date,
    required Iterable<String> targetStudents,
    required String code,
  }) async {
    if (!isHead || targetStudents.isEmpty) return;
    _pushUndo();
    final d = formatYmd(date);
    _marks.putIfAbsent(d, () => {});
    for (final st in targetStudents) {
      final newMark = code.isEmpty
          ? DayMark.empty()
          : DayMark(pairs: [code, code, code, code], by: 'h');
      if (newMark.isEmpty) {
        _marks[d]!.remove(st);
        _netDelete('/marks/$d/${Uri.encodeComponent(_fbKey(st))}');
      } else {
        _marks[d]![st] = newMark;
        _netPut('/marks/$d/${Uri.encodeComponent(_fbKey(st))}', newMark.toJson());
      }
    }
    notifyListeners();
    await _saveCache();
    _logAction(
      'массовая отметка (${code.isEmpty ? "снято" : code}) для ${targetStudents.length} чел. за $d',
      '',
    );
  }

  // --- Инструменты старосты: рандом, Тайный Санта, ручные часы ---
  Future<List<String>> runRandom(int count, {List<String>? customPool}) async {
    final pool = List<String>.of(customPool ?? _students);
    if (pool.isEmpty) return const [];
    pool.shuffle(Random());
    final picked = pool.take(count.clamp(1, pool.length)).toList();
    _lastRandomNames = picked;
    _lastRandomBy = _currentUser ?? 'Староста';
    notifyListeners();

    await _netPut('/cfg/randAlert', {
      'names': picked,
      't': DateTime.now().millisecondsSinceEpoch,
      'by': _lastRandomBy,
      'kind': customPool == null ? 'all' : 'list',
    });
    _logAction('запустил рандом: ${picked.join(", ")}', '');
    return picked;
  }

  Future<void> toggleSecretSanta() async {
    if (!isHead) return;
    if (_santaActive) {
      _santaActive = false;
      _santaMap = {};
      notifyListeners();
      await _netPut('/cfg/santa', false);
      await _netDelete('/cfg/santaMap');
      _logAction('отменил игру Тайный Санта', '');
    } else {
      final shuffled = List<String>.of(_students)..shuffle(Random());
      final map = <String, String>{};
      for (int i = 0; i < shuffled.length; i++) {
        map[shuffled[i]] = shuffled[(i + 1) % shuffled.length];
      }
      _santaActive = true;
      _santaMap = map;
      notifyListeners();
      await _netPut('/cfg/santa', true);
      await _netPut('/cfg/santaMap', map);
      _logAction('запустил игру Тайный Санта', '');
    }
  }

  /// Вносит часы по видам пропусков (карточка «Часы» на сайте). Пустой набор
  /// обнуляет внесённое. Отметки из приложения остаются.
  Future<void> saveManualHours(String student, Map<String, int> byCode) async {
    if (!isHead) return;
    final key = _fbKey(student);
    final clean = <String, int>{
      for (final e in byCode.entries)
        if (e.value > 0) e.key: e.value > 999 ? 999 : e.value,
    };
    if (clean.isEmpty) {
      _manualHours.remove(key);
    } else {
      _manualHours[key] = clean;
    }
    notifyListeners();
    if (clean.isEmpty) {
      await _netDelete('/hrs/${Uri.encodeComponent(key)}');
      _logAction('обнулил внесённые часы', student);
    } else {
      await _netPut('/hrs/${Uri.encodeComponent(key)}', clean);
      var total = 0;
      clean.forEach((c, h) {
        if (c != 'ПР') total += h;
      });
      final parts = clean.entries.map((e) => '${e.key} ${e.value}').join(', ');
      _logAction('внёс часы: $parts (всего $total ч)', student);
    }
  }

  /// «Вернуть прежнее» после сохранения часов.
  Future<void> restoreManualHours(
      String student, Map<String, int> previous) async {
    if (!isHead) return;
    final key = _fbKey(student);
    if (previous.isEmpty) {
      _manualHours.remove(key);
    } else {
      _manualHours[key] = Map<String, int>.of(previous);
    }
    notifyListeners();
    if (previous.isEmpty) {
      await _netDelete('/hrs/${Uri.encodeComponent(key)}');
    } else {
      await _netPut('/hrs/${Uri.encodeComponent(key)}', previous);
    }
    _logAction('вернул прежние внесённые часы', student);
  }

  /// Есть ли у студента стартовые часы («до журнала»).
  bool hasBaseHours(String student) => _baseHours.containsKey(_fbKey(student));

  /// «Сброс часов студента» из админки: удаляет стартовые часы (cfg `base`).
  Future<void> resetBaseHours(String student) async {
    if (!isHead) return;
    final key = _fbKey(student);
    if (_baseHours.remove(key) == null) return;
    notifyListeners();
    await _netDelete('/base/${Uri.encodeComponent(key)}');
    _logAction('сбросил стартовые часы', student);
  }

  Map<String, int> getManualHours(String student) =>
      _manualHours[_fbKey(student)] ?? const {};

  Map<String, StudentStats> calculateStats({String? fromYmd, String? toYmd}) {
    final result = <String, StudentStats>{};
    final hasRange = (fromYmd != null && fromYmd.isNotEmpty) ||
        (toYmd != null && toYmd.isNotEmpty);

    for (final st in _students) {
      final s = StudentStats();
      if (!hasRange) {
        final b = _baseHours[_fbKey(st)];
        if (b != null) {
          s.total += b.tot;
          s.unexcused += b.pn;
          if (b.pn > 0) s.byCode['ПН'] = b.pn;
        }
        final mh = _manualHours[_fbKey(st)];
        if (mh != null) {
          mh.forEach((code, h) {
            s.byCode[code] = (s.byCode[code] ?? 0) + h;
            if (code != 'ПР' && code != 'Н') s.total += h;
            if (code == 'ПН') s.unexcused += h;
          });
        }
      }
      result[st] = s;
    }

    _marks.forEach((date, dayMap) {
      if (fromYmd != null && fromYmd.isNotEmpty && date.compareTo(fromYmd) < 0) {
        return;
      }
      if (toYmd != null && toYmd.isNotEmpty && date.compareTo(toYmd) > 0) {
        return;
      }
      dayMap.forEach((st, mk) {
        final s = result.putIfAbsent(st, () => StudentStats());
        if ((mk.pairs.contains('Б') || mk.pairs.contains('Ц')) &&
            mk.sickH != null) {
          final code = mk.pairs.contains('Б') ? 'Б' : 'Ц';
          s.byCode[code] = (s.byCode[code] ?? 0) + mk.sickH!;
          s.total += mk.sickH!;
        } else {
          for (final c in mk.pairs) {
            if (c.isEmpty) continue;
            s.byCode[c] = (s.byCode[c] ?? 0) + 2;
            if (c != 'ПР' && c != 'Н') s.total += 2;
            if (c == 'ПН') s.unexcused += 2;
          }
        }
      });
    });

    return result;
  }

  String generateCsvExport() {
    final dates = _marks.keys.toList()..sort();
    final stMap = calculateStats();
    final buf = StringBuffer('﻿');
    buf.writeln(['Студент', ...dates, 'Всего часов', 'ПН часов', 'Н часов']
        .map((e) => '"${e.replaceAll('"', '""')}"')
        .join(';'));
    for (final st in _students) {
      final s = stMap[st] ?? StudentStats();
      final row = <String>[
        st,
        ...dates.map((d) {
          final mk = _marks[d]?[st];
          if (mk == null || mk.isEmpty) return '+';
          return '${mk.describe(withReason: true)} (${mk.missedHours} ч)';
        }),
        '${s.total}',
        '${s.unexcused}',
        '${s.byCode['Н'] ?? 0}',
      ];
      buf.writeln(row.map((e) => '"${e.replaceAll('"', '""')}"').join(';'));
    }
    return buf.toString();
  }

  Future<void> _netPut(String subPath, dynamic body) async {
    try {
      final uri = Uri.parse('$dbUrl${_groupPath(_group)}$subPath.json');
      await http
          .put(uri, body: jsonEncode(body))
          .timeout(const Duration(seconds: 8));
      _syncError = null;
    } catch (_) {
      _syncError = 'Сохранено локально (офлайн)';
      notifyListeners();
    }
  }

  Future<void> _netDelete(String subPath) async {
    try {
      final uri = Uri.parse('$dbUrl${_groupPath(_group)}$subPath.json');
      await http.delete(uri).timeout(const Duration(seconds: 8));
    } catch (_) {}
  }

  void _logAction(String action, String target) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = '${now}_${Random().nextInt(9999)}';
    final entry = {
      't': now,
      'w': _currentUser ?? 'Пользователь',
      'n': target,
      'a': action,
    };
    _logs.insert(
      0,
      LogEntry(
        timestamp: now,
        who: _currentUser ?? 'Пользователь',
        target: target,
        action: action,
      ),
    );
    _netPut('/log/$id', entry);
  }
}
