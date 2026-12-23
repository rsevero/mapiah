// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th_project_tree_visible_row.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_tree_ui_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/th_element.dart';

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

const String _text =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 1 1 station -id p1\n'
    '  point 2 2 station -id p2\n'
    'endscrap\n'
    'scrap s2\n'
    '  point 5 5 station -id p3\n'
    '  point 6 6 station -id p4\n'
    'endscrap\n';

String _rowId(TH2FileEditController controller, int mpID) =>
    th2ElementTreeRowId(
      th2FilePath: controller.th2File.filename,
      elementMPID: mpID,
    );

void _select(TH2FileEditController controller, List<String> thIDs) {
  final List<THElement> elements = thIDs
      .map(controller.th2File.elementByTHID)
      .toList();

  controller.setActiveScrap(elements.first.parentMPID);
  controller.selectionController.setSelectedElements(elements, setState: true);
}

void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final THProjectTreeUIController ui = MPLocator().thProjectTreeUIController;

  setUp(() async {
    await TH2TextModeTestAux.setUp();
    ui.expandedTH2ScrapIds.clear();
    ui.expandedStandaloneTH2FileIds.clear();
  });

  int generation() => ui.treeRevealRequest?.generation ?? 0;

  test('a canvas selection expands only its scrap and the file row, and '
      'asks the tree to show its rows', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );
    final THElement p3 = controller.th2File.elementByTHID('p3');
    final THElement p4 = controller.th2File.elementByTHID('p4');
    final int s1 = controller.th2File.elementByTHID('p1').parentMPID;

    ui.collapse(standaloneTH2FileRowId(controller.th2File.filename));

    final int before = generation();

    _select(controller, <String>['p4', 'p3']);

    expect(ui.expandedTH2ScrapIds, <String>{_rowId(controller, p3.parentMPID)});
    expect(ui.isTH2ScrapCollapsed(_rowId(controller, s1)), isTrue);
    expect(
      ui.isExpanded(standaloneTH2FileRowId(controller.th2File.filename)),
      isTrue,
    );
    expect(ui.treeRevealRequest!.generation, greaterThan(before));
    // In tree (file) order, whatever the selection order.
    expect(ui.treeRevealRequest!.rowIds, <String>[
      _rowId(controller, p3.mpID),
      _rowId(controller, p4.mpID),
    ]);
  });

  test('revealing never collapses rows', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );
    final int s1 = controller.th2File.elementByTHID('p1').parentMPID;
    final int s2 = controller.th2File.elementByTHID('p3').parentMPID;

    ui.toggleTH2ScrapCollapsed(_rowId(controller, s1));
    _select(controller, <String>['p3']);

    expect(ui.isTH2ScrapCollapsed(_rowId(controller, s1)), isFalse);
    expect(ui.isTH2ScrapCollapsed(_rowId(controller, s2)), isFalse);
  });

  test(
    'a scrap selection shows the scrap rows without expanding scraps',
    () async {
      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _text,
      );
      final int s2 = controller.th2File.elementByTHID('p3').parentMPID;

      controller.selectionController.toggleSelectedScrap(s2);

      expect(ui.expandedTH2ScrapIds, isEmpty);
      expect(ui.treeRevealRequest!.rowIds, <String>[_rowId(controller, s2)]);
    },
  );

  group('with the setting to expand scraps off', () {
    setUp(() {
      MPLocator().mpSettingsController.setBool(
        MPSettingID.TH2Edit_ExpandScrapsOfSelectedElements,
        false,
      );
      addTearDown(
        () => MPLocator().mpSettingsController.resetBool(
          MPSettingID.TH2Edit_ExpandScrapsOfSelectedElements,
        ),
      );
    });

    test('a selection keeps its scrap collapsed and shows the scrap '
        'row', () async {
      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _text,
      );
      final int s2 = controller.th2File.elementByTHID('p3').parentMPID;
      final String fileRowId = standaloneTH2FileRowId(
        controller.th2File.filename,
      );

      ui.collapse(fileRowId);
      _select(controller, <String>['p3', 'p4']);

      expect(ui.expandedTH2ScrapIds, isEmpty);
      expect(ui.isExpanded(fileRowId), isTrue);
      expect(ui.treeRevealRequest!.rowIds, <String>[_rowId(controller, s2)]);
    });

    test('a selection in an expanded scrap shows the element row', () async {
      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _text,
      );
      final THElement p3 = controller.th2File.elementByTHID('p3');

      ui.toggleTH2ScrapCollapsed(_rowId(controller, p3.parentMPID));
      _select(controller, <String>['p3']);

      expect(ui.treeRevealRequest!.rowIds, <String>[
        _rowId(controller, p3.mpID),
      ]);
    });
  });

  test('an unchanged selection publishes nothing', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );

    _select(controller, <String>['p1']);

    final int before = generation();

    _select(controller, <String>['p1']);
    controller.triggerAllElementsRedraw();

    expect(generation(), before);
  });

  test('a selection made in text mode publishes nothing', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );

    await TH2TextModeTestAux.enter(controller);

    final int before = generation();

    _select(controller, <String>['p3']);

    expect(generation(), before);
    expect(ui.expandedTH2ScrapIds, isEmpty);
  });

  test('activating a tab shows its selection in the tree', () async {
    final Directory directory = TH2TextModeTestAux.tempDirectory();
    final TH2FileEditController a = await TH2TextModeTestAux.open(
      _text,
      directory: directory,
      name: 'a.th2',
    );

    _select(a, <String>['p3']);

    final TH2FileEditController b = await TH2TextModeTestAux.open(
      _text,
      directory: directory,
      name: 'b.th2',
    );

    _select(b, <String>['p1']);
    expect(ui.treeRevealRequest!.rowIds, <String>[
      _rowId(b, b.th2File.elementByTHID('p1').mpID),
    ]);

    MPLocator().mpGeneralController.addFileTab(a.th2File.filename);

    expect(ui.treeRevealRequest!.rowIds, <String>[
      _rowId(a, a.th2File.elementByTHID('p3').mpID),
    ]);
  });
}
