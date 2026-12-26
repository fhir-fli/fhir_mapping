import 'package:fhir_mapping/fhir_mapping.dart';
import 'package:test/test.dart';

import 'support/json_builder.dart';

/// HL7's parser (StructureMapUtilities.parse, org.hl7.fhir.r5 6.0.0 to
/// master, read 2026-12-25): a map with a name and no id gets the id
/// Utilities.makeId(name), which keeps only ASCII letters, digits, `-` and
/// `.`; an empty result sets no id.
Future<void> main() async {
  final parser = await StructureMapParser.create(const StubMappingModel());
  Map<String, dynamic> parse(String name) => const StubMappingModel().toJson(
    parser.parse(
      'map "http://example.org/StructureMap/x" = "$name"\n\n'
          'group G(source src, target tgt) {\n}\n',
      'test',
    ),
  );

  test('spaces, underscores and brackets are dropped', () {
    expect(parse('my_map (v2)')['id'], 'mymapv2');
  });

  test('letters, digits, - and . are kept', () {
    expect(parse('Map-1.2')['id'], 'Map-1.2');
  });

  test('non-ASCII characters are dropped, as Java drops them', () {
    expect(parse('Café 日本')['id'], 'Caf');
  });

  test('a name with none of the kept characters sets no id', () {
    expect(parse('___')['id'], isNull);
  });
}
