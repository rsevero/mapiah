// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/th_project/th_missing_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/pages/th2_file_tabs_page.dart';
import 'package:material_ui/material_ui.dart';

import 'th2_element_tree_test_aux.dart';
import 'th_test_aux.dart';

/// New files inside a project (`docs/plans/2026-12-11-new-files-in-project.md`),
/// §4.5: the project tree's Include new file submenus and Create file.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  late TH2TreeTestProject project;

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
    await tester.pump();

    // Expanding a .th2 row loads its file: let the loads finish, or their
    // files stay open and Windows can't delete the project folder.
    await settleTH2Load(tester, project.pathOf('a.th2'));
    await settleTH2Load(tester, project.pathOf('b.th2'));
  }

  Finder rowOf(THProjectNode node) =>
      find.byKey(ValueKey('THProjectTreeNodeWidget|${node.id}'));

  Finder entry(String name, THProjectNode node) =>
      find.byKey(ValueKey('THProjectTreeRowContextMenu$name|${node.id}'));

  Future<void> rightClick(WidgetTester tester, THProjectNode node) async {
    await tester.tap(rowOf(node), buttons: kSecondaryButton);
    await tester.pump();
    await tester.pump();
  }

  Future<void> closeMenu(WidgetTester tester) async {
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
  }

  testWidgets('each row offers the submenus of its kind', (
    WidgetTester tester,
  ) async {
    await openTree(tester);

    final THProjectNode root = locator.thProjectController.projectRootNode!;
    final THProjectNode survey = findNode(
      (THProjectNode node) => node is THSurveyNode,
    );
    final THProjectNode th2 = th2NodeOf(project, 'a.th2');
    final THProjectNode missing = findNode(
      (THProjectNode node) => node is THMissingFileNode,
    );

    await rightClick(tester, root);
    expect(entry('IncludeBefore', root), findsNothing);
    expect(entry('IncludeInside', root), findsOneWidget);
    expect(entry('IncludeAfter', root), findsNothing);
    expect(find.text('Include new file inside'), findsOneWidget);
    await closeMenu(tester);

    await rightClick(tester, survey);
    expect(entry('IncludeBefore', survey), findsOneWidget);
    expect(entry('IncludeInside', survey), findsOneWidget);
    expect(entry('IncludeAfter', survey), findsOneWidget);
    await closeMenu(tester);

    await rightClick(tester, th2);
    expect(entry('IncludeBefore', th2), findsOneWidget);
    expect(entry('IncludeInside', th2), findsNothing);
    expect(entry('IncludeAfter', th2), findsOneWidget);
    await closeMenu(tester);

    await rightClick(tester, missing);
    expect(entry('IncludeBefore', missing), findsOneWidget);
    expect(entry('CreateMissing', missing), findsOneWidget);
    expect(find.text('Create file'), findsOneWidget);
    await closeMenu(tester);
  });

  testWidgets('no .th2 item where the line would go into the configuration '
      'file', (WidgetTester tester) async {
    await openTree(tester);

    final THProjectNode root = locator.thProjectController.projectRootNode!;
    final THProjectNode cave = locator.thProjectController.nodeByCanonicalPath(
      project.pathOf('cave.th'),
    )!;

    await rightClick(tester, root);
    await tester.tap(entry('IncludeInside', root));
    await tester.pump();
    expect(entry('IncludeInsideTH', root), findsOneWidget);
    expect(entry('IncludeInsideTH2', root), findsNothing);
    await closeMenu(tester);
    await closeMenu(tester);

    await rightClick(tester, cave);
    await tester.tap(entry('IncludeAfter', cave));
    await tester.pump();
    expect(entry('IncludeAfterTH', cave), findsOneWidget);
    expect(entry('IncludeAfterTH2', cave), findsNothing);
    await closeMenu(tester);
    await closeMenu(tester);

    await rightClick(tester, cave);
    await tester.tap(entry('IncludeInside', cave));
    await tester.pump();
    expect(entry('IncludeInsideTH2', cave), findsOneWidget);
    await closeMenu(tester);
    await closeMenu(tester);
  });

  testWidgets('a submenu item opens the New file dialog for its type', (
    WidgetTester tester,
  ) async {
    await openTree(tester);

    final THProjectNode survey = findNode(
      (THProjectNode node) => node is THSurveyNode,
    );

    await rightClick(tester, survey);
    await tester.tap(entry('IncludeInside', survey));
    await tester.pump();
    await tester.tap(entry('IncludeInsideTH2', survey));
    await tester.pump();
    await tester.pump();

    expect(find.text('New .th2 file'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey<String>('MPNewProjectFileDialogName')),
      'north',
    );
    await tester.pump();

    expect(
      find.text('Adds "  input north.th2" to cave.th, on line 5.'),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey<String>('MPNewProjectFileDialogCancel')),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('New .th2 file'), findsNothing);
    expect(File(project.pathOf('north.th2')).existsSync(), isFalse);
  });
}
