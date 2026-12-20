import 'package:site_core/site_core.dart';

import 'home.dart';

const config = AppConfig(
  appName: 'SiteBook',
  appNameAr: 'سايت بوك لليومية',
  seedColor: 0xFF37474F,
  proProductId: 'sitebook_pro',
  privacyPolicyUrl: 'privacy/sitebook.html',
);

void main() => runSiteApp(config, (_) {
      License.revalidate(config);
      return const HomePage();
    });
