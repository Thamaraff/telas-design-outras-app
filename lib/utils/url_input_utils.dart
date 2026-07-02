class UrlNormalizationResult {
  const UrlNormalizationResult({
    required this.normalized,
    required this.addedHttps,
  });

  final String normalized;
  final bool addedHttps;
}

UrlNormalizationResult normalizeWebsiteUrl(String? input) {
  final raw = (input ?? '').trim();
  if (raw.isEmpty) {
    return const UrlNormalizationResult(normalized: '', addedHttps: false);
  }

  final lowerRaw = raw.toLowerCase();
  if (lowerRaw.startsWith('http://') || lowerRaw.startsWith('https://')) {
    return UrlNormalizationResult(normalized: raw, addedHttps: false);
  }

  return UrlNormalizationResult(
    normalized: 'https://$raw',
    addedHttps: true,
  );
}

bool isValidWebsiteUrl(String? input) {
  final normalized = normalizeWebsiteUrl(input).normalized;
  if (normalized.isEmpty) return true;

  final uri = Uri.tryParse(normalized);
  if (uri == null) return false;
  if (!uri.hasScheme) return false;
  final scheme = uri.scheme.toLowerCase();
  if (scheme != 'http' && scheme != 'https') return false;
  if (uri.host.trim().isEmpty) return false;
  if (!uri.host.contains('.')) return false;
  return true;
}
