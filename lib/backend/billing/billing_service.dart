import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '/backend/stripe/payment_manager.dart';
import 'billing_catalog.dart';
import 'billing_models.dart';
import 'store_billing_service.dart';

/// Central entrypoint for billing flows.
///
/// For now this preserves the existing Stripe implementation while giving us a
/// single place to later route iOS and Android through native store billing.
class BillingService {
  const BillingService._();

  static bool get supportsNativeStoreBilling =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android);

  static Future<bool> canUseNativeStoreBilling(
    BillingOffering offering,
  ) async {
    if (!supportsNativeStoreBilling) return false;
    if (!BillingCatalog.hasProductId(offering)) return false;
    return StoreBillingService.instance.isAvailable();
  }

  static bool shouldPreferNativeStoreBilling(BillingOffering offering) {
    if (!supportsNativeStoreBilling) return false;
    if (!BillingCatalog.hasProductId(offering)) return false;
    return BillingCatalog.shouldPreferNativeStoreBilling(offering);
  }

  static Future<List<String>> configuredNativeStoreProductIds() async {
    if (!supportsNativeStoreBilling) return const [];
    return BillingCatalog.configuredProductIds().toList()..sort();
  }

  static Future<BillingPaymentResponse> processOneTimePayment(
    BuildContext context, {
    required num amount,
    required String currency,
    required String customerEmail,
    String customerName = '',
    String description = '',
    bool allowGooglePay = false,
    bool allowApplePay = false,
    ThemeMode themeStyle = ThemeMode.system,
    Color? buttonColor,
    Color? buttonTextColor,
    BillingOffering? nativeStoreOffering,
    bool preferNativeStoreBilling = false,
  }) async {
    if (preferNativeStoreBilling && nativeStoreOffering != null) {
      final canUseStore = await canUseNativeStoreBilling(nativeStoreOffering);
      if (canUseStore) {
        return StoreBillingService.instance
            .purchaseProductByOffering(nativeStoreOffering);
      }
      return const BillingPaymentResponse(
        errorMessage:
            'Billing nativo solicitado, mas a loja não está pronta neste ambiente. Verifique disponibilidade e product IDs.',
      );
    }

    final response = await processStripePayment(
      context,
      amount: amount,
      currency: currency,
      customerEmail: customerEmail,
      customerName: customerName,
      description: description,
      allowGooglePay: allowGooglePay,
      allowApplePay: allowApplePay,
      themeStyle: themeStyle,
      buttonColor: buttonColor,
      buttonTextColor: buttonTextColor,
    );
    return BillingPaymentResponse(
      paymentId: response.paymentId,
      customerId: response.customerId,
      paymentCaptured: response.paymentId != null,
      errorMessage: response.errorMessage,
      provider: BillingProviderType.stripe,
    );
  }

  static Future<BillingSetupResponse> processFuturePaymentSetup(
    BuildContext context, {
    required String customerEmail,
    String customerName = '',
    bool allowApplePay = false,
    ThemeMode themeStyle = ThemeMode.system,
    bool preferNativeStoreBilling = false,
    BillingApplePayFutureChargeConfig? applePayConfig,
  }) async {
    if (preferNativeStoreBilling && supportsNativeStoreBilling) {
      return BillingSetupResponse(
        errorMessage:
            'O fluxo atual de aprovação com cobrança futura precisa ser redesenhado para Apple/Google Billing. Nesta etapa, mantenha-o no Stripe até concluirmos a migração do backend e do processo de aprovação.',
        provider: defaultTargetPlatform == TargetPlatform.iOS
            ? BillingProviderType.appStore
            : BillingProviderType.googlePlay,
      );
    }

    final response = await processStripeSetupForFuturePayment(
      context,
      customerEmail: customerEmail,
      customerName: customerName,
      allowApplePay: allowApplePay,
      themeStyle: themeStyle,
      applePayConfig: applePayConfig,
    );
    return BillingSetupResponse(
      setupIntentId: response.setupIntentId,
      customerId: response.customerId,
      errorMessage: response.errorMessage,
      provider: BillingProviderType.stripe,
    );
  }
}
