// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/th_project/th_centreline_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/pages/th2_file_tabs_page.dart';
import 'package:mapiah/src/widgets/mp_rename_survey_dialog_widget.dart';
import 'package:material_ui/material_ui.dart';

import 'th2_element_tree_test_aux.dart';
import 'th_test_aux.dart';

const String _caveContents =
    'survey cave\n'
    '  input a.th2\n'
    '  input b.th2\n'
    '  survey main\n'
    '    centreline\n'
    '      1 2 10 0 0\n'
    '    endcentreline\n'
    '  endsurvey\n'
    'endsurvey\n';

/// _Rename survey…_, step 5 (`docs/plans/2026-12-21-rename-survey.md`):
/// the entry points of the project tree.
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
    locator.thProjectTreeUIController.expandedTH2ScrapIds.clear();
    locator.mpGeneralController.mainWindow.setSidebarCollapsed(false);
    locator.mpSettingsController.setBool(
      MPSettingID.Main_TelemetryConsent,
      false,
    );
    project = TH2TreeTestProject.create();
    project.write('cave.th', _caveContents);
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
    await tester.pump();

    /// The expanded `.th2` rows load their files: let the reads finish, so
    /// no file is still open when the test ends.
    await settleTH2Load(tester, project.pathOf('a.th2'));
    await settleTH2Load(tester, project.pathOf('b.th2'));
  }

  THSurveyNode surveyNode(String id) {
    THSurveyNode? found;

    void visit(THProjectNode node) {
      if ((found == null) &&
          (node is THSurveyNode) &&
          (node.survey.surveyId == id)) {
        found = node;
      }
      node.children.forEach(visit);
    }

    visit(locator.thProjectController.projectRootNode!);

    return found!;
  }

  T findNode<T extends THProjectNode>() {
    T? found;

    void visit(THProjectNode node) {
      if ((found == null) && (node is T)) {
        found = node;
      }
      node.children.forEach(visit);
    }

    visit(locator.thProjectController.projectRootNode!);

    return found!;
  }

  Future<void> rightClick(WidgetTester tester, THProjectNode node) async {
    await tester.tap(
      find.byKey(ValueKey('THProjectTreeNodeWidget|${node.id}')).first,
      buttons: kSecondaryButton,
    );
    await tester.pump();
    await tester.pump();
  }

  Future<void> closeMenu(WidgetTester tester) async {
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
  }

  Finder entry(THProjectNode node) => find.byKey(
    ValueKey('THProjectTreeRowContextMenuRenameSurvey|${node.id}'),
  );

  String surveyField(WidgetTester tester) => tester
      .widget<TextField>(
        find.byKey(const ValueKey<String>('MPRenameSurveyDialogSurvey')),
      )
      .controller!
      .text;

  testWidgets('on survey, .th file and root rows, not on centreline and '
      '.th2 rows', (WidgetTester tester) async {
    await openTree(tester);

    final THProjectNode root = locator.thProjectController.projectRootNode!;
    final THProjectNode caveFile = locator.thProjectController
        .nodeByCanonicalPath(project.pathOf('cave.th'))!;

    for (final THProjectNode node in <THProjectNode>[
      root,
      surveyNode('cave'),
      surveyNode('main'),
      caveFile,
    ]) {
      await rightClick(tester, node);
      expect(entry(node), findsOneWidget, reason: node.id);
      await closeMenu(tester);
    }

    for (final THProjectNode node in <THProjectNode>[
      findNode<THCentrelineNode>(),
      th2NodeOf(project, 'a.th2'),
    ]) {
      await rightClick(tester, node);
      expect(entry(node), findsNothing, reason: node.id);
      await closeMenu(tester);
    }
  });

  testWidgets('from a survey row, the dialog starts with its survey', (
    WidgetTester tester,
  ) async {
    await openTree(tester);

    final THSurveyNode main = surveyNode('main');

    await rightClick(tester, main);
    await tester.tap(entry(main));
    await tester.pumpAndSettle();

    expect(find.byType(MPRenameSurveyDialogWidget), findsOneWidget);
    expect(surveyField(tester), 'main.cave');
  });

  testWidgets('from the root row, the survey field starts empty', (
    WidgetTester tester,
  ) async {
    await openTree(tester);

    final THProjectNode root = locator.thProjectController.projectRootNode!;

    await rightClick(tester, root);
    await tester.tap(entry(root));
    await tester.pumpAndSettle();

    expect(find.byType(MPRenameSurveyDialogWidget), findsOneWidget);
    expect(surveyField(tester), isEmpty);

    final Finder suggestions = find.byWidgetPredicate(
      (Widget widget) =>
          (widget.key is ValueKey<String>) &&
          (widget.key! as ValueKey<String>).value.startsWith(
            'MPRenameSurveyDialogSuggestion|',
          ),
    );

    expect(suggestions, findsWidgets);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(suggestions, findsNothing);
    expect(find.byType(MPRenameSurveyDialogWidget), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.byType(MPRenameSurveyDialogWidget), findsNothing);
  });
}
