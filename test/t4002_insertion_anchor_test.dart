// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_element_edit_controller.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/types/th_line_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:material_ui/material_ui.dart';

import 'th_test_aux.dart';

/// New, pasted and duplicated points, lines and areas go where XTherion would
/// put them: right before the insertion anchor, which follows the selection
/// and the last element created. See
/// docs/plans/2026-11-30-xtherion-insertion-position.md.
const String _fixture =
    'encoding utf-8\n'
    'scrap s1 -projection plan\n'
    '  point 1 1 station -id p1 -name 1\n'
    '  line wall -id l1\n'
    '    100 100\n'
    '    200 100\n'
    '    300 100\n'
    '  endline\n'
    '  line border -id b1 -close on\n'
    '    0 -50\n'
    '    10 -50\n'
    '    10 -40\n'
    '    0 -50\n'
    '  endline\n'
    '  area water -id a1\n'
    '    b1\n'
    '  endarea\n'
    '  point 400 400 section -id x1 -scrap s1-xs-1\n'
    '  point 7 7 station -id p3 -name 3\n'
    'endscrap\n'
    'scrap s2 -projection plan\n'
    '  point 5 5 station -id p2 -name 2\n'
    'endscrap\n';

void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();

  late TH2FileEditController controller;

  TH2File th2File() => controller.th2File;

  TH2FileEditElementEditController edit() => controller.elementEditController;

  int id(String thID) => th2File().mpIDByTHID(thID)!;

  THScrap scrap(String thID) => th2File().elementByMPID(id(thID)) as THScrap;

  THElement element(String thID) => th2File().elementByMPID(id(thID));

  /// Describes a child list with thIDs, `new` for elements without one, or
  /// element type names.
  List<String> describe(List<int> childrenMPIDs) {
    return childrenMPIDs.map((int childMPID) {
      final THElement child = th2File().elementByMPID(childMPID);

      if (th2File().hasTHIDByElement(child)) {
        return th2File().thidByMPID(childMPID);
      }

      if ((child is THPoint) || (child is THLine) || (child is THArea)) {
        return 'new';
      }

      return child.elementType.name;
    }).toList();
  }

  List<String> childrenOf(String scrapTHID) =>
      describe(scrap(scrapTHID).childrenMPIDs);

  Future<void> load() async {
    mpLocator.mpGeneralController.reset();
    controller = mpLocator.mpGeneralController.getTH2FileEditController(
      filename: '/tmp/mapiah-t4002.th2',
      fileBytes: Uint8List.fromList(utf8.encode(_fixture)),
    );
    await controller.load();
    expect(controller.isBroken, isFalse);
    controller.setActiveScrap(id('s1'));
  }

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    await mpLocator.mpSettingsController.initialized;
    await load();
  });

  /// Adds a point with the Add point tool's controller method and returns
  /// its MPID.
  int addPoint(Offset canvasPosition) {
    final Set<int> before = scrap('s1').childrenMPIDs.toSet();

    edit().addPoint(
      newPointScreenPosition: controller.offsetCanvasToScreen(canvasPosition),
      pointTypeString: 'blocks',
      pointSubtypeString: '',
    );

    return controller.th2File
        .scrapByMPID(controller.activeScrapID)
        .childrenMPIDs
        .firstWhere((int mpID) => !before.contains(mpID));
  }

  /// Selects [thIDs], then clears the selection, as starting a drawing tool
  /// does.
  void selectThenClear(List<String> thIDs) {
    controller.selectionController.setSelectedElements(
      thIDs.map(element).toList(),
    );
    controller.selectionController.clearSelectedElements();
  }

  int indexIn(String scrapTHID, int mpID) =>
      scrap(scrapTHID).childrenMPIDs.indexOf(mpID);

  group('drawing tools', () {
    test('without an anchor, a new point goes to the start of the scrap', () {
      expect(edit().insertionAnchorMPID, isNull);

      final int newPoint = addPoint(const Offset(50, 50));

      expect(indexIn('s1', newPoint), 0);
      expect(edit().insertionAnchorMPID, newPoint);
    });

    test('a new point goes right before the last selected element', () {
      selectThenClear(<String>['l1']);

      expect(edit().insertionAnchorMPID, id('l1'));

      addPoint(const Offset(50, 50));

      expect(childrenOf('s1').take(3).toList(), <String>['p1', 'new', 'l1']);
    });

    test('consecutive points stack, each on top of the previous one', () {
      selectThenClear(<String>['b1']);

      final int first = addPoint(const Offset(50, 50));
      final int second = addPoint(const Offset(60, 60));

      expect(indexIn('s1', second), indexIn('s1', first) - 1);
      expect(indexIn('s1', first), indexIn('s1', id('b1')) - 1);
    });

    test(
      'with several elements selected, the anchor comes first in the file',
      () {
        selectThenClear(<String>['p3', 'b1', 'l1']);

        expect(edit().insertionAnchorMPID, id('l1'));
      },
    );

    test('a selected area is the anchor, not its border line', () {
      selectThenClear(<String>['a1']);

      expect(edit().insertionAnchorMPID, id('a1'));
    });

    test('a new line goes before the anchor and becomes the anchor', () {
      selectThenClear(<String>['p3']);
      controller.areaLineCreationController.addNewLineLineSegment(
        controller.offsetCanvasToScreen(const Offset(500, 500)),
      );
      controller.areaLineCreationController.addNewLineLineSegment(
        controller.offsetCanvasToScreen(const Offset(600, 500)),
      );
      controller.areaLineCreationController.finalizeNewLineCreation();

      final List<String> children = childrenOf('s1');
      final int newLineIndex = children.indexOf('new');

      expect(newLineIndex, children.indexOf('p3') - 1);
      expect(
        th2File().elementByMPID(scrap('s1').childrenMPIDs[newLineIndex]),
        isA<THLine>(),
      );
      expect(
        edit().insertionAnchorMPID,
        scrap('s1').childrenMPIDs[newLineIndex],
      );
    });

    test(
      'the Add area tool puts the area before the anchor, not the line',
      () async {
        selectThenClear(<String>['p1']);
        controller.stateController.setState(MPTH2FileEditStateType.addArea);

        await controller.stateController.onPrimaryButtonClick(
          PointerUpEvent(
            position: controller.offsetCanvasToScreen(const Offset(200, 100)),
          ),
        );

        final List<int> children = scrap('s1').childrenMPIDs;

        expect(th2File().elementByMPID(children[0]), isA<THArea>());
        expect(describe(children).sublist(1, 3), <String>['p1', 'l1']);
        expect(edit().insertionAnchorMPID, children[0]);
      },
    );

    test('map-connection lines go before the anchor without moving it', () {
      controller.selectionController.setSelectedElements(<THElement>[
        element('x1'),
      ]);
      controller.areaLineCreationController.createMapConnectionLines();

      final List<int> children = scrap('s1').childrenMPIDs;
      final int x1Index = children.indexOf(id('x1'));

      expect(th2File().elementByMPID(children[x1Index - 1]), isA<THLine>());
      expect(
        (th2File().elementByMPID(children[x1Index - 1]) as THLine).lineType,
        THLineType.mapConnection,
      );
      expect(edit().insertionAnchorMPID, id('x1'));
    });
  });

  group('anchor removed or reset', () {
    test('after deleting the anchor, new points go where it was', () {
      controller.selectionController.setSelectedElements(<THElement>[
        element('l1'),
      ]);
      controller.selectionController.removeSelected();

      expect(childrenOf('s1').take(2).toList(), <String>['p1', 'b1']);

      final int newPoint = addPoint(const Offset(50, 50));

      expect(indexIn('s1', newPoint), 1);
    });

    test('after deleting the last element, new points go before endscrap', () {
      controller.selectionController.setSelectedElements(<THElement>[
        element('p3'),
      ]);
      controller.selectionController.removeSelected();

      final int newPoint = addPoint(const Offset(50, 50));
      final List<String> children = childrenOf('s1');

      expect(indexIn('s1', newPoint), children.length - 2);
      expect(children.last, 'endscrap');
    });

    test('undoing a creation and drawing again uses the same position', () {
      selectThenClear(<String>['b1']);

      final int first = addPoint(const Offset(50, 50));
      final int firstIndex = indexIn('s1', first);
      final List<int> before = List<int>.of(scrap('s1').childrenMPIDs)
        ..remove(first);

      controller.undo();

      expect(scrap('s1').childrenMPIDs, before);

      final int second = addPoint(const Offset(60, 60));

      expect(indexIn('s1', second), firstIndex);
    });

    test('changing the active scrap resets the anchor', () {
      selectThenClear(<String>['l1']);
      controller.setActiveScrap(id('s2'));

      expect(edit().insertionAnchorMPID, isNull);

      controller.setActiveScrap(id('s1'));

      final int newPoint = addPoint(const Offset(50, 50));

      expect(indexIn('s1', newPoint), 0);
    });

    test('an anchor in another scrap is not used', () {
      selectThenClear(<String>['l1']);
      controller.setActiveScrap(id('s2'));
      controller.selectionController.setSelectedElements(<THElement>[
        element('p2'),
      ]);

      expect(edit().insertionAnchorMPID, id('p2'));

      controller.selectionController.clearSelectedElements();

      final int newPoint = addPoint(const Offset(50, 50));

      expect(scrap('s2').childrenMPIDs.indexOf(newPoint), 0);
    });
  });

  group('paste and duplicate', () {
    test('a duplicate goes right before the anchor and becomes the anchor', () {
      controller.selectionController.setSelectedElements(<THElement>[
        element('l1'),
      ]);

      final List<int> pasted = controller.copyPasteController
          .duplicateSelectedElements();

      expect(pasted.length, 1);
      expect(childrenOf('s1').take(3).toList(), <String>['p1', 'l1-1', 'l1']);
      expect(edit().insertionAnchorMPID, pasted.first);

      controller.selectionController.clearSelectedElements();

      final int newPoint = addPoint(const Offset(50, 50));

      expect(indexIn('s1', newPoint), indexIn('s1', pasted.first) - 1);
    });

    test('pasted elements keep clipboard order before the anchor', () {
      controller.selectionController.setSelectedElements(<THElement>[
        element('p3'),
        element('p1'),
      ]);
      controller.copyPasteController.copySelectedElements();
      selectThenClear(<String>['b1']);

      final List<int> before = List<int>.of(scrap('s1').childrenMPIDs);
      final List<int> pasted = controller.copyPasteController.pasteElements();
      final int b1Index = indexIn('s1', id('b1'));

      expect(scrap('s1').childrenMPIDs.sublist(b1Index - 2, b1Index), pasted);
      expect(
        (th2File().elementByMPID(pasted[0]) as THPoint).position.coordinates,
        const Offset(7, 7),
      );

      controller.undo();

      expect(scrap('s1').childrenMPIDs, before);
    });

    test('a duplicated area goes before the anchor with its border line', () {
      controller.selectionController.setSelectedElements(<THElement>[
        element('a1'),
      ]);

      final List<int> pasted = controller.copyPasteController
          .duplicateSelectedElements();
      final int a1Index = indexIn('s1', id('a1'));
      final List<int> children = scrap('s1').childrenMPIDs;

      expect(children.sublist(a1Index - 2, a1Index), pasted);
      expect(th2File().elementByMPID(pasted[0]), isA<THLine>());
      expect(th2File().elementByMPID(pasted[1]), isA<THArea>());
      expect(children[a1Index - 3], id('b1'));
    });
  });
}
