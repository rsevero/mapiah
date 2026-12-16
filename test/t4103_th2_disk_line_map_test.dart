// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th2_text_line_map.dart';
import 'package:mapiah/src/commands/factories/mp_command_factory.dart';
import 'package:mapiah/src/controllers/mp_ide_bridge_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

/// An invented drawing. Its lines, 1-based: 1 encoding, 2 scrap s1,
/// 3 point p1, 4 line l1, 5–7 its line points, 8 endline, 9 point p2,
/// 10 endscrap.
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
    'endscrap\n';

/// [TH2FileEditController.diskLineMap]: the map of a `.th2` file's text as
/// it is on disk, kept for the IDE bridge
/// (`docs/plans/2026-12-10-ide-bridge.md`).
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

  test('without the bridge no disk line map is kept', () async {
    MPLocator().setIDEBridgeControllerForTesting(null);

    final TH2FileEditController controller = await open();

    expect(controller.diskLineMap, isNull);
  });

  test('a load keeps the parser map of the text on disk', () async {
    final TH2FileEditController controller = await open();
    final TH2TextLineMap lineMap = controller.diskLineMap!;

    expect(lineMap.lineCount, 10);
    expect(lineMap.ownerOfLine(2), mpIDOf(controller, 'p1'));
    expect(lineMap.rangeOf(mpIDOf(controller, 'l1')), (3, 7));
  });

  test('a save replaces the map with the writer\'s map', () async {
    final TH2FileEditController controller = await open();
    final THElement p1 = controller.th2File.elementByTHID('p1');
    final int revision = controller.diskTextRevision;

    controller.setActiveScrapByChildElement(p1);
    controller.execute(
      MPCommandFactory.removeElements(
        mpIDs: <int>[p1.mpID],
        th2File: controller.th2File,
      ),
    );
    await controller.saveTH2File();

    final String saved = TH2TextModeTestAux.readFile(controller);
    final List<String> savedLines = saved.split('\n');
    final TH2TextLineMap lineMap = controller.diskLineMap!;
    final int l1Line = savedLines.indexWhere(
      (String line) => line.contains('-id l1'),
    );

    expect(controller.diskTextRevision, revision + 1);
    expect(saved, isNot(contains('-id p1')));
    expect(lineMap.ownerOfLine(l1Line), mpIDOf(controller, 'l1'));
    expect(lineMap.lineCount, greaterThanOrEqualTo(savedLines.length - 1));
  });

  test('a save writes the same bytes with or without the map', () async {
    Future<String> saveWithoutP1({required bool keepsMap}) async {
      MPLocator().setIDEBridgeControllerForTesting(
        keepsMap ? MPIDEBridgeController() : null,
      );

      final TH2FileEditController controller = await open();
      final THElement p1 = controller.th2File.elementByTHID('p1');

      controller.setActiveScrapByChildElement(p1);
      controller.execute(
        MPCommandFactory.removeElements(
          mpIDs: <int>[p1.mpID],
          th2File: controller.th2File,
        ),
      );
      await controller.saveTH2File();

      expect(controller.diskTextRevision, 1);
      expect(controller.diskLineMap, keepsMap ? isNotNull : isNull);

      return TH2TextModeTestAux.readFile(controller);
    }

    final String withoutMap = await saveWithoutP1(keepsMap: false);
    final String withMap = await saveWithoutP1(keepsMap: true);

    expect(withMap, withoutMap);
  });
}
