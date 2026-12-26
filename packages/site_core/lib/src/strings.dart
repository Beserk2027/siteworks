import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show DateFormat;

import 'input.dart';
import 'languages.dart';
import 'settings.dart';

/// String table by key, in English and Arabic. Each app registers its own
/// strings with [Strings.register]. Other languages are looked up by the
/// English text (see [Translations]), or by `@key` where the same English word
/// needs another translation. Lookups fall back to English, then to the key.
class Strings {
  static final Map<String, Map<String, String>> _table = {
    'en': {
      'settings': 'Settings',
      'language': 'Language',
      'units': 'Units',
      'metric': 'Metric',
      'imperial': 'Imperial',
      'remove_ads': 'Remove ads',
      'restore': 'Restore purchases',
      'unlock_pro': 'Unlock full version',
      'privacy': 'Privacy policy',
      'search': 'Search',
      'result': 'Result',
      'calculate': 'Calculate',
      'share': 'Share',
      'save': 'Save',
      'delete': 'Delete',
      'cancel': 'Cancel',
      'add': 'Add',
      'edit': 'Edit',
      'copy': 'Copy',
      'copied': 'Copied',
      'thanks': 'Thank you for your purchase',
      'purchase_failed': 'Purchase not completed',
      'store_unavailable': 'The store is not available on this device',
      'guidance': 'Results are estimates. Check them before ordering or building.',
      'yearly_terms': '{price} a year. It renews each year until you cancel. You can cancel at any time in Google Play, under Subscriptions.',
      'buy_full': 'Buy the full version',
      'enter_key': 'Enter licence key',
      'licence_key': 'Licence key',
      'activate': 'Activate',
      'key_ok': 'Full version unlocked. Thank you!',
      'key_invalid': 'That licence key is not valid.',
      'key_wrong': 'That key is for a different app.',
      'key_network': 'Could not reach the licence server. Check your connection.',
      'free_limit': 'You have reached the free limit. Unlock the full version to continue.',
      'full_version': 'Full version',
      'unlocked': 'Unlocked',
      'how_to': 'How to use',
      'how_watch': 'Watch how this app works',
      'how_watch_sub': 'A short video, about 20 seconds',
      'how_play': 'Play',
      'close': 'Close',
      'read_steps': 'Or read the steps',
      'video_offline': 'The video needs an internet connection. You can read the steps below.',
      'try_again': 'Try again',
      'play': 'Play video',
      'pause': 'Pause video',
      'delete_ask': 'Delete this?',
      'delete_note': 'It cannot be brought back.',
      'currency': 'Currency',
      'currency_search': 'Search by name or code',
      'currency_note': 'Changing the currency does not convert amounts you have already typed.',
      'currency_use': 'Use {code}',
      'rates_by': 'Rates by ExchangeRate-API',
      'watch_one_more': 'Watch a short ad and continue for free',
      'ad_choices': 'Ad privacy choices',
      'offer_own': 'Our app',
      'offer_partner': 'Sponsored',
    },
    'ar': {
      'settings': 'الإعدادات',
      'language': 'اللغة',
      'units': 'الوحدات',
      'metric': 'متري',
      'imperial': 'إمبراطوري',
      'remove_ads': 'إزالة الإعلانات',
      'restore': 'استعادة المشتريات',
      'unlock_pro': 'فتح النسخة الكاملة',
      'privacy': 'سياسة الخصوصية',
      'search': 'بحث',
      'result': 'النتيجة',
      'calculate': 'احسب',
      'share': 'مشاركة',
      'save': 'حفظ',
      'delete': 'حذف',
      'cancel': 'إلغاء',
      'add': 'إضافة',
      'edit': 'تعديل',
      'copy': 'نسخ',
      'copied': 'تم النسخ',
      'thanks': 'شكراً لشرائك',
      'purchase_failed': 'لم تكتمل عملية الشراء',
      'store_unavailable': 'المتجر غير متاح على هذا الجهاز',
      'guidance': 'النتائج تقديرية. تحقق منها قبل الطلب أو التنفيذ.',
      'yearly_terms': '{price} في السنة. يتجدد كل سنة حتى تلغيه. يمكنك الإلغاء في أي وقت من «الاشتراكات» في Google Play.',
      'buy_full': 'شراء النسخة الكاملة',
      'enter_key': 'إدخال مفتاح الترخيص',
      'licence_key': 'مفتاح الترخيص',
      'activate': 'تفعيل',
      'key_ok': 'تم فتح النسخة الكاملة. شكراً لك!',
      'key_invalid': 'مفتاح الترخيص غير صالح.',
      'key_wrong': 'هذا المفتاح لتطبيق آخر.',
      'key_network': 'تعذر الاتصال بخادم الترخيص. تحقق من الاتصال.',
      'free_limit': 'وصلت إلى الحد المجاني. افتح النسخة الكاملة للمتابعة.',
      'full_version': 'النسخة الكاملة',
      'unlocked': 'مفعّلة',
      'how_to': 'طريقة الاستخدام',
      'how_watch': 'شاهد كيف يعمل التطبيق',
      'how_watch_sub': 'فيديو قصير، حوالي ٢٠ ثانية',
      'how_play': 'تشغيل',
      'close': 'إغلاق',
      'read_steps': 'أو اقرأ الخطوات',
      'video_offline': 'يحتاج الفيديو إلى الإنترنت. يمكنك قراءة الخطوات أدناه.',
      'try_again': 'حاول مرة أخرى',
      'play': 'تشغيل الفيديو',
      'pause': 'إيقاف الفيديو',
      'delete_ask': 'هل تريد الحذف؟',
      'delete_note': 'لا يمكن استرجاعه بعد الحذف.',
      'currency': 'العملة',
      'currency_search': 'ابحث بالاسم أو الرمز',
      'currency_note': 'تغيير العملة لا يحوّل المبالغ التي أدخلتها من قبل.',
      'currency_use': 'استخدم {code}',
      'rates_by': 'الأسعار من ExchangeRate-API',
      'watch_one_more': 'شاهد إعلاناً قصيراً وتابع مجاناً',
      'ad_choices': 'خيارات خصوصية الإعلانات',
      'offer_own': 'من تطبيقاتنا',
      'offer_partner': 'إعلان',
    },
  };

