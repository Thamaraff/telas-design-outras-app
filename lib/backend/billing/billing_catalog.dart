enum BillingOffering {
  businessMonthlySubscriptionLocal,
  businessMonthlySubscriptionNational,
  businessMonthlySubscriptionInternational,
  eventPaidPublication,
  homepageHighlightNormal4Days,
  homepageHighlightNormal7Days,
  homepageHighlightBanner4Days,
  homepageHighlightBanner7Days,
  homepageHighlightWideNormal4Days,
  homepageHighlightWideNormal7Days,
  homepageHighlightWideBanner4Days,
  homepageHighlightWideBanner7Days,
}

enum BillingPurchaseKind {
  subscription,
  consumable,
}

class BillingCatalog {
  const BillingCatalog._();

  static const bool enableBusinessMonthlySubscriptionLocalNativeBilling =
      bool.fromEnvironment(
    'IAP_ENABLE_BUSINESS_MONTHLY_LOCAL',
    defaultValue: false,
  );

  static const bool enableBusinessMonthlySubscriptionNationalNativeBilling =
      bool.fromEnvironment(
    'IAP_ENABLE_BUSINESS_MONTHLY_NATIONAL',
    defaultValue: false,
  );

  static const bool
      enableBusinessMonthlySubscriptionInternationalNativeBilling =
      bool.fromEnvironment(
    'IAP_ENABLE_BUSINESS_MONTHLY_INTERNATIONAL',
    defaultValue: false,
  );

  static const bool enableEventPaidPublicationNativeBilling =
      bool.fromEnvironment(
    'IAP_ENABLE_EVENT_PUBLICATION',
    defaultValue: false,
  );

  static const bool enableHomepageHighlightNormal4DaysNativeBilling =
      bool.fromEnvironment(
    'IAP_ENABLE_HOMEPAGE_NORMAL_4',
    defaultValue: false,
  );

  static const bool enableHomepageHighlightNormal7DaysNativeBilling =
      bool.fromEnvironment(
    'IAP_ENABLE_HOMEPAGE_NORMAL_7',
    defaultValue: false,
  );

  static const bool enableHomepageHighlightBanner4DaysNativeBilling =
      bool.fromEnvironment(
    'IAP_ENABLE_HOMEPAGE_BANNER_4',
    defaultValue: false,
  );

  static const bool enableHomepageHighlightBanner7DaysNativeBilling =
      bool.fromEnvironment(
    'IAP_ENABLE_HOMEPAGE_BANNER_7',
    defaultValue: false,
  );

  static const bool enableHomepageHighlightWideNormal4DaysNativeBilling =
      bool.fromEnvironment(
    'IAP_ENABLE_HOMEPAGE_WIDE_NORMAL_4',
    defaultValue: false,
  );

  static const bool enableHomepageHighlightWideNormal7DaysNativeBilling =
      bool.fromEnvironment(
    'IAP_ENABLE_HOMEPAGE_WIDE_NORMAL_7',
    defaultValue: false,
  );

  static const bool enableHomepageHighlightWideBanner4DaysNativeBilling =
      bool.fromEnvironment(
    'IAP_ENABLE_HOMEPAGE_WIDE_BANNER_4',
    defaultValue: false,
  );

  static const bool enableHomepageHighlightWideBanner7DaysNativeBilling =
      bool.fromEnvironment(
    'IAP_ENABLE_HOMEPAGE_WIDE_BANNER_7',
    defaultValue: false,
  );

  static const String businessMonthlySubscriptionLocalProductId =
      String.fromEnvironment(
    'IAP_PRODUCT_BUSINESS_MONTHLY_LOCAL',
    defaultValue: '',
  );

  static const String businessMonthlySubscriptionNationalProductId =
      String.fromEnvironment(
    'IAP_PRODUCT_BUSINESS_MONTHLY_NATIONAL',
    defaultValue: '',
  );

  static const String businessMonthlySubscriptionInternationalProductId =
      String.fromEnvironment(
    'IAP_PRODUCT_BUSINESS_MONTHLY_INTERNATIONAL',
    defaultValue: '',
  );

  static const String eventPaidPublicationProductId = String.fromEnvironment(
    'IAP_PRODUCT_EVENT_PUBLICATION',
    defaultValue: '',
  );

  static const String homepageHighlightNormal4DaysProductId =
      String.fromEnvironment(
    'IAP_PRODUCT_HOMEPAGE_NORMAL_4',
    defaultValue: '',
  );

  static const String homepageHighlightNormal7DaysProductId =
      String.fromEnvironment(
    'IAP_PRODUCT_HOMEPAGE_NORMAL_7',
    defaultValue: '',
  );

  static const String homepageHighlightBanner4DaysProductId =
      String.fromEnvironment(
    'IAP_PRODUCT_HOMEPAGE_BANNER_4',
    defaultValue: '',
  );

  static const String homepageHighlightBanner7DaysProductId =
      String.fromEnvironment(
    'IAP_PRODUCT_HOMEPAGE_BANNER_7',
    defaultValue: '',
  );

  static const String homepageHighlightWideNormal4DaysProductId =
      String.fromEnvironment(
    'IAP_PRODUCT_HOMEPAGE_WIDE_NORMAL_4',
    defaultValue: '',
  );

  static const String homepageHighlightWideNormal7DaysProductId =
      String.fromEnvironment(
    'IAP_PRODUCT_HOMEPAGE_WIDE_NORMAL_7',
    defaultValue: '',
  );

  static const String homepageHighlightWideBanner4DaysProductId =
      String.fromEnvironment(
    'IAP_PRODUCT_HOMEPAGE_WIDE_BANNER_4',
    defaultValue: '',
  );

