// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_selection_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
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

const Offset _overPoint = Offset(-150, 0);
const Offset _overLine = Offset(-50, -30);
const Offset _overAreaBorder = Offset(50, 30);
const Offset _insideArea = Offset(130, 45);
const Offset _overPointOfOtherScrap = Offset(-100, -100);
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
      filename: p.join(Directory.systemTemp.path, 'mapiah-t4252.th2'),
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
  });

  tearDown(() {
    MPInteractionAux.debugPressedKeysOverride = null;
    debugDefaultTargetPlatformOverride = null;
  });

  /// Whether a click there finds an element.
  bool isClickable(Offset canvasPosition) => controller.selectionController
      .getSelectableElementsClickedWithoutDialog(
        screenCoordinates: controller.offsetCanvasToScreen(canvasPosition),
        selectionType: THSelectionType.pla,
      )
      .isNotEmpty;

  /// Checks a grid of positions over the whole drawing.
  void expectHandWhereClickable() {
    int clickable = 0;

    for (double x = -200; x <= 200; x += 7) {
      for (double y = -130; y <= 130; y += 7) {
        final Offset position = Offset(x, y);
        final bool isHand = cursorAt(position) == SystemMouseCursors.click;

        expect(isHand, isClickable(position), reason: '$position');
        clickable += isHand ? 1 : 0;
      }
    }
    expect(clickable, greaterThan(0));
  }

  test('it is a pointing hand over points, lines and borders of areas', () {
    expect(cursorAt(_overPoint), SystemMouseCursors.click);
    expect(cursorAt(_overLine), SystemMouseCursors.click);
    expect(cursorAt(_overAreaBorder), SystemMouseCursors.click);
    expect(cursorAt(_insideArea), SystemMouseCursors.basic);
    expect(cursorAt(_overPointOfOtherScrap), SystemMouseCursors.basic);
    expect(cursorAt(_overNothing), SystemMouseCursors.basic);
  });

  test('it is the arrow over a hidden element', () {
    select(<String>['p1']);
    controller.hideElementController.performHideSelectedOrClearHidden();

    expect(cursorAt(_overPoint), SystemMouseCursors.basic);
    expect(cursorAt(_overLine), SystemMouseCursors.click);
  });

  test('it is a hand exactly where a click selects, at any zoom and after a '
      'change', () {
    for (final double scale in <double>[1.0, 0.3, 4.0]) {
      controller.setCanvasScale(scale);
      expectHandWhereClickable();
    }

    controller.setCanvasScale(1.0);
    select(<String>['p1', 'l1']);
    controller.selectionController.removeSelected();
    expect(cursorAt(_overPoint), SystemMouseCursors.basic);
    expectHandWhereClickable();

    controller.undo();
    controller.selectionController.deselectAllElements();
    expect(cursorAt(_overPoint), SystemMouseCursors.click);
    expectHandWhereClickable();
  });

  test('it changes nothing of what Shift+click selects', () {
    MPInteractionAux.debugPressedKeysOverride = <LogicalKeyboardKey>{
      LogicalKeyboardKey.shiftLeft,
    };
    controller.selectionController.clickedElements.clear();

    for (int i = 0; i < 3; i++) {
      expect(cursorAt(_overAreaBorder), SystemMouseCursors.click);
    }

    expect(controller.selectionController.clickedElements, isEmpty);
    expect(controller.selectionController.isAreaBorderCycleClick, isFalse);
  });

  test('over a selected element, it is the four arrows on Windows', () {
    select(<String>['p1']);

    for (final (TargetPlatform, MouseCursor) expected
        in <(TargetPlatform, MouseCursor)>[
          (TargetPlatform.windows, SystemMouseCursors.move),
          (TargetPlatform.linux, SystemMouseCursors.grab),
          (TargetPlatform.macOS, SystemMouseCursors.grab),
        ]) {
      debugDefaultTargetPlatformOverride = expected.$1;
      expect(cursorAt(_overPoint), expected.$2);
    }
  });

  test('it is the arrow while a selection window is drawn, and shows what is '
      'under it at the end', () {
    PointerMoveEvent moveTo(Offset position) => PointerMoveEvent(
      position: controller.offsetCanvasToScreen(position),
      buttons: kPrimaryButton,
    );

    moveMouse(_overPoint);
    controller.stateController.onPrimaryButtonPointerDown(
      PointerDownEvent(
        position: controller.offsetCanvasToScreen(_overPoint),
        buttons: kPrimaryButton,
      ),
    );
    controller.stateController.onPrimaryButtonDragUpdate(moveTo(_overNothing));
    expect(controller.canvasCursor, SystemMouseCursors.basic);

    controller.stateController.onPrimaryButtonDragUpdate(moveTo(_overLine));
    expect(controller.canvasCursor, SystemMouseCursors.basic);

    controller.stateController.onPrimaryButtonDragEnd(
      PointerUpEvent(position: controller.offsetCanvasToScreen(_overLine)),
    );
    expect(controller.canvasCursor, SystemMouseCursors.click);
  });
}
