/// True in builds made for Google Play (`--dart-define=STORE=play`). Google
/// requires its own billing there and allows no link to another checkout, so
/// these builds sell through Play and never show Payhip or licence keys.
/// Uptodown, other stores and the website use the normal build.
const playBuild = String.fromEnvironment('STORE') == 'play';

/// Per-app settings. Each app passes one of these to [SiteApp].
class AppConfig {
  const AppConfig({
    required this.appId,
    required this.appName,
    required this.appNameAr,
    required this.seedColor,
    this.bannerAdUnitId = '',
    this.rewardedAdUnitId = '',
    this.removeAdsProductId,
    this.proProductId,
    this.privacyPolicyUrl,
    this.buyUrl,
    this.licenseProductId,
    this.usePlayBilling = playBuild,
    this.showUnits = true,
    this.showCurrency = false,
  });

  /// Short name used in file names, such as `sitequote`.
  final String appId;
  final String appName;
  final String appNameAr;
  final int seedColor;

  /// AdMob units for people who have not bought the app: the banner, and the
  /// video they can choose to watch at a free limit. An empty one is off. Each
  /// app also needs its own AdMob App ID in AndroidManifest.xml.
  final String bannerAdUnitId, rewardedAdUnitId;

  bool get adsEnabled => bannerAdUnitId.isNotEmpty || rewardedAdUnitId.isNotEmpty;

  /// Play Billing product that removes ads, if offered.
  final String? removeAdsProductId;

  /// Play Billing product that unlocks the paid version, if offered.
  final String? proProductId;

  final String? privacyPolicyUrl;

  /// Checkout page where the paid version is sold outside Google Play (for
  /// example a Gumroad product page). Buyers receive a licence key.
  final String? buyUrl;

  /// Gumroad product id that licence keys must belong to.
  final String? licenseProductId;

  /// Sell through Google Play Billing instead of licence keys. On in Google
  /// Play builds only.
  final bool usePlayBilling;

  /// Whether the settings page offers metric or imperial units.
  final bool showUnits;

  /// Whether the settings page offers the currency for amounts.
  final bool showCurrency;

  bool get isPaidApp => proProductId != null;
}
