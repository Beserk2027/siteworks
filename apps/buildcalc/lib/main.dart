import 'package:site_core/site_core.dart';

import 'home.dart';

const config = AppConfig(
  appId: 'buildcalc',
  showCurrency: true,
  appName: 'BuildCalc Suite',
  appNameAr: 'حاسبة البناء',
  seedColor: 0xFFE07A1F,
  adsEnabled: true,
  removeAdsProductId: 'buildcalc_remove_ads',
  privacyPolicyUrl: 'privacy/buildcalc.html',
);

void main() => runSiteApp(config, (_) => const HomePage());
