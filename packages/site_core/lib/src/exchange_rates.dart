import 'dart:convert';

import 'package:http/http.dart' as http;

import 'settings.dart';

/// Free daily exchange rates (no key) from ExchangeRate-API's open endpoint.
/// Rates are cached on the device so they also work offline.
class ExchangeRates {
  static const source = 'https://open.er-api.com/v6/latest/USD';
  static const attributionUrl = 'https://www.exchangerate-api.com';
  static const _key = 'fx_cache';

  ExchangeRates(this.perUsd, this.updated);
  final Map<String, double> perUsd;
  final DateTime? updated;

  static ExchangeRates? cached() {
    final raw = Settings.instance.getString(_key);
    if (raw == null) return null;
    return _parse(raw);
  }

  static ExchangeRates? _parse(String raw) {
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      if (j['result'] != 'success') return null;
      final rates = (j['rates'] as Map).map(
          (k, v) => MapEntry(k as String, (v as num).toDouble()));
      final ts = j['time_last_update_unix'] as int?;
      return ExchangeRates(rates,
          ts == null ? null : DateTime.fromMillisecondsSinceEpoch(ts * 1000));
    } catch (_) {
      return null;
    }
  }

  /// Fetches fresh rates; falls back to the cache when offline.
  static Future<ExchangeRates?> load() async {
    try {
      final res = await http.get(Uri.parse(source)).timeout(const Duration(seconds: 15));
      final r = _parse(res.body);
      if (r != null) {
        await Settings.instance.setString(_key, res.body);
        return r;
      }
    } catch (_) {}
    return cached();
  }

  double convert(double amount, String from, String to) {
    final f = perUsd[from], t = perUsd[to];
    if (f == null || t == null || f == 0) return 0;
    return amount / f * t;
  }
}
