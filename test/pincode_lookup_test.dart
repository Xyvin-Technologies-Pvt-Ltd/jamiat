import 'package:flutter_test/flutter_test.dart';
import 'package:jamiat/src/data/services/pincode_lookup_service.dart';

void main() {
  test('parses a successful India Post PIN payload', () {
    const body = '''
[{"Message":"Number of pincode(s) found:1","Status":"Success","PostOffice":[{"Name":"Malappuram","District":"Malappuram","State":"Kerala","Country":"India","Pincode":"676505"}]}]
''';
    final result = PincodeLookupService.parseIndiaPostResponse('676505', body);
    expect(result, isNotNull);
    expect(result!.state, 'Kerala');
    expect(result.district, 'Malappuram');
    expect(result.country, 'India');
  });

  test('returns null when PIN is not found', () {
    const body =
        '[{"Message":"No records found","Status":"Error","PostOffice":null}]';
    expect(PincodeLookupService.parseIndiaPostResponse('000000', body), isNull);
  });

  test('matches Kerala district aliases', () {
    expect(
      placeNamesMatch('Calicut', 'Kozhikode', aliases: kKeralaDistrictAliases),
      isTrue,
    );
    expect(
      placeNamesMatch('Orissa', 'Odisha', aliases: kIndiaStateAliases),
      isTrue,
    );
  });
}
