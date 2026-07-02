import 'dart:convert';

class RegionOption {
  const RegionOption({required this.slug, required this.label});

  final String slug;
  final String label;
}

class CountryOption {
  const CountryOption({
    required this.slug,
    required this.label,
    required this.regionSlugs,
  });

  final String slug;
  final String label;
  final List<String> regionSlugs;
}

const List<RegionOption> kRegionOptions = [
  RegionOption(slug: 'sydney', label: 'Sydney'),
  RegionOption(slug: 'melbourne', label: 'Melbourne'),
  RegionOption(slug: 'brisbane', label: 'Brisbane'),
  RegionOption(slug: 'gold_coast', label: 'Gold Coast'),
  RegionOption(slug: 'perth', label: 'Perth'),
  RegionOption(slug: 'florida', label: 'Florida'),
  RegionOption(slug: 'abu_dhabi', label: 'Abu Dhabi'),
  RegionOption(slug: 'dubai', label: 'Dubai'),
];

const List<CountryOption> kCountryOptions = [
  CountryOption(
    slug: 'australia',
    label: 'Australia',
    regionSlugs: [
      'sydney',
      'melbourne',
      'brisbane',
      'gold_coast',
      'perth',
    ],
  ),
  CountryOption(
    slug: 'united_states',
    label: 'United States',
    regionSlugs: ['florida'],
  ),
  CountryOption(
    slug: 'united_arab_emirates',
    label: 'United Arab Emirates',
    regionSlugs: ['abu_dhabi', 'dubai'],
  ),
];

// Rollout control: keep only released regions visible to users.
const List<String> kEnabledRegionSlugs = [
  'sydney',
];

// Public rollout control for region selection in the app UI.
// Keep new markets implemented, but only expose Sydney for now.
const List<String> kSelectableRegionSlugs = [
  'sydney',
];

// Regions we want to tease in the UI, but keep unavailable for now.
const List<String> kPreviewRegionSlugs = [
  'perth',
  'dubai',
  'brisbane',
  'gold_coast',
];

List<RegionOption> get enabledRegionOptions => kRegionOptions
    .where((option) => kEnabledRegionSlugs.contains(option.slug))
    .toList(growable: false);

List<RegionOption> get selectableRegionOptions => kRegionOptions
    .where((option) => kSelectableRegionSlugs.contains(option.slug))
    .toList(growable: false);

List<RegionOption> get previewRegionOptions => kRegionOptions
    .where((option) => kPreviewRegionSlugs.contains(option.slug))
    .toList(growable: false);

bool isRegionEnabled(String? raw) {
  final slug = normalizeRegionSlug(raw);
  return kEnabledRegionSlugs.contains(slug);
}

bool isSelectableRegion(String? raw) {
  final slug = normalizeRegionSlug(raw);
  return kSelectableRegionSlugs.contains(slug);
}

bool isPreviewRegion(String? raw) {
  final slug = normalizeRegionSlug(raw);
  return kPreviewRegionSlugs.contains(slug);
}

List<CountryOption> get enabledCountryOptions => kCountryOptions
    .where(
      (option) => option.regionSlugs
          .any((region) => kEnabledRegionSlugs.contains(region)),
    )
    .toList(growable: false);

const String kDefaultRegionSlug = 'sydney';

String normalizeRegionSlug(String? raw) {
  final value = (raw ?? '').trim().toLowerCase();
  if (value == 'gold coast') return 'gold_coast';
  if (value == 'abu dhabi') return 'abu_dhabi';
  if (value == 'abhu dabi') return 'abu_dhabi';
  if (value.isEmpty) return kDefaultRegionSlug;
  return value;
}

String normalizeCountrySlug(String? raw) {
  final value = (raw ?? '').trim().toLowerCase();
  if (value == 'australia') return 'australia';
  if (value == 'united states' || value == 'usa' || value == 'us') {
    return 'united_states';
  }
  if (value == 'united arab emirates' || value == 'uae') {
    return 'united_arab_emirates';
  }
  if (value.isEmpty) {
    return countrySlugFromRegion(kDefaultRegionSlug);
  }
  return value;
}

