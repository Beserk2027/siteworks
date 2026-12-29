import 'package:site_core/site_core.dart';

import 'home.dart';
import 'model.dart';

const config = AppConfig(
  appId: 'crewclock',
  showUnits: false,
  showCurrency: true,
  appName: 'CrewClock',
  appNameAr: 'كرو كلوك للحضور',
  seedColor: 0xFF2E7D32,
  bannerAdUnitId: 'ca-app-pub-1635442727740491/6060506571',
  rewardedAdUnitId: 'ca-app-pub-1635442727740491/7560244323',
  proProductId: 'crewclock_full',
  privacyPolicyUrl: 'privacy/crewclock.html',
);

void main() => runSiteApp(config, (_) => const HomePage(), prepare: Repo.migrate);
