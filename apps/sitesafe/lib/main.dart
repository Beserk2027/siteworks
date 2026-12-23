import 'package:site_core/site_core.dart';

import 'home.dart';

const config = AppConfig(
  appId: 'sitesafe',
  showUnits: false,
  appName: 'SiteSafe Toolbox',
  appNameAr: 'صندوق السلامة للموقع',
  seedColor: 0xFFF2A900,
  adsEnabled: true,
  bannerAdUnitId: 'ca-app-pub-1635442727740491/4548599450',
  removeAdsProductId: 'sitesafe_remove_ads',
  privacyPolicyUrl: 'privacy/sitesafe.html',
);

void main() => runSiteApp(config, (_) => const HomePage());
