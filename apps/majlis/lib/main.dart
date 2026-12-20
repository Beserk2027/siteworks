import 'package:site_core/site_core.dart';

import 'home.dart';

const config = AppConfig(
  appName: 'Majlis Feed',
  appNameAr: 'مجلس فيد',
  seedColor: 0xFF00796B,
  adsEnabled: true,
  proProductId: 'majlis_pro',
  privacyPolicyUrl: 'privacy/majlis.html',
);

void main() => runSiteApp(config, (_) => const HomePage());
