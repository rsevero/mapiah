// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/auxiliary/th_project_tree_visible_row.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_tree_ui_controller.dart';
import 'package:mapiah/src/controllers/types/mp_zoom_to_fit_type.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/widgets/th2_element_tree_row_widget.dart';
import 'package:material_ui/material_ui.dart';

import 'th2_element_tree_test_aux.dart';
import 'th_test_aux.dart';

const String _contents =
    'encoding utf-8\n'
    'scrap s1 -projection plan\n'
    '  point 0 0 station -id p1 -name 1\n'
    '  point 5000 5000 station -id far -name far\n'
    '  line wall -id wide\n'
    '    -3000 -100\n'
    '    3000 -100\n'
    '  endline\n'
    'endscrap\n'
    'scrap s2 -projection plan\n'
    '  point -4000 4000 station -id p2 -name 2\n'
    'endscrap\n';

void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();
  final List<TH2TreeTestProject> projects = <TH2TreeTestProject>[];

  THProjectTreeUIController ui() => mpLocator.thProjectTreeUIController;

  TH2FileEditController controllerOf(String path) =>
      mpLocator.mpGeneralController.getTH2FileEditControllerIfExists(path)!;

  String rowIdOf(String path, int mpID) =>
      th2ElementTreeRowId(th2FilePath: path, elementMPID: mpID);

  Finder elementRow(String path, String thID) => find.byKey(
    ValueKey(
      'TH2ElementTreeRowWidget|${rowIdOf(path, controllerOf(path).th2File.mpIDByTHID(thID)!)}',
    ),
  );

  Finder scrapRow(String path, int scrapMPID) => find.byKey(
    ValueKey('TH2ElementTreeRowWidget|${rowIdOf(path, scrapMPID)}'),
  );

  Rect visibleOf(TH2FileEditController controller) => Rect.fromPoints(
    controller.offsetScreenToCanvas(Offset.zero),
    controller.offsetScreenToCanvas(
      Offset(controller.screenSize.width, controller.screenSize.height),
    ),
  );

  bool isInside(Rect outer, Rect inner) =>
      (inner.left >= outer.left - 1e-6) &&
      (inner.right <= outer.right + 1e-6) &&
      (inner.top >= outer.top - 1e-6) &&
      (inner.bottom <= outer.bottom + 1e-6);

  Rect boxOf(TH2FileEditController controller, String thID) {
    final THElement element = controller.th2File.elementByTHID(thID);

    return switch (element) {
      THPoint() => element.getBoundingBox(controller)!,
      THLine() => element.getBoundingBox(controller)!,
      _ => throw StateError('Unexpected element $thID'),
    };
  }

  /// Opens the project with `a.th2` in its tab, every scrap row expanded,
  /// and the canvas at scale 1 centered on p1, with nothing selected.
  Future<String> openZoomedIn(WidgetTester tester) async {
    final TH2TreeTestProject project = TH2TreeTestProject.create(
      aContents: _contents,
    );

    projects.add(project);
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(buildTH2TreeTestApp());
    await tester.pump();
    await openTH2TreeProject(tester, project);

    final String path = project.pathOf('a.th2');

    await tester.runAsync(
      () => mpLocator.mpGeneralController
          .getTH2FileEditController(filename: path)
          .load(),
    );
    mpLocator.mpGeneralController.addFileTab(path);
    await tester.pump();
    await tester.pump();
    expandTH2TreeScraps(path);
    await tester.pump();

    final TH2FileEditController controller = controllerOf(path);
    final THElement p1 = controller.th2File.elementByTHID('p1');

    controller.selectionController.setSelectedElements(<THElement>[
      p1,
    ], setState: true);
    controller.zoomToFit(zoomFitToType: MPZoomToFitType.selection);
    controller.setCanvasScale(1.0);
    controller.selectionController.setSelectedElements(
      <THElement>[],
      setState: true,
    );
    await tester.pump();

    return path;
  }

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    await mpLocator.mpSettingsController.initialized;
    MPTextToUser.initialize();
    mpLocator.thProjectController.closeProject();
    mpLocator.mpGeneralController.reset();
    ui().setFilterText('');
    ui().expandedNodeIds.clear();
    ui().expandedTH2ScrapIds.clear();
    MPLocator().mpGeneralController.mainWindow.setSidebarCollapsed(false);
    MPLocator().mpGeneralController.mainWindow.showTree();
    th2ElementTreeTapTracker.reset();
    th2ElementTreeTapTracker.now = () => DateTime(2026);
  });

  tearDown(() {
    mpLocator.thProjectController.closeProject();
    mpLocator.mpGeneralController.reset();
    mpLocator.thProjectController.isParsing = false;
    th2ElementTreeTapTracker.now = DateTime.now;

    for (final TH2TreeTestProject project in projects) {
      project.delete();
    }

    projects.clear();
  });

  testWidgets('clicking the row of an off-screen element pans the canvas to '
      'it and keeps the scale', (WidgetTester tester) async {
    final String path = await openZoomedIn(tester);
    final TH2FileEditController controller = controllerOf(path);

    expect(isInside(visibleOf(controller), boxOf(controller, 'far')), isFalse);

    await tester.tap(elementRow(path, 'far'));
    await tester.pump();

    expect(controller.canvasScale, 1.0);
    expect(isInside(visibleOf(controller), boxOf(controller, 'far')), isTrue);
  });

  testWidgets('clicking the row of an element larger than the view zooms out', (
    WidgetTester tester,
  ) async {
    final String path = await openZoomedIn(tester);
    final TH2FileEditController controller = controllerOf(path);

    await tester.tap(elementRow(path, 'wide'));
    await tester.pump();

    expect(controller.canvasScale, lessThan(1.0));
    expect(isInside(visibleOf(controller), boxOf(controller, 'wide')), isTrue);
  });

  testWidgets('a Ctrl+click that removes an element does not move the view', (
    WidgetTester tester,
  ) async {
    final String path = await openZoomedIn(tester);
    final TH2FileEditController controller = controllerOf(path);

    await tester.tap(elementRow(path, 'p1'));
    await tester.pump();

    final double centerX = controller.canvasCenterX;
    final double centerY = controller.canvasCenterY;

    // `far` is off screen; adding it with Ctrl moves the view to show the
    // selection.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.tap(elementRow(path, 'far'));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();

    expect(
      (controller.canvasCenterX != centerX) ||
          (controller.canvasCenterY != centerY) ||
          (controller.canvasScale != 1.0),
      isTrue,
    );

    final double afterAddX = controller.canvasCenterX;
    final double afterAddY = controller.canvasCenterY;
    final double afterAddScale = controller.canvasScale;

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.tap(elementRow(path, 'far'));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();

    expect(
      controller.selectionController.mpSelectedElementsLogical.keys,
      isNot(contains(controller.th2File.mpIDByTHID('far'))),
    );
    expect(controller.canvasCenterX, afterAddX);
    expect(controller.canvasCenterY, afterAddY);
    expect(controller.canvasScale, afterAddScale);
  });

  testWidgets('clicking a scrap row shows the whole scrap', (
    WidgetTester tester,
  ) async {
    final String path = await openZoomedIn(tester);
    final TH2FileEditController controller = controllerOf(path);
    final int s2 = controller.th2File.elementByTHID('p2').parentMPID;

    await tester.tap(scrapRow(path, s2));
    await tester.pump();

    final Rect scrapBox = controller.th2File
        .scrapByMPID(s2)
        .getBoundingBox(controller)!;

    expect(isInside(visibleOf(controller), scrapBox), isTrue);
  });

  testWidgets('double-clicking a row still zooms to fit the selection', (
    WidgetTester tester,
  ) async {
    final String path = await openZoomedIn(tester);
    final TH2FileEditController controller = controllerOf(path);

    // A reveal never zooms in; zoom to fit does, for a small point.
    await tester.tap(elementRow(path, 'p1'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(controller.canvasScale, 1.0);
    await tester.tap(elementRow(path, 'p1'));
    await tester.pump();

    expect(controller.canvasScale, greaterThan(1.0));
    expect(isInside(visibleOf(controller), boxOf(controller, 'p1')), isTrue);
  });
}