  static const String homepageHighlightWideBanner7DaysProductId =
      String.fromEnvironment(
    'IAP_PRODUCT_HOMEPAGE_WIDE_BANNER_7',
    defaultValue: '',
  );

  static String productIdForOffering(BillingOffering offering) {
    switch (offering) {
      case BillingOffering.businessMonthlySubscriptionLocal:
        return businessMonthlySubscriptionLocalProductId;
      case BillingOffering.businessMonthlySubscriptionNational:
        return businessMonthlySubscriptionNationalProductId;
      case BillingOffering.businessMonthlySubscriptionInternational:
        return businessMonthlySubscriptionInternationalProductId;
      case BillingOffering.eventPaidPublication:
        return eventPaidPublicationProductId;
      case BillingOffering.homepageHighlightNormal4Days:
        return homepageHighlightNormal4DaysProductId;
      case BillingOffering.homepageHighlightNormal7Days:
        return homepageHighlightNormal7DaysProductId;
      case BillingOffering.homepageHighlightBanner4Days:
        return homepageHighlightBanner4DaysProductId;
      case BillingOffering.homepageHighlightBanner7Days:
        return homepageHighlightBanner7DaysProductId;
      case BillingOffering.homepageHighlightWideNormal4Days:
        return homepageHighlightWideNormal4DaysProductId;
      case BillingOffering.homepageHighlightWideNormal7Days:
        return homepageHighlightWideNormal7DaysProductId;
      case BillingOffering.homepageHighlightWideBanner4Days:
        return homepageHighlightWideBanner4DaysProductId;
      case BillingOffering.homepageHighlightWideBanner7Days:
        return homepageHighlightWideBanner7DaysProductId;
    }
  }

  static bool hasProductId(BillingOffering offering) =>
      productIdForOffering(offering).trim().isNotEmpty;

  static bool shouldPreferNativeStoreBilling(BillingOffering offering) {
    switch (offering) {
      case BillingOffering.businessMonthlySubscriptionLocal:
        return enableBusinessMonthlySubscriptionLocalNativeBilling;
      case BillingOffering.businessMonthlySubscriptionNational:
        return enableBusinessMonthlySubscriptionNationalNativeBilling;
      case BillingOffering.businessMonthlySubscriptionInternational:
        return enableBusinessMonthlySubscriptionInternationalNativeBilling;
      case BillingOffering.eventPaidPublication:
        return enableEventPaidPublicationNativeBilling;
      case BillingOffering.homepageHighlightNormal4Days:
        return enableHomepageHighlightNormal4DaysNativeBilling;
      case BillingOffering.homepageHighlightNormal7Days:
        return enableHomepageHighlightNormal7DaysNativeBilling;
      case BillingOffering.homepageHighlightBanner4Days:
        return enableHomepageHighlightBanner4DaysNativeBilling;
      case BillingOffering.homepageHighlightBanner7Days:
        return enableHomepageHighlightBanner7DaysNativeBilling;
      case BillingOffering.homepageHighlightWideNormal4Days:
        return enableHomepageHighlightWideNormal4DaysNativeBilling;
      case BillingOffering.homepageHighlightWideNormal7Days:
        return enableHomepageHighlightWideNormal7DaysNativeBilling;
      case BillingOffering.homepageHighlightWideBanner4Days:
        return enableHomepageHighlightWideBanner4DaysNativeBilling;
      case BillingOffering.homepageHighlightWideBanner7Days:
        return enableHomepageHighlightWideBanner7DaysNativeBilling;
    }
  }

  static BillingPurchaseKind purchaseKindForOffering(
    BillingOffering offering,
  ) {
    switch (offering) {
      case BillingOffering.businessMonthlySubscriptionLocal:
      case BillingOffering.businessMonthlySubscriptionNational:
      case BillingOffering.businessMonthlySubscriptionInternational:
        return BillingPurchaseKind.subscription;
      case BillingOffering.eventPaidPublication:
      case BillingOffering.homepageHighlightNormal4Days:
      case BillingOffering.homepageHighlightNormal7Days:
      case BillingOffering.homepageHighlightBanner4Days:
      case BillingOffering.homepageHighlightBanner7Days:
      case BillingOffering.homepageHighlightWideNormal4Days:
      case BillingOffering.homepageHighlightWideNormal7Days:
      case BillingOffering.homepageHighlightWideBanner4Days:
      case BillingOffering.homepageHighlightWideBanner7Days:
        return BillingPurchaseKind.consumable;
    }
  }

  static BillingOffering? homepageHighlightOfferingFor({
    required String type,
    required int days,
    bool wideCoverage = false,
  }) {
    if (wideCoverage) {
      if (type == 'normal' && days == 4) {
        return BillingOffering.homepageHighlightWideNormal4Days;
      }
      if (type == 'normal' && days == 7) {
        return BillingOffering.homepageHighlightWideNormal7Days;
      }
      if (type == 'banner' && days == 4) {
        return BillingOffering.homepageHighlightWideBanner4Days;
      }
      if (type == 'banner' && days == 7) {
        return BillingOffering.homepageHighlightWideBanner7Days;
      }
      return null;
    }
    if (type == 'normal' && days == 4) {
      return BillingOffering.homepageHighlightNormal4Days;
    }
    if (type == 'normal' && days == 7) {
      return BillingOffering.homepageHighlightNormal7Days;
    }
    if (type == 'banner' && days == 4) {
      return BillingOffering.homepageHighlightBanner4Days;
    }
    if (type == 'banner' && days == 7) {
      return BillingOffering.homepageHighlightBanner7Days;
    }
    return null;
  }

  static Set<String> configuredProductIds() {
    return BillingOffering.values
        .map(productIdForOffering)
        .map((id) => id.trim())
        .where((id) => id.isNotEmpty)
        .toSet();
  }
}
