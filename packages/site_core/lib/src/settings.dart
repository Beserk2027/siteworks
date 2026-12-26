import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'currency.dart';
import 'languages.dart';

/// App-wide settings stored on the device.
class Settings extends ChangeNotifier {
  Settings._(this._prefs);

  static late Settings instance;

  static Future<Settings> load() async {
    final prefs = await SharedPreferences.getInstance();
    instance = Settings._(prefs);
    await Translations.load(instance.languageCode);
    await CurrencyNames.load();
    return instance;
  }

  final SharedPreferences _prefs;

  /// The chosen language. Until one is chosen the app follows the device.
  String get languageCode {
    final chosen = _prefs.getString('lang');
    return chosen != null && isAppLanguage(chosen) ? chosen : deviceLanguage();
  }

  /// Switches at once when the language needs no file or is already loaded,
  /// and otherwise as soon as its texts have been read.
  set languageCode(String v) {
    if (Translations.isReady(v)) {
      _setLanguage(v);
    } else {
      Translations.load(v).then((_) => _setLanguage(v));
    }
  }

  void _setLanguage(String v) {
    _prefs.setString('lang', v);
    notifyListeners();
  }

  /// Set at the start of an app. The web apps share one storage, and a currency
  /// chosen in one must not change what the amounts in another one mean.
  String appId = '';

  String get _currencyKey => 'currency_$appId';

  /// The currency the user chose for this app, or null.
  String? get chosenCurrency {
    final c = _prefs.getString(_currencyKey);
    return c == null || c.isEmpty ? null : c;
  }

  /// The currency for new documents and amounts: the chosen one, or until then
  /// the one of the phone's country.
  String get currency => chosenCurrency ?? deviceCurrency();
  set currency(String v) {
    _prefs.setString(_currencyKey, v);
    notifyListeners();
  }

  bool get metric => _prefs.getBool('metric') ?? true;
  set metric(bool v) {
    _prefs.setBool('metric', v);
    notifyListeners();
  }

  /// Key of something bought. The web apps share one storage, and buying one
  /// app must not unlock the others there.
  String ownKey(String key) => kIsWeb ? '${key}_$appId' : key;

  bool get adsRemoved => _prefs.getBool(ownKey('ads_removed')) ?? false;
  set adsRemoved(bool v) {
    _prefs.setBool(ownKey('ads_removed'), v);
    notifyListeners();
  }

  bool get proUnlocked => _prefs.getBool(ownKey('pro')) ?? false;
  set proUnlocked(bool v) {
    _prefs.setBool(ownKey('pro'), v);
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
