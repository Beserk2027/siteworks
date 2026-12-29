import 'package:site_core/site_core.dart';

import 'home.dart';

const config = AppConfig(
  appId: 'tradedocs',
  showUnits: false,
  showCurrency: true,
  appName: 'TradeDocs',
  appNameAr: 'تريد دوكس للمستندات التجارية',
  seedColor: 0xFF0D47A1,
  bannerAdUnitId: 'ca-app-pub-1635442727740491/5415986231',
  privacyPolicyUrl: 'privacy/tradedocs.html',
);

/// Partner offers (freight quotes, cargo insurance, payments) come from a
/// small JSON file so referral links can change without an app update.
final partners = RemoteConfig(configUrl('partners.json'), {'partners': <dynamic>[], 'disclosure': ''});

void main() => runSiteApp(config, (_) => const HomePage());
