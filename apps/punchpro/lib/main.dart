import 'package:site_core/site_core.dart';

import 'home.dart';

const config = AppConfig(
  appId: 'punchpro',
  showUnits: false,
  appName: 'PunchPro',
  appNameAr: 'بانش برو للملاحظات',
  seedColor: 0xFFC0392B,
  proProductId: 'punchpro_full',
  privacyPolicyUrl: 'privacy/punchpro.html',
);

void main() => runSiteApp(config, (_) => const HomePage());
