import 'dart:convert';

import '/utils/region_utils.dart';

const String kBusinessPlanLocal = 'local_business';
const String kBusinessPlanOnlineNational = 'online_national_business';
const String kBusinessPlanOnlineInternational = 'online_international_business';

// Rollout flag: keep the international plan fully implemented, but hidden
// from the plan picker until we decide to enable it publicly.
const bool kShowInternationalBusinessPlan = false;

class BusinessPlanOption {
  const BusinessPlanOption({
    required this.planType,
    required this.businessType,
    required this.coverageType,
    required this.titlePt,
    required this.titleEn,
    required this.descriptionPt,
    required this.descriptionEn,
    required this.coveragePt,
    required this.coverageEn,
    required this.monthlyPriceAud,
  });

  final String planType;
  final String businessType;
  final String coverageType;
  final String titlePt;
  final String titleEn;
  final String descriptionPt;
  final String descriptionEn;
  final String coveragePt;
  final String coverageEn;
  final double monthlyPriceAud;
}

const List<BusinessPlanOption> kBusinessPlanOptions = [
  BusinessPlanOption(
    planType: kBusinessPlanLocal,
    businessType: 'local',
    coverageType: 'region',
    titlePt: 'Business local',
    titleEn: 'Local business',
    descriptionPt:
        'Para negócios que atendem em uma cidade ou região específica.',
    descriptionEn: 'For businesses that serve one city or a specific region.',
    coveragePt: 'Exibição em 1 região',
    coverageEn: 'Visible in 1 region',
    monthlyPriceAud: 7.99,
  ),
  BusinessPlanOption(
    planType: kBusinessPlanOnlineNational,
    businessType: 'online',
    coverageType: 'country',
    titlePt: 'Business online nacional',
    titleEn: 'National online business',
    descriptionPt:
        'Para negócios online que atendem clientes em todo o país selecionado.',
    descriptionEn:
        'For online businesses serving customers across the selected country.',
    coveragePt: 'Exibição em todas as regiões disponíveis do país',
    coverageEn: 'Visible in all available regions of the country',
    monthlyPriceAud: 14.99,
  ),
  BusinessPlanOption(
    planType: kBusinessPlanOnlineInternational,
    businessType: 'online',
    coverageType: 'international',
    titlePt: 'Business online internacional',
    titleEn: 'International online business',
    descriptionPt:
        'Para negócios online que atendem clientes em todos os países disponíveis no meuBR.',
    descriptionEn:
        'For online businesses serving customers in every country available on meuBR.',
    coveragePt: 'Exibição em todos os países e regiões ativos da plataforma',
    coverageEn: 'Visible in all active countries and regions on the platform',
    monthlyPriceAud: 29.99,
  ),
];

List<BusinessPlanOption> selectableBusinessPlanOptions() {
  return kBusinessPlanOptions.where((option) {
    if (option.planType == kBusinessPlanOnlineInternational) {
      return kShowInternationalBusinessPlan;
    }
    return true;
  }).toList(growable: false);
}

String normalizeBusinessPlanType(String? raw) {
  final value = (raw ?? '').trim().toLowerCase();
  switch (value) {
    case kBusinessPlanOnlineNational:
      return kBusinessPlanOnlineNational;
    case kBusinessPlanOnlineInternational:
      return kBusinessPlanOnlineInternational;
    case kBusinessPlanLocal:
    default:
      return kBusinessPlanLocal;
  }
}

BusinessPlanOption businessPlanOptionFromType(String? raw) {
  final normalized = normalizeBusinessPlanType(raw);
  return kBusinessPlanOptions.firstWhere(
    (option) => option.planType == normalized,
    orElse: () => kBusinessPlanOptions.first,
  );
}

bool isOnlineBusinessPlan(String? raw) =>
    businessPlanOptionFromType(raw).businessType == 'online';

double businessPlanPriceAud(String? raw) =>
    businessPlanOptionFromType(raw).monthlyPriceAud;

int businessPlanPriceCents(String? raw) =>
    (businessPlanPriceAud(raw) * 100).round();

bool isNationalBusinessPlan(String? raw) =>
    normalizeBusinessPlanType(raw) == kBusinessPlanOnlineNational;

bool isWideCoverageBusinessPlan(String? raw) =>
    normalizeBusinessPlanType(raw) == kBusinessPlanOnlineNational ||
    normalizeBusinessPlanType(raw) == kBusinessPlanOnlineInternational;

double businessHighlightPriceAud({
  required String? planType,
  required String type,
  required int days,
}) {
  final normalizedType = type.trim().toLowerCase();
  final wideCoverage = isWideCoverageBusinessPlan(planType);

  if (normalizedType == 'banner') {
    if (days == 4) return wideCoverage ? 25.99 : 12.99;
    if (days == 7) return wideCoverage ? 39.99 : 19.99;
    return 0.0;
  }

  if (days == 4) return wideCoverage ? 9.99 : 4.99;
  if (days == 7) return wideCoverage ? 17.99 : 8.99;
  return 0.0;
}

