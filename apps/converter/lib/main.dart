import 'package:site_core/site_core.dart';

import 'home.dart';

const config = AppConfig(
  appId: 'converter',
  showUnits: false,
  appName: 'Unit & Trade Converter',
  appNameAr: 'محوّل الوحدات والتجارة',
  seedColor: 0xFF1F6FE0,
  adsEnabled: true,
  bannerAdUnitId: 'ca-app-pub-1635442727740491/2348464022',
  removeAdsProductId: 'converter_remove_ads',
  privacyPolicyUrl: 'privacy/converter.html',
);

void main() => runSiteApp(config, (_) => const HomePage());
