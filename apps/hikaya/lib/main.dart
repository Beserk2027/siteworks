import 'package:site_core/site_core.dart';

import 'home.dart';

const config = AppConfig(
  appId: 'hikaya',
  appName: 'Hikaya',
  appNameAr: 'حكاية',
  seedColor: 0xFFB0285F,
  privacyPolicyUrl: 'privacy/hikaya.html',
  showUnits: false,
);

const repo = 'Beserk2027/siteworks';

/// The catalog and creator terms live on the free website, so series and the
/// revenue share can change without an app update.
final remote = RemoteConfig(configUrl('dramas.json'), {
  'commission_pct': 20,
  'submit_url': 'https://github.com/$repo/issues/new?template=drama.yml',
  'report_url': 'https://github.com/$repo/issues/new?template=report.yml',
  'series': <dynamic>[],
});

void main() => runSiteApp(config, (_) => const HomePage());
