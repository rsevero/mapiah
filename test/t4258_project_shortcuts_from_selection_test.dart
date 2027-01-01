// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_project_command_start.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_project/th2_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_centreline_node.dart';
import 'package:mapiah/src/elements/th_project/th_data_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_scrap_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/widgets/mp_join_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_joins_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_rename_file_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_rename_scrap_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_rename_station_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_rename_survey_dialog_widget.dart';
import 'package:material_ui/material_ui.dart';

import 'mp_shortcut_test_aux.dart';
import 'th2_element_tree_test_aux.dart';
import 'th_test_aux.dart';

const String _caveContents =
    'encoding utf-8\n' // 1
    'survey cave\n' // 2
    '  input a.th2\n' // 3
    '  input b.th2\n' // 4
    '  centreline\n' // 5
    '    data normal from to length compass clino\n' // 6
    '    1 2 10 0 0\n' // 7
    '  endcentreline\n' // 8
    '  survey inner\n' // 9
    '    centreline\n' // 10
    '      data normal from to length compass clino\n' // 11
    '      5 6 10 0 0\n' // 12
    '    endcentreline\n' // 13
    '    scrap inline\n' // 14
    '    endscrap\n' // 15
    '  endsurvey\n' // 16
    'endsurvey\n'; // 17

const String _aContents =
    'encoding utf-8\n'
    'scrap s1 -projection plan\n'
    '  point 1 1 station -id p1 -name 1\n'
    '  point 2 2 station -id p2 -name 2\n'
    '  line border -id b1 -close on\n'
    '    10 20\n'
    '    30 40\n'
    '    50 20\n'
    '    10 20\n'
    '  endline\n'
    '  area water\n'
    '    b1\n'
    '  endarea\n'
    'endscrap\n'
    'scrap s2 -projection plan\n'
    '  point 5 5 station -id p5 -name 2\n'
    'endscrap\n';

