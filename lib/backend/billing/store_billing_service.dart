import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import 'billing_catalog.dart';
import 'billing_models.dart';

class StoreBillingService {
  StoreBillingService._();

  static final StoreBillingService instance = StoreBillingService._();

  final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _purchaseSubscription;
  Completer<BillingPaymentResponse>? _pendingPurchase;
  String? _pendingProductId;

  Future<bool> isAvailable() => _inAppPurchase.isAvailable();

  Future<List<ProductDetails>> loadConfiguredProducts() async {
    return loadProducts(BillingCatalog.configuredProductIds());
  }

  Future<List<ProductDetails>> loadProducts(Set<String> productIds) async {
    if (productIds.isEmpty) return const [];
    final response = await _inAppPurchase.queryProductDetails(productIds);
    return response.productDetails;
  }

  Future<BillingPaymentResponse> purchaseProductByOffering(
    BillingOffering offering,
  ) async {
    final productId = BillingCatalog.productIdForOffering(offering).trim();
    if (productId.isEmpty) {
      return const BillingPaymentResponse(
        errorMessage:
            'Produto da loja não configurado para esta oferta. Configure o product ID antes de ativar o billing nativo.',
      );
    }
    return purchaseProduct(
      productId,
      purchaseKind: BillingCatalog.purchaseKindForOffering(offering),
    );
  }

  Future<BillingPaymentResponse> purchaseProduct(
    String productId, {
    BillingPurchaseKind purchaseKind = BillingPurchaseKind.consumable,
  }) async {
    final trimmedProductId = productId.trim();
    if (trimmedProductId.isEmpty) {
      return const BillingPaymentResponse(
        errorMessage: 'Product ID da loja ausente.',
      );
    }

    final available = await isAvailable();
    if (!available) {
      return const BillingPaymentResponse(
        errorMessage: 'Loja indisponível neste dispositivo no momento.',
      );
    }

    if (_pendingPurchase != null) {
      return const BillingPaymentResponse(
        errorMessage: 'Já existe uma compra em andamento.',
      );
    }

    await _ensurePurchaseListener();
    final response = await _inAppPurchase.queryProductDetails(
      {trimmedProductId},
    );

    if (response.error != null) {
      return BillingPaymentResponse(
        errorMessage: response.error!.message,
        provider: _currentProvider(),
      );
    }

    if (response.productDetails.isEmpty) {
      return const BillingPaymentResponse(
        errorMessage:
            'Produto não encontrado na loja. Verifique o cadastro no App Store Connect ou Play Console.',
      );
    }

    final product = response.productDetails.first;
    final purchaseParam = PurchaseParam(productDetails: product);
    final completer = Completer<BillingPaymentResponse>();
    _pendingPurchase = completer;
    _pendingProductId = trimmedProductId;

    final started = purchaseKind == BillingPurchaseKind.subscription
        ? await _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam)
        : await _inAppPurchase.buyConsumable(purchaseParam: purchaseParam);

    if (!started) {
      _clearPendingPurchase();
      return BillingPaymentResponse(
        errorMessage: 'Não foi possível iniciar a compra na loja.',
        provider: _currentProvider(),
      );
    }

    return completer.future;
  }

  Future<void> restorePurchases() async {
    await _ensurePurchaseListener();
    await _inAppPurchase.restorePurchases();
  }

  Future<void> _ensurePurchaseListener() async {
    _purchaseSubscription ??=
        _inAppPurchase.purchaseStream.listen(_onPurchaseUpdates);
  }

  Future<void> _onPurchaseUpdates(List<PurchaseDetails> purchases) async {
    if (_pendingPurchase == null || _pendingProductId == null) return;

    for (final purchase in purchases) {
      if (purchase.productID != _pendingProductId) continue;

      if (purchase.status == PurchaseStatus.pending) {
        continue;
      }

      if (purchase.pendingCompletePurchase) {
        await _inAppPurchase.completePurchase(purchase);
      }

      if (purchase.status == PurchaseStatus.purchased ||
          purchase.status == PurchaseStatus.restored) {
        _completePendingPurchase(
          BillingPaymentResponse(
            paymentId: purchase.purchaseID ?? purchase.productID,
            productId: purchase.productID,
            customerId: null,
            paymentCaptured: true,
            errorMessage: null,
            provider: _currentProvider(),
          ),
        );
        return;
      }

      if (purchase.status == PurchaseStatus.canceled) {
        _completePendingPurchase(
          BillingPaymentResponse(
            errorMessage: '',
            provider: _currentProvider(),
          ),
        );
        return;
      }

      if (purchase.status == PurchaseStatus.error) {
        _completePendingPurchase(
          BillingPaymentResponse(
            errorMessage:
                purchase.error?.message ?? 'Erro desconhecido na compra.',
            provider: _currentProvider(),
          ),
        );
        return;
      }
    }
  }

  void _completePendingPurchase(BillingPaymentResponse response) {
    final completer = _pendingPurchase;
    _clearPendingPurchase();
    if (completer != null && !completer.isCompleted) {
      completer.complete(response);
    }
  }

  void _clearPendingPurchase() {
    _pendingPurchase = null;
    _pendingProductId = null;
  }

  BillingProviderType _currentProvider() {
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return BillingProviderType.appStore;
      case TargetPlatform.android:
        return BillingProviderType.googlePlay;
      default:
        return BillingProviderType.stripe;
    }
  }
}
