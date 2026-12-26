import 'dart:async';

import 'package:in_app_purchase/in_app_purchase.dart';

import 'app_config.dart';
import 'settings.dart';

/// One-time purchases through Google Play Billing: "remove ads" and "pro".
/// Entitlements are stored on the device and restored from Play on request.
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
  }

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
        }
        if (p.productID == cfg?.proProductId) {
          Settings.instance.proUnlocked = true;
          Settings.instance.adsRemoved = true;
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
