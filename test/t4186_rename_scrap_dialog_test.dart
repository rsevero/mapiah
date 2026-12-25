// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/auxiliary/th_project_tree_visible_row.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_scrap_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/elements/th_station_index/th_scrap_entry.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/pages/th2_file_tabs_page.dart';
import 'package:mapiah/src/widgets/mp_rename_scrap_dialog_widget.dart';
import 'package:material_ui/material_ui.dart';

import 'th2_element_tree_test_aux.dart';
import 'th_test_aux.dart';

const String _caveContents =
    'survey cave\n'
    '  input a.th2\n'
    '  input b.th2\n'
    '  scrap inline\n'
    '  endscrap\n'
    '  map m1\n'
    '    s1\n'
    '  endmap\n'
    'endsurvey\n';

const String _aContents =
    'encoding utf-8\n'
    'scrap s1 -projection plan\n'
    '  point 1 1 section -scrap s2\n'
    'endscrap s1\n'
    'scrap s2 -projection plan\n'
    '  point 5 5 section -scrap s1\n'
    'endscrap\n';

/// _Rename scrap…_, step 8 (`docs/plans/2026-12-25-rename-scrap.md`): the
/// dialog, and its entry points in the project tree, the element tree and
/// the scrap options window.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  late TH2TreeTestProject project;
  late TH2FileEditController controller;

  String path() => project.pathOf('a.th2');

  THScrap scrapOf(String id) => controller.th2File.getScraps().firstWhere(
    (THScrap scrap) => scrap.thID == id,
  );

  Finder treeRowOf(int mpID) => find.byKey(
    ValueKey(
      'TH2ElementTreeRowWidget|${th2ElementTreeRowId(th2FilePath: path(), elementMPID: mpID)}',
    ),
  );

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
    project = TH2TreeTestProject.create(aContents: _aContents);
    project.write('cave.th', _caveContents);
    project.write('b.th2', 'encoding utf-8\nscrap other\nendscrap\n');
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
    controller = (await settleTH2Load(tester, path()))!;
    // Loaded now, in real time, so the dialog doesn't wait for file I/O.
    await tester.runAsync(
      () async => locator.thProjectController.projectScraps(),
    );
    expandTH2TreeScraps(path());
    await tester.pump();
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

  Future<void> rightClick(WidgetTester tester, Finder finder) async {
    await tester.tap(finder.first, buttons: kSecondaryButton);
    await tester.pump();
    await tester.pump();
  }

  Future<void> closeMenu(WidgetTester tester) async {
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
  }

  Finder projectEntry(THProjectNode node) =>
      find.byKey(ValueKey('THProjectTreeRowContextMenuRenameScrap|${node.id}'));

  Finder field(String name) =>
      find.byKey(ValueKey<String>('MPRenameScrapDialog$name'));

  String textIn(WidgetTester tester, String name) =>
      tester.widget<TextField>(field(name)).controller!.text;

  bool isRenameEnabled(WidgetTester tester) =>
      tester.widget<ButtonStyleButton>(field('Rename')).onPressed != null;

  Future<void> type(WidgetTester tester, String name, String text) async {
    await tester.enterText(field(name), text);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openFromRow(WidgetTester tester, THProjectNode node) async {
    await rightClick(
      tester,
      find.byKey(ValueKey('THProjectTreeNodeWidget|${node.id}')),
    );
    await tester.tap(projectEntry(node));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the project\'s scraps, with their files and lines', (
    WidgetTester tester,
  ) async {
    await openTree(tester);

    final List<THScrapEntry> scraps = (await tester.runAsync(
      () async => locator.thProjectController.projectScraps(),
    ))!;

    String lineOf(String fullName) {
      final THScrapEntry scrap = scraps.singleWhere(
        (THScrapEntry scrap) => scrap.fullName == fullName,
      );

      return '${scrap.filePath.split(RegExp(r'[\\/]')).last}'
          ':${scrap.lineNumber}';
    }

    expect(lineOf('inline@cave'), 'cave.th:4');
    expect(lineOf('s1@cave'), 'a.th2:2');
    expect(lineOf('s2@cave'), 'a.th2:5');
  });

  testWidgets('project tree: on root, .th, .th2 and scrap rows, not on '
      'surveys', (WidgetTester tester) async {
    await openTree(tester);

    final THProjectNode th2Row = th2NodeOf(project, 'a.th2');
    final THProjectNode inline = findNode<THScrapNode>();

    for (final (THProjectNode node, Matcher matcher)
        in <(THProjectNode, Matcher)>[
          (locator.thProjectController.projectRootNode!, findsOneWidget),
          (
            locator.thProjectController.nodeByCanonicalPath(
              project.pathOf('cave.th'),
            )!,
            findsOneWidget,
          ),
          (th2Row, findsOneWidget),
          (inline, findsOneWidget),
          (findNode<THSurveyNode>(), findsNothing),
        ]) {
      await rightClick(
        tester,
        find.byKey(ValueKey('THProjectTreeNodeWidget|${node.id}')),
      );
      expect(projectEntry(node), matcher, reason: node.id);
      await closeMenu(tester);
    }

    await openFromRow(tester, inline);
    expect(textIn(tester, 'Scrap'), 'inline@cave');
  });

  testWidgets('from a file row: no scrap chosen, and the file\'s first', (
    WidgetTester tester,
  ) async {
    await openTree(tester);
    await openFromRow(tester, th2NodeOf(project, 'a.th2'));

    expect(textIn(tester, 'Scrap'), isEmpty);

    final List<THScrapEntry> scraps = tester
        .widget<MPRenameScrapDialogWidget>(
          find.byType(MPRenameScrapDialogWidget),
        )
        .scraps;

    expect(scraps.take(2).map((THScrapEntry scrap) => scrap.fullName), <String>[
      's1@cave',
      's2@cave',
    ]);
    expect(
      scraps.map((THScrapEntry scrap) => scrap.fullName),
      contains('inline@cave'),
    );

    await type(tester, 'Scrap', 's1');
    await tester.tap(field('Suggestion|s1@cave'));
    await tester.pumpAndSettle();
    expect(textIn(tester, 'Scrap'), 's1@cave');
    expect(
      tester.widget<TextField>(field('NewName')).focusNode!.hasFocus,
      isTrue,
    );
  });

  testWidgets('element tree: from a scrap, lists the changes and renames', (
    WidgetTester tester,
  ) async {
    await openTree(tester);
    await rightClick(tester, treeRowOf(scrapOf('s1').mpID));
    await tester.tap(find.text('Rename scrap…'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    expect(textIn(tester, 'Scrap'), 's1@cave');
    expect(isRenameEnabled(tester), isFalse);

    await type(tester, 'NewName', 'new');

    expect(find.text('4 changes:'), findsOneWidget);
    expect(find.text('cave.th:7  new'), findsOneWidget);
    expect(find.text('a.th2  scrap s1 → scrap new'), findsOneWidget);
    expect(find.text('a.th2  endscrap s1 → endscrap new'), findsOneWidget);
    expect(find.text('a.th2  -scrap s1 → new'), findsOneWidget);
    expect(field('Warning'), findsNothing);

    await type(tester, 'NewName', 'x.s');

    expect(find.text('a.th2  endscrap s1 → endscrap'), findsOneWidget);
    expect(
      find.text(
        "Therion doesn't accept this ID on endscrap, so it will be removed "
        'from there. Nothing else depends on it.',
      ),
      findsOneWidget,
    );
    expect(isRenameEnabled(tester), isTrue);

    await tester.tap(field('Rename'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(MPRenameScrapDialogWidget), findsNothing);
    expect(controller.th2File.hasElementByTHID('x.s'), isTrue);
    expect(controller.th2File.hasElementByTHID('s1'), isFalse);
  });

  testWidgets('refused IDs and an unknown scrap, with the reason', (
    WidgetTester tester,
  ) async {
    await openTree(tester);
    await openFromRow(tester, findNode<THScrapNode>());

    for (final (String id, String reason) in <(String, String)>[
      ('a b', "Therion doesn't accept this ID"),
      ('inline', "This is already the scrap's ID."),
      ('m1', 'A map of the same survey already has this ID: cave.th:6.'),
      ('s2', 'A scrap of the same survey already has this ID: a.th2.'),
    ]) {
      await type(tester, 'NewName', id);
      expect(find.textContaining(reason), findsOneWidget, reason: id);
      expect(isRenameEnabled(tester), isFalse);
    }

    await type(tester, 'Scrap', 'nowhere');
    expect(find.text('No scrap of the project has this ID.'), findsOneWidget);
    expect(isRenameEnabled(tester), isFalse);
  });

  testWidgets('scrap options window: a button', (WidgetTester tester) async {
    await openTree(tester);
    locator.mpGeneralController.addFileTab(path());
    await tester.pumpAndSettle();
    await rightClick(tester, treeRowOf(scrapOf('s2').mpID));
    await tester.tap(find.text('Options…'));
    await tester.pumpAndSettle();

    final Finder button = find.byKey(
      const ValueKey<String>('MPScrapOptionsRenameScrap'),
    );

    expect(button, findsOneWidget);

    await tester.tap(button);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    expect(textIn(tester, 'Scrap'), 's2@cave');
  });
}
