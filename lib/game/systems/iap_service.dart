import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../data/rpg_shop_data.dart';
import 'save_manager.dart';

/// Compile-time switch:
/// - Production Play Store AAB MUST leave defaultValue = false (100% real Google Play Billing).
/// - Sideloaded Test APK may pass `--dart-define=ENABLE_IAP_SANDBOX=true` so the developer
///   can preview RPG Gear & VIP purchases before publishing products on Google Play Console.
const bool kEnableIapSandbox = bool.fromEnvironment(
  'ENABLE_IAP_SANDBOX',
  defaultValue: false,
);

enum IapOutcome {
  started,
  purchasedSandbox,
  storeUnavailable,
  productNotPublished,
  failed,
}

class IapService extends ChangeNotifier {
  IapService._();
  static final IapService instance = IapService._();

  SaveManager? _saveManager;
  StreamSubscription<List<PurchaseDetails>>? _sub;
  final Map<String, ProductDetails> _products = {};

  bool _initialized = false;
  bool storeAvailable = false;
  bool isBusy = false;
  String? lastStatusMessage;

  bool get isSandboxMode => kEnableIapSandbox;

  bool get _supportsNativeStore {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  Future<void> init(SaveManager saveManager) async {
    _saveManager = saveManager;
    if (_initialized) return;
    _initialized = true;

    if (!_supportsNativeStore) {
      storeAvailable = false;
      notifyListeners();
      return;
    }

    try {
      final iap = InAppPurchase.instance;
      storeAvailable = await iap.isAvailable();
      _sub = iap.purchaseStream.listen(
        _onPurchaseUpdates,
        onError: (Object err) {
          isBusy = false;
          lastStatusMessage = 'Billing error: $err';
          notifyListeners();
        },
      );

      if (storeAvailable) {
        final response = await iap.queryProductDetails(allStoreProductIds);
        for (final p in response.productDetails) {
          _products[p.id] = p;
        }
      }
    } catch (_) {
      storeAvailable = false;
    }
    notifyListeners();
  }

  String localizedPrice(String productId, String fallback) {
    return _products[productId]?.price ?? fallback;
  }

  Future<IapOutcome> buyProduct(String productId) async {
    final save = _saveManager;
    if (save == null) return IapOutcome.failed;

    if (kEnableIapSandbox) {
      isBusy = true;
      notifyListeners();
      await save.grantIapProduct(productId, isRestore: false);
      isBusy = false;
      lastStatusMessage = 'SANDBOX_OK:$productId';
      notifyListeners();
      return IapOutcome.purchasedSandbox;
    }

    if (!_supportsNativeStore || !storeAvailable) {
      return IapOutcome.storeUnavailable;
    }

    final details = _products[productId];
    if (details == null) {
      // Retry query once in case network reconnected
      try {
        final response = await InAppPurchase.instance.queryProductDetails({productId});
        if (response.productDetails.isNotEmpty) {
          _products[productId] = response.productDetails.first;
        }
      } catch (_) {}
    }

    final resolved = _products[productId];
    if (resolved == null) {
      return IapOutcome.productNotPublished;
    }

    try {
      isBusy = true;
      notifyListeners();
      final param = PurchaseParam(productDetails: resolved);
      final ok = await InAppPurchase.instance.buyNonConsumable(purchaseParam: param);
      if (!ok) {
        isBusy = false;
        notifyListeners();
        return IapOutcome.failed;
      }
      return IapOutcome.started;
    } catch (_) {
      isBusy = false;
      notifyListeners();
      return IapOutcome.failed;
    }
  }

  Future<bool> restorePurchases() async {
    if (kEnableIapSandbox) {
      notifyListeners();
      return true;
    }
    if (!_supportsNativeStore || !storeAvailable) return false;
    try {
      isBusy = true;
      notifyListeners();
      await InAppPurchase.instance.restorePurchases();
      isBusy = false;
      notifyListeners();
      return true;
    } catch (_) {
      isBusy = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> _onPurchaseUpdates(List<PurchaseDetails> updates) async {
    final save = _saveManager;
    for (final p in updates) {
      switch (p.status) {
        case PurchaseStatus.pending:
          isBusy = true;
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          if (save != null) {
            await save.grantIapProduct(
              p.productID,
              isRestore: p.status == PurchaseStatus.restored,
            );
          }
          if (p.pendingCompletePurchase) {
            await InAppPurchase.instance.completePurchase(p);
          }
          isBusy = false;
          lastStatusMessage = 'PURCHASE_OK:${p.productID}';
        case PurchaseStatus.error:
          isBusy = false;
          lastStatusMessage = p.error?.message ?? 'Purchase failed';
        case PurchaseStatus.canceled:
          isBusy = false;
      }
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
