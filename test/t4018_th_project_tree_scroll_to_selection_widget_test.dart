// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/auxiliary/th_project_tree_visible_row.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_tree_ui_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/widgets/th2_element_tree_row_widget.dart';
import 'package:mapiah/src/widgets/th_project_tree_widget.dart';
import 'package:material_ui/material_ui.dart';

import 'th2_element_tree_test_aux.dart';
import 'th_test_aux.dart';

/// Scrap s1 holds enough points to push scrap s2's `target` point below the
/// tree's viewport.
String _longContents({int points = 80}) {
  final StringBuffer buffer = StringBuffer('encoding utf-8\n');

  buffer.write('scrap s1 -projection plan\n');
  for (int i = 0; i < points; i++) {
    buffer.write('  point $i 0 station -id p$i -name $i\n');
  }
  buffer.write('endscrap\n');
  buffer.write('scrap s2 -projection plan\n');
  buffer.write('  point 5 5 station -id target -name target\n');
  buffer.write('endscrap\n');

  return buffer.toString();
}

void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();
  final List<TH2TreeTestProject> projects = <TH2TreeTestProject>[];

  THProjectTreeUIController ui() => mpLocator.thProjectTreeUIController;

  TH2FileEditController controllerOf(String path) =>
      mpLocator.mpGeneralController.getTH2FileEditControllerIfExists(path)!;

  Finder elementRow(String path, String thID) => find.byKey(
    ValueKey(
      'TH2ElementTreeRowWidget|${th2ElementTreeRowId(th2FilePath: path, elementMPID: controllerOf(path).th2File.mpIDByTHID(thID)!)}',
    ),
  );

  Finder treeScrollable() => find
      .descendant(
        of: find.descendant(
          of: find.byType(THProjectTreeWidget),
          matching: find.byType(CustomScrollView),
        ),
        matching: find.byType(Scrollable),
      )
      .first;

  double treeOffset(WidgetTester tester) =>
      tester.state<ScrollableState>(treeScrollable()).position.pixels;

  bool isFullyVisible(WidgetTester tester, Finder row) {
    if (row.evaluate().isEmpty) {
      return false;
    }

    final Rect viewport = tester.getRect(treeScrollable());
    final Rect rect = tester.getRect(row);

    return (rect.top >= viewport.top - 0.5) &&
        (rect.bottom <= viewport.bottom + 0.5);
  }

  void select(String path, String thID) {
    final TH2FileEditController controller = controllerOf(path);
    final THElement element = controller.th2File.elementByTHID(thID);

    controller.setActiveScrap(element.parentMPID);
    controller.selectionController.setSelectedElements(<THElement>[
      element,
    ], setState: true);
  }

  /// Opens a project whose `a.th2` has [_longContents], loads `a.th2` in its
  /// tab and expands scrap s1, so the tree is longer than its viewport.
  Future<String> openLongProject(WidgetTester tester, {int points = 80}) async {
    final TH2TreeTestProject project = TH2TreeTestProject.create(
      aContents: _longContents(points: points),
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

    final TH2FileEditController controller = controllerOf(path);
    final int s1 = controller.th2File.elementByTHID('p0').parentMPID;

    ui().expandedTH2ScrapIds.add(
      th2ElementTreeRowId(th2FilePath: path, elementMPID: s1),
    );
    await tester.pump();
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
  });

  tearDown(() {
    mpLocator.thProjectController.closeProject();
    mpLocator.mpGeneralController.reset();
    mpLocator.thProjectController.isParsing = false;

    for (final TH2TreeTestProject project in projects) {
      project.delete();
    }

    projects.clear();
  });

  testWidgets('a canvas selection below the viewport scrolls the tree just '
      'enough to show its row', (WidgetTester tester) async {
    final String path = await openLongProject(tester);

    expect(treeOffset(tester), 0);
    expect(isFullyVisible(tester, elementRow(path, 'target')), isFalse);

    select(path, 'target');
    await tester.pump();
    await tester.pump();
    await tester.pump();

    final Finder row = elementRow(path, 'target');

    expect(isFullyVisible(tester, row), isTrue);
    // Minimal: the row ends at the bottom of the viewport.
    expect(
      tester.getRect(row).bottom,
      closeTo(tester.getRect(treeScrollable()).bottom, 1),
    );
  });

  testWidgets('a selection window with many elements scrolls the tree once', (
    WidgetTester tester,
  ) async {
    final String path = await openLongProject(tester);
    final TH2FileEditController controller = controllerOf(path);

    controller.setActiveScrap(
      controller.th2File.elementByTHID('p0').parentMPID,
    );
    await tester.pump();

    /// Down in the tree, so that showing the first selected row scrolls it.
    final ScrollPosition position = tester
        .state<ScrollableState>(treeScrollable())
        .position;

    position.jumpTo(position.maxScrollExtent);
    await tester.pump();

    final int generation = ui().treeRevealRequest?.generation ?? 0;
    int scrolls = 0;

    void countScroll() => scrolls++;

    position.addListener(countScroll);
    addTearDown(() => position.removeListener(countScroll));

    final Rect canvas = tester.getRect(
      find.byKey(ValueKey('TH2FileWidgetStack|${controller.th2FileMPID}')),
    );
    final Offset firstPoint =
        canvas.topLeft + controller.offsetCanvasToScreen(Offset.zero);
    final Offset lastPoint =
        canvas.topLeft + controller.offsetCanvasToScreen(const Offset(79, 0));
    final TestGesture mouse = await tester.startGesture(
      firstPoint + const Offset(-20, -20),
      kind: PointerDeviceKind.mouse,
      buttons: kPrimaryMouseButton,
    );

    for (int i = 1; i <= 4; i++) {
      await mouse.moveTo(
        Offset.lerp(
          firstPoint + const Offset(-20, -20),
          lastPoint + const Offset(20, 20),
          i / 4,
        )!,
      );
      await tester.pump();
    }

    expect(ui().treeRevealRequest?.generation ?? 0, generation);
    expect(scrolls, 0);

    await mouse.up();
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(
      controller.selectionController.mpSelectedElementsLogical,
      hasLength(80),
    );
    expect(ui().treeRevealRequest!.generation, generation + 1);
    expect(scrolls, 1);
    expect(isFullyVisible(tester, elementRow(path, 'p0')), isTrue);
  });

  testWidgets('a selection whose row is visible does not scroll', (
    WidgetTester tester,
  ) async {
    final String path = await openLongProject(tester);

    select(path, 'p2');
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(treeOffset(tester), 0);
  });

  testWidgets('a row above the viewport scrolls to the top', (
    WidgetTester tester,
  ) async {
    final String path = await openLongProject(tester);

    select(path, 'target');
    await tester.pump();
    await tester.pump();
    await tester.pump();
    expect(treeOffset(tester), greaterThan(0));

    select(path, 'p0');
    await tester.pump();
    await tester.pump();
    await tester.pump();

    final Finder row = elementRow(path, 'p0');

    expect(isFullyVisible(tester, row), isTrue);
    expect(
      tester.getRect(row).top,
      closeTo(tester.getRect(treeScrollable()).top, 1),
    );
  });

  testWidgets('scrolling to a far row does not build the rows in between', (
    WidgetTester tester,
  ) async {
    final String path = await openLongProject(tester, points: 1000);
    int builtRows = 0;

    debugOnRebuildDirtyWidget = (Element element, bool builtOnce) {
      if (element.widget is TH2ElementTreeRowWidget) {
        builtRows++;
      }
    };
    addTearDown(() => debugOnRebuildDirtyWidget = null);

    for (final String thID in <String>['target', 'p0']) {
      builtRows = 0;
      select(path, thID);
      await tester.pump();
      await tester.pump();
      await tester.pump();

      expect(isFullyVisible(tester, elementRow(path, thID)), isTrue);
      expect(builtRows, inInclusiveRange(1, 300), reason: thID);
    }
    debugOnRebuildDirtyWidget = null;
  });

  test('rows are split into runs of the same height', () {
    const TH2OutsideProjectHeaderRow header = TH2OutsideProjectHeaderRow();
    const THProjectUnincludedTruncatedRow row =
        THProjectUnincludedTruncatedRow();

    expect(projectTreeRowRuns(<THProjectTreeVisibleRow>[]), isEmpty);
    expect(
      projectTreeRowRuns(<THProjectTreeVisibleRow>[row, row, header, row]),
      <THProjectTreeRowRun>[
        (firstIndex: 0, count: 2, extent: row.extent),
        (firstIndex: 2, count: 1, extent: header.extent),
        (firstIndex: 3, count: 1, extent: row.extent),
      ],
    );
  });

  testWidgets('a row hidden by the filter neither scrolls nor clears the '
      'filter', (WidgetTester tester) async {
    final String path = await openLongProject(tester);

    // Matches p7 and p70 to p79, not `target`.
    ui().setFilterText('p7');
    await tester.pump();
    await tester.pump();

    final double before = treeOffset(tester);

    select(path, 'target');
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(ui().filterText, 'p7');
    expect(treeOffset(tester), before);
  });

  testWidgets('with the sidebar collapsed, showing it again scrolls to the '
      'selection', (WidgetTester tester) async {
    final String path = await openLongProject(tester);

    MPLocator().mpGeneralController.mainWindow.setSidebarCollapsed(true);
    await tester.pump();

    select(path, 'target');
    await tester.pump();

    MPLocator().mpGeneralController.mainWindow.setSidebarCollapsed(false);
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(isFullyVisible(tester, elementRow(path, 'target')), isTrue);

    // Lets the sidebar state's persistence timer run out.
    await tester.pump(
      const Duration(milliseconds: mpProjectTreeUIPersistDebounceMilliseconds),
    );
  });
}
