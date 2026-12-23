import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App-wide settings stored on the device.
class Settings extends ChangeNotifier {
  Settings._(this._prefs);

  static late Settings instance;

  static Future<Settings> load() async {
    final prefs = await SharedPreferences.getInstance();
    instance = Settings._(prefs);
    return instance;
  }

  final SharedPreferences _prefs;

  /// The chosen language. Until one is chosen the app follows the device.
  String get languageCode =>
      _prefs.getString('lang') ?? (PlatformDispatcher.instance.locale.languageCode == 'ar' ? 'ar' : 'en');
  set languageCode(String v) {
    _prefs.setString('lang', v);
    notifyListeners();
  }

  bool get metric => _prefs.getBool('metric') ?? true;
  set metric(bool v) {
    _prefs.setBool('metric', v);
    notifyListeners();
  }

  bool get adsRemoved => _prefs.getBool('ads_removed') ?? false;
  set adsRemoved(bool v) {
    _prefs.setBool('ads_removed', v);
    notifyListeners();
  }

  bool get proUnlocked => _prefs.getBool('pro') ?? false;
  set proUnlocked(bool v) {
    _prefs.setBool('pro', v);
    notifyListeners();
  }

  String? getString(String key) => _prefs.getString(key);
  Future<void> setString(String key, String value) async {
    await _prefs.setString(key, value);
    notifyListeners();
  }

  int getInt(String key, [int fallback = 0]) => _prefs.getInt(key) ?? fallback;
  Future<void> setInt(String key, int value) => _prefs.setInt(key, value);
}
