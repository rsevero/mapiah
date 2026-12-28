// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_snap_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:path/path.dart' as p;

import 'mp_shortcut_test_aux.dart';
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
    '    50 80\n'
    '    50 -80\n'
    '  endline\n'
    '  area water -id a1\n'
    '    b1\n'
    '  endarea\n'
    'endscrap\n';

const Offset _overPoint1 = Offset(-150, 0);
const Offset _overPoint2 = Offset(-150, 100);
const Offset _overLine = Offset(-50, 30);
const Offset _overAreaBorder = Offset(50, 30);
const Offset _overNothing = Offset(-100, -50);
const Offset _dragDelta = Offset(40, 25);
final Set<LogicalKeyboardKey> _shift = <LogicalKeyboardKey>{
  LogicalKeyboardKey.shiftLeft,
};
Set<LogicalKeyboardKey> get _mainModifier => <LogicalKeyboardKey>{
  MPShortcutTestAux.mainModifier,
};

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
      filename: p.join(Directory.systemTemp.path, 'mapiah-t4244.th2'),
      fileBytes: Uint8List.fromList(utf8.encode(_fixture)),
    );
    await controller.load();
    controller.updateScreenSize(const Size(800, 600));
    controller.setActiveScrap(controller.th2File.mpIDByTHID('s1')!);
    controller.setCanvasScale(1.0);
    controller.centerCanvasOn(Offset.zero);
  });

  tearDown(() {
    MPInteractionAux.debugPressedKeysOverride = null;
  });

  void select(List<String> thIDs) {
    controller.selectionController.setSelectedElements(<THElement>[
      for (final String thID in thIDs) controller.th2File.elementByTHID(thID),
    ], setState: true);
  }

  void pressButton(Offset canvasPosition) {
    controller.stateController.onPrimaryButtonPointerDown(
      PointerDownEvent(
        position: controller.offsetCanvasToScreen(canvasPosition),
        buttons: kPrimaryButton,
      ),
    );
  }

  void dragTo(Offset canvasPosition) {
    controller.stateController.onPrimaryButtonDragUpdate(
      PointerMoveEvent(
        position: controller.offsetCanvasToScreen(canvasPosition),
        buttons: kPrimaryButton,
      ),
    );
  }

  void releaseButton(Offset canvasPosition) {
    controller.stateController.onPrimaryButtonDragEnd(
      PointerUpEvent(position: controller.offsetCanvasToScreen(canvasPosition)),
    );
  }

  MPTH2FileEditStateType stateType() => controller.stateController.state.type;

  Offset pointPosition(String thID) =>
      (controller.th2File.elementByTHID(thID) as THPoint).position.coordinates;

  bool isSelected(String thID) => controller.selectionController
      .isElementSelected(controller.th2File.elementByTHID(thID));

  test('Shift+drag on a selected point moves the whole selection', () {
    select(<String>['p1', 'p2']);
    MPInteractionAux.debugPressedKeysOverride = _shift;

    pressButton(_overPoint1);
    dragTo(_overPoint1 + (_dragDelta / 2));
    expect(stateType(), MPTH2FileEditStateType.movingElements);
    expect(
      controller.selectionController.getSelectionWindowCanvasRect(),
      Rect.zero,
    );

    dragTo(_overPoint1 + _dragDelta);
    releaseButton(_overPoint1 + _dragDelta);

    expect(
      pointPosition('p1'),
      within<Offset>(distance: 0.01, from: _overPoint1 + _dragDelta),
    );
    expect(
      pointPosition('p2'),
      within<Offset>(distance: 0.01, from: _overPoint2 + _dragDelta),
    );
    expect(isSelected('p1'), isTrue);
    expect(isSelected('p2'), isTrue);
    expect(stateType(), MPTH2FileEditStateType.selectNonEmptySelection);
  });

  test('it also works on a selected line and on the border of a selected '
      'area', () {
    for (final (String thID, Offset start) in <(String, Offset)>[
      ('l1', _overLine),
      ('a1', _overAreaBorder),
    ]) {
      select(<String>[thID]);
      MPInteractionAux.debugPressedKeysOverride = _shift;

      pressButton(start);
      dragTo(start + _dragDelta);

      expect(stateType(), MPTH2FileEditStateType.movingElements, reason: thID);
      releaseButton(start + _dragDelta);
      MPInteractionAux.debugPressedKeysOverride = null;
    }
  });

  /// The drag is so short that, with snap, the point goes back to its place.
  Offset positionAfterShortDrag(Offset shortDrag) {
    final Offset start = pointPosition('p1');

    pressButton(start);
    dragTo(start + shortDrag);
    expect(stateType(), MPTH2FileEditStateType.movingElements);
    releaseButton(start + shortDrag);
    expect(stateType(), MPTH2FileEditStateType.selectNonEmptySelection);

    return pointPosition('p1') - start;
  }

  test('a drag that ends after a single mouse move also moves the element, '
      'with snap unless Shift is pressed', () {
    const Offset shortDrag = Offset(3, 2);

    select(<String>['p1']);
    controller.snapController.setSnapTargets(
      pointTarget: MPSnapPointTarget.point,
      linePointTarget: MPSnapLinePointTarget.none,
    );
    MPInteractionAux.debugPressedKeysOverride = <LogicalKeyboardKey>{};
    expect(positionAfterShortDrag(shortDrag), Offset.zero);

    MPInteractionAux.debugPressedKeysOverride = _shift;
    expect(
      positionAfterShortDrag(shortDrag),
      within<Offset>(distance: 0.01, from: shortDrag),
    );

    MPInteractionAux.debugPressedKeysOverride = <LogicalKeyboardKey>{};
    controller.snapController.setSnapTargets(
      pointTarget: MPSnapPointTarget.none,
      linePointTarget: MPSnapLinePointTarget.none,
    );
    expect(
      positionAfterShortDrag(shortDrag),
      within<Offset>(distance: 0.01, from: shortDrag),
    );
  });

  test('Shift pressed after the button, before moving, works too', () {
    select(<String>['p1']);

    pressButton(_overPoint1);
    MPInteractionAux.debugPressedKeysOverride = _shift;
    dragTo(_overPoint1 + _dragDelta);

    expect(stateType(), MPTH2FileEditStateType.movingElements);
  });

  test('the main modifier+drag from an empty place or an unselected element '
      'adds with a selection window, also when it crosses a selected '
      'element', () {
    for (final Offset start in <Offset>[
      _overNothing,
      _overPoint2 + const Offset(-1, 1),
    ]) {
      select(<String>['p1']);
      MPInteractionAux.debugPressedKeysOverride = _mainModifier;

      pressButton(start);
      dragTo(_overPoint1);
      expect(stateType(), MPTH2FileEditStateType.selectNonEmptySelection);
      expect(
        controller.selectionController.getSelectionWindowCanvasRect(),
        isNot(Rect.zero),
      );

      releaseButton(_overPoint1);
      expect(isSelected('p1'), isTrue);
      expect(pointPosition('p1'), _overPoint1);
      MPInteractionAux.debugPressedKeysOverride = null;
    }
  });

  test('a quick drag, whose first mouse move is already off the selected '
      'element, moves the selection', () {
    for (final (String thID, Offset start) in <(String, Offset)>[
      ('p1', _overPoint1),
      ('l1', _overLine),
      ('a1', _overAreaBorder),
    ]) {
      select(<String>[thID]);
      MPInteractionAux.debugPressedKeysOverride = <LogicalKeyboardKey>{};

      pressButton(start);
      dragTo(start + _dragDelta);

      expect(stateType(), MPTH2FileEditStateType.movingElements, reason: thID);
      expect(
        controller.selectionController.getSelectionWindowCanvasRect(),
        Rect.zero,
        reason: thID,
      );
      releaseButton(start + _dragDelta);
      expect(isSelected(thID), isTrue, reason: thID);
    }

    expect(
      pointPosition('p1'),
      within<Offset>(distance: 0.01, from: _overPoint1 + _dragDelta),
    );
  });

  test('a selection window from an empty place that crosses a selected '
      'element does not move it', () {
    select(<String>['p1']);
    MPInteractionAux.debugPressedKeysOverride = <LogicalKeyboardKey>{};

    pressButton(_overNothing);
    dragTo(_overPoint1);
    expect(stateType(), MPTH2FileEditStateType.selectNonEmptySelection);
    expect(
      controller.selectionController.getSelectionWindowCanvasRect(),
      isNot(Rect.zero),
    );

    dragTo(_overPoint2 + const Offset(-20, 20));
    releaseButton(_overPoint2 + const Offset(-20, 20));

    expect(pointPosition('p1'), _overPoint1);
    expect(isSelected('p1'), isTrue);
    expect(isSelected('p2'), isTrue);
  });

  test('the main modifier+click on a selected element takes it out', () async {
    select(<String>['p1', 'p2']);
    MPInteractionAux.debugPressedKeysOverride = _mainModifier;

    pressButton(_overPoint1);
    await controller.stateController.onPrimaryButtonClick(
      PointerUpEvent(position: controller.offsetCanvasToScreen(_overPoint1)),
    );

    expect(isSelected('p1'), isFalse);
    expect(isSelected('p2'), isTrue);
  });

  test('a drag does not remember that the one before started on a selected '
      'element', () {
    select(<String>['p1']);
    MPInteractionAux.debugPressedKeysOverride = _shift;

    pressButton(_overPoint1);
    pressButton(_overNothing);
    dragTo(_overNothing + _dragDelta);

    expect(stateType(), MPTH2FileEditStateType.selectNonEmptySelection);
  });

  test(
    'Shift+drag on an element that is not selected selects and moves it',
    () {
      select(<String>['p1']);
      MPInteractionAux.debugPressedKeysOverride = _shift;

      pressButton(_overPoint2);
      dragTo(_overPoint2 + _dragDelta);
      expect(stateType(), MPTH2FileEditStateType.movingElements);
      releaseButton(_overPoint2 + _dragDelta);

      expect(isSelected('p1'), isFalse);
      expect(isSelected('p2'), isTrue);
      expect(
        pointPosition('p2'),
        within<Offset>(distance: 0.01, from: _overPoint2 + _dragDelta),
      );
    },
  );

  test('the main modifier+drag on a selected element moves the selection on '
      'one axis', () {
    select(<String>['p1']);
    MPInteractionAux.debugPressedKeysOverride = _mainModifier;

    pressButton(_overPoint1);
    dragTo(_overPoint1 + _dragDelta);
    expect(stateType(), MPTH2FileEditStateType.movingElements);
    releaseButton(_overPoint1 + _dragDelta);

    expect(
      pointPosition('p1'),
      within<Offset>(
        distance: 0.01,
        from: _overPoint1 + Offset(_dragDelta.dx, 0),
      ),
    );
  });
}
