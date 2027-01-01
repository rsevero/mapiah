// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_numeric_aux.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_snap_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/types/mp_end_control_point_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/selectable/mp_selectable.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:path/path.dart' as p;

import 'mp_shortcut_test_aux.dart';
import 'th_test_aux.dart';

const String _fixture =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 0 100 station -id p1 -name 1\n'
    '  line wall -id l1\n'
    '    -150 0\n'
    '    -50 0\n'
    '    -20 60 50 60 80 0\n'
    '    180 0\n'
    '  endline\n'
    'endscrap\n';

const Offset _point0 = Offset(-150, 0);
const Offset _point1 = Offset(-50, 0);
const Offset _point3 = Offset(180, 0);
const Offset _controlPoint1 = Offset(-20, 60);

/// The middle of the curve, between the line points 1 and 2.
const Offset _onCurve = Offset(15, 45);
const Offset _onStraightSegment = Offset(-100, 0);
const Offset _overNothing = Offset(-150, -80);
const Offset _nearStation = Offset(2, 103);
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
      filename: p.join(Directory.systemTemp.path, 'mapiah-t4245.th2'),
      fileBytes: Uint8List.fromList(utf8.encode(_fixture)),
    );
    await controller.load();
    controller.updateScreenSize(const Size(800, 600));
    controller.setActiveScrap(controller.th2File.mpIDByTHID('s1')!);
    controller.setCanvasScale(1.0);
    controller.centerCanvasOn(Offset.zero);
    controller.snapController.setSnapTargets(
      pointTarget: MPSnapPointTarget.point,
      linePointTarget: MPSnapLinePointTarget.none,
    );
    controller.selectionController.setSelectedElements(<THElement>[
      controller.th2File.elementByTHID('l1'),
    ]);
    controller.stateController.setState(MPTH2FileEditStateType.editSingleLine);
  });

  tearDown(() {
    MPInteractionAux.debugPressedKeysOverride = null;
  });

  List<THLineSegment> segments() =>
      (controller.th2File.elementByTHID('l1') as THLine).getLineSegments(
        controller.th2File,
      );

  Offset pointPosition(int index) => segments()[index].endPoint.coordinates;

  bool isPointSelected(int index) => controller
      .selectionController
      .selectedEndControlPoints
      .containsKey(segments()[index].mpID);

  void selectPoints(List<int> indexes) {
    controller.selectionController.setSelectedEndPoints(<THLineSegment>[
      for (final int index in indexes) segments()[index],
    ]);
    controller.selectionController.updateSelectableEndAndControlPoints();
  }

  Future<void> pressButton(Offset canvasPosition) async {
    await controller.stateController.onPrimaryButtonPointerDown(
      PointerDownEvent(
        position: controller.offsetCanvasToScreen(canvasPosition),
        buttons: kPrimaryButton,
      ),
    );
    // The state controller doesn't wait for the state's search of the points.
    await Future<void>.delayed(Duration.zero);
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

  test('Shift+drag on a selected line point moves the selected ones without '
      'snap', () async {
    selectPoints(<int>[0, 1]);
    MPInteractionAux.debugPressedKeysOverride = _shift;

    await pressButton(_point1);
    dragTo(_point1 + const Offset(10, 10));
    expect(stateType(), MPTH2FileEditStateType.movingEndControlPoints);

    dragTo(_nearStation);
    releaseButton(_nearStation);

    expect(
      pointPosition(1),
      within<Offset>(distance: 0.01, from: _nearStation),
    );
    expect(
      pointPosition(0),
      within<Offset>(distance: 0.01, from: _point0 + _nearStation - _point1),
    );
    expect(pointPosition(3), _point3);
    expect(isPointSelected(0), isTrue);
    expect(isPointSelected(1), isTrue);
    expect(stateType(), MPTH2FileEditStateType.editSingleLine);
  });

  test(
    'Shift+drag on a selected control point moves it without snap',
    () async {
      selectPoints(<int>[1, 2]);
      controller.selectionController.setSelectedEndControlPoint(
        controller.selectionController.selectableEndControlPoints.firstWhere(
          (MPSelectableEndControlPoint point) =>
              point.type == MPEndControlPointType.controlPoint1,
        ),
      );
      MPInteractionAux.debugPressedKeysOverride = _shift;

      await pressButton(_controlPoint1);
      dragTo(_controlPoint1 + const Offset(5, 5));
      expect(stateType(), MPTH2FileEditStateType.movingSingleControlPoint);

      dragTo(_nearStation);
      releaseButton(_nearStation);

      expect(
        (segments()[2] as THBezierCurveLineSegment).controlPoint1.coordinates,
        within<Offset>(distance: 0.01, from: _nearStation),
      );
    },
  );

  test('Shift+drag on a curve bends it without snap', () async {
    selectPoints(<int>[0]);
    MPInteractionAux.debugPressedKeysOverride = _shift;

    await pressButton(_onCurve);
    dragTo(_onCurve + const Offset(5, 5));
    expect(stateType(), MPTH2FileEditStateType.movingBezierCurve);

    dragTo(_nearStation);
    releaseButton(_nearStation);

    final THBezierCurveLineSegment curve =
        segments()[2] as THBezierCurveLineSegment;
    final List<Offset> controlPoints = <Offset>[
      pointPosition(1),
      curve.controlPoint1.coordinates,
      curve.controlPoint2.coordinates,
      curve.endPoint.coordinates,
    ];
    final double t = MPNumericAux.closestBezierT(
      controlPoints: controlPoints,
      point: _nearStation,
    );

    expect(
      MPNumericAux.deCasteljau(controlPoints, t),
      within<Offset>(distance: 0.1, from: _nearStation),
    );
    expect(pointPosition(1), _point1);
    expect(pointPosition(2), const Offset(80, 0));
    expect(stateType(), MPTH2FileEditStateType.editSingleLine);
  });

  test('the main modifier+drag on a straight line segment adds with a '
      'selection window', () async {
    selectPoints(<int>[3]);
    MPInteractionAux.debugPressedKeysOverride = _mainModifier;

    await pressButton(_onStraightSegment);
    dragTo(_point1 + const Offset(10, 10));
    expect(stateType(), MPTH2FileEditStateType.editSingleLine);
    releaseButton(_point1 + const Offset(10, -10));

    expect(isPointSelected(3), isTrue);
  });

  test('the main modifier+click on a curve adds its line points', () async {
    selectPoints(<int>[3]);
    MPInteractionAux.debugPressedKeysOverride = _mainModifier;

    await pressButton(_onCurve);
    await controller.stateController.onPrimaryButtonClick(
      PointerUpEvent(position: controller.offsetCanvasToScreen(_onCurve)),
    );

    expect(isPointSelected(1), isTrue);
    expect(isPointSelected(2), isTrue);
    expect(isPointSelected(3), isTrue);
  });

  test('the main modifier+drag from an empty place or from a line point not '
      'selected adds with a selection window', () async {
    for (final Offset start in <Offset>[_overNothing, _point0]) {
      selectPoints(<int>[3]);
      MPInteractionAux.debugPressedKeysOverride = _mainModifier;

      await pressButton(start);
      dragTo(_point1 + const Offset(10, 10));
      expect(stateType(), MPTH2FileEditStateType.editSingleLine);
      expect(
        controller.selectionController.getSelectionWindowCanvasRect(),
        isNot(Rect.zero),
      );
      releaseButton(_point1 + const Offset(10, 10));

      expect(isPointSelected(0), isTrue);
      expect(isPointSelected(1), isTrue);
      expect(isPointSelected(3), isTrue);
      expect(pointPosition(0), _point0);
      MPInteractionAux.debugPressedKeysOverride = null;
    }
  });

  test(
    'the main modifier+click adds a line point to the selection and takes it '
    'out',
    () async {
      selectPoints(<int>[0]);
      MPInteractionAux.debugPressedKeysOverride = _mainModifier;

      for (final bool isSelected in <bool>[true, false]) {
        await pressButton(_point1);
        await controller.stateController.onPrimaryButtonClick(
          PointerUpEvent(position: controller.offsetCanvasToScreen(_point1)),
        );

        expect(isPointSelected(0), isTrue);
        expect(isPointSelected(1), isSelected);
      }
    },
  );

  test('Shift+drag on a line point that is not selected selects and moves '
      'it', () async {
    selectPoints(<int>[3]);
    MPInteractionAux.debugPressedKeysOverride = _shift;

    await pressButton(_point1);
    dragTo(_point1 + const Offset(10, 10));
    expect(stateType(), MPTH2FileEditStateType.movingEndControlPoints);
    dragTo(_nearStation);
    releaseButton(_nearStation);

    expect(isPointSelected(1), isTrue);
    expect(isPointSelected(3), isFalse);
    expect(
      pointPosition(1),
      within<Offset>(distance: 0.01, from: _nearStation),
    );
  });
}
