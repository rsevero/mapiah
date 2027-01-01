// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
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
const Offset _insideArea = Offset(130, 45);
const Offset _overNothing = Offset(-100, -50);

/// The pointer over a selected element, which can be dragged: the open hand,
/// or the four arrows on Windows, where Flutter has no open hand.
MouseCursor get _overSelected =>
    (defaultTargetPlatform == TargetPlatform.windows)
    ? SystemMouseCursors.move
    : SystemMouseCursors.grab;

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
      filename: p.join(Directory.systemTemp.path, 'mapiah-t4225.th2'),
      fileBytes: Uint8List.fromList(utf8.encode(_fixture)),
    );
    await controller.load();
    controller.updateScreenSize(const Size(800, 600));
    controller.setActiveScrap(controller.th2File.mpIDByTHID('s1')!);
    controller.setCanvasScale(1.0);
    controller.centerCanvasOn(Offset.zero);
  });

  void select(List<String> thIDs) {
    controller.selectionController.setSelectedElements(<THElement>[
      for (final String thID in thIDs) controller.th2File.elementByTHID(thID),
    ], setState: true);
  }

  MouseCursor cursorAt(Offset canvasPosition) {
    controller.performSetMousePosition(
      controller.offsetCanvasToScreen(canvasPosition),
    );

    return controller.canvasCursor;
  }

  test('the pointer is an open hand over a selected point only', () {
    select(<String>['p1']);

    expect(cursorAt(_overPoint1), _overSelected);
    expect(cursorAt(_overPoint2), SystemMouseCursors.click);
    expect(cursorAt(_overLine), SystemMouseCursors.click);
    expect(cursorAt(_overNothing), SystemMouseCursors.basic);
  });

  test('the pointer is an open hand over a selected line', () {
    select(<String>['l1']);

    expect(cursorAt(_overLine), _overSelected);
    expect(cursorAt(_overPoint1), SystemMouseCursors.click);
  });

  test('over a selected area, the pointer is an open hand on its border line, '
      'where it can be dragged', () {
    select(<String>['a1']);

    expect(cursorAt(_overAreaBorder), _overSelected);
    expect(cursorAt(_insideArea), SystemMouseCursors.basic);
  });

  test('with several elements selected, each one changes the pointer', () {
    select(<String>['p1', 'l1']);

    expect(cursorAt(_overPoint1), _overSelected);
    expect(cursorAt(_overLine), _overSelected);
    expect(cursorAt(_overPoint2), SystemMouseCursors.click);
  });

  test('with nothing selected, the pointer is never an open hand', () {
    expect(cursorAt(_overPoint1), SystemMouseCursors.click);
    expect(cursorAt(_overLine), SystemMouseCursors.click);
  });

  test('a click that selects another element changes the pointer without '
      'moving it', () async {
    select(<String>['p1']);
    expect(cursorAt(_overPoint2), SystemMouseCursors.click);

    final MPTH2FileEditState state = controller.stateController.state;

    await state.onPrimaryButtonClick(
      PointerUpEvent(position: controller.offsetCanvasToScreen(_overPoint2)),
    );

    expect(controller.stateController.state, same(state));
    expect(controller.canvasCursor, _overSelected);
  });
}
