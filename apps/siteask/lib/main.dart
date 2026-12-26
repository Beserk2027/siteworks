import 'package:site_core/site_core.dart';

import 'ai.dart';
import 'home.dart';

const config = AppConfig(
  appId: 'siteask',
  showUnits: false,
  showCurrency: true,
  appName: 'SiteAsk AI',
  appNameAr: 'سايت آسك للذكاء الاصطناعي',
  seedColor: 0xFF5E35B1,
  bannerAdUnitId: 'ca-app-pub-1635442727740491/1909480324',
  rewardedAdUnitId: 'ca-app-pub-1635442727740491/1184069514',
  proProductId: 'siteask_pro',
  privacyPolicyUrl: 'privacy/siteask.html',
);

void main() => runSiteApp(config, (_) {
      remote.refresh();
      return const HomePage();
    });
