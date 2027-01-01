// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:path/path.dart' as p;

import 'th2_file_tabs_page_test_aux.dart';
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
const Offset _nearPoint = Offset(-150, 20);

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

  Future<void> loadDrawing() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    controller = mpLocator.mpGeneralController.getTH2FileEditController(
      filename: p.join(Directory.systemTemp.path, 'mapiah-t4253.th2'),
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

  Future<void> show(WidgetTester tester) async {
    await tester.runAsync(loadDrawing);
    await tester.pumpWidget(
      buildTH2FileTabsPageTestApp(th2FileEditController: controller),
    );
    await tester.pump();
    showDrawing();
    await tester.pump();
  }

  testWidgets('the pointer changes when an element is removed from under it '
      'and comes back', (WidgetTester tester) async {
    await show(tester);
    select(<String>['p1']);
    expect(cursorAt(_overPoint), _overSelected);

    controller.selectionController.removeSelected();
    await tester.pump();
    expect(controller.canvasCursor, SystemMouseCursors.basic);

    controller.undo();
    await tester.pump();
    expect(controller.canvasCursor, isNot(SystemMouseCursors.basic));
  });

  testWidgets('the pointer changes when what is under it is hidden', (
    WidgetTester tester,
  ) async {
    await show(tester);
    select(<String>['p1']);
    moveMouse(_overPoint);

    controller.hideElementController.performHideSelectedOrClearHidden();
    await tester.pump();
    expect(controller.canvasCursor, SystemMouseCursors.basic);

    controller.hideElementController.performHideSelectedOrClearHidden();
    await tester.pump();
    expect(controller.canvasCursor, SystemMouseCursors.click);
  });

  testWidgets('the pointer changes after a pan and a zoom', (
    WidgetTester tester,
  ) async {
    await show(tester);
    expect(cursorAt(_nearPoint), SystemMouseCursors.basic);

    controller.centerCanvasOn(_overPoint - _nearPoint);
    await tester.pump();
    expect(controller.canvasCursor, SystemMouseCursors.click);

    controller.setCanvasScale(8.0);
    await tester.pump();
    expect(controller.canvasCursor, SystemMouseCursors.basic);
  });

  testWidgets('out of the canvas, the pointer is not worked out', (
    WidgetTester tester,
  ) async {
    await show(tester);
    controller.performSetMousePosition(mpMousePositionOutsideCanvas);
    controller.setCanvasCursor(SystemMouseCursors.wait);

    controller.centerCanvasOn(const Offset(5, 5));
    await tester.pump();
    expect(controller.canvasCursor, SystemMouseCursors.wait);
  });
}
