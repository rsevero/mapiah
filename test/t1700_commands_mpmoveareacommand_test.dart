// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/commands/factories/mp_command_factory.dart';
import 'package:mapiah/src/commands/mp_command.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_selection_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_writer.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'th_test_aux.dart';

class FakePathProviderPlatform extends PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async {
    return '/tmp';
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = FakePathProviderPlatform();
  final MPLocator mpLocator = MPLocator();
  group('command: MPMoveAreaCommand', () {
    setUp(() {
      mpLocator.appLocalizations = AppLocalizationsEn();
      mpLocator.mpGeneralController.reset();
    });

    const successes = [
      {
        'file': '2025-10-09-001-area_and_line.th2',
        'length': 11,
        'encoding': 'UTF-8',
        'selectedLineSegmentsCount': 3,
        'asFileOriginal': r'''encoding UTF-8
scrap test
  area clay
    blaus
  endarea
  line contour -id blaus -close on -visibility off
    2736.2 -808.5
    2894.3 -202.7
    2264.5 -205.7
  endline
endscrap
''',
        'asFileChanged': r'''encoding UTF-8
scrap test
  area clay
    blaus
  endarea
  line contour -id blaus -close on -visibility off
    2736.2 -808.5
    2788.9 -606.566667 2841.6 -404.633333 2894.3 -202.7
    2684.366667 -203.7 2474.433333 -204.7 2264.5 -205.7
  endline
endscrap
''',
      },
    ];

    int count = 1;

    for (var success in successes) {
      test(
        'apply and undo yields original state (equal by value, not identity) : ${success['file']} - ${count++}',
        () async {
          try {
            final parser = TH2FileParser();
            final writer = TH2FileWriter();
            mpLocator.mpGeneralController.reset();
            final String path = THTestAux.testPath(success['file']! as String);
            final (parsedFile, isSuccessful, errors) = await parser.parse(
              path,
              forceNewController: true,
            );
            expect(isSuccessful, isTrue, reason: 'Parser errors: $errors');
            expect(parsedFile, isA<TH2File>());
            expect(parsedFile.encoding, (success['encoding'] as String));
            expect(parsedFile.countElements(), success['length']);

            final asFile = writer.serialize(parsedFile);
            expect(asFile, success['asFileOriginal']);
            final TH2FileEditController controller = mpLocator
                .mpGeneralController
                .getTH2FileEditController(filename: path);

            // Snapshot original state (deep clone via toMap/fromMap)
            final TH2File snapshotOriginal = TH2File.fromMap(
              parsedFile.toMap(),
            );

            /// Execution: taken from MPTH2FileEditStateMovingElements.onPrimaryButtonDragEnd()
            /// Execution: taken from MPCommandFactory.moveElementsFromReferenceElementExactPosition()

            controller.setActiveScrap(parsedFile.getScraps().first.mpID);

            final THScrap activeScrap = controller.th2File.scrapByMPID(
              controller.activeScrapID,
            );
            final THLine selectedLine = activeScrap.getLines(parsedFile).first;
            final Iterable<THLineSegment> selectedLineSegments = selectedLine
                .getLineSegments(parsedFile);

            expect(
              selectedLineSegments.length,
              success['selectedLineSegmentsCount'],
            );

            final MPCommand setLineSegmentsTypeCommand =
                MPCommandFactory.setLineSegmentsType(
                  selectedLineSegmentType:
                      MPSelectedLineSegmentType.bezierCurveLineSegment,
                  th2File: parsedFile,
                  originalLineSegments: selectedLineSegments,
                );

            controller.execute(setLineSegmentsTypeCommand);

            final String asFileChanged = writer.serialize(controller.th2File);

            expect(asFileChanged, success['asFileChanged']);

            controller.undo();

            final String asFileUndone = writer.serialize(controller.th2File);

            expect(asFileUndone, success['asFileOriginal']);

            // Assert: final state equals original by value but is not the same object
            expect(identical(controller.th2File, snapshotOriginal), isFalse);
            expect(controller.th2File == snapshotOriginal, isTrue);
          } catch (e, st) {
            fail('Unexpected exception: $e\n$st');
          }
        },
      );
    }
  });
}
