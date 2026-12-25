// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th_station_references_aux.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_reference.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_parser.dart';

import 'th_test_aux.dart';

const String th2Content =
    'encoding utf-8\n'
    'scrap s1 -station-names p "" -stations [1 2]\n'
    '  point 10 10 station -name 1\n'
    '  point 20 20 extra -from 1\n'
    '  point 30 30 station -name 2\n'
    'endscrap\n'
    'scrap s2 -stations p1\n'
    '  point 0 0 station -name 1@side\n'
    '  point 5 5 station -name p1\n'
    'endscrap\n';

/// _Rename station…_, step 1B (`docs/plans/2026-12-16-rename-station.md`):
/// where `.th2` files name a station.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  late TH2File th2File;

  setUp(() async {
    MPLocator().mpGeneralController.reset();
    final (TH2File file, bool isSuccessful, List<String> errors) =
        await TH2FileParser().parse('/p/cave.th2', contents: th2Content);

    expect(isSuccessful, isTrue, reason: errors.join('\n'));
    th2File = file;
  });

  List<String> find(String fullName, {List<String>? namespace}) =>
      THStationReferencesAux(fullName: fullName)
          .findInTH2(
            TH2NameReferenceFile(
              filePath: '/p/cave.th2',
              th2File: th2File,
              surveyPath: namespace ?? <String>['cave'],
            ),
          )
          .map((TH2NameReference r) {
            final THElement element = th2File.elements[r.elementMPID]!;
            final String owner = (element is THScrap)
                ? 'scrap ${element.thID}'
                : 'point';

            return '$owner ${r.optionType!.name}[${r.index}] ${r.word} '
                '"${r.affixes.prefix}"';
          })
          .toList();

  test('-name, -from and -stations, with the scrap\'s prefix', () {
    expect(find('p1@cave'), <String>[
      'scrap s1 stations[0] 1 "p"',
      'point station[0] 1 "p"',
      'point from[0] 1 "p"',
      'scrap s2 stations[0] p1 ""',
      'point station[0] p1 ""',
    ]);
  });

  test('a name with @ is read from the scrap\'s namespace', () {
    expect(find('1@side.cave'), <String>['point station[0] 1@side ""']);
  });

  test('another namespace finds nothing', () {
    expect(find('p1@cave', namespace: <String>['other']), isEmpty);
  });

  test('findAll gives the .th and .th2 references together', () {
    final THNameReferences references =
        const THStationReferencesAux(fullName: 'p2@cave').findAll(
          thFiles: <THNameReferenceFile>[
            const THNameReferenceFile(
              filePath: '/p/cave.th',
              content:
                  'survey cave\n'
                  '  centreline\n'
                  '    p1 p2 10 90 0\n'
                  '  endcentreline\n'
                  'endsurvey\n',
              surveyPath: <String>[],
            ),
          ],
          th2Files: <TH2NameReferenceFile>[
            TH2NameReferenceFile(
              filePath: '/p/cave.th2',
              th2File: th2File,
              surveyPath: const <String>['cave'],
            ),
          ],
        );

    expect(references.th, hasLength(1));
    expect(references.th2, hasLength(2));
    expect(references.count, 3);
  });
}
