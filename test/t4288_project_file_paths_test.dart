// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/auxiliary/th_project_tree_visible_row.dart';
import 'package:mapiah/src/auxiliary/th_project_unincluded_files_aux.dart';
import 'package:mapiah/src/controllers/th_project_unincluded_files_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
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

/// Where project files are
/// (`docs/plans/2027-01-01-project-file-locations.md`), step 1: the path of
/// the rows, _Copy path_ and the files of the list of errors.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final THProjectUnincludedFilesController unincluded =
      locator.thProjectUnincludedFilesController;
  late TH2TreeTestProject project;
  late List<String> copied;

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

    /// Synchronous, so the scans finish inside the fake async zone.
    unincluded.scanner = (String folder) async =>
        THProjectUnincludedFilesAux.scanSync(folder);
    addTearDown(() => unincluded.scanner = THProjectUnincludedFilesAux.scan);

    if (unincluded.isSectionCollapsed) {
      unincluded.toggleSectionCollapsed();
    }

    copied = <String>[];
    project = TH2TreeTestProject.create();
    Directory(project.pathOf('sections')).createSync();
    project.write(
      'cave.th',
      'survey cave\n  input a.th2\n  input sections/part.th\nendsurvey\n',
    );
    project.write(
      p.join('sections', 'part.th'),
      'survey part\n  input gone.th\nendsurvey\n',
    );
    project.write('extra.th', 'survey extra\nendsurvey\n');
    project.write('other.th', 'survey other\nendsurvey\n');
    addTearDown(project.delete);
  });

  Future<void> openTree(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async {
        if (call.method == 'Clipboard.setData') {
          final Map<Object?, Object?> data =
              call.arguments as Map<Object?, Object?>;

          copied.add(data['text']! as String);
        }

        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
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

    /// The rows start expanded only down to the first `.th2` file.
    locator.thProjectTreeUIController.expandAncestorsOf(
      locator.thProjectController.nodeByCanonicalPath(
        pathOf(p.join('sections', 'gone.th')),
      )!,
    );
    await tester.runAsync(unincluded.refresh);
    await tester.pump();
  }

  Finder nodeRow(String id) =>
      find.byKey(ValueKey('THProjectTreeNodeWidget|$id'));

  Finder unincludedRow(String name) =>
      find.byKey(ValueKey('THProjectUnincludedFileRow|${pathOf(name)}'));

  Finder copyPathItem(String rowId) =>
      find.byKey(ValueKey('MPFileLocationCopyPath|$rowId'));

  Future<void> rightClick(WidgetTester tester, Finder finder) async {
    await tester.tap(finder, buttons: kSecondaryButton);
    await tester.pump();
    await tester.pump();
  }

  testWidgets('the rows of files show their paths, also of a missing one', (
    WidgetTester tester,
  ) async {
    await openTree(tester);

    for (final String name in <String>[
      'cave.th',
      'a.th2',
      p.join('sections', 'part.th'),
      p.join('sections', 'gone.th'),
    ]) {
      expect(
        find.descendant(
          of: nodeRow('file:${pathOf(name)}'),
          matching: find.byTooltip(pathOf(name)),
        ),
        findsOneWidget,
        reason: name,
      );
    }

    final THProjectNode survey = locator.thProjectController.projectRootNode!
        .withDescendants()
        .whereType<THSurveyNode>()
        .first;

    expect(
      find.byKey(ValueKey('THProjectTreeNodePathTooltip|${survey.id}')),
      findsNothing,
    );
  });

  testWidgets('Copy path copies the path of a file, also of a missing one', (
    WidgetTester tester,
  ) async {
    await openTree(tester);

    for (final String name in <String>[
      'a.th2',
      p.join('sections', 'gone.th'),
    ]) {
      final String rowId = 'file:${pathOf(name)}';

      await rightClick(tester, nodeRow(rowId));
      await tester.tap(copyPathItem(rowId));
      await tester.pumpAndSettle();
    }

    expect(copied, <String>[
      pathOf('a.th2'),
      pathOf(p.join('sections', 'gone.th')),
    ]);
  });

  testWidgets('a survey row has no Copy path', (WidgetTester tester) async {
    await openTree(tester);

    final THProjectNode survey = locator.thProjectController.projectRootNode!
        .withDescendants()
        .whereType<THSurveyNode>()
        .first;

    await rightClick(tester, nodeRow(survey.id));

    expect(find.byType(MenuItemButton), findsWidgets);
    expect(find.text('Copy path'), findsNothing);
  });

  testWidgets('a file not included: its path in the tooltip, and Copy path '
      'for it or for all the selected ones', (WidgetTester tester) async {
    await openTree(tester);

    expect(
      find.byTooltip(
        "${pathOf('extra.th')}\n"
        "Not included in the project: Therion doesn't read this file.",
      ),
      findsOneWidget,
    );

    final String extraId = unincludedFileRowId(pathOf('extra.th'));

    await rightClick(tester, unincludedRow('extra.th'));
    expect(find.text('Copy path'), findsOneWidget);
    await tester.tap(copyPathItem(extraId));
    await tester.pumpAndSettle();

    await tester.tap(unincludedRow('extra.th'));
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.tap(unincludedRow('other.th'));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();

    final int count = unincluded
        .selectedPathsFor(locator.thProjectController.activeSelectedNodeId)
        .length;

    await rightClick(tester, unincludedRow('extra.th'));
    expect(find.text('Copy $count paths'), findsOneWidget);
    await tester.tap(copyPathItem(extraId));
    await tester.pumpAndSettle();

    expect(copied.first, pathOf('extra.th'));
    expect(
      copied.last.split('\n'),
      allOf(
        hasLength(count),
        containsAll(<String>[pathOf('extra.th'), pathOf('other.th')]),
      ),
    );
  });

  testWidgets('the list of errors says which file each one is in', (
    WidgetTester tester,
  ) async {
    await openTree(tester);
    await tester.tap(find.text('Project errors: 1'));
    await tester.pump();

    expect(
      find.text('sections/part.th: File not found: gone.th'),
      findsOneWidget,
    );
  });
}
