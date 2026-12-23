import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart' show NumberFormat;

import 'currency_data.dart';
import 'settings.dart';

export 'currency_data.dart' show currencyDecimals;

/// Names of the currencies in every language of the apps.
class CurrencyNames {
  static Map<String, dynamic> _names = const {};

  static Future<void> load() async {
    if (_names.isNotEmpty) return;
    try {
      final data = await rootBundle.load('packages/site_core/assets/currencies.json');
      _names = jsonDecode(utf8.decode(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes))) as Map<String, dynamic>;
    } catch (_) {
      // Without the file the codes are shown alone.
    }
  }

  static String? find(String lang, String code) => (_names[lang] as Map?)?[code] as String?;
}

/// The name of a currency in the chosen language, or null for a code that is
/// not in the list.
String? currencyName(String code) => CurrencyNames.find(Settings.instance.languageCode, code);

/// For example "KWD · Kuwaiti Dinar".
String currencyLabel(String code) {
  final name = currencyName(code);
  return name == null ? code : '$code · $name';
}

/// Decimals of a currency: 3 for KWD, 0 for JPY, and 2 for a sign or short
/// form the user typed.
int decimalsOf(String code) => currencyDecimals[code] ?? 2;

/// The currency of the phone's country, or US dollars.
String deviceCurrency() {
  for (final l in PlatformDispatcher.instance.locales) {
    final c = countryCurrency[l.countryCode];
    if (c != null) return c;
  }
  return 'USD';
}

/// [v] to the smallest unit of the currency, so the lines of a document add up
/// to its total.
double roundMoney(double v, String code) {
  if (!v.isFinite) return 0;
  final p = math.pow(10, decimalsOf(code));
  // The factor makes up for halves that are stored a hair too low (1.005).
  return (v * p * (1 + 1e-12)).roundToDouble() / p + 0.0;
}

/// An amount without its currency, with the right number of decimals. A [rate]
/// (a price for one unit) keeps up to four, so 0.125 is not shown as 0.13.
String formatMoney(double v, String code, {bool rate = false}) {
  final d = decimalsOf(code);
  final min = '0' * d, more = rate ? '#' * (4 - d) : '';
  final digits = '$min$more';
  final value = rate ? v : roundMoney(v, code);
  return NumberFormat(digits.isEmpty ? '#,##0' : '#,##0.$digits', 'en').format(value.isFinite ? value : 0);
}

/// An amount with its currency: "KWD 1,250.500". Codes are used instead of
/// signs because $ or £ alone stands for several currencies.
String moneyText(double v, String code, {bool rate = false}) {
  final amount = formatMoney(v, code, rate: rate);
  return code.isEmpty ? amount : '$code $amount';
}
