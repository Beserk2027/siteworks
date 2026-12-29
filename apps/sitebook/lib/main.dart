import 'package:site_core/site_core.dart';

import 'home.dart';

const config = AppConfig(
  appId: 'sitebook',
  showUnits: false,
  appName: 'SiteBook',
  appNameAr: 'سايت بوك ليوميات الموقع',
  seedColor: 0xFF37474F,
  bannerAdUnitId: 'ca-app-pub-1635442727740491/2140396686',
  rewardedAdUnitId: 'ca-app-pub-1635442727740491/3676839638',
  proProductId: 'sitebook_pro',
  privacyPolicyUrl: 'privacy/sitebook.html',
);

void main() => runSiteApp(config, (_) => const HomePage());
