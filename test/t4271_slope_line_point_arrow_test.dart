// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_command_option_aux.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_lsize_orientation_aux.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/painters/types/mp_lsize_orientation_info.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:path/path.dart' as p;

import 'mp_shortcut_test_aux.dart';
import 'th_test_aux.dart';

/// A horizontal line, whose left side is up: azimuth 0.
const String _fixture =
    'encoding utf-8\n'
    'scrap s1\n'
    '  line slope -id l1\n'
    '    -150 0\n'
    '    l-size 50\n'
    '    -50 0\n'
    '    orientation 90\n'
    '    50 0\n'
    '    l-size 60\n'
    '    orientation 45\n'
    '    150 0\n'
    '  endline\n'
    'endscrap\n';

void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('Test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();
  late TH2FileEditController controller;

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    controller = mpLocator.mpGeneralController.getTH2FileEditController(
      filename: p.join(Directory.systemTemp.path, 'mapiah-t4271.th2'),
      fileBytes: Uint8List.fromList(utf8.encode(_fixture)),
    );
    await controller.load();
    controller.updateScreenSize(const Size(800, 600));
    controller.setActiveScrap(controller.th2File.mpIDByTHID('s1')!);
    controller.setCanvasScale(2.0);
    controller.centerCanvasOn(Offset.zero);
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

  double? lSize(int index) => MPCommandOptionAux.getLSize(segments()[index]);

  double? orientation(int index) =>
      MPCommandOptionAux.getOrientation(segments()[index]);

  void selectPoints(List<int> indexes) {
    controller.selectionController.setSelectedEndPoints(<THLineSegment>[
      for (final int index in indexes) segments()[index],
    ]);
    controller.selectionController.updateSelectableEndAndControlPoints();
  }

  MPLSizeOrientationInfo? arrow() =>
      MPLSizeOrientationAux.selectedLinePointArrow(controller);

  Future<void> press(Offset canvasPosition) async {
    await controller.stateController.onPrimaryButtonPointerDown(
      PointerDownEvent(
        position: controller.offsetCanvasToScreen(canvasPosition),
        buttons: kPrimaryButton,
      ),
    );
    await Future<void>.delayed(Duration.zero);
  }

  Future<void> drag(Offset from, Offset to) async {
    await press(from);
    controller.stateController.onPrimaryButtonDragUpdate(
      PointerMoveEvent(
        position: controller.offsetCanvasToScreen(to),
        buttons: kPrimaryButton,
      ),
    );
    expect(
      controller.elementEditController.highlightedLinePointArrowMPID,
      controller.selectionController.selectedEndControlPoints.keys.single,
    );
    controller.stateController.onPrimaryButtonDragEnd(
      PointerUpEvent(position: controller.offsetCanvasToScreen(to)),
    );
  }

  double lengthOnCanvas() => MPLSizeOrientationAux.arrowLengthOnCanvas(
    lSize: arrow()!.lSize,
    th2FileEditController: controller,
  );

  test('the arrow is as long as the l-size on the drawing, or has a fixed '
      'length on the screen without it', () {
    selectPoints(<int>[0]);
    expect(arrow()!.orientation, closeTo(0, 0.001));
    expect(lengthOnCanvas(), 50);

    selectPoints(<int>[1]);
    expect(arrow()!.orientation, 90);
    expect(lengthOnCanvas(), 15);

    controller.setCanvasScale(1.0);
    expect(lengthOnCanvas(), 30);
    selectPoints(<int>[0]);
    expect(lengthOnCanvas(), 50);
  });

  test('several selected line points have no arrow being edited', () {
    selectPoints(<int>[0, 1]);
    expect(arrow(), isNull);
  });

  test('dragging the arrow changes only the l-size of a line point without '
      'orientation, and can be undone', () async {
    selectPoints(<int>[0]);
    await drag(const Offset(-150, 40), const Offset(-150, 60));

    expect(lSize(0), 70);
    expect(orientation(0), isNull);
    expect(controller.elementEditController.linePointLSize, isNull);
    expect(segments()[0].endPoint.coordinates, const Offset(-150, 0));

    controller.undo();
    expect(lSize(0), 50);
  });

  test('dragging the arrow changes only the orientation of a line point '
      'without l-size', () async {
    selectPoints(<int>[1]);
    await drag(const Offset(-38, 0), const Offset(-50, 12));

    expect(orientation(1), 0);
    expect(lSize(1), isNull);
  });

  test('the arrow turns with the pointer, without jumping to it', () async {
    selectPoints(<int>[2]);

    /// Off the middle of the arrow, straight to a quarter of a turn more.
    const Offset grabbed = Offset(31, 29);
    await drag(
      const Offset(50, 0) + grabbed,
      const Offset(50, 0) + Offset(grabbed.dy, -grabbed.dx),
    );

    expect(orientation(2), 135);
    expect(lSize(2), 60);
  });

  test('Alt sets the l-size and the main modifier the orientation of a line '
      'point without them', () async {
    selectPoints(<int>[1]);
    MPInteractionAux.debugPressedKeysOverride = <LogicalKeyboardKey>{
      LogicalKeyboardKey.altLeft,
    };
    await drag(const Offset(-38, 0), const Offset(-28, 0));
    expect(lSize(1), 50);

    selectPoints(<int>[0]);
    MPInteractionAux.debugPressedKeysOverride = <LogicalKeyboardKey>{
      MPShortcutTestAux.mainModifier,
    };
    await drag(const Offset(-150, 40), const Offset(-110, 0));
    expect(orientation(0), 90);
  });

  test('a click on the arrow changes nothing', () async {
    selectPoints(<int>[0]);
    await press(const Offset(-150, 40));
    await controller.stateController.onPrimaryButtonClick(
      PointerUpEvent(
        position: controller.offsetCanvasToScreen(const Offset(-150, 40)),
      ),
    );

    expect(lSize(0), 50);
    expect(orientation(0), isNull);
    expect(controller.selectionController.selectedEndControlPoints.keys, <int>[
      segments()[0].mpID,
    ]);
    expect(
      controller.stateController.state.type,
      MPTH2FileEditStateType.editSingleLine,
    );
  });

  test('the arrow is highlighted under the pointer', () {
    selectPoints(<int>[0]);
    controller.performSetMousePosition(
      controller.offsetCanvasToScreen(const Offset(-150, 40)),
    );
    expect(
      controller.elementEditController.highlightedLinePointArrowMPID,
      segments()[0].mpID,
    );

    controller.performSetMousePosition(
      controller.offsetCanvasToScreen(const Offset(-150, 80)),
    );
    expect(
      controller.elementEditController.highlightedLinePointArrowMPID,
      isNull,
    );
  });

  for (final List<int> selected in <List<int>>[
    <int>[],
    <int>[1],
    <int>[0, 1],
  ]) {
    test('dragging the arrow of another line point selects only that point, '
        'with $selected selected', () async {
      selectPoints(selected);
      await drag(const Offset(-150, 40), const Offset(-150, 60));

      expect(lSize(0), 70);
      expect(orientation(0), isNull);
      expect(orientation(1), 90);
      expect(
        controller.selectionController.selectedEndControlPoints.keys,
        <int>[segments()[0].mpID],
      );
    });
  }

  test('a click on the arrow of another line point only selects that '
      'point', () async {
    selectPoints(<int>[1]);
    await press(const Offset(-150, 40));
    await controller.stateController.onPrimaryButtonClick(
      PointerUpEvent(
        position: controller.offsetCanvasToScreen(const Offset(-150, 40)),
      ),
    );

    expect(lSize(0), 50);
    expect(controller.selectionController.selectedEndControlPoints.keys, <int>[
      segments()[0].mpID,
    ]);
    expect(
      controller.stateController.state.type,
      MPTH2FileEditStateType.editSingleLine,
    );
  });

  test('the arrow of a line point not selected is highlighted under the '
      'pointer, except while the l-size of another one is edited', () {
    selectPoints(<int>[1]);
    controller.performSetMousePosition(
      controller.offsetCanvasToScreen(const Offset(-150, 40)),
    );
    expect(
      controller.elementEditController.highlightedLinePointArrowMPID,
      segments()[0].mpID,
    );

    controller.elementEditController.setCommandOptionTypeBeingEdited(
      THCommandOptionType.lSize,
    );
    expect(
      controller.elementEditController.highlightedLinePointArrowMPID,
      isNull,
    );
  });

  test('editing the l-size of a line point without it starts at the default '
      'of xTherion', () {
    selectPoints(<int>[1]);
    controller.elementEditController.setCommandOptionTypeBeingEdited(
      THCommandOptionType.lSize,
    );
    expect(lengthOnCanvas(), 40);

    controller.elementEditController.setCommandOptionTypeBeingEdited(null);
    expect(arrow()!.lSize, isNull);
  });
}
