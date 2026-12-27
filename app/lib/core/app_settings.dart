import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'theme/theme_registry.dart';

/// Версия как в iOS: «27.3», «28» (без хвоста «.0» и номера сборки).
String prettyVersion(String v) {
  var s = v.trim();
  while (s.endsWith('.0')) {
    s = s.substring(0, s.length - 2);
  }
  return s;
}

/// Настройки устройства из окна «⚙️ Настройки».
/// Ключи те же, что на сайте: set:vib, set:oled, perf:mode, bio:delay.
class AppSettings extends ChangeNotifier {
  AppSettings._();
  static final AppSettings instance = AppSettings._();

  bool vib = true;
  bool bio = false;

  /// Через сколько минут после сворачивания блокировать: '0' (сразу), '2', '10'.
  String bioDelay = '2';

  /// 'auto', 'high' (плавный) или 'low' (экономный).
  String perf = 'auto';
  bool oled = false;
  bool snow = true;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    vib = p.getBool('set:vib') ?? true;
    bio = p.getBool('set:bio') ?? false;
    bioDelay = p.getString('bio:delay') ?? '2';
    perf = p.getString('perf:mode') ?? 'auto';
    oled = p.getBool('set:oled') ?? false;
    snow = p.getBool('set:snow') ?? true;
    kOledBlack = oled;
    notifyListeners();
  }

  Future<void> setVib(bool v) async {
    vib = v;
    notifyListeners();
    (await SharedPreferences.getInstance()).setBool('set:vib', v);
  }

  Future<void> setBio(bool v) async {
    bio = v;
    notifyListeners();
    (await SharedPreferences.getInstance()).setBool('set:bio', v);
  }

  Future<void> setBioDelay(String v) async {
    bioDelay = v;
    notifyListeners();
    (await SharedPreferences.getInstance()).setString('bio:delay', v);
  }

  Future<void> setSnow(bool v) async {
    snow = v;
    notifyListeners();
    (await SharedPreferences.getInstance()).setBool('set:snow', v);
  }

  Future<void> setPerf(String v) async {
    perf = v;
    notifyListeners();
    (await SharedPreferences.getInstance()).setString('perf:mode', v);
  }

  Future<void> setOled(bool v) async {
    oled = v;
    kOledBlack = v;
    notifyListeners();
    (await SharedPreferences.getInstance()).setBool('set:oled', v);
  }

  /// «Сбросить»: как на сайте, биометрия и OLED не меняются.
  Future<void> resetDefaults() async {
    vib = true;
    bioDelay = '2';
    perf = 'auto';
    snow = true;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setBool('set:vib', true);
    await p.setString('bio:delay', '2');
    await p.setString('perf:mode', 'auto');
    await p.setBool('set:snow', true);
  }
}
