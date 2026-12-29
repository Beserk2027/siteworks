import 'package:site_core/site_core.dart';

import 'content.dart';
import 'home.dart';

const config = AppConfig(
  appId: 'toolpick',
  showUnits: false,
  showCurrency: true,
  appName: 'ToolPick',
  appNameAr: 'تول بيك لاختيار العدد',
  seedColor: 0xFF00897B,
  bannerAdUnitId: 'ca-app-pub-1635442727740491/2447518447',
  privacyPolicyUrl: 'privacy/toolpick.html',
);

/// Partner links live in a small JSON file so they can change without an app
/// update. Set the URL once the free hosting is ready.
final remote = RemoteConfig(configUrl('toolpick.json'), {'stores': defaultStores, 'disclosure': ''});

void main() => runSiteApp(config, (_) {
      remote.refresh();
      return const HomePage();
    });
