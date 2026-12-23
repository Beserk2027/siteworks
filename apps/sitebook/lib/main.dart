import 'package:site_core/site_core.dart';

import 'home.dart';

const config = AppConfig(
  appId: 'sitebook',
  showUnits: false,
  appName: 'SiteBook',
  appNameAr: 'سايت بوك ليوميات الموقع',
  seedColor: 0xFF37474F,
  proProductId: 'sitebook_pro',
  privacyPolicyUrl: 'privacy/sitebook.html',
);

void main() => runSiteApp(config, (_) => const HomePage());
