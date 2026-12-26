import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:site_core/site_core.dart';

const config = AppConfig(
  appId: 'test',
  appName: 'Test',
  appNameAr: 'Test',
  seedColor: 0xFF1565C0,
  proProductId: 'test_pro',
  removeAdsProductId: 'test_no_ads',
);

void main() {
  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // No Play service in tests: keep the plugin from trying to connect.
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    SharedPreferences.setMockInitialValues({});
    await Settings.load();
    await Billing.instance.init(config);
  });
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('a Play plan unlocks, and locks again when Play no longer lists it', () async {
    await Billing.instance.applyOwned({'test_pro'});
    expect(Settings.instance.proUnlocked, isTrue);
    expect(Settings.instance.adsRemoved, isTrue);
    await Billing.instance.applyOwned({});
    expect(Settings.instance.proUnlocked, isFalse);
    expect(Settings.instance.adsRemoved, isFalse);
  });

  test('a licence key bought elsewhere stays unlocked', () async {
    Settings.instance.proUnlocked = true;
    Settings.instance.adsRemoved = true;
    await Billing.instance.applyOwned({});
    expect(Settings.instance.proUnlocked, isTrue);
    expect(Settings.instance.adsRemoved, isTrue);
  });

  test('removing ads does not unlock Pro, and stays when a Pro plan ends', () async {
    await Billing.instance.applyOwned({'test_no_ads'});
    expect(Settings.instance.proUnlocked, isFalse);
    expect(Settings.instance.adsRemoved, isTrue);
    await Billing.instance.applyOwned({'test_pro', 'test_no_ads'});
    await Billing.instance.applyOwned({'test_no_ads'});
    expect(Settings.instance.proUnlocked, isFalse);
    expect(Settings.instance.adsRemoved, isTrue);
  });
}
