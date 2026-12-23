import 'dart:convert';

import 'package:http/http.dart' as http;

/// Result of an India Post PIN lookup.
class PincodeLookupResult {
  const PincodeLookupResult({
    required this.pincode,
    required this.country,
    required this.state,
    required this.district,
  });

  final String pincode;
  final String country;
  final String state;
  final String district;
}

/// Looks up Indian PIN codes via the public India Post API.
class PincodeLookupService {
  PincodeLookupService({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  static final _pinPattern = RegExp(r'^\d{6}$');

  Future<PincodeLookupResult?> lookupIndia(String rawPincode) async {
    final pincode = rawPincode.trim();
    if (!_pinPattern.hasMatch(pincode)) return null;

    final uri = Uri.https('api.postalpincode.in', '/pincode/$pincode');
    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 12));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Unable to look up pin code');
    }

    return parseIndiaPostResponse(pincode, response.body);
  }

  /// Exposed for unit tests.
  static PincodeLookupResult? parseIndiaPostResponse(
    String pincode,
    String body,
  ) {
    final decoded = jsonDecode(body);
    if (decoded is! List || decoded.isEmpty) return null;
    final first = decoded.first;
    if (first is! Map) return null;
    if ((first['Status'] ?? '').toString() != 'Success') return null;

    final offices = first['PostOffice'];
    if (offices is! List || offices.isEmpty) return null;
    final office = offices.first;
    if (office is! Map) return null;

    final state = (office['State'] ?? '').toString().trim();
    final district = (office['District'] ?? '').toString().trim();
    final country = (office['Country'] ?? 'India').toString().trim();
    if (state.isEmpty || district.isEmpty) return null;

    return PincodeLookupResult(
      pincode: pincode,
      country: country.isEmpty ? 'India' : country,
      state: state,
      district: district,
    );
  }
}

/// Loose place-name match for state/district autofill.
String normalizePlaceName(String? value) {
  return (value ?? '')
      .toLowerCase()
      .replaceAll('&', ' and ')
      .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
      .trim();
}

const Map<String, String> kIndiaStateAliases = {
  'orissa': 'odisha',
  'pondicherry': 'puducherry',
  'nct of delhi': 'delhi',
  'delhi nct': 'delhi',
  'jammu kashmir': 'jammu and kashmir',
};

const Map<String, String> kKeralaDistrictAliases = {
  'calicut': 'kozhikode',
  'trichur': 'thrissur',
  'cannanore': 'kannur',
  'quilon': 'kollam',
  'alleppey': 'alappuzha',
  'palghat': 'palakkad',
  'trichur district': 'thrissur',
};

bool placeNamesMatch(String? a, String? b, {Map<String, String>? aliases}) {
  var left = normalizePlaceName(a);
  var right = normalizePlaceName(b);
  if (left.isEmpty || right.isEmpty) return false;
  if (aliases != null) {
    left = aliases[left] ?? left;
    right = aliases[right] ?? right;
  }
  return left == right;
}
