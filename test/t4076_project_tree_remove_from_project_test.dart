// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/auxiliary/th_project_unincluded_files_aux.dart';
import 'package:mapiah/src/controllers/th_project_unincluded_files_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/th_project/th_missing_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/pages/th2_file_tabs_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th2_element_tree_test_aux.dart';
import 'th_test_aux.dart';

/// Removing a file from the project
/// (`docs/plans/2026-12-13-remove-from-project.md`), §4.2: the project
/// tree's _Remove from project_ entry and its question.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final THProjectUnincludedFilesController unincluded =
      locator.thProjectUnincludedFilesController;
  late TH2TreeTestProject project;
  late List<String> messages;

  String pathOf(String name) =>
      THProjectPathResolver.canonicalize(p.absolute(project.pathOf(name)));

  setUp(() async {
    locator.appLocalizations = AppLocalizationsEn();
    await locator.mpSettingsController.initialized;
    MPTextToUser.initialize();
    locator.thProjectController.closeProject();
    locator.mpGeneralController.reset();
    locator.thProjectTreeUIController.setFilterText('');
    locator.thProjectTreeUIController.expandedNodeIds.clear();
    locator.mpGeneralController.mainWindow.setSidebarCollapsed(false);
    locator.mpSettingsController.setBool(
      MPSettingID.Main_TelemetryConsent,
      false,
    );
    unincluded.scanner = (String folder) async =>
        THProjectUnincludedFilesAux.scanSync(folder);
    messages = <String>[];
    MPDialogAux.showMessage = messages.add;
    addTearDown(() {
      MPDialogAux.showMessage = MPDialogAux.showSnackBar;
      unincluded.scanner = THProjectUnincludedFilesAux.scan;
    });
    project = TH2TreeTestProject.create();
    File(project.pathOf('cave.th')).writeAsStringSync(
      'survey cave\n'
      '  input a.th2\n'
      '  input b.th2\n'
      '  input missing.th2\n'
      'endsurvey\n',
    );
    addTearDown(project.delete);
  });

  Future<void> openTree(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const TH2FileTabsPage(),
      ),
    );
    await openTH2TreeProject(tester, project);

    void expandAll(THProjectNode node) {
      locator.thProjectTreeUIController.expand(node.id);
      node.children.forEach(expandAll);
    }

    expandAll(locator.thProjectController.projectRootNode!);
    await tester.runAsync(unincluded.refresh);
    await tester.pump();

    // Expanding a .th2 row loads its file: let the loads finish, or their
    // files stay open and Windows can't delete the project folder.
    await settleTH2Load(tester, project.pathOf('a.th2'));
    await settleTH2Load(tester, project.pathOf('b.th2'));
  }

  /// Lets the project's reparses, which run in `Future(...)` timers and
  /// real file reads, finish.
  Future<void> settle(WidgetTester tester) async {
    for (int i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 1));
    }
  }

  THProjectNode findNode(bool Function(THProjectNode node) test) {
    THProjectNode? found;

    void visit(THProjectNode node) {
      if ((found == null) && test(node)) {
        found = node;
      }

      node.children.forEach(visit);
    }

    visit(locator.thProjectController.projectRootNode!);

    return found!;
  }

  THProjectNode nodeOf(String name) =>
      locator.thProjectController.nodeByCanonicalPath(pathOf(name))!;

  Finder rowOf(THProjectNode node) =>
      find.byKey(ValueKey('THProjectTreeNodeWidget|${node.id}'));

  Finder removeEntry(THProjectNode node) => find.byKey(
    ValueKey('THProjectTreeRowContextMenuRemoveFromProject|${node.id}'),
  );

  Future<void> rightClick(WidgetTester tester, THProjectNode node) async {
    /// A file read twice has two rows; the first is the one at its node's
    /// line.
    await tester.tap(rowOf(node).first, buttons: kSecondaryButton);
    await tester.pump();
    await tester.pump();
  }

  Future<void> closeMenu(WidgetTester tester) async {
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
  }

  String content(String name) =>
      locator.thProjectController.textContentSnapshot(pathOf(name)).content;

  testWidgets('the entry is on included, .th2 and missing file rows only', (
    WidgetTester tester,
  ) async {
    await openTree(tester);

    final THProjectNode root = locator.thProjectController.projectRootNode!;
    final THProjectNode survey = findNode(
      (THProjectNode node) => node is THSurveyNode,
    );
    final THProjectNode missing = findNode(
      (THProjectNode node) => node is THMissingFileNode,
    );

    for (final THProjectNode node in <THProjectNode>[
      nodeOf('cave.th'),
      nodeOf('a.th2'),
      missing,
    ]) {
      await rightClick(tester, node);
      expect(removeEntry(node), findsOneWidget);
      await closeMenu(tester);
    }

    for (final THProjectNode node in <THProjectNode>[root, survey]) {
      await rightClick(tester, node);
      expect(removeEntry(node), findsNothing);
      await closeMenu(tester);
    }
  });

  testWidgets('a .th2 file is removed without a question, its line '
      'commented, and it moves to Not included in the project', (
    WidgetTester tester,
  ) async {
    await openTree(tester);

    final THProjectNode a = nodeOf('a.th2');

    await rightClick(tester, a);
    await tester.tap(removeEntry(a));
    await settle(tester);

    expect(find.text('Remove from the project?'), findsNothing);
    expect(
      content('cave.th'),
      'survey cave\n#  input a.th2\n  input b.th2\n  input missing.th2\n'
      'endsurvey\n',
    );
    expect(File(project.pathOf('a.th2')).existsSync(), isTrue);
    expect(
      locator.thProjectController.nodeByCanonicalPath(pathOf('a.th2')),
      isNull,
    );
    expect(
      find.byKey(ValueKey('THProjectUnincludedFileRow|${pathOf('a.th2')}')),
      findsOneWidget,
    );
    expect(
      locator.thProjectController.activeSelectedNodeId,
      nodeOf('cave.th').id,
    );
  });

  testWidgets('a .th file asks first, with the count of files it reads; '
      'Cancel changes nothing', (WidgetTester tester) async {
    await openTree(tester);

    final THProjectNode cave = nodeOf('cave.th');

    await rightClick(tester, cave);
    await tester.tap(removeEntry(cave));
    await tester.pump();
    await tester.pump();

    expect(find.text('Remove from the project?'), findsOneWidget);
    expect(find.textContaining('nor the 2 files it reads'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey<String>('MPRemoveFromProjectCancel')),
    );
    await settle(tester);

    expect(locator.thProjectController.dirtyFilePaths, isEmpty);
    expect(content('thconfig'), 'source cave.th\n');
  });

  testWidgets('Remove comments the source line of a .th file', (
    WidgetTester tester,
  ) async {
    await openTree(tester);

    final THProjectNode cave = nodeOf('cave.th');

    await rightClick(tester, cave);
    await tester.tap(removeEntry(cave));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.text('Remove'));
    await settle(tester);

    expect(content('thconfig'), '#source cave.th\n');
    expect(
      locator.thProjectController.nodeByCanonicalPath(pathOf('cave.th')),
      isNull,
    );
  });

  testWidgets('unsaved changes in a removed .th file: Save and remove saves '
      'it first and closes its text tab', (WidgetTester tester) async {
    await openTree(tester);

    final THTextEditorController editor = locator.mpGeneralController
        .getTextEditorController(pathOf('cave.th'));

    await tester.runAsync(() => editor.loadFile(pathOf('cave.th')));
    locator.mpGeneralController.addFileTab(pathOf('cave.th'));
    await tester.pump();

    const String edited =
        'survey cave\n  input a.th2\n  input b.th2\nendsurvey\n';

    editor.setContent(edited);
    await tester.runAsync(editor.flushPendingReparse);
    await tester.pump();

    expect(
      locator.thProjectController.dirtyFilePaths,
      contains(pathOf('cave.th')),
    );

    final THProjectNode cave = nodeOf('cave.th');

    await rightClick(tester, cave);
    await tester.tap(removeEntry(cave));
    await tester.pump();
    await tester.pump();

    expect(find.text('Save and remove'), findsOneWidget);

    await tester.tap(find.text('Save and remove'));
    await settle(tester);

    expect(File(project.pathOf('cave.th')).readAsStringSync(), edited);
    expect(content('thconfig'), '#source cave.th\n');
    expect(
      locator.mpGeneralController.allOpenFiles,
      isNot(contains(pathOf('cave.th'))),
    );
  });

  testWidgets('a file still read elsewhere says so', (
    WidgetTester tester,
  ) async {
    File(project.pathOf('cave.th')).writeAsStringSync(
      'survey cave\n  input a.th2\n  input b.th2\n  input a.th2\nendsurvey\n',
    );
    await openTree(tester);

    final THProjectNode a = nodeOf('a.th2');

    await rightClick(tester, a);
    await tester.tap(removeEntry(a).first);
    await settle(tester);

    expect(messages, <String>['a.th2 is still read by cave.th, line 4.']);
  });
}
