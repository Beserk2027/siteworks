import 'package:site_core/site_core.dart';

import 'home.dart';

const config = AppConfig(
  appId: 'globeline',
  showUnits: false,
  appName: 'Globeline',
  appNameAr: 'غلوب لاين',
  seedColor: 0xFF00796B,
  adsEnabled: true,
  proProductId: 'globeline_pro',
  privacyPolicyUrl: 'privacy/globeline.html',
);

void main() => runSiteApp(config, (_) => const HomePage());
