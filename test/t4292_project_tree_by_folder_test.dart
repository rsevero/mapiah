// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_file_manager_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/auxiliary/th_project_tree_visible_row.dart';
import 'package:mapiah/src/auxiliary/th_project_unincluded_files_aux.dart';
import 'package:mapiah/src/controllers/th_project_tree_ui_controller.dart';
import 'package:mapiah/src/controllers/types/mp_project_tree_view.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th2_element_tree_test_aux.dart';
import 'th_test_aux.dart';

/// The project tree by folder
/// (`docs/plans/2027-01-01-project-file-locations.md`), step 4, in the
/// workspace.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final THProjectTreeUIController treeUI = locator.thProjectTreeUIController;
  late TH2TreeTestProject project;

  String pathOf(String name) =>
      THProjectPathResolver.canonicalize(p.absolute(project.pathOf(name)));

  String fileId(String name) => 'file:${pathOf(name)}';

  String folderId(String name) => projectFolderRowId(pathOf(name));

  final String partName = p.join('sections', 'part.th');

  void resetChoices() => locator.mpSettingsController
    ..resetStringList(MPSettingID.Internal_ProjectTreeViews)
    ..resetEnum(MPSettingID.ProjectTree_DefaultView);

  setUp(() async {
    locator.appLocalizations = AppLocalizationsEn();
    await locator.mpSettingsController.initialized;
    await locator.mpProjectTreeViewController.loaded;
    MPTextToUser.initialize();
    locator.thProjectController.closeProject();
    locator.mpGeneralController.reset();
    treeUI.setFilterText('');
    locator.mpGeneralController.mainWindow.setSidebarCollapsed(false);
    resetChoices();

    locator.thProjectUnincludedFilesController.scanner = (
      String folder,
    ) async => THProjectUnincludedFilesAux.scanSync(folder);
    addTearDown(
      () => locator.thProjectUnincludedFilesController.scanner =
          THProjectUnincludedFilesAux.scan,
    );

    project = TH2TreeTestProject.create();
    Directory(project.pathOf('sections')).createSync();
    project.write(
      'cave.th',
      'survey cave\n  input a.th2\n  input sections/part.th\nendsurvey\n',
    );
    project.write(partName, 'survey part\nendsurvey\n');
    addTearDown(project.delete);
    addTearDown(resetChoices);
  });

  Future<void> openTree(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(buildTH2TreeTestApp());
    await openTH2TreeProject(tester, project);
    await tester.pump();
  }

  Future<void> show(WidgetTester tester, MPProjectTreeView view) async {
    locator.mpProjectTreeViewController.choose(view);
    await tester.pump();
    await tester.pump();
  }

  Finder nodeRow(String id) =>
      find.byKey(ValueKey('THProjectTreeNodeWidget|$id'));

  Finder folderRow(String name) =>
      find.byKey(ValueKey('THProjectFolderRow|${pathOf(name)}'));

  testWidgets('shows the folders, and a tap collapses and expands one', (
    WidgetTester tester,
  ) async {
    await openTree(tester);
    expect(folderRow('sections'), findsNothing);

    await show(tester, MPProjectTreeView.folder);

    expect(folderRow('.'), findsOneWidget);
    expect(folderRow('sections'), findsOneWidget);
    expect(find.byTooltip(pathOf('sections')), findsOneWidget);

    for (final String name in <String>[
      'thconfig',
      'cave.th',
      'a.th2',
      partName,
    ]) {
      expect(nodeRow(fileId(name)), findsOneWidget, reason: name);
    }

    await tester.tap(folderRow('sections'));
    await tester.pump();
    expect(nodeRow(fileId(partName)), findsNothing);

    await tester.tap(folderRow('sections'));
    await tester.pump();
    expect(nodeRow(fileId(partName)), findsOneWidget);
  });

  testWidgets('a file shows its surveys, and not the files it reads', (
    WidgetTester tester,
  ) async {
    await openTree(tester);
    await show(tester, MPProjectTreeView.folder);

    final THProjectNode survey = locator.thProjectController.projectRootNode!
        .withDescendants()
        .whereType<THSurveyNode>()
        .first;

    expect(nodeRow(survey.id), findsNothing);

    treeUI.expand(fileId('cave.th'));
    await tester.pump();

    expect(nodeRow(survey.id), findsOneWidget);
    expect(nodeRow(fileId('a.th2')), findsOneWidget);
  });

  testWidgets('each way keeps its own expanded rows', (
    WidgetTester tester,
  ) async {
    await openTree(tester);

    final Set<String> before = treeUI.expandedNodeIds.toSet();

    await show(tester, MPProjectTreeView.folder);
    treeUI
      ..expand(fileId('cave.th'))
      ..collapse(folderId('sections'));
    await show(tester, MPProjectTreeView.projectStructure);

    expect(treeUI.expandedNodeIds, before);

    await show(tester, MPProjectTreeView.folder);

    expect(treeUI.isExpanded(fileId('cave.th')), isTrue);
    expect(treeUI.isExpanded(folderId('sections')), isFalse);
  });

  testWidgets('revealing a file expands its folders', (
    WidgetTester tester,
  ) async {
    await openTree(tester);
    await show(tester, MPProjectTreeView.folder);
    treeUI
      ..collapse(folderId('.'))
      ..collapse(folderId('sections'));
    await tester.pump();
    expect(nodeRow(fileId(partName)), findsNothing);

    treeUI.expandAncestorsOf(
      locator.thProjectController.nodeByCanonicalPath(pathOf(partName))!,
    );
    await tester.pump();

    expect(nodeRow(fileId(partName)), findsOneWidget);
  });

  testWidgets('the selected row is shown after changing the way', (
    WidgetTester tester,
  ) async {
    await openTree(tester);
    await show(tester, MPProjectTreeView.folder);
    treeUI.collapse(folderId('sections'));
    await show(tester, MPProjectTreeView.projectStructure);

    locator.thProjectController.selectNode(fileId(partName));
    await show(tester, MPProjectTreeView.folder);

    expect(nodeRow(fileId(partName)), findsOneWidget);
  });

  testWidgets('expanding a .th2 file by folder loads it', (
    WidgetTester tester,
  ) async {
    await openTree(tester);
    await show(tester, MPProjectTreeView.folder);

    treeUI.expand(fileId('a.th2'));
    await tester.pump();
    await settleTH2Load(tester, pathOf('a.th2'));

    expect(
      locator.mpGeneralController
          .getTH2FileEditControllerIfExists(pathOf('a.th2'))
          ?.isFileLoaded,
      isTrue,
    );
  });

  testWidgets('the menu of a folder copies its path and opens it', (
    WidgetTester tester,
  ) async {
    final List<Uri> opened = <Uri>[];
    final MPFileManagerAux fileManager = MPFileManagerAux.instance;

    MPFileManagerAux.instance = MPFileManagerAux(
      openUrl: (Uri uri) async {
        opened.add(uri);

        return true;
      },
    );
    addTearDown(() => MPFileManagerAux.instance = fileManager);

    await openTree(tester);
    await show(tester, MPProjectTreeView.folder);
    await tester.tap(folderRow('sections'), buttons: kSecondaryButton);
    await tester.pump();
    await tester.pump();

    expect(find.text('Copy path'), findsOneWidget);
    expect(find.text('Open folder'), findsOneWidget);

    await tester.tap(find.text('Open folder'));
    await tester.pumpAndSettle();

    expect(opened, <Uri>[Uri.directory(pathOf('sections'))]);
  });
}
