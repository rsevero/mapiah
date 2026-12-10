// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_ide_bridge_line_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th2_text_element_locator.dart';
import 'package:mapiah/src/commands/factories/mp_command_factory.dart';
import 'package:mapiah/src/controllers/mp_ide_bridge_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

/// An invented drawing. Its lines, 1-based: 1 encoding, 2 scrap s1,
/// 3 point p1 (station 1@a), 4 line l1, 5–7 its line points, 8 endline,
/// 9 point p2, 10 endscrap, 11 scrap s2, 12 point p3, 13 endscrap.
const String _text =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 1 1 station -id p1 -name 1@a\n'
    '  line wall -id l1\n'
    '    0 0\n'
    '    10 0\n'
    '    10 10\n'
    '  endline\n'
    '  point 5 5 label -id p2 -text "x"\n'
    'endscrap\n'
    'scrap s2\n'
    '  point 5 5 station -id p3 -name 2@a\n'
    'endscrap\n';

void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  setUp(() async {
    await TH2TextModeTestAux.setUp();
    MPLocator().setIDEBridgeControllerForTesting(MPIDEBridgeController());
  });

  tearDown(() {
    MPLocator().setIDEBridgeControllerForTesting(null);
  });

  Future<TH2FileEditController> open() => TH2TextModeTestAux.open(_text);

  int mpIDOf(TH2FileEditController controller, String thID) =>
      controller.th2File.mpIDByTHID(thID)!;

  List<int?> drawables(List<TH2TextLocation> locations) =>
      locations.map(MPIDEBridgeLineAux.drawableMPIDOf).toList();

  test('line ranges map to the elements that own them', () async {
    final TH2FileEditController controller = await open();
    final List<TH2TextLocation> point = MPIDEBridgeLineAux.locateLines(
      firstLine: 3,
      lastLine: 3,
      lineMap: controller.diskLineMap!,
      th2File: controller.th2File,
    );
    final List<TH2TextLocation> wholeScrap = MPIDEBridgeLineAux.locateLines(
      firstLine: 2,
      lastLine: 10,
      lineMap: controller.diskLineMap!,
      th2File: controller.th2File,
    );

    expect(drawables(point), <int>[mpIDOf(controller, 'p1')]);
    expect(drawables(wholeScrap).whereType<int>().toSet(), <int>{
      mpIDOf(controller, 'p1'),
      mpIDOf(controller, 'l1'),
      mpIDOf(controller, 'p2'),
    });
  });

  test('a line point line names its line', () async {
    final TH2FileEditController controller = await open();
    final List<TH2TextLocation> locations = MPIDEBridgeLineAux.locateLines(
      firstLine: 6,
      lastLine: 6,
      lineMap: controller.diskLineMap!,
      th2File: controller.th2File,
    );

    expect(locations.single, isA<TH2TextLocationSelectLinePoint>());
    expect(drawables(locations), <int>[mpIDOf(controller, 'l1')]);
  });

  test('lines outside the text or without an owner are skipped', () async {
    final TH2FileEditController controller = await open();

    expect(
      MPIDEBridgeLineAux.locateLines(
        firstLine: 1,
        lastLine: 1,
        lineMap: controller.diskLineMap!,
        th2File: controller.th2File,
      ),
      isEmpty,
    );
    expect(
      MPIDEBridgeLineAux.locateLines(
        firstLine: 50,
        lastLine: 60,
        lineMap: controller.diskLineMap!,
        th2File: controller.th2File,
      ),
      isEmpty,
    );
  });

  test('a reveal plan keeps the first target\'s scrap', () async {
    final TH2FileEditController controller = await open();
    final List<TH2TextLocation> locations = <TH2TextLocation>[
      ...MPIDEBridgeLineAux.locateLines(
        firstLine: 12,
        lastLine: 12,
        lineMap: controller.diskLineMap!,
        th2File: controller.th2File,
      ),
      ...MPIDEBridgeLineAux.locateLines(
        firstLine: 3,
        lastLine: 3,
        lineMap: controller.diskLineMap!,
        th2File: controller.th2File,
      ),
    ];
    final MPIDEBridgeRevealPlan plan = MPIDEBridgeLineAux.planReveal(
      locations,
    )!;

    expect(plan.scrapMPID, mpIDOf(controller, 's2'));
    expect(plan.elementMPIDs, <int>[mpIDOf(controller, 'p3')]);
    expect(plan.singleLocation, isNull);
  });

  test('a scrap line plans a scrap with no elements', () async {
    final TH2FileEditController controller = await open();
    final MPIDEBridgeRevealPlan plan = MPIDEBridgeLineAux.planReveal(
      MPIDEBridgeLineAux.locateLines(
        firstLine: 11,
        lastLine: 11,
        lineMap: controller.diskLineMap!,
        th2File: controller.th2File,
      ),
    )!;

    expect(plan.scrapMPID, mpIDOf(controller, 's2'));
    expect(plan.elementMPIDs, isEmpty);
    expect(plan.singleLocation, isA<TH2TextLocationActivateScrap>());
  });

  test('an element is described with its lines on disk', () async {
    final TH2FileEditController controller = await open();
    final THElement p1 = controller.th2File.elementByTHID('p1');
    final THElement l1 = controller.th2File.elementByTHID('l1');

    expect(
      MPIDEBridgeLineAux.describeElement(
        element: p1,
        th2File: controller.th2File,
        lineMap: controller.diskLineMap,
      ),
      <String, Object?>{
        'kind': 'point',
        'type': 'station',
        'id': 'p1',
        'name': '1@a',
        'scrap': 's1',
        'firstLine': 3,
        'lastLine': 3,
      },
    );
    expect(
      MPIDEBridgeLineAux.describeElement(
        element: l1,
        th2File: controller.th2File,
        lineMap: controller.diskLineMap,
      ),
      <String, Object?>{
        'kind': 'line',
        'type': 'wall',
        'id': 'l1',
        'scrap': 's1',
        'firstLine': 4,
        'lastLine': 8,
      },
    );
  });

  test('while dirty, a removed element\'s lines are skipped', () async {
    final TH2FileEditController controller = await open();
    final THElement p2 = controller.th2File.elementByTHID('p2');

    controller.setActiveScrapByChildElement(p2);
    controller.execute(
      MPCommandFactory.removeElements(
        mpIDs: <int>[p2.mpID],
        th2File: controller.th2File,
      ),
    );

    expect(
      MPIDEBridgeLineAux.locateLines(
        firstLine: 9,
        lastLine: 9,
        lineMap: controller.diskLineMap!,
        th2File: controller.th2File,
      ),
      isEmpty,
    );
    expect(
      drawables(
        MPIDEBridgeLineAux.locateLines(
          firstLine: 3,
          lastLine: 3,
          lineMap: controller.diskLineMap!,
          th2File: controller.th2File,
        ),
      ),
      <int>[mpIDOf(controller, 'p1')],
    );
  });
}
