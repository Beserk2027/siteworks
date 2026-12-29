import 'package:site_core/site_core.dart';

import 'home.dart';

const config = AppConfig(
  appId: 'punchpro',
  showUnits: false,
  appName: 'PunchPro',
  appNameAr: 'بانش برو للملاحظات',
  seedColor: 0xFFC0392B,
  bannerAdUnitId: 'ca-app-pub-1635442727740491/3312567070',
  rewardedAdUnitId: 'ca-app-pub-1635442727740491/7480353279',
  proProductId: 'punchpro_full',
  privacyPolicyUrl: 'privacy/punchpro.html',
);

void main() => runSiteApp(config, (_) => const HomePage());
