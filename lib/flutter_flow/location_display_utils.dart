String _readFirstStringField(
  Map<String, dynamic>? data,
  List<String> keys,
) {
  if (data == null) return '';
  for (final key in keys) {
    final value = data[key];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
  }
  return '';
}

String extractNeighborhood({
  required String fullAddress,
  Map<String, dynamic>? extraData,
}) {
  final explicitShort = _readFirstStringField(extraData, const [
    'bairro',
    'suburb',
    'neighborhood',
    'localShort',
  ]);
  if (explicitShort.isNotEmpty) return explicitShort;

  final value = fullAddress.trim();
  if (value.isEmpty) return '';

  if (value.contains('/')) {
    final parts = value
        .split('/')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isNotEmpty) return parts.first;
  }

  if (value.contains(',')) {
    final parts = value
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.length >= 2) return parts[parts.length - 2];
    if (parts.isNotEmpty) return parts.first;
  }

  if (value.contains('-')) {
    final segments = value
        .split('-')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    for (final segment in segments) {
      final clean =
          segment.replaceAll(RegExp(r'\b[A-Z]{2,3}\b\s*\d{4}\b.*$'), '').trim();
      final hasDigits = RegExp(r'\d').hasMatch(clean);
      if (clean.isNotEmpty && !hasDigits && clean.split(' ').length <= 3) {
        return clean;
      }
    }
  }

  return value;
}

String extractFullAddress({
  required String fallbackAddress,
  Map<String, dynamic>? extraData,
}) {
  final explicitFull = _readFirstStringField(extraData, const [
    'enderecoCompleto',
    'endereco',
    'address',
    'localCompleto',
    'fullAddress',
  ]);
  if (explicitFull.isNotEmpty) return explicitFull;
  return fallbackAddress.trim();
}
