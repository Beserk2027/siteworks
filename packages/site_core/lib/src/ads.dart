import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import 'app_config.dart';
import 'offers.dart';
import 'settings.dart';

/// Google ads for people who have not bought the app. Off on the web, after a
/// purchase, and in apps whose AdMob codes are not set yet.
class Ads {
  static final ValueNotifier<bool> _started = ValueNotifier(false);
  static bool _busy = false;
  static bool _personal = true;

  /// Changes to true once ads may be requested.
  static ValueListenable<bool> get state => _started;
  static bool get started => _started.value;

  /// True for people who bought the full version or removed the ads.
  static bool get removed => Settings.instance.adsRemoved || Settings.instance.proUnlocked;

  static AdRequest get request => AdRequest(nonPersonalizedAds: _personal ? null : true);

  /// Asks for consent where the law requires it (Google shows its own form,
  /// set up in AdMob under Privacy & messaging) and then starts the ads.
  static Future<void> init(AppConfig config) async {
    if (!config.adsEnabled || started || _busy || kIsWeb || removed) return;
    _busy = true;
    try {
      if (!await _consent()) return;
      await MobileAds.instance.initialize();
      _started.value = true;
      Rewarded.preload(config);
    } catch (_) {
      // Ads are optional: the app keeps working without them.
    } finally {
      _busy = false;
    }
  }

  /// False when the person must consent to ads and has not.
  static Future<bool> _consent() async {
    final updated = Completer<bool>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => updated.complete(true),
      (_) => updated.complete(false),
    );
    if (!await updated.future.timeout(const Duration(seconds: 15), onTimeout: () => false)) {
      // No connection, or no consent message set up in AdMob: nobody was
      // asked, so only ads that do not use personal data.
      _personal = await ConsentInformation.instance.canRequestAds();
      return true;
    }
    final closed = Completer<void>();
    await ConsentForm.loadAndShowConsentFormIfRequired((_) {
      if (!closed.isCompleted) closed.complete();
    });
    await closed.future;
    return ConsentInformation.instance.canRequestAds();
  }

  /// Whether this person must be able to change the consent they gave.
  static Future<bool> get privacyChoices async {
    if (!started) return false;
    try {
      return await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      return false;
    }
  }

  static Future<void> showPrivacyChoices() => ConsentForm.showPrivacyOptionsForm((_) {});
}

/// A short video the person chooses to watch to get something free.
class Rewarded {
  static final ValueNotifier<bool> _ready = ValueNotifier(false);
  static RewardedAd? _ad;
  static bool _loading = false;
  static AppConfig? _config;

  /// True while a video is loaded. Offer it only then, so that no button
  /// leads nowhere.
  static ValueListenable<bool> get ready => _ready;

  @visibleForTesting
  static set debugReady(bool v) => _ready.value = v;

  static void preload(AppConfig config) {
    _config = config;
    if (config.rewardedAdUnitId.isEmpty || !Ads.started || Ads.removed || _ad != null || _loading) return;
    _loading = true;
    RewardedAd.load(
      adUnitId: config.rewardedAdUnitId,
      request: Ads.request,
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _ad = ad;
          _loading = false;
          _ready.value = true;
        },
        onAdFailedToLoad: (_) => _loading = false,
      ),
    );
  }

  /// Shows the video; completes with true when it was watched to the reward.
  static Future<bool> show() async {
    final ad = _ad;
    if (ad == null) return false;
    _ad = null;
    _ready.value = false;
    final done = Completer<bool>();
    var earned = false;
    void close(RewardedAd a) {
      a.dispose();
      if (!done.isCompleted) done.complete(earned);
      preload(_config!);
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: close,
      onAdFailedToShowFullScreenContent: (a, _) => close(a),
    );
    await ad.show(onUserEarnedReward: (_, _) => earned = true);
    return done.future;
  }
}

/// An adaptive banner at the bottom of a screen. When there is no ad to show,
/// a screen with [offers] shows one of our own apps or a partner instead.
/// People who bought the app see neither.
class BannerSlot extends StatefulWidget {
  const BannerSlot({super.key, required this.config, this.offers = false});
  final AppConfig config;
  final bool offers;

  @override
  State<BannerSlot> createState() => _BannerSlotState();
}

class _BannerSlotState extends State<BannerSlot> {
  BannerAd? _ad;
  bool _loaded = false;
  bool _failed = false;

  bool get _wanted => widget.config.bannerAdUnitId.isNotEmpty && Ads.started && !Ads.removed;

  @override
  void initState() {
    super.initState();
    Ads.state.addListener(_onStarted);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  void _onStarted() {
    if (mounted) _load();
  }

  Future<void> _load() async {
    if (_ad != null || _failed || !_wanted) return;
    final width = MediaQuery.of(context).size.width.truncate();
    final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
    if (!mounted || _ad != null) return;
    if (size == null) {
      setState(() => _failed = true);
      return;
    }
    _ad = BannerAd(
      adUnitId: widget.config.bannerAdUnitId,
      size: size,
      request: Ads.request,
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          _ad = null;
          if (mounted) setState(() => _failed = true);
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    Ads.state.removeListener(_onStarted);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([Settings.instance, Ads.state]),
        builder: (context, _) {
          if (Ads.removed) return const SizedBox.shrink();
          if (_wanted && _loaded && _ad != null) {
            return SafeArea(
              top: false,
              child: SizedBox(
                width: _ad!.size.width.toDouble(),
                height: _ad!.size.height.toDouble(),
                child: AdWidget(ad: _ad!),
              ),
            );
          }
          // While a banner is loading the space stays empty.
          if (!widget.offers || (_wanted && !_failed)) return const SizedBox.shrink();
          return OfferCard(config: widget.config);
        },
      );
}
