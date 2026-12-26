import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

import 'app_config.dart';
import 'settings.dart';

/// Purchases through Google Play Billing: "remove ads" and "pro", one-time or
/// yearly. What was bought is stored on the device, restored from Play on
/// request, and checked again at each start in Google Play builds.
class Billing {
  Billing._();
  static final Billing instance = Billing._();

  final _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _sub;
  AppConfig? _config;
  final _results = StreamController<bool>.broadcast();

  /// Emits true when a purchase or restore grants something, false on failure.
  Stream<bool> get results => _results.stream;

  Future<void> init(AppConfig config) async {
    _config = config;
    if (config.removeAdsProductId == null && config.proProductId == null) {
      return;
    }
    try {
      _sub ??= _iap.purchaseStream.listen(_onPurchases, onError: (_) {});
    } catch (_) {}
    if (config.usePlayBilling && !kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      unawaited(_sync());
    }
  }

  /// Asks Play what this account owns now. Unlocks on a new phone, and locks
  /// again after a refund or when a yearly plan has ended. When Play cannot
  /// answer, nothing changes.
  Future<void> _sync() async {
    try {
      if (!await available()) return;
      final res = await _iap
          .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>()
          .queryPastPurchases();
      if (res.error != null) return;
      for (final p in res.pastPurchases) {
        if (p.pendingCompletePurchase && p.status != PurchaseStatus.pending) {
          await _iap.completePurchase(p);
        }
      }
      await applyOwned({
        for (final p in res.pastPurchases)
          if (p.status != PurchaseStatus.pending) p.productID,
      });
    } catch (_) {}
  }

  /// Makes the stored state match the products Play says are [owned]. Only
  /// takes away what Play gave: a licence key bought elsewhere stays valid.
  @visibleForTesting
  Future<void> applyOwned(Set<String> owned) async {
    final cfg = _config;
    final s = Settings.instance;
    final pro = owned.contains(cfg?.proProductId);
    final noAds = pro || owned.contains(cfg?.removeAdsProductId);
    if (pro) {
      s.proUnlocked = true;
    } else if (s.getInt(_proFromPlay) == 1) {
      s.proUnlocked = false;
    }
    if (noAds) {
      s.adsRemoved = true;
    } else if (s.getInt(_adsFromPlay) == 1) {
      s.adsRemoved = false;
    }
    await s.setInt(_proFromPlay, pro ? 1 : 0);
    await s.setInt(_adsFromPlay, noAds ? 1 : 0);
  }

  static const _proFromPlay = 'play_pro', _adsFromPlay = 'play_no_ads';

  Future<bool> available() async {
    try {
      return await _iap.isAvailable();
    } catch (_) {
      return false;
    }
  }

  Future<String?> priceOf(String productId) async {
    if (!await available()) return null;
    try {
      final res = await _iap.queryProductDetails({productId});
      return res.productDetails.isEmpty ? null : res.productDetails.first.price;
    } catch (_) {
      return null;
    }
  }

  /// Whether Play sells the product as a yearly plan rather than once.
  Future<bool> isYearly(String productId) async {
    try {
      if (!await available()) return false;
      final res = await _iap.queryProductDetails({productId});
      return res.productDetails.any((p) => p is GooglePlayProductDetails && p.subscriptionIndex != null);
    } catch (_) {
      return false;
    }
  }

  /// Starts the Play purchase sheet. Returns false if the product is unknown
  /// or the store is unavailable.
  Future<bool> buy(String productId) async {
    if (!await available()) return false;
    final res = await _iap.queryProductDetails({productId});
    if (res.productDetails.isEmpty) return false;
    return _iap.buyNonConsumable(
      purchaseParam: PurchaseParam(productDetails: res.productDetails.first),
    );
  }

  Future<void> restore() async {
    if (await available()) await _iap.restorePurchases();
  }

  void _onPurchases(List<PurchaseDetails> list) async {
    final cfg = _config;
    for (final p in list) {
      if (p.status == PurchaseStatus.purchased ||
          p.status == PurchaseStatus.restored) {
        if (p.productID == cfg?.removeAdsProductId) {
          Settings.instance.adsRemoved = true;
          await Settings.instance.setInt(_adsFromPlay, 1);
        }
        if (p.productID == cfg?.proProductId) {
          Settings.instance.proUnlocked = true;
          Settings.instance.adsRemoved = true;
          await Settings.instance.setInt(_proFromPlay, 1);
          await Settings.instance.setInt(_adsFromPlay, 1);
        }
        _results.add(true);
      } else if (p.status == PurchaseStatus.error ||
          p.status == PurchaseStatus.canceled) {
        _results.add(false);
      }
      if (p.pendingCompletePurchase) await _iap.completePurchase(p);
    }
  }
}
