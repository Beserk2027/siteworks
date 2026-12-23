import 'package:site_core/site_core.dart';

import 'home.dart';

const config = AppConfig(
  appId: 'globeline',
  showUnits: false,
  appName: 'Globeline',
  appNameAr: 'غلوب لاين',
  seedColor: 0xFF00796B,
  adsEnabled: true,
  bannerAdUnitId: 'ca-app-pub-1635442727740491/6318489466',
  proProductId: 'globeline_pro',
  privacyPolicyUrl: 'privacy/globeline.html',
);

void main() => runSiteApp(config, (_) => const HomePage());
