class BillingPaymentResponse {
  const BillingPaymentResponse({
    this.paymentId,
    this.customerId,
    this.productId,
    this.paymentCaptured = false,
    this.errorMessage,
    this.provider = BillingProviderType.stripe,
  });

  final String? paymentId;
  final String? customerId;
  final String? productId;
  final bool paymentCaptured;
  final String? errorMessage;
  final BillingProviderType provider;
}

class BillingSetupResponse {
  const BillingSetupResponse({
    this.setupIntentId,
    this.customerId,
    this.errorMessage,
    this.provider = BillingProviderType.stripe,
  });

  final String? setupIntentId;
  final String? customerId;
  final String? errorMessage;
  final BillingProviderType provider;
}

enum BillingApplePayFutureChargeRequestType {
  oneTime,
  recurring,
}

enum BillingApplePayFutureChargeItemKind {
  deferred,
  immediate,
  monthlyRecurring,
}

class BillingApplePayFutureChargeItem {
  const BillingApplePayFutureChargeItem({
    required this.label,
    required this.amount,
    this.kind = BillingApplePayFutureChargeItemKind.deferred,
    this.startDate,
  });

  final String label;
  final double amount;
  final BillingApplePayFutureChargeItemKind kind;
  final DateTime? startDate;
}

class BillingApplePayFutureChargeConfig {
  const BillingApplePayFutureChargeConfig({
    required this.items,
    this.requestType = BillingApplePayFutureChargeRequestType.oneTime,
    this.requestDescription,
    this.managementUrl,
    this.currencyCode = 'AUD',
  });

  final List<BillingApplePayFutureChargeItem> items;
  final BillingApplePayFutureChargeRequestType requestType;
  final String? requestDescription;
  final String? managementUrl;
  final String currencyCode;
}

enum BillingProviderType {
  stripe,
  appStore,
  googlePlay,
}

extension BillingProviderTypeSerializer on BillingProviderType {
  String get storageValue {
    switch (this) {
      case BillingProviderType.stripe:
        return 'stripe';
      case BillingProviderType.appStore:
        return 'app_store';
      case BillingProviderType.googlePlay:
        return 'google_play';
    }
  }
}
