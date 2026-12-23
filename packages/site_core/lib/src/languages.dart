import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

/// The languages offered in every app: code, name in that language, and name
/// in English. English and Arabic are written in the Dart code; the others are
/// read from `assets/i18n/<code>.json`, keyed by the English text.
///
/// To add a language, add it here and add its JSON files, then run
/// `python3 tools/i18n/check.py`.
const appLanguages = <(String code, String name, String english)>[
  ('en', 'English', 'English'),
  ('ar', 'العربية', 'Arabic'),
  ('bn', 'বাংলা', 'Bengali'),
  ('zh', '简体中文', 'Chinese (Simplified)'),
  ('fil', 'Filipino', 'Filipino'),
  ('fr', 'Français', 'French'),
  ('de', 'Deutsch', 'German'),
  ('hi', 'हिन्दी', 'Hindi'),
  ('id', 'Bahasa Indonesia', 'Indonesian'),
  ('pt', 'Português', 'Portuguese'),
  ('ru', 'Русский', 'Russian'),
  ('es', 'Español', 'Spanish'),
  ('tr', 'Türkçe', 'Turkish'),
  ('ur', 'اردو', 'Urdu'),
];

/// Languages written from right to left.
const rtlLanguages = {'ar', 'ur'};

bool isAppLanguage(String code) => appLanguages.any((l) => l.$1 == code);

String languageName(String code) => appLanguages.firstWhere((l) => l.$1 == code, orElse: () => appLanguages.first).$2;

String languageEnglishName(String code) => appLanguages.firstWhere((l) => l.$1 == code, orElse: () => appLanguages.first).$3;

/// The first of the phone's languages that the apps offer, or English.
String deviceLanguage() {
  for (final l in PlatformDispatcher.instance.locales) {
    // Older Android versions use the former codes of these two.
    final code = switch (l.languageCode) { 'tl' => 'fil', 'in' => 'id', final c => c };
    if (isAppLanguage(code)) return code;
  }
  return 'en';
}

/// Translations of the current language, keyed by the English text.
class Translations {
  static final Map<String, Map<String, String>> _loaded = {};

  /// True for English and Arabic, which need no file, and for loaded languages.
  static bool isReady(String lang) => lang == 'en' || lang == 'ar' || _loaded.containsKey(lang);

  /// Reads the shared texts and the app's own texts of [lang].
  static Future<void> load(String lang) async {
    if (isReady(lang)) return;
    final all = <String, String>{};
    for (final path in ['packages/site_core/assets/i18n/$lang.json', 'assets/i18n/$lang.json']) {
      try {
        // Decoded from bytes: loadString hands large files to an isolate.
        final data = await rootBundle.load(path);
        final json = jsonDecode(utf8.decode(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes)));
        all.addAll((json as Map).cast<String, String>());
      } catch (_) {
        // Tests and apps without own texts have only one of the two files.
      }
    }
    _loaded[lang] = all;
  }

  /// The translation of [english] in [lang], or null.
  static String? find(String lang, String english) => _loaded[lang]?[english];

  @visibleForTesting
  static void set(String lang, Map<String, String> texts) => _loaded[lang] = texts;
}
