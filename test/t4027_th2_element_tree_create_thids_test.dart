// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/auxiliary/th_project_tree_visible_row.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/pages/th2_file_tabs_page.dart';
import 'package:material_ui/material_ui.dart';

import 'th2_element_tree_test_aux.dart';
import 'th_test_aux.dart';

const String _contents =
    'encoding utf-8\n'
    'scrap s1 -projection plan\n'
    '  point 1 1 station -name 1\n'
    '  line wall\n'
    '    10 20\n'
    '    30 40\n'
    '  endline\n'
    '  point 3 3 station -id p3 -name 3\n'
    'endscrap\n'
    'scrap s2 -projection plan\n'
    '  point 5 5 station -name 2\n'
    'endscrap\n';

void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  late TH2TreeTestProject project;
  late TH2FileEditController controller;
  late List<String> messages;

  String path() => project.pathOf('a.th2');

  String rowIdOf(int mpID) =>
      th2ElementTreeRowId(th2FilePath: path(), elementMPID: mpID);

  Finder rowOf(int mpID) =>
      find.byKey(ValueKey('TH2ElementTreeRowWidget|${rowIdOf(mpID)}'));

  int scrapID(String thID) => controller.th2File.mpIDByTHID(thID)!;

  /// The first point of scrap s1, which has no id.
  int firstPointID() => controller.th2File
      .scrapByMPID(scrapID('s1'))
      .childrenMPIDs
      .firstWhere(
        (int mpID) => controller.th2File.elementByMPID(mpID) is THPoint,
      );

  bool has(String thID) => controller.th2File.hasElementByTHID(thID);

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
    messages = <String>[];
    TH2FileEditControllerBase.onUserMessageForTesting = messages.add;
    addTearDown(() => TH2FileEditControllerBase.onUserMessageForTesting = null);
    project = TH2TreeTestProject.create(aContents: _contents);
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
    await tester.tap(
      find.byKey(
        ValueKey('THProjectTreeNodeChevron|${th2NodeOf(project, 'a.th2').id}'),
      ),
    );
    await tester.pump();
    controller = (await settleTH2Load(tester, path()))!;
    expandTH2TreeScraps(path());
    await tester.pump();
  }

  Future<void> rightClick(WidgetTester tester, Finder finder) async {
    await tester.tap(finder, buttons: kSecondaryButton);
    await tester.pump();
    await tester.pump();
  }

  testWidgets('file row: Create IDs for all elements', (
    WidgetTester tester,
  ) async {
    await openTree(tester);
    final String fileRowId = th2NodeOf(project, 'a.th2').id;
    final Finder fileRow = find.byKey(
      ValueKey('THProjectTreeNodeWidget|$fileRowId'),
    );
    final String entryKey =
        'THProjectTreeRowContextMenuCreateAllTHIDs|$fileRowId';

    await rightClick(tester, fileRow);
    expect(
      tester.widget<MenuItemButton>(find.byKey(ValueKey(entryKey))).onPressed,
      isNotNull,
    );
    expect(find.text('Create IDs for all elements'), findsOneWidget);

    await tester.tap(find.byKey(ValueKey(entryKey)));
    await tester.pump();

    expect(has('s1-point1'), isTrue);
    expect(has('s1-line1'), isTrue);
    expect(has('s2-point1'), isTrue);
    expect(has('p3'), isTrue);
    expect(messages, <String>['Created 3 IDs.']);
    expect(
      locator.mpGeneralController.mainWindow.openFileOrder,
      contains(path()),
    );

    // Nothing left to do: the entry is disabled.
    await rightClick(tester, fileRow);
    expect(
      tester.widget<MenuItemButton>(find.byKey(ValueKey(entryKey))).onPressed,
      isNull,
    );

    controller.undo();
    expect(has('s1-point1'), isFalse);
    expect(has('s2-point1'), isFalse);
  });

  testWidgets(
    'scrap rows: Create IDs for elements acts on the selected scraps',
    (WidgetTester tester) async {
      await openTree(tester);
      controller.selectionController.toggleSelectedScrap(scrapID('s1'));
      controller.selectionController.toggleSelectedScrap(scrapID('s2'));
      await tester.pump();

      await rightClick(tester, rowOf(scrapID('s2')));
      final String entryKey =
          'THProjectTreeRowContextMenuCreateTHIDs|${rowIdOf(scrapID('s2'))}';

      expect(find.text('Create IDs for elements'), findsOneWidget);
      await tester.tap(find.byKey(ValueKey(entryKey)));
      await tester.pump();

      expect(has('s1-point1'), isTrue);
      expect(has('s1-line1'), isTrue);
      expect(has('s2-point1'), isTrue);
    },
  );

  testWidgets('scrap row not selected: acts on that scrap alone', (
    WidgetTester tester,
  ) async {
    await openTree(tester);

    await rightClick(tester, rowOf(scrapID('s2')));
    await tester.tap(
      find.byKey(
        ValueKey(
          'THProjectTreeRowContextMenuCreateTHIDs|${rowIdOf(scrapID('s2'))}',
        ),
      ),
    );
    await tester.pump();

    expect(has('s2-point1'), isTrue);
    expect(has('s1-point1'), isFalse);
    expect(has('s1-line1'), isFalse);
  });

  testWidgets('element rows: Create IDs acts on the clicked element', (
    WidgetTester tester,
  ) async {
    await openTree(tester);
    final int point = firstPointID();

    await rightClick(tester, rowOf(point));
    final String entryKey =
        'THProjectTreeRowContextMenuCreateTHIDs|${rowIdOf(point)}';

    expect(find.text('Create IDs'), findsOneWidget);
    await tester.tap(find.byKey(ValueKey(entryKey)));
    await tester.pump();

    expect(has('s1-point1'), isTrue);
    expect(has('s1-line1'), isFalse);
    expect(has('s2-point1'), isFalse);
    expect(messages, <String>['Created 1 ID.']);
  });

  testWidgets('element rows: an element that has an id gets it disabled', (
    WidgetTester tester,
  ) async {
    await openTree(tester);
    final int namedPoint = controller.th2File.mpIDByTHID('p3')!;

    await rightClick(tester, rowOf(namedPoint));

    expect(
      tester
          .widget<MenuItemButton>(
            find.byKey(
              ValueKey(
                'THProjectTreeRowContextMenuCreateTHIDs|${rowIdOf(namedPoint)}',
              ),
            ),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('element rows: with several selected, acts on all of them', (
    WidgetTester tester,
  ) async {
    await openTree(tester);
    final List<int> children = controller.th2File
        .scrapByMPID(scrapID('s1'))
        .childrenMPIDs
        .where(
          (int mpID) =>
              (controller.th2File.elementByMPID(mpID) is THPoint) ||
              (controller.th2File.elementByMPID(mpID) is THLine),
        )
        .toList();

    controller.setActiveScrap(scrapID('s1'));
    controller.selectionController.setSelectedElements(
      children.map(controller.th2File.elementByMPID).toList(),
      setState: true,
    );
    await tester.pump();

    final int point = firstPointID();

    await rightClick(tester, rowOf(point));
    await tester.tap(
      find.byKey(
        ValueKey('THProjectTreeRowContextMenuCreateTHIDs|${rowIdOf(point)}'),
      ),
    );
    await tester.pump();

    expect(has('s1-point1'), isTrue);
    expect(has('s1-line1'), isTrue);
    expect(has('s2-point1'), isFalse);
    expect(messages, <String>['Created 2 IDs.']);
  });
}
