// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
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
    '    -50 0\n'
    '    -80 40 -20 60 -50 100\n'
    '  endline\n'
    '  line border -id b1 -close on\n'
    '    50 -80\n'
    '    170 -80\n'
    '    170 80\n'
    '    50 80\n'
    '    50 -80\n'
    '  endline\n'
    '  area water -id a1\n'
    '    b1\n'
    '  endarea\n'
    'endscrap\n'
    'scrap s2\n'
    '  point -100 -100 station -id p3 -name 3\n'
    'endscrap\n';

const Offset _overLinePoint = Offset(-50, 0);
const Offset _overOtherLinePoint = Offset(-50, -100);
const Offset _overControlPoint = Offset(-80, 40);
const Offset _overLineSegment = Offset(-50, -50);
const Offset _overPointElement = Offset(-150, 0);
const Offset _overNothing = Offset(-100, -50);

void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();
  late TH2FileEditController controller;

  Future<void> loadDrawing() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    controller = mpLocator.mpGeneralController.getTH2FileEditController(
      filename: p.join(Directory.systemTemp.path, 'mapiah-t4254.th2'),
      fileBytes: Uint8List.fromList(utf8.encode(_fixture)),
    );
    await controller.load();
  }

  void showDrawing() {
    controller.setActiveScrap(controller.th2File.mpIDByTHID('s1')!);
    controller.setCanvasScale(1.0);
    controller.centerCanvasOn(Offset.zero);
  }

  void moveMouse(Offset canvasPosition) => controller.performSetMousePosition(
    controller.offsetCanvasToScreen(canvasPosition),
  );

  MouseCursor cursorAt(Offset canvasPosition) {
    moveMouse(canvasPosition);

    return controller.canvasCursor;
  }

  void select(List<String> thIDs) {
    controller.selectionController.setSelectedElements(<THElement>[
      for (final String thID in thIDs) controller.th2File.elementByTHID(thID),
    ], setState: true);
  }

  setUp(() async {
    await loadDrawing();
    controller.updateScreenSize(const Size(800, 600));
    showDrawing();
    select(<String>['l1']);
    controller.stateController.setState(MPTH2FileEditStateType.editSingleLine);
    controller.selectionController.updateSelectableEndAndControlPoints();
  });

  test('in line edit, it is a pointing hand only over line points', () {
    expect(cursorAt(_overLinePoint), SystemMouseCursors.click);
    expect(cursorAt(_overOtherLinePoint), SystemMouseCursors.click);
    expect(cursorAt(_overLineSegment), SystemMouseCursors.precise);
    expect(cursorAt(_overPointElement), SystemMouseCursors.precise);
    expect(cursorAt(_overNothing), SystemMouseCursors.precise);
  });

  test('it is a pointing hand over a control point only while it is shown', () {
    expect(cursorAt(_overControlPoint), SystemMouseCursors.precise);

    controller.selectionController.setSelectedEndPoints(<THLineSegment>[
      (controller.th2File.elementByTHID('l1') as THLine).getLineSegments(
        controller.th2File,
      )[1],
    ]);
    controller.selectionController.updateSelectableEndAndControlPoints();
    expect(cursorAt(_overControlPoint), SystemMouseCursors.click);
  });

  test('it is the cross while a selection window is drawn', () async {
    moveMouse(_overNothing);
    controller.stateController.onPrimaryButtonPointerDown(
      PointerDownEvent(
        position: controller.offsetCanvasToScreen(_overNothing),
        buttons: kPrimaryButton,
      ),
    );
    // The state controller doesn't wait for the state's search of the points.
    await Future<void>.delayed(Duration.zero);
    controller.stateController.onPrimaryButtonDragUpdate(
      PointerMoveEvent(
        position: controller.offsetCanvasToScreen(_overLinePoint),
        buttons: kPrimaryButton,
      ),
    );
    expect(controller.canvasCursor, SystemMouseCursors.precise);

    controller.stateController.onPrimaryButtonDragEnd(
      PointerUpEvent(position: controller.offsetCanvasToScreen(_overLinePoint)),
    );
    expect(controller.canvasCursor, SystemMouseCursors.click);
  });
}