  static void register(Map<String, Map<String, String>> extra) {
    extra.forEach((lang, map) => (_table[lang] ??= {}).addAll(map));
  }

  static String get(String key) {
    final lang = Settings.instance.languageCode;
    final own = _table[lang]?[key];
    if (own != null) return own;
    final en = _table['en']?[key];
    return Translations.find(lang, '@$key') ?? (en == null ? key : Translations.find(lang, en) ?? en);
  }

  static bool get isArabic => Settings.instance.languageCode == 'ar';

  static bool get isEnglish => Settings.instance.languageCode == 'en';

  /// Whether the chosen language is written from right to left.
  static bool get isRtl => rtlLanguages.contains(Settings.instance.languageCode);

  static TextDirection get direction => isRtl ? TextDirection.rtl : TextDirection.ltr;
}

/// A text in the chosen language, given its English and Arabic versions. The
/// other languages are looked up by the English text; without a translation
/// the English text is shown.
String pick(String en, String ar) {
  final lang = Settings.instance.languageCode;
  if (lang == 'en') return en;
  if (lang == 'ar') return ar.isEmpty ? en : ar;
  return Translations.find(lang, en) ?? en;
}

/// [pick] for each text of a list.
List<String> pickAll(List<String> en, List<String> ar) =>
    Strings.isArabic ? ar : [for (final t in en) pick(t, '')];

/// [pick] with values put in place of `{name}`.
String pickWith(String en, String ar, Map<String, Object> values) {
  var text = pick(en, ar);
  values.forEach((k, v) => text = text.replaceAll('{$k}', '$v'));
  return text;
}

/// Two-language label for PDFs, which are read by people on both sides of a
/// deal: English, then the chosen language (Arabic when that is English).
String pdfPair(String en, String ar, {String separator = ' / '}) {
  final other = Strings.isEnglish ? ar : pick(en, ar);
  return other == en ? en : '$en$separator$other';
}

/// A date in the chosen language, for example `localDate(DateFormat.yMMMd, d)`.
/// Digits stay 0-9 so they match the other numbers in the apps.
String localDate(DateFormat Function([String?]) style, DateTime date, {bool time = false}) {
  final f = style(Settings.instance.languageCode);
  if (time) f.add_Hm();
  return latinDigits(f.format(date));
}

/// A counted noun in Arabic: مصدر واحد, مصدران, 3 مصادر, 11 مصدراً.
String arabicCount(int n, {required String one, required String two, required String few, required String many}) =>
    switch (n) { 1 => one, 2 => two, _ => n % 100 >= 3 && n % 100 <= 10 ? '$n $few' : '$n $many' };

/// Chooses the form of a text that depends on a number. Forms are separated by
/// `|`: one|other, or one|few|many in Russian (1 день, 2 дня, 5 дней).
String pluralForm(String text, num n) {
  final forms = text.split('|');
  if (forms.length == 1) return text;
  final lang = Settings.instance.languageCode;
  final whole = n == n.roundToDouble();
  if (forms.length == 3) {
    final i = n.round();
    if (!whole) return forms[1]; // 1,5 дня
    if (i % 10 == 1 && i % 100 != 11) return forms[0];
    if (i % 10 >= 2 && i % 10 <= 4 && (i % 100 < 12 || i % 100 > 14)) return forms[1];
    return forms[2];
  }
  final single = switch (lang) { 'fr' || 'pt' || 'hi' || 'bn' => n < 2, _ => n == 1 };
  return forms[single ? 0 : 1];
}

/// Keeps a value and its Latin unit in reading order inside right-to-left
/// text: without it "12 kg" is shown as "kg 12".
String ltr(String text) => Strings.isRtl ? '\u2066$text\u2069' : text;

/// Short alias used throughout the apps.
String tr(String key) => Strings.get(key);
