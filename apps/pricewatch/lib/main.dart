import 'package:site_core/site_core.dart';

import 'home.dart';

const config = AppConfig(
  appId: 'pricewatch',
  showUnits: false,
  showCurrency: true,
  appName: 'MaterialPrice Watch',
  appNameAr: 'مراقب أسعار المواد',
  seedColor: 0xFF6A1B9A,
  bannerAdUnitId: 'ca-app-pub-1635442727740491/5555587031',
  privacyPolicyUrl: 'privacy/pricewatch.html',
);

/// Market prices (built monthly by a free GitHub Actions job) and the
/// supplier directory, both hosted on GitHub Pages. Set the URLs once hosting
/// is ready.
final marketFeed = RemoteConfig(configUrl('prices.json'), {'series': <String, dynamic>{}, 'source': ''});
final directory = RemoteConfig(configUrl('suppliers.json'), {'suppliers': <dynamic>[], 'advertise_url': ''});

void main() => runSiteApp(config, (_) => const HomePage());
