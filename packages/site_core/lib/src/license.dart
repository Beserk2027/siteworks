import 'dart:convert';

import 'package:http/http.dart' as http;

import 'app_config.dart';
import 'remote_config.dart';
import 'settings.dart';

enum LicenseResult { ok, invalid, wrongProduct, network }

/// Unlocks the paid version with a licence key bought on Payhip (paid out
/// through PayPal, works for individuals in the UAE) or Gumroad. Both only
/// take a share of each sale, so there is no fixed cost.
///
/// The website's config/licences.json holds, per paid product:
///   provider   "payhip" (default when "secret" is set) or "gumroad"
///   product_id Gumroad product id (Gumroad only)
///   secret     Payhip product secret key (Payhip only)
///   buy_url    the checkout page
///   valid_days optional: the key expires this many days after purchase,
///              used for SiteBook's yearly plan
class License {
  static final remote = RemoteConfig(configUrl('licences.json'), {});

  static Map<String, dynamic> _entry(AppConfig c) =>
      ((remote.data[c.proProductId ?? ''] as Map?) ?? {}).cast<String, dynamic>();

  static String _provider(Map<String, dynamic> e) =>
      (e['provider'] as String?) ?? ((e['secret'] as String? ?? '').isNotEmpty ? 'payhip' : 'gumroad');

  static String? productId(AppConfig c) => (_entry(c)['product_id'] as String?) ?? c.licenseProductId;
  static String? buyUrl(AppConfig c) {
    final u = _entry(c)['buy_url'] as String?;
    return (u != null && u.isNotEmpty) ? u : c.buyUrl;
  }

  static bool _configured(AppConfig c) {
    final e = _entry(c);
    return _provider(e) == 'payhip'
        ? (e['secret'] as String? ?? '').isNotEmpty
        : (productId(c) ?? '').isNotEmpty;
  }

  /// Returns true (active), false (not valid), or throws on network errors.
  static Future<bool> _check(AppConfig c, String key, {bool count = true}) async {
    final e = _entry(c);
    if (_provider(e) == 'payhip') {
      final headers = {'product-secret-key': e['secret'] as String, 'Accept': 'application/json'};
      final res = await http
          .get(Uri.parse('https://payhip.com/api/v2/license/verify?license_key=${Uri.encodeQueryComponent(key)}'),
              headers: headers)
          .timeout(const Duration(seconds: 20));
      if (res.statusCode >= 500) throw Exception('server');
      if (res.body.trim().isEmpty) return false;
      // A wrong key comes back as 400 {"data":[],"error":true}.
      final body = jsonDecode(res.body);
      final data = body is Map ? body['data'] : null;
      if (data is! Map || data['enabled'] != true) return false;
      return _withinDays(e, data['date']);
    }
    final res = await http.post(
      Uri.parse('https://api.gumroad.com/v2/licenses/verify'),
      headers: {'Accept': 'application/json'},
      body: {'product_id': productId(c) ?? '', 'license_key': key, 'increment_uses_count': '$count'},
    ).timeout(const Duration(seconds: 20));
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (!isActive(body)) return false;
    return _withinDays(e, ((body['purchase'] as Map?) ?? {})['sale_timestamp']);
  }

  static bool _withinDays(Map<String, dynamic> e, Object? purchased) {
    final days = (e['valid_days'] as num?)?.toInt();
    if (days == null || days <= 0) return true;
    DateTime? when = purchased is String ? DateTime.tryParse(purchased) : null;
    when ??= purchased is num ? DateTime.fromMillisecondsSinceEpoch(purchased.toInt() * 1000) : null;
    // Unknown date format: fall back to when this phone first activated the key.
    when ??= DateTime.fromMillisecondsSinceEpoch(
        Settings.instance.getInt(Settings.instance.ownKey('license_first')) == 0
            ? DateTime.now().millisecondsSinceEpoch
            : Settings.instance.getInt(Settings.instance.ownKey('license_first')));
    return DateTime.now().difference(when).inDays < days;
  }

  /// Gumroad: true when the purchase is paid and, for a subscription, still running.
  static bool isActive(Map<String, dynamic> body) {
    if (body['success'] != true) return false;
    final p = (body['purchase'] as Map?) ?? {};
    if (p['refunded'] == true || p['chargebacked'] == true || p['disputed'] == true) return false;
    if (p['subscription_ended_at'] != null || p['subscription_failed_at'] != null) return false;
    return true;
  }

  static Future<LicenseResult> activate(AppConfig config, String key) async {
    final trimmed = key.trim();
    if (trimmed.isEmpty) return LicenseResult.invalid;
    if (!_configured(config)) return LicenseResult.wrongProduct;
    try {
      if (!await _check(config, trimmed)) return LicenseResult.invalid;
      final s = Settings.instance;
      if (s.getString(s.ownKey('license_key')) != trimmed || s.getInt(s.ownKey('license_first')) == 0) {
        await s.setInt(s.ownKey('license_first'), DateTime.now().millisecondsSinceEpoch);
      }
      await s.setString(s.ownKey('license_key'), trimmed);
      await s.setInt(s.ownKey('license_checked'), DateTime.now().millisecondsSinceEpoch);
      s.proUnlocked = true;
      s.adsRemoved = true;
      return LicenseResult.ok;
    } catch (_) {
      return LicenseResult.network;
    }
  }

  /// Re-checks a stored key about once a week and locks the paid features
  /// again when it was refunded or has expired. Offline or server errors
  /// keep the current state.
  static Future<void> revalidate(AppConfig config, {Duration every = const Duration(days: 7)}) async {
    final s = Settings.instance;
    final key = s.getString(s.ownKey('license_key'));
    if (key == null || key.isEmpty || !_configured(config)) return;
    final last = DateTime.fromMillisecondsSinceEpoch(s.getInt(s.ownKey('license_checked')));
    if (DateTime.now().difference(last) < every) return;
    try {
      final ok = await _check(config, key, count: false);
      await s.setInt(s.ownKey('license_checked'), DateTime.now().millisecondsSinceEpoch);
      if (!ok) {
        s.proUnlocked = false;
        s.adsRemoved = false;
      }
    } catch (_) {}
  }
}
