import 'package:site_core/site_core.dart';

import 'home.dart';
import 'texts.dart';

const config = AppConfig(
  appId: 'healthkitchen',
  appName: 'Health Kitchen',
  appNameAr: 'مطبخ الصحة',
  seedColor: 0xFF2E7D32,
  adsEnabled: true,
  bannerAdUnitId: 'ca-app-pub-1635442727740491/3173451379',
  proProductId: 'healthkitchen_pro',
  privacyPolicyUrl: 'privacy/healthkitchen.html',
);

/// Partner shop links and the disclosure line live on the website, so they
/// can be added or changed without a new app version.
final links = RemoteConfig(configUrl('healthkitchen_links.json'), {'shop': <dynamic>[], 'disclosure': ''});

void main() => runSiteApp(config, (_) {
      registerTexts();
      links.refresh();
      return const LoadingGate();
    });
