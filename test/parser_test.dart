import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:fhir_mapping/fhir_mapping.dart';
import 'package:test/test.dart';

import 'support/json_builder.dart';

/// Every published example map, parsed over the stub model, must give the
/// published JSON (R4B shape), element for element.
Future<void> main() async {
  final parser = await StructureMapParser.create(const StubMappingModel());
  final files =
      Directory('test/parser_examples')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  test('all 58 published examples are present', () {
    expect(files.length, 58);
  });
  for (final file in files) {
    final expected =
        jsonDecode(file.readAsStringSync()) as Map<String, dynamic>
          ..remove('text')
          ..remove('meta');
    final mapText =
        File(file.path.replaceAll('.json', '.map')).readAsStringSync();
    test(file.path, () {
      final parsed = parser.parse(mapText, 'fhirmap');
      final ours =
          const StubMappingModel().toJson(parsed)
            ..remove('text')
            ..remove('meta');
      final javaId = _idNotFromJava[file.uri.pathSegments.last];
      if (javaId != null) {
        expect(ours['id'], javaId);
        expected['id'] = javaId;
      }
      expect(
        const DeepCollectionEquality().equals(expected, ours),
        isTrue,
        reason: const JsonEncoder.withIndent('  ').convert(ours),
      );
    });
  }
}

/// Published files whose map has no id line and whose id HL7's parser does
/// not give, with the id it gives (Utilities.makeId(name); see
/// map_id_from_name_test.dart). The published id keeps an underscore, which
/// makeId drops; what made it is unknown. (Both ids are longer than the 64
/// characters the FHIR id rule allows; makeId does not shorten.)
const _idNotFromJava = <String, String>{
  'AllergyIntoleranceEncounter-associatedEncounter-Extension-3to4.json':
      'R3toR4conversionforCareConnectAllergyIntoleranceencounter-'
      'associatedEncounterextension',
};