String regionLabelFromSlug(String? raw) {
  final slug = normalizeRegionSlug(raw);
  for (final option in kRegionOptions) {
    if (option.slug == slug) return option.label;
  }
  return 'Sydney';
}

String countrySlugFromRegion(String? raw) {
  final regionSlug = normalizeRegionSlug(raw);
  for (final option in kCountryOptions) {
    if (option.regionSlugs.contains(regionSlug)) return option.slug;
  }
  return 'australia';
}

String countryLabelFromSlug(String? raw) {
  final slug = normalizeCountrySlug(raw);
  for (final option in kCountryOptions) {
    if (option.slug == slug) return option.label;
  }
  return 'Australia';
}

String? _optionalRegionSlug(String? raw) {
  final value = (raw ?? '').trim();
  if (value.isEmpty) return null;
  return normalizeRegionSlug(value);
}

String? _optionalCountrySlug(String? raw) {
  final value = (raw ?? '').trim();
  if (value.isEmpty) return null;
  return normalizeCountrySlug(value);
}

List<String> _orderedDistinctRegions(
  Iterable<String> rawRegions, {
  bool enabledOnly = true,
}) {
  final allowed = enabledOnly
      ? kEnabledRegionSlugs.toSet()
      : kRegionOptions.map((option) => option.slug).toSet();
  final requested = rawRegions
      .where((slug) => slug.trim().isNotEmpty && allowed.contains(slug))
      .toSet();
  final orderedSource = enabledOnly
      ? kEnabledRegionSlugs
      : kRegionOptions.map((option) => option.slug);
  return orderedSource
      .where((slug) => requested.contains(slug))
      .toList(growable: false);
}

List<String> regionSlugsForCountry(String? raw, {bool enabledOnly = true}) {
  final countrySlug = normalizeCountrySlug(raw);
  for (final option in kCountryOptions) {
    if (option.slug != countrySlug) continue;
    final regions = enabledOnly
        ? option.regionSlugs
            .where((slug) => kEnabledRegionSlugs.contains(slug))
            .toList(growable: false)
        : List<String>.from(option.regionSlugs);
    return regions;
  }
  return const [];
}

List<String> enabledCountrySlugs() =>
    enabledCountryOptions.map((option) => option.slug).toList(growable: false);

List<String> effectiveRegionSlugsFromData(
  Map<String, dynamic> data, {
  bool enabledOnly = true,
  String? fallbackRegion,
}) {
  final explicitEffective = normalizeRegionSlugList(data['effectiveRegions']);
  if (explicitEffective.isNotEmpty) {
    return _orderedDistinctRegions(
      explicitEffective,
      enabledOnly: enabledOnly,
    );
  }

  final coverageType =
      ((data['coverageType'] ?? '').toString()).trim().toLowerCase();
  final explicitRegions = normalizeRegionSlugList(data['regions']);

  if (coverageType == 'international') {
    return _orderedDistinctRegions(
      kRegionOptions.map((option) => option.slug),
      enabledOnly: enabledOnly,
    );
  }

  if (coverageType == 'country') {
    if (explicitRegions.isNotEmpty) {
      return _orderedDistinctRegions(
        explicitRegions,
        enabledOnly: enabledOnly,
      );
    }
    final countries = normalizeCountrySlugList(data['countries']);
    if (countries.isNotEmpty) {
      final regions = <String>{
        for (final country in countries)
          ...regionSlugsForCountry(country, enabledOnly: enabledOnly),
      };
      return _orderedDistinctRegions(regions, enabledOnly: enabledOnly);
    }
    final country = _optionalCountrySlug((data['country'] ?? '').toString());
    if (country != null) {
      return regionSlugsForCountry(country, enabledOnly: enabledOnly);
    }
  }

  if (coverageType == 'region') {
    if (explicitRegions.isNotEmpty) {
      return _orderedDistinctRegions(
        explicitRegions,
        enabledOnly: enabledOnly,
      );
    }
    final region = _optionalRegionSlug(
      (data['region'] ?? fallbackRegion ?? '').toString(),
    );
    return region == null
        ? const []
        : _orderedDistinctRegions([region], enabledOnly: enabledOnly);
  }

  if (explicitRegions.isNotEmpty) {
    return _orderedDistinctRegions(explicitRegions, enabledOnly: enabledOnly);
  }

  final region = _optionalRegionSlug(
    (data['region'] ?? fallbackRegion ?? '').toString(),
  );
  if (region != null) {
    return _orderedDistinctRegions([region], enabledOnly: enabledOnly);
  }

  final countries = normalizeCountrySlugList(data['countries']);
  if (countries.isNotEmpty) {
    final regions = <String>{
      for (final country in countries)
        ...regionSlugsForCountry(country, enabledOnly: enabledOnly),
    };
    return _orderedDistinctRegions(regions, enabledOnly: enabledOnly);
  }

  final country = _optionalCountrySlug((data['country'] ?? '').toString());
  if (country != null) {
    return regionSlugsForCountry(country, enabledOnly: enabledOnly);
  }

  return const [];
}

