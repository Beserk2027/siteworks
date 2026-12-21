import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'app_config.dart';
import 'settings.dart';

/// Starts the Mobile Ads SDK when the app shows ads.
class Ads {
  static bool _started = false;

  static Future<void> init(AppConfig config) async {
    if (!config.adsEnabled || _started || kIsWeb) return;
    try {
      await MobileAds.instance.initialize();
      _started = true;
    } catch (_) {
      // Ads are optional: the app keeps working without them.
    }
  }

  static bool get started => _started;
}

/// An adaptive banner at the bottom of a screen. Shows nothing when ads are
/// off for this app, removed by purchase, or not loaded.
class BannerSlot extends StatefulWidget {
  const BannerSlot({super.key, required this.config});
  final AppConfig config;

  @override
  State<BannerSlot> createState() => _BannerSlotState();
}

class _BannerSlotState extends State<BannerSlot> {
  BannerAd? _ad;
  bool _loaded = false;

  bool get _wanted =>
      widget.config.adsEnabled &&
      Ads.started &&
      !Settings.instance.adsRemoved &&
      // A paid licence also removes ads in apps that have both.
      !(widget.config.isPaidApp && Settings.instance.proUnlocked);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ad == null && _wanted) _load();
  }

  Future<void> _load() async {
    final width = MediaQuery.of(context).size.width.truncate();
    final size =
        await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
    if (size == null || !mounted) return;
    _ad = BannerAd(
      adUnitId: widget.config.bannerAdUnitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) => setState(() => _loaded = true),
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          _ad = null;
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_wanted || !_loaded || _ad == null) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      child: SizedBox(
        width: _ad!.size.width.toDouble(),
        height: _ad!.size.height.toDouble(),
        child: AdWidget(ad: _ad!),
      ),
    );
  }
}
