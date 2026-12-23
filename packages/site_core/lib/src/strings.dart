import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show DateFormat;

import 'input.dart';
import 'settings.dart';

/// Minimal two-language string table. Each app registers its own strings with
/// [Strings.register]; lookups fall back to English, then to the key itself.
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
    },
  };

  static void register(Map<String, Map<String, String>> extra) {
    extra.forEach((lang, map) => (_table[lang] ??= {}).addAll(map));
  }

  static String get(String key) {
    final lang = Settings.instance.languageCode;
    return _table[lang]?[key] ?? _table['en']?[key] ?? key;
  }

  static bool get isArabic => Settings.instance.languageCode == 'ar';

  static TextDirection get direction =>
      isArabic ? TextDirection.rtl : TextDirection.ltr;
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

/// Keeps a value and its Latin unit in reading order inside Arabic text:
/// without it "12 kg" is shown as "kg 12".
String ltr(String text) => Strings.isArabic ? '\u2066$text\u2069' : text;

/// Short alias used throughout the apps.
String tr(String key) => Strings.get(key);
