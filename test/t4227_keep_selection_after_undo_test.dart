// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/commands/factories/mp_command_factory.dart';
import 'package:mapiah/src/commands/mp_command.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/selected/mp_selected_element.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

const String _fixture =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point -150 0 station -id p1 -name 1\n'
    '  point -150 100 station -id p2 -name 2\n'
    '  line wall -id l1\n'
    '    -50 -100\n'
    '    -50 100\n'
    '  endline\n'
    '  line border -id b1 -close on\n'
    '    50 -80\n'
    '    170 -80\n'
    '    170 80\n'
    '    50 -80\n'
    '  endline\n'
    '  area water -id a1\n'
    '    b1\n'
    '  endarea\n'
    'endscrap\n';

const Offset _delta = Offset(10, 20);

void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();
  late TH2FileEditController controller;

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    controller = mpLocator.mpGeneralController.getTH2FileEditController(
      filename: p.join(Directory.systemTemp.path, 'mapiah-t4227.th2'),
      fileBytes: Uint8List.fromList(utf8.encode(_fixture)),
    );
    await controller.load();
    controller.updateScreenSize(const Size(800, 600));
    controller.setActiveScrap(controller.th2File.mpIDByTHID('s1')!);
  });

  int mpIDOf(String thID) => controller.th2File.mpIDByTHID(thID)!;

  void select(List<String> thIDs) {
    controller.selectionController.setSelectedElements(<THElement>[
      for (final String thID in thIDs) controller.th2File.elementByTHID(thID),
    ], setState: true);
  }

  Set<int> selected() =>
      controller.selectionController.mpSelectedElementsLogical.keys.toSet();

  MPTH2FileEditStateType stateType() => controller.stateController.state.type;

  /// Moves the selected elements, as a drag does.
  void moveSelected() {
    controller.execute(
      MPCommandFactory.moveElementsFromDeltaOnCanvas(
        mpSelectedElements:
            controller.selectionController.mpSelectedElementsLogical.values,
        deltaOnCanvas: _delta,
      ),
    );
  }

  Offset positionOf(String thID) =>
      (controller.th2File.elementByTHID(thID) as THPoint).position.coordinates;

  test('undo and redo keep the selected point they move', () {
    select(<String>['p1']);

    final Offset start = positionOf('p1');

    moveSelected();

    final Offset end = positionOf('p1');

    expect(end, isNot(start));

    controller.undo();

    expect(positionOf('p1'), start);
    expect(selected(), <int>{mpIDOf('p1')});
    expect(stateType(), MPTH2FileEditStateType.selectNonEmptySelection);

    final MPSelectedPoint selectedPoint =
        controller.selectionController.mpSelectedElementsLogical[mpIDOf('p1')]!
            as MPSelectedPoint;

    expect(selectedPoint.originalPointClone.position.coordinates, start);

    controller.redo();

    expect(positionOf('p1'), end);
    expect(selected(), <int>{mpIDOf('p1')});
  });

  test('undo keeps several selected elements, a line and an area included', () {
    for (final List<String> thIDs in <List<String>>[
      <String>['p1', 'l1'],
      <String>['a1'],
    ]) {
      select(thIDs);
      moveSelected();
      controller.undo();

      expect(selected(), thIDs.map(mpIDOf).toSet());
    }
  });

  test('undo keeps the whole selection when it changes a part of it', () {
    select(<String>['p1']);
    moveSelected();
    select(<String>['p1', 'p2']);
    controller.undo();

    expect(selected(), <int>{mpIDOf('p1'), mpIDOf('p2')});
  });

  test('undo clears the selection when it changes another element', () {
    select(<String>['p1', 'p2']);
    moveSelected();
    select(<String>['p1']);
    controller.undo();

    expect(selected(), isEmpty);
    expect(stateType(), MPTH2FileEditStateType.selectEmptySelection);
  });

  test('undo clears the selection when it removes the selected element', () {
    final THPoint newPoint = THPoint.fromString(
      parentMPID: controller.activeScrapID,
      pointTypeString: 'station',
      pointDataList: <String>['0', '0'],
    );

    controller.execute(MPAddPointCommand(newPoint: newPoint, posCommand: null));
    controller.selectionController.setSelectedElements(<THElement>[
      newPoint,
    ], setState: true);
    controller.undo();

    expect(controller.th2File.hasElementByMPID(newPoint.mpID), isFalse);
    expect(selected(), isEmpty);
    expect(stateType(), MPTH2FileEditStateType.selectEmptySelection);
  });

  test('undo while editing a line goes on editing it, with its points', () {
    select(<String>['l1']);
    controller.stateController.setState(MPTH2FileEditStateType.editSingleLine);
    controller.selectionController.selectAllEndPoints();

    final Set<int> points = controller
        .selectionController
        .selectedEndControlPoints
        .keys
        .toSet();

    expect(points, hasLength(2));

    moveSelected();
    controller.undo();

    expect(stateType(), MPTH2FileEditStateType.editSingleLine);
    expect(selected(), <int>{mpIDOf('l1')});
    expect(
      controller.selectionController.selectedEndControlPoints.keys.toSet(),
      points,
    );
  });
}
