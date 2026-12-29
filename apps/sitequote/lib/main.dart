import 'package:site_core/site_core.dart';

import 'home.dart';
import 'model.dart';

const config = AppConfig(
  appId: 'sitequote',
  showUnits: false,
  showCurrency: true,
  appName: 'SiteQuote',
  appNameAr: 'سايت كوت للعروض',
  seedColor: 0xFF1E5AA8,
  bannerAdUnitId: 'ca-app-pub-1635442727740491/3213805204',
  rewardedAdUnitId: 'ca-app-pub-1635442727740491/3812571008',
  proProductId: 'sitequote_full',
  privacyPolicyUrl: 'privacy/sitequote.html',
);

/// Free version: 3 new documents a month and up to 2 more for watching ads, with a small footer line.
const freeDocs = MonthlyQuota('docs', 3, bonus: AdBonus('docs', max: 2, monthly: true));

void main() => runSiteApp(config, (_) => const HomePage(), prepare: Repo.migrate);