List<String> normalizeRegionSlugList(dynamic raw) {
  final values = _dynamicList(raw);
  return values
      .map((item) => normalizeRegionSlug(item?.toString()))
      .where((item) => item.trim().isNotEmpty)
      .toSet()
      .toList(growable: false);
}

List<String> normalizeCountrySlugList(dynamic raw) {
  final values = _dynamicList(raw);
  return values
      .map((item) => normalizeCountrySlug(item?.toString()))
      .where((item) => item.trim().isNotEmpty)
      .toSet()
      .toList(growable: false);
}

List<dynamic> _dynamicList(dynamic raw) {
  if (raw is List) return raw;
  if (raw is String) {
    final safeRaw = raw.trim();
    if (safeRaw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(safeRaw);
      if (decoded is List) return decoded;
    } catch (_) {}
    return safeRaw
        .split(',')
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList(growable: false);
  }
  return const [];
}

bool regionMatches(Map<String, dynamic> data, String selectedRegion) {
  final selected = normalizeRegionSlug(selectedRegion);
  final selectedCountry = countrySlugFromRegion(selected);
  final coverageType =
      ((data['coverageType'] ?? '').toString()).trim().toLowerCase();
  final docRegions = normalizeRegionSlugList(data['regions']);
  final docCountries = normalizeCountrySlugList(data['countries']);
  final rawCountry = (data['country'] ?? '').toString().trim();
  final docCountry = rawCountry.isEmpty ? '' : normalizeCountrySlug(rawCountry);
  final docRegion = normalizeRegionSlug((data['region'] ?? '').toString());

  if (coverageType == 'international') return true;
  if (coverageType == 'country') {
    if (docCountries.isNotEmpty) return docCountries.contains(selectedCountry);
    if (docCountry.isNotEmpty) return docCountry == selectedCountry;
    if (docRegions.isNotEmpty) return docRegions.contains(selected);
    return countrySlugFromRegion(docRegion) == selectedCountry;
  }
  if (coverageType == 'region') {
    if (docRegions.isNotEmpty) return docRegions.contains(selected);
    return docRegion == selected;
  }

  if (docRegions.isNotEmpty) return docRegions.contains(selected);
  if (docCountries.isNotEmpty) return docCountries.contains(selectedCountry);
  if (docCountry.isNotEmpty) return docCountry == selectedCountry;
  if (docRegion.isEmpty) return selected == kDefaultRegionSlug;
  return docRegion == selected;
}

bool isPublicBusinessStatus(String? raw) {
  final status = (raw ?? '').trim().toLowerCase();
  return status == 'active' || status == 'approved';
}

Map<String, dynamic> withRegionFields(
  Map<String, dynamic> map,
  String selectedRegion,
) {
  final region = normalizeRegionSlug(selectedRegion);
  return {
    ...map,
    'region': region,
    'regionLabel': regionLabelFromSlug(region),
  };
}
