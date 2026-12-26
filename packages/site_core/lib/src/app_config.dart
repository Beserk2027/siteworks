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
    this.adsEnabled = false,
    this.bannerAdUnitId = testBannerAdUnitId,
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

  /// Whether this app shows banner ads (ad-supported apps).
  final bool adsEnabled;

  /// AdMob banner unit. Defaults to Google's public test unit until the real
  /// one is created in the AdMob account.
  final String bannerAdUnitId;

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

  /// Google's documented test banner unit for Android.
  static const testBannerAdUnitId = 'ca-app-pub-3940256099942544/6300978111';
}
