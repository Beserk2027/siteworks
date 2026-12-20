import 'dart:convert';

import 'package:http/http.dart' as http;

import 'app_config.dart';
import 'remote_config.dart';
import 'settings.dart';

enum LicenseResult { ok, invalid, wrongProduct, network }

/// Unlocks the paid version with a licence key bought on Gumroad. Gumroad's
/// licence check needs no secret key, and Gumroad charges only a share of
/// each sale, so there is no fixed cost.
class License {
  /// Gumroad product ids and checkout links per app, kept in the website's
  /// config/licences.json so they can be set without a new app version.
  static final remote = RemoteConfig(configUrl('licences.json'), {});

  static Map<String, dynamic> _entry(AppConfig c) =>
      ((remote.data[c.proProductId ?? ''] as Map?) ?? {}).cast<String, dynamic>();

  static String? productId(AppConfig c) => (_entry(c)['product_id'] as String?) ?? c.licenseProductId;
  static String? buyUrl(AppConfig c) => (_entry(c)['buy_url'] as String?) ?? c.buyUrl;

  static const _endpoint = 'https://api.gumroad.com/v2/licenses/verify';

  static Future<Map<String, dynamic>?> _verify(String productId, String key, {bool count = true}) async {
    final res = await http.post(
      Uri.parse(_endpoint),
      headers: {'Accept': 'application/json'},
      body: {'product_id': productId, 'license_key': key, 'increment_uses_count': '$count'},
    ).timeout(const Duration(seconds: 20));
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  /// True when the purchase is paid and, for a subscription, still running.
  static bool isActive(Map<String, dynamic> body) {
    if (body['success'] != true) return false;
    final p = (body['purchase'] as Map?) ?? {};
    if (p['refunded'] == true || p['chargebacked'] == true || p['disputed'] == true) return false;
    if (p['subscription_ended_at'] != null || p['subscription_failed_at'] != null) return false;
    return true;
  }

  static Future<LicenseResult> activate(AppConfig config, String key) async {
    final trimmed = key.trim();
    final product = productId(config);
    if (trimmed.isEmpty) return LicenseResult.invalid;
    if (product == null || product.isEmpty) return LicenseResult.wrongProduct;
    try {
      final body = await _verify(product, trimmed);
      if (body == null || !isActive(body)) return LicenseResult.invalid;
      await Settings.instance.setString('license_key', trimmed);
      await Settings.instance.setInt('license_checked', DateTime.now().millisecondsSinceEpoch);
      Settings.instance.proUnlocked = true;
      Settings.instance.adsRemoved = true;
      return LicenseResult.ok;
    } catch (_) {
      return LicenseResult.network;
    }
  }

  /// For subscriptions: re-checks a stored key about once a week and locks
  /// the paid features again when the subscription has ended. Offline or
  /// server errors keep the current state.
  static Future<void> revalidate(AppConfig config, {Duration every = const Duration(days: 7)}) async {
    final s = Settings.instance;
    final key = s.getString('license_key');
    final product = productId(config);
    if (key == null || key.isEmpty || product == null) return;
    final last = DateTime.fromMillisecondsSinceEpoch(s.getInt('license_checked'));
    if (DateTime.now().difference(last) < every) return;
    try {
      final body = await _verify(product, key, count: false);
      if (body == null) return;
      await s.setInt('license_checked', DateTime.now().millisecondsSinceEpoch);
      if (!isActive(body)) {
        s.proUnlocked = false;
        s.adsRemoved = false;
      }
    } catch (_) {}
  }
}
