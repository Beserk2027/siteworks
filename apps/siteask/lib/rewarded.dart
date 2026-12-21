import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:site_core/site_core.dart';

import 'ai.dart';

/// "Watch a short ad for more messages today" on Android. On the web and
/// when ads are not running it is simply not offered.
class Rewarded {
  static RewardedAd? _ad;
  static bool _loading = false;

  static bool get available => !kIsWeb && Ads.started && !Settings.instance.proUnlocked;
  static bool get ready => _ad != null;

  static void preload() {
    if (!available || _ad != null || _loading) return;
    _loading = true;
    RewardedAd.load(
      adUnitId: remote.data['rewarded_unit'] as String? ?? '',
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _ad = ad;
          _loading = false;
        },
        onAdFailedToLoad: (_) => _loading = false,
      ),
    );
  }

  /// Shows the ad; completes with true when the reward was earned.
  static Future<bool> show() async {
    final ad = _ad;
    if (ad == null) {
      preload();
      return false;
    }
    _ad = null;
    final done = Completer<bool>();
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        if (!done.isCompleted) done.complete(earned);
        preload();
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        if (!done.isCompleted) done.complete(false);
        preload();
      },
    );
    await ad.show(onUserEarnedReward: (_, _) async {
      earned = true;
      await Quota.addBonus((remote.data['reward_bonus'] as num? ?? 10).toInt());
    });
    return done.future;
  }
}