int businessHighlightPriceCents({
  required String? planType,
  required String type,
  required int days,
}) =>
    (businessHighlightPriceAud(
          planType: planType,
          type: type,
          days: days,
        ) *
        100)
        .round();

Map<String, dynamic> businessCoverageFieldsForPlan({
  required String? planType,
  required String selectedRegion,
}) {
  final option = businessPlanOptionFromType(planType);
  final region = normalizeRegionSlug(selectedRegion);
  final country = countrySlugFromRegion(region);

  switch (option.planType) {
    case kBusinessPlanOnlineNational:
      final regions = regionSlugsForCountry(country, enabledOnly: true);
      return <String, dynamic>{
        'businessType': option.businessType,
        'coverageType': option.coverageType,
        'planType': option.planType,
        'region': region,
        'regions': regions,
        'country': country,
        'countries': [country],
        'online': true,
        'basePrice': option.monthlyPriceAud.toStringAsFixed(2),
      };
    case kBusinessPlanOnlineInternational:
      final countries = enabledCountrySlugs();
      final regions = enabledRegionOptions
          .map((regionOption) => regionOption.slug)
          .toList(growable: false);
      return <String, dynamic>{
        'businessType': option.businessType,
        'coverageType': option.coverageType,
        'planType': option.planType,
        'region': region,
        'regions': regions,
        'country': country,
        'countries': countries,
        'online': true,
        'basePrice': option.monthlyPriceAud.toStringAsFixed(2),
      };
    case kBusinessPlanLocal:
    default:
      return <String, dynamic>{
        'businessType': option.businessType,
        'coverageType': option.coverageType,
        'planType': option.planType,
        'region': region,
        'regions': [region],
        'country': country,
        'countries': [country],
        'online': false,
        'basePrice': option.monthlyPriceAud.toStringAsFixed(2),
      };
  }
}

String businessPlanTitle(
  String? raw, {
  bool english = false,
}) {
  final option = businessPlanOptionFromType(raw);
  return english ? option.titleEn : option.titlePt;
}

String businessCoverageLabel(
  String? raw, {
  bool english = false,
}) {
  final option = businessPlanOptionFromType(raw);
  return english ? option.coverageEn : option.coveragePt;
}

String businessCoverageSummaryFromData(
  Map<String, dynamic> data, {
  bool english = false,
}) {
  final coverageType =
      ((data['coverageType'] ?? '').toString()).trim().toLowerCase();
  final country = countryLabelFromSlug((data['country'] ?? '').toString());
  final countries = normalizeCountrySlugList(data['countries'])
      .map(countryLabelFromSlug)
      .toList(growable: false);
  final regions = normalizeRegionSlugList(data['regions'])
      .map(regionLabelFromSlug)
      .toList(growable: false);

  switch (coverageType) {
    case 'country':
      final targetCountry = countries.isNotEmpty ? countries.first : country;
      return english
          ? 'All available regions in $targetCountry'
          : 'Todas as regiões disponíveis em $targetCountry';
    case 'international':
      return english
          ? 'All active countries and regions on meuBR'
          : 'Todos os países e regiões ativos no meuBR';
    case 'region':
    default:
      final region = regions.isNotEmpty
          ? regions.first
          : regionLabelFromSlug((data['region'] ?? '').toString());
      return english ? '1 region: $region' : '1 região: $region';
  }
}

String businessCountriesSummary(Map<String, dynamic> data) {
  final countries = normalizeCountrySlugList(data['countries'])
      .map(countryLabelFromSlug)
      .toList(growable: false);
  if (countries.isEmpty) {
    final country = (data['country'] ?? '').toString().trim();
    if (country.isEmpty) return '-';
    return countryLabelFromSlug(country);
  }
  return countries.join(', ');
}

String businessRegionsSummary(Map<String, dynamic> data) {
  final regions = normalizeRegionSlugList(data['regions'])
      .map(regionLabelFromSlug)
      .toList(growable: false);
  if (regions.isEmpty) {
    final region = (data['region'] ?? '').toString().trim();
    if (region.isEmpty) return '-';
    return regionLabelFromSlug(region);
  }
  return regions.join(', ');
}

Map<String, String> serializeBusinessPlanQueryParameters(
  Map<String, dynamic> coverageFields,
) {
  return <String, String>{
    'businessType': (coverageFields['businessType'] ?? '').toString(),
    'coverageType': (coverageFields['coverageType'] ?? '').toString(),
    'planType': (coverageFields['planType'] ?? '').toString(),
    'region': (coverageFields['region'] ?? '').toString(),
    'country': (coverageFields['country'] ?? '').toString(),
    'regions': jsonEncode(coverageFields['regions'] ?? const <String>[]),
    'countries': jsonEncode(coverageFields['countries'] ?? const <String>[]),
    'basePrice': (coverageFields['basePrice'] ?? '').toString(),
  };
}
