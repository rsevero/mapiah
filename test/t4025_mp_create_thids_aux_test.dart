// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_create_thids_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_parser.dart';

import 'th_test_aux.dart';

const String _contents =
    'encoding utf-8\n'
    'scrap cave-scrap1 -projection plan\n'
    '  point 1 1 station -name 1\n'
    '  line wall\n'
    '    10 20\n'
    '    30 40\n'
    '  endline\n'
    '  line pit -id cave-scrap1-line1\n'
    '    10 20\n'
    '    30 40\n'
    '  endline\n'
    '  line wall\n'
    '    50 60\n'
    '    70 80\n'
    '  endline\n'
    '  point 2 2 u:bat\n'
    '  area water\n'
    '    cave-scrap1-line1\n'
    '  endarea\n'
    '  point 3 3 label -id named-point -text hello\n'
    'endscrap\n'
    'scrap cave-scrap2 -projection plan\n'
    '  point 5 5 station -name 2\n'
    '  line wall\n'
    '    1 2\n'
    '    3 4\n'
    '  endline\n'
    'endscrap\n';

const String _allNamedContents =
    'encoding utf-8\n'
    'scrap s1 -projection plan\n'
    '  point 1 1 station -id p1 -name 1\n'
    '  line wall -id l1\n'
    '    10 20\n'
    '    30 40\n'
    '  endline\n'
    'endscrap\n';

void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();

  setUp(() {
    locator.appLocalizations = AppLocalizationsEn();
    locator.mpGeneralController.reset();
  });

  Future<TH2File> parse(String contents) async {
    final (
      TH2File file,
      bool isSuccessful,
      List<String> errors,
    ) = await TH2FileParser().parse(
      THTestAux.testPath('t4025_create_thids.th2'),
      contents: contents,
    );

    expect(isSuccessful, isTrue, reason: 'Parser errors: $errors');

    return file;
  }

  int idOf(TH2File file, String thID) => file.mpIDByTHID(thID)!;

  /// The planned ids, by the description of their element.
  List<String> plannedIDs(List<MPPlannedTHID> plan) =>
      plan.map((MPPlannedTHID planned) => planned.thID).toList();

  group('MPCreateTHIDsAux.plan', () {
    test('whole file: only elements without ids, in file order', () async {
      final TH2File file = await parse(_contents);
      final List<MPPlannedTHID> plan = MPCreateTHIDsAux.plan(th2File: file);

      expect(plannedIDs(plan), <String>[
        'cave-scrap1-point1',
        'cave-scrap1-line2',
        'cave-scrap1-line3',
        'cave-scrap1-point2',
        'cave-scrap1-area1',
        'cave-scrap2-point1',
        'cave-scrap2-line1',
      ]);
    });

    test('each kind is numbered on its own, whatever the type', () async {
      final TH2File file = await parse(_contents);
      final List<MPPlannedTHID> plan = MPCreateTHIDsAux.plan(th2File: file);
      final List<String> types = plan
          .map((MPPlannedTHID planned) => planned.element.elementType.name)
          .toList();

      expect(types, <String>[
        'point',
        'line',
        'line',
        'point',
        'area',
        'point',
        'line',
      ]);
      // The user-defined point (u:bat) gets a plain point id.
      expect(plan[3].thID, 'cave-scrap1-point2');
    });

    test(
      'ids already in the file are skipped and the counter goes on',
      () async {
        final TH2File file = await parse(_contents);
        final List<MPPlannedTHID> plan = MPCreateTHIDsAux.plan(th2File: file);

        expect(file.hasElementByTHID('cave-scrap1-line1'), isTrue);
        expect(plannedIDs(plan), isNot(contains('cave-scrap1-line1')));
        expect(plannedIDs(plan).toSet().length, plan.length);
      },
    );

    test('scope of one scrap leaves the other untouched', () async {
      final TH2File file = await parse(_contents);
      final List<MPPlannedTHID> plan = MPCreateTHIDsAux.plan(
        th2File: file,
        mpIDs: <int>[idOf(file, 'cave-scrap2')],
      );

      expect(plannedIDs(plan), <String>[
        'cave-scrap2-point1',
        'cave-scrap2-line1',
      ]);
    });

    test('scope of elements plans only those lacking an id', () async {
      final TH2File file = await parse(_contents);
      final int scrap1 = idOf(file, 'cave-scrap1');
      final List<int> children = file.scrapByMPID(scrap1).childrenMPIDs;
      final int firstPoint = children.firstWhere(
        (int mpID) => file.elementByMPID(mpID).elementType.name == 'point',
      );
      final int namedPoint = idOf(file, 'named-point');
      final int namedLine = idOf(file, 'cave-scrap1-line1');
      final List<MPPlannedTHID> plan = MPCreateTHIDsAux.plan(
        th2File: file,
        mpIDs: <int>[namedPoint, firstPoint, namedLine],
      );

      expect(plannedIDs(plan), <String>['cave-scrap1-point1']);
      expect(plan.single.element.mpID, firstPoint);
    });

    test('a scrap and one of its elements plan that element once', () async {
      final TH2File file = await parse(_contents);
      final int scrap2 = idOf(file, 'cave-scrap2');
      final int point = file
          .scrapByMPID(scrap2)
          .childrenMPIDs
          .firstWhere(
            (int mpID) => file.elementByMPID(mpID).elementType.name == 'point',
          );
      final List<MPPlannedTHID> plan = MPCreateTHIDsAux.plan(
        th2File: file,
        mpIDs: <int>[point, scrap2],
      );

      expect(plannedIDs(plan), <String>[
        'cave-scrap2-point1',
        'cave-scrap2-line1',
      ]);
    });

    test('elements of two scraps get their own scrap prefix', () async {
      final TH2File file = await parse(_contents);
      int firstLineOf(String scrapTHID) => file
          .scrapByMPID(idOf(file, scrapTHID))
          .childrenMPIDs
          .firstWhere(
            (int mpID) =>
                (file.elementByMPID(mpID).elementType.name == 'line') &&
                !file.hasTHIDByElement(file.elementByMPID(mpID)),
          );
      final List<MPPlannedTHID> plan = MPCreateTHIDsAux.plan(
        th2File: file,
        mpIDs: <int>[firstLineOf('cave-scrap2'), firstLineOf('cave-scrap1')],
      );

      expect(plannedIDs(plan), <String>[
        'cave-scrap1-line2',
        'cave-scrap2-line1',
      ]);
    });

    test('a file where every element has an id plans nothing', () async {
      final TH2File file = await parse(_allNamedContents);

      expect(MPCreateTHIDsAux.plan(th2File: file), isEmpty);
    });
  });
}
