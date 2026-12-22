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
import 'package:mapiah/src/elements/th_project/th_centreline_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/pages/th2_file_tabs_page.dart';
import 'package:mapiah/src/widgets/mp_rename_station_dialog_widget.dart';
import 'package:material_ui/material_ui.dart';

import 'th2_element_tree_test_aux.dart';
import 'th_test_aux.dart';

const String _caveContents =
    'survey cave\n'
    '  input a.th2\n'
    '  input b.th2\n'
    '  centreline\n'
    '    1 2 10 0 0\n'
    '    2 p3 10 90 0\n'
    '  endcentreline\n'
    'endsurvey\n';

const String _aContents =
    'encoding utf-8\n'
    'scrap s1 -projection plan\n'
    '  point 1 1 station -name 1\n'
    '  point 2 2 station -name 9\n'
    '  point 4 4 label -text hello\n'
    'endscrap\n'
    'scrap s2 -projection plan -station-names p ""\n'
    '  point 5 5 station -name 3\n'
    'endscrap\n';

/// _Rename station…_, step 6 (`docs/plans/2026-12-16-rename-station.md`):
/// the entry points of the project tree, the element tree and the options
/// window.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  late TH2TreeTestProject project;
  late TH2FileEditController controller;

  String path() => project.pathOf('a.th2');

  THPoint pointAt(double x) => controller.th2File.elements.values
      .whereType<THPoint>()
      .firstWhere((THPoint point) => point.position.coordinates.dx == x);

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

  Finder projectEntry(THProjectNode node) => find.byKey(
    ValueKey('THProjectTreeRowContextMenuRenameStation|${node.id}'),
  );

  String stationField(WidgetTester tester) => tester
      .widget<TextField>(
        find.byKey(const ValueKey<String>('MPRenameStationDialogStation')),
      )
      .controller!
      .text;

  testWidgets('the station of a .th2 point: its -name, in its file\'s '
      'survey, with its scrap\'s prefix', (WidgetTester tester) async {
    await openTree(tester);

    expect(
      locator.thProjectController
          .stationOfTH2Point(
            th2Path: path(),
            point: pointAt(1),
            th2File: controller.th2File,
          )
          ?.fullName,
      '1@cave',
    );
    expect(
      locator.thProjectController
          .stationOfTH2Point(
            th2Path: path(),
            point: pointAt(5),
            th2File: controller.th2File,
          )
          ?.fullName,
      'p3@cave',
    );

    /// A name no centreline has, and a point that isn't a station.
    expect(
      locator.thProjectController.stationOfTH2Point(
        th2Path: path(),
        point: pointAt(2),
        th2File: controller.th2File,
      ),
      isNull,
    );
    expect(
      locator.thProjectController.stationOfTH2Point(
        th2Path: path(),
        point: pointAt(4),
        th2File: controller.th2File,
      ),
      isNull,
    );
  });

  testWidgets('project tree: on survey, centreline, root, .th and .th2 '
      'rows', (WidgetTester tester) async {
    await openTree(tester);

    final THProjectNode root = locator.thProjectController.projectRootNode!;
    final THProjectNode cave = findNode<THSurveyNode>();
    final THProjectNode centreline = findNode<THCentrelineNode>();
    final THProjectNode th2Row = th2NodeOf(project, 'a.th2');
    final THProjectNode caveFile = locator.thProjectController
        .nodeByCanonicalPath(project.pathOf('cave.th'))!;

    for (final THProjectNode node in <THProjectNode>[
      root,
      cave,
      centreline,
      caveFile,
      th2Row,
    ]) {
      await rightClick(
        tester,
        find.byKey(ValueKey('THProjectTreeNodeWidget|${node.id}')),
      );
      expect(projectEntry(node), findsOneWidget, reason: node.id);
      await closeMenu(tester);
    }

    await rightClick(
      tester,
      find.byKey(ValueKey('THProjectTreeNodeWidget|${th2Row.id}')),
    );
    await tester.tap(projectEntry(th2Row));
    await tester.pumpAndSettle();

    expect(find.byType(MPRenameStationDialogWidget), findsOneWidget);
    expect(stationField(tester), isEmpty);

    final Finder suggestions = find.byWidgetPredicate(
      (Widget widget) =>
          (widget.key is ValueKey<String>) &&
          (widget.key! as ValueKey<String>).value.startsWith(
            'MPRenameStationDialogSuggestion|',
          ),
    );

    expect(suggestions, findsWidgets);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(suggestions, findsNothing);
    expect(find.byType(MPRenameStationDialogWidget), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.byType(MPRenameStationDialogWidget), findsNothing);
  });

  testWidgets('element tree: on a station point, opening the dialog on its '
      'station', (WidgetTester tester) async {
    await openTree(tester);

    final THPoint label = pointAt(4);
    final THPoint station = pointAt(1);

    await rightClick(tester, treeRowOf(label.mpID));
    expect(find.text('Rename station…'), findsNothing);
    await closeMenu(tester);

    await rightClick(tester, treeRowOf(station.mpID));
    await tester.tap(find.text('Rename station…'));
    await tester.pumpAndSettle();

    expect(find.byType(MPRenameStationDialogWidget), findsOneWidget);
    expect(stationField(tester), '1@cave');
  });

  testWidgets('options window: a button for a single station point', (
    WidgetTester tester,
  ) async {
    await openTree(tester);

    locator.mpGeneralController.addFileTab(path());
    await tester.pumpAndSettle();

    /// Opens the options window as the canvas's right click does.
    Future<void> showOptionsOf(List<THElement> elements) async {
      controller.selectionController.setSelectedElements(
        elements,
        setState: true,
      );
      controller.optionEditController.showOptionsOverlayWindow();
      await tester.pumpAndSettle();
    }

    final Finder button = find.byKey(
      const ValueKey<String>('MPOptionsEditRenameStation'),
    );

    await showOptionsOf(<THElement>[pointAt(1), pointAt(5)]);
    expect(button, findsNothing);

    await showOptionsOf(<THElement>[pointAt(4)]);
    expect(button, findsNothing);

    await showOptionsOf(<THElement>[pointAt(5)]);
    expect(button, findsOneWidget);

    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(find.byType(MPRenameStationDialogWidget), findsOneWidget);
    expect(stationField(tester), 'p3@cave');
  });
}
