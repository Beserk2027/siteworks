import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:site_core/site_core.dart';

const config = AppConfig(
  appId: 'test',
  appName: 'Test',
  appNameAr: 'Test',
  seedColor: 0xFF1565C0,
  proProductId: 'test_full',
);

Future<LicenseResult> activateWith(http.Response Function(http.Request) handler,
    {Map<String, dynamic>? entry}) async {
  SharedPreferences.setMockInitialValues({});
  await Settings.load();
  License.remote.reset();
  await Settings.instance.setString('rc_${License.remote.url.hashCode}',
      jsonEncode({'test_full': entry ?? {'provider': 'payhip', 'secret': 'prod_sk_x', 'buy_url': 'https://payhip.com/b/x'}}));
  return http.runWithClient(() => License.activate(config, ' KEY-1 '), () => MockClient((r) async => handler(r)));
}

void main() {
  test('valid Payhip key unlocks and sends the secret header', () async {
    late http.Request seen;
    final r = await activateWith((req) {
      seen = req;
      return http.Response(jsonEncode({'data': {'enabled': true, 'license_key': 'KEY-1', 'date': '2026-12-22 05:00:00'}}), 200);
    });
    expect(r, LicenseResult.ok);
    expect(seen.headers['product-secret-key'], 'prod_sk_x');
    expect(seen.url.queryParameters['license_key'], 'KEY-1');
    expect(Settings.instance.proUnlocked, isTrue);
  });

  test('wrong key (400, data list) is invalid, not a network error', () async {
    final r = await activateWith((_) => http.Response('{"data":[],"error":true}', 400));
    expect(r, LicenseResult.invalid);
  });

  test('refunded key (enabled false) is invalid', () async {
    final r = await activateWith((_) => http.Response(jsonEncode({'data': {'enabled': false}}), 200));
    expect(r, LicenseResult.invalid);
  });

  test('yearly key older than 365 days is invalid', () async {
    final r = await activateWith(
        (_) => http.Response(jsonEncode({'data': {'enabled': true, 'date': '2024-01-01 00:00:00'}}), 200),
        entry: {'provider': 'payhip', 'secret': 'prod_sk_x', 'valid_days': 365});
    expect(r, LicenseResult.invalid);
  });

  test('missing secret means not set up yet', () async {
    final r = await activateWith((_) => http.Response('', 200), entry: {'provider': 'payhip', 'secret': ''});
    expect(r, LicenseResult.wrongProduct);
  });
}
