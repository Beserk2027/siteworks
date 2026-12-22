import 'package:site_core/site_core.dart';

import 'home.dart';

const config = AppConfig(
  appId: 'sitequote',
  showUnits: false,
  appName: 'SiteQuote',
  appNameAr: 'سايت كوت للعروض',
  seedColor: 0xFF1E5AA8,
  proProductId: 'sitequote_full',
  privacyPolicyUrl: 'privacy/sitequote.html',
);

/// Free version: 3 new documents a month, with a small footer line.
const freeDocs = MonthlyQuota('docs', 3);

void main() => runSiteApp(config, (_) => const HomePage());
