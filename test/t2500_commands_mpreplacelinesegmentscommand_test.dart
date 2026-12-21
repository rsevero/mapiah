// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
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
  group('command: MPReplaceLineSegmentsCommand', () {
    setUp(() {
      mpLocator.appLocalizations = AppLocalizationsEn();
      mpLocator.mpGeneralController.reset();
    });

    const successes = [
      {
        'file': '2025-10-27-001-straight_line.th2',
        'length': 22,
        'encoding': 'UTF-8',
        'lineID': 'blaus',
        'canvasScale': 1.0,
        'asFileOriginal': r'''encoding UTF-8
scrap Trianglinho-1R1-2p -projection plan -scale [ 0 0 39.3701 0 0 0 1 0 m ]
  line wall
    64.21 -61.41
    72.46 -61.74
    80.37 -62.39
    94.52 -63.03
    108.76 -65.62
    122.36 -69.18
    136.13 -72.61
    149.51 -75.33
    163.77 -75.33
    176.39 -81.51
    181.55 -94.76
    182.36 -109.48
    184.3 -123.49
    187.86 -137.32
    189.64 -150.59
    193.21 -164.67
    207.76 -171.21
  endline
endscrap
''',
        'asFileChanged': r'''encoding UTF-8
scrap Trianglinho-1R1-2p -projection plan -scale [ 0 0 39.3701 0 0 0 1 0 m ]
  line wall
    64.21 -61.41
    94.52 -63.03
    149.51 -75.33
    163.77 -75.33
    176.39 -81.51
    181.55 -94.76
    184.3 -123.49
    193.21 -164.67
    207.76 -171.21
  endline
endscrap
''',
      },
      {
        'file': '2025-10-27-002-bezier_line.th2',
        'length': 14,
        'encoding': 'UTF-8',
        'lineID': 'blaus',
        'canvasScale': 0.1,
        'asFileOriginal': r'''encoding UTF-8
scrap test
  line contour -id blaus
    2736.2 -808.5
    2750.782742 -763.207098 2753.753042 -701.893597 2758.628372 -639.551633
    2763.257801 -580.354048 2769.604935 -520.22913 2789.2 -472
    2809.032418 -423.426792 2838.554614 -384.357056 2861.959832 -348.981931
    2892.706019 -302.511515 2912.896336 -262.41677 2886.6 -215.5
    2855.709105 -160.405969 2808.046183 -173.796362 2749.134226 -199.081695
    2705.425227 -217.841836 2655.523955 -243.149803 2601.7 -251.9
    2547.483456 -260.696578 2488.777976 -248.14154 2432.707201 -233.731693
    2370.020304 -217.621543 2310.626565 -199.193039 2264.5 -205.7
  endline
endscrap
''',
        'asFileChanged':
            'encoding UTF-8\n'
            'scrap test\n'
            '  line contour -id blaus\n'
            '    2736.2 -808.5\n'
            '    2750.782742 -763.207098 2753.753042 -701.893597 2758.628372 -639.551633\n'
            '    2758.6284 -639.5516 2770.547 -487.1451 2861.959832 -348.981931\n'
            '    2892.706019 -302.511515 2912.896336 -262.41677 2886.6 -215.5\n'
            '    2855.709105 -160.405969 2808.046183 -173.796362 2749.134226 -199.081695\n'
            '    2705.425227 -217.841836 2655.523955 -243.149803 2601.7 -251.9\n'
            '    2547.483456 -260.696578 2488.777976 -248.14154 2432.707201 -233.731693\n'
            '    2370.020304 -217.621543 2310.626565 -199.193039 2264.5 -205.7\n'
            '  endline\n'
            'endscrap\n'
            '',
      },
    ];

    for (var success in successes) {
      test(
        'apply and undo yields original state (equal by value, not identity) : ${success['file']}',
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
              controller.th2File.toMap(),
            );

            /// Execution: taken from TH2FileEditElementEditController.simplifySelectedLines()

            final Iterable<THElement> lines = parsedFile.getLines();

            controller.setCanvasScale(success['canvasScale'] as double);
            controller.selectionController.setSelectedElements(
              lines,
              setState: true,
            );
            controller.elementEditController.simplifySelectedLines();

            final String asFileChanged = writer.serialize(controller.th2File);

            expect(asFileChanged, success['asFileChanged']);

            // Undo the action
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
