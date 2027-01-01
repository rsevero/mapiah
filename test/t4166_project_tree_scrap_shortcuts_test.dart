// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/auxiliary/th_project_tree_visible_row.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_tree_ui_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/pages/th2_file_tabs_page.dart';
import 'package:material_ui/material_ui.dart';

import 'th2_element_tree_test_aux.dart';
import 'th_test_aux.dart';

void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final THProjectTreeUIController ui = locator.thProjectTreeUIController;
  late TH2TreeTestProject project;
  late TH2FileEditController controller;

  setUp(() async {
    locator.appLocalizations = AppLocalizationsEn();
    await locator.mpSettingsController.initialized;
    MPTextToUser.initialize();
    locator.thProjectController.closeProject();
    locator.mpGeneralController.reset();
    ui.setFilterText('');
    ui.expandedNodeIds.clear();
    ui.expandedTH2ScrapIds.clear();
    locator.mpGeneralController.mainWindow.setSidebarCollapsed(false);
    locator.mpSettingsController.setBool(
      MPSettingID.Main_TelemetryConsent,
      false,
    );
    project = TH2TreeTestProject.create();
    addTearDown(project.delete);
    addTearDown(() => ui.setFilterText(''));
  });

  String scrapRowId(int scrapMPID) => th2ElementTreeRowId(
    th2FilePath: project.pathOf('a.th2'),
    elementMPID: scrapMPID,
  );

  Set<int> expandedScraps() => controller.th2File.scrapMPIDs
      .where((int mpID) => !ui.isTH2ScrapCollapsed(scrapRowId(mpID)))
      .toSet();

  /// Opens a.th2 in a tab, with the keyboard focus on its canvas.
  Future<void> openFile(WidgetTester tester) async {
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
    await tester.tap(
      find.byKey(
        ValueKey('THProjectTreeNodeChevron|${th2NodeOf(project, 'a.th2').id}'),
      ),
    );
    await tester.pump();
    controller = (await settleTH2Load(tester, project.pathOf('a.th2')))!;
    locator.mpGeneralController.addFileTab(project.pathOf('a.th2'));
    await tester.pump();
    controller.th2FileFocusNode.requestFocus();
    await tester.pump();
  }

  Future<void> pressK(WidgetTester tester, {required bool alt}) async {
    if (alt) {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    }

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);

    if (alt) {
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    }

    await tester.pump();
  }

  testWidgets('Shift+K expands and collapses only the active scrap', (
    WidgetTester tester,
  ) async {
    await openFile(tester);

    final int scrapCount = controller.th2File.scrapMPIDs.length;
    final int activeScrap = controller.activeScrapID;
    final Finder pointRow = find.byKey(
      ValueKey<String>(
        'TH2ElementTreeRowWidget|'
        '${scrapRowId(controller.th2File.mpIDByTHID('p1')!)}',
      ),
    );

    expect(scrapCount, greaterThan(1));
    expect(expandedScraps(), isEmpty);
    expect(pointRow, findsNothing);

    await pressK(tester, alt: false);
    expect(expandedScraps(), <int>{activeScrap});
    expect(pointRow, findsOneWidget);

    await pressK(tester, alt: false);
    expect(expandedScraps(), isEmpty);
    expect(pointRow, findsNothing);
    expect(controller.activeScrapID, activeScrap);
    expect(controller.th2File.scrapMPIDs.length, scrapCount);
  });

  testWidgets('Alt+Shift+K expands all scraps, also when only some are '
      'collapsed, then collapses them', (WidgetTester tester) async {
    await openFile(tester);

    final Set<int> allScraps = controller.th2File.scrapMPIDs.toSet();

    await pressK(tester, alt: false);
    await pressK(tester, alt: true);
    expect(expandedScraps(), allScraps);

    await pressK(tester, alt: true);
    expect(expandedScraps(), isEmpty);
  });

  testWidgets('under a collapsed file row, Shift+K shows the scrap expanded '
      'instead of collapsing it out of sight', (WidgetTester tester) async {
    await openFile(tester);

    final String fileNodeId = th2NodeOf(project, 'a.th2').id;

    await pressK(tester, alt: false);
    ui.collapse(fileNodeId);
    await tester.pump();
    await pressK(tester, alt: false);

    expect(ui.isExpanded(fileNodeId), isTrue);
    expect(expandedScraps(), <int>{controller.activeScrapID});
  });

  testWidgets('the shortcuts do nothing while the tree is filtered', (
    WidgetTester tester,
  ) async {
    await openFile(tester);
    ui.setFilterText('p1');
    await tester.pump();
    await pressK(tester, alt: false);
    await pressK(tester, alt: true);

    expect(expandedScraps(), isEmpty);
  });
}