/// Where the keyboard shortcuts of the project commands start from
/// (`docs/plans/2026-12-28-project-shortcuts-from-selection.md`).
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  late TH2TreeTestProject project;
  late MPWorkspaceWindowController window;

  setUp(() async {
    locator.appLocalizations = AppLocalizationsEn();
    await locator.mpSettingsController.initialized;
    MPTextToUser.initialize();
    locator.thProjectController.closeProject();
    locator.mpGeneralController.reset();
    locator.thProjectTreeUIController.setFilterText('');
    locator.thProjectTreeUIController.expandedNodeIds.clear();
    window = locator.mpGeneralController.mainWindow..setSidebarCollapsed(false);
    project = TH2TreeTestProject.create(aContents: _aContents)
      ..write('cave.th', _caveContents);
    addTearDown(project.delete);
  });

  tearDown(() {
    locator.thProjectController.closeProject();
    locator.mpGeneralController.reset();
  });

  Future<void> openProject(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildTH2TreeTestApp());
    await openTH2TreeProject(tester, project);
    for (final THProjectNode node
        in locator.thProjectController.projectRootNode!.withDescendants()) {
      locator.thProjectTreeUIController.expand(node.id);
    }
    await tester.pump();
    await settleTH2Load(tester, project.pathOf('a.th2'));
    await settleTH2Load(tester, project.pathOf('b.th2'));
  }

  Future<TH2FileEditController> openDrawing(WidgetTester tester) async {
    await openProject(tester);
    locator.mpGeneralController.addFileTab(project.pathOf('a.th2'));
    await tester.pump();

    final TH2FileEditController controller = (await settleTH2Load(
      tester,
      project.pathOf('a.th2'),
    ))!;

    controller.activeFocusNode.requestFocus();
    await tester.pump();

    return controller;
  }

  Future<THTextEditorController> openText(WidgetTester tester) async {
    await openProject(tester);

    final String path = project.pathOf('cave.th');
    final THTextEditorController text = locator.mpGeneralController
        .getTextEditorController(path);

    await tester.runAsync(() => text.loadFile(path));
    locator.mpGeneralController.addFileTab(path);
    await settleTH2Tree(tester, maxAttempts: 5);
    await tester.showKeyboard(find.byType(EditableText).last);
    await tester.pump();

    return text;
  }

  Future<MPProjectCommandStart> start(WidgetTester tester) async =>
      (await tester.runAsync(() => MPProjectCommandStart.find(window)))!;

  /// Presses the keys of [command] and waits for [dialog].
  Future<void> press(
    WidgetTester tester,
    MPShortcut command,
    Type dialog,
  ) async {
    final MPShortcutKeys keys = command.keys.first;

    await tester.sendKeyDownEvent(MPShortcutTestAux.mainModifier);
    if (keys.shift) {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    }
    await tester.sendKeyEvent(keys.key!);
    if (keys.shift) {
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    }
    await tester.sendKeyUpEvent(MPShortcutTestAux.mainModifier);
    await settleTH2Tree(
      tester,
      until: () => find.byType(dialog).evaluate().isNotEmpty,
    );
    await settleTH2Tree(tester, maxAttempts: 10);
    expect(find.byType(dialog), findsOneWidget);
  }

  String fieldOf(WidgetTester tester, String key) => tester
      .widget<TextField>(find.byKey(ValueKey<String>(key)))
      .controller!
      .text;

  void focusRow(WidgetTester tester, String key) {
    Focus.of(
      tester.element(
        find
            .descendant(
              of: find.byKey(ValueKey<String>(key)),
              matching: find.byType(Row),
            )
            .first,
      ),
    ).requestFocus();
  }

  T single<T extends THElement>(
    TH2FileEditController controller,
    bool Function(T element) test,
  ) => controller.th2File.elements.values.whereType<T>().singleWhere(test);

  THPoint pointAt(TH2FileEditController controller, double x) =>
      single<THPoint>(
        controller,
        (THPoint point) => point.position.coordinates.dx == x,
      );

  THScrap scrap(TH2FileEditController controller, String id) =>
      single<THScrap>(controller, (THScrap scrap) => scrap.thID == id);

  testWidgets('without a tab: the whole project', (WidgetTester tester) async {
    await openProject(tester);

    final MPProjectCommandStart found = await start(tester);

    expect(found.node, locator.thProjectController.projectRootNode);
    expect(found.survey, isNull);
    expect(found.joinMPIDs, isEmpty);
  });

  testWidgets('a text: the innermost block around the cursor', (
    WidgetTester tester,
  ) async {
    final THTextEditorController text = await openText(tester);

    Future<MPProjectCommandStart> at(int line) {
      text.setCursorPosition(line: line - 1, column: 0);

      return start(tester);
    }

    MPProjectCommandStart found = await at(1);

    expect(found.node, isA<THDataFileNode>());
    expect(found.survey, isNull);

    for (final int line in <int>[2, 3, 17]) {
      found = await at(line);
      expect(found.node, isA<THSurveyNode>(), reason: '$line');
      expect(found.survey!.survey.surveyId, 'cave', reason: '$line');
      expect(found.scrapNode, isA<THDataFileNode>(), reason: '$line');
    }

    found = await at(7);
    expect(found.node, isA<THCentrelineNode>());
    expect(found.survey!.survey.surveyId, 'cave');

    for (final int line in <int>[9, 12, 16]) {
      found = await at(line);
      expect(found.survey!.survey.surveyId, 'inner', reason: '$line');
    }

    found = await at(14);
    expect(found.node, isA<THScrapNode>());
    expect(found.scrapNode, found.node);
  });

  testWidgets('a text just typed: its new lines count', (
    WidgetTester tester,
  ) async {
    final THTextEditorController text = await openText(tester);

    await tester.enterText(
      find.byType(EditableText).last,
      _caveContents.replaceFirst('survey cave\n', '#\n#\n#\nsurvey cave\n'),
    );
    text.setCursorPosition(line: 9 - 1, column: 0);
    expect((await start(tester)).survey!.survey.surveyId, 'cave');
    text.setCursorPosition(line: 12 - 1, column: 0);
    expect((await start(tester)).survey!.survey.surveyId, 'inner');
  });

  testWidgets('a text: Rename survey, and Joins of the whole project', (
    WidgetTester tester,
  ) async {
    final THTextEditorController text = await openText(tester);

    text.setCursorPosition(line: 12 - 1, column: 0);
    await press(tester, MPShortcut.renameSurvey, MPRenameSurveyDialogWidget);
    expect(fieldOf(tester, 'MPRenameSurveyDialogSurvey'), 'inner.cave');
    Navigator.of(tester.element(find.byType(MPRenameSurveyDialogWidget))).pop();
    await tester.pumpAndSettle();

    await press(tester, MPShortcut.joins, MPJoinsDialogWidget);
    expect(
      tester
          .widget<MPJoinsDialogWidget>(find.byType(MPJoinsDialogWidget))
          .surveyName,
      isNull,
    );
  });

  testWidgets('a drawing: its selection', (WidgetTester tester) async {
    final TH2FileEditController controller = await openDrawing(tester);
    final THPoint first = pointAt(controller, 1);
    final THPoint second = pointAt(controller, 2);
    final THLine line = single<THLine>(controller, (_) => true);
    final THArea area = single<THArea>(controller, (_) => true);

    Future<MPProjectCommandStart> of(List<THElement> elements) {
      controller.selectionController.setSelectedElements(
        elements,
        setState: true,
      );

      return start(tester);
    }

    MPProjectCommandStart found = await start(tester);

    expect(found.node, isA<TH2FileNode>());
    expect(found.joinMPIDs, isEmpty);
    expect(found.station, isNull);
    expect(found.scrapMPID, controller.activeScrapID);
    expect(found.survey, isNull);

    found = await of(<THElement>[first]);
    expect(found.station?.fullName, '1@cave');
    expect(found.joinMPIDs, <int>[first.mpID]);

    found = await of(<THElement>[first, second, line]);
    expect(found.station, isNull);
    expect(
      found.joinMPIDs,
      unorderedEquals(<int>[first.mpID, second.mpID, line.mpID]),
    );

    found = await of(<THElement>[first, area]);
    expect(found.joinMPIDs, isEmpty);
  });

  testWidgets('a drawing: scraps selected in the tree', (
    WidgetTester tester,
  ) async {
    final TH2FileEditController controller = await openDrawing(tester);
    final int s1 = scrap(controller, 's1').mpID;
    final int s2 = scrap(controller, 's2').mpID;

    expect(controller.activeScrapID, s1);
    controller.selectionController.toggleSelectedScrap(s2);

    MPProjectCommandStart found = await start(tester);

    expect(found.scrapMPID, s2);
    expect(found.joinMPIDs, <int>[s2]);

    controller.selectionController.toggleSelectedScrap(s1);
    found = await start(tester);
    expect(found.scrapMPID, s1);
    expect(found.joinMPIDs, <int>[s1, s2]);
  });

  testWidgets('a drawing: the dialogs are filled in', (
    WidgetTester tester,
  ) async {
    final TH2FileEditController controller = await openDrawing(tester);

    controller.selectionController.setSelectedElements(<THElement>[
      pointAt(controller, 1),
    ], setState: true);
    await tester.pump();

    await press(tester, MPShortcut.renameStation, MPRenameStationDialogWidget);
    expect(fieldOf(tester, 'MPRenameStationDialogStation'), '1@cave');
    Navigator.of(tester.element(find.byType(MPRenameStationDialogWidget)))
        .pop();
    await tester.pumpAndSettle();

    await press(tester, MPShortcut.renameScrap, MPRenameScrapDialogWidget);
    expect(fieldOf(tester, 'MPRenameScrapDialogScrap'), 's1@cave');
    Navigator.of(tester.element(find.byType(MPRenameScrapDialogWidget))).pop();
    await tester.pumpAndSettle();

    await press(tester, MPShortcut.join, MPJoinDialogWidget);
    expect(fieldOf(tester, 'MPJoinDialogField|0'), 'p1@cave');
  });

  testWidgets('the tree: the row with the focus, before the active tab', (
    WidgetTester tester,
  ) async {
    final TH2FileEditController controller = await openDrawing(tester);
    final THProjectFileNode cave = locator.thProjectController
        .nodeByCanonicalPath(project.pathOf('cave.th'))!;
    final THSurveyNode inner = cave
        .withDescendants()
        .whereType<THSurveyNode>()
        .singleWhere((THSurveyNode node) => node.survey.surveyId == 'inner');

    expect(
      MPProjectCommandStart.renameableFile(window),
      project.pathOf('a.th2'),
    );

    focusRow(tester, 'THProjectTreeNodeWidget|${inner.id}');
    await tester.pump();
    expect((await start(tester)).node.id, inner.id);

    /// Not a file: the one of the active tab.
    expect(
      MPProjectCommandStart.renameableFile(window),
      project.pathOf('a.th2'),
    );

    focusRow(tester, 'THProjectTreeNodeWidget|${cave.id}');
    await tester.pump();
    expect((await start(tester)).node, cave);
    await press(tester, MPShortcut.renameFile, MPRenameFileDialogWidget);
    expect(
      tester
          .widget<MPRenameFileDialogWidget>(
            find.byType(MPRenameFileDialogWidget),
          )
          .filePath,
      cave.absolutePath,
    );
    Navigator.of(tester.element(find.byType(MPRenameFileDialogWidget))).pop();
    await tester.pumpAndSettle();
    expect(controller.isDisposed, isFalse);
  });

  testWidgets('a file outside the project: the whole project', (
    WidgetTester tester,
  ) async {
    await openProject(tester);
    project.write('other.th', 'survey other\nendsurvey\n');

    final String path = project.pathOf('other.th');

    await tester.runAsync(
      () => locator.mpGeneralController
          .getTextEditorController(path)
          .loadFile(path),
    );
    locator.mpGeneralController.addFileTab(path);
    await settleTH2Tree(tester, maxAttempts: 5);
    expect(
      (await start(tester)).node,
      locator.thProjectController.projectRootNode,
    );
    expect(MPProjectCommandStart.renameableFile(window), isNull);
  });
}
