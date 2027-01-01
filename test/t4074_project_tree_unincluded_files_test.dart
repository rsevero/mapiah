// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/auxiliary/th_project_tree_visible_row.dart';
import 'package:mapiah/src/auxiliary/th_project_unincluded_files_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th_project_new_file_aux.dart';
import 'package:mapiah/src/controllers/th_project_unincluded_files_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/th_project/th2_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_data_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/pages/th2_file_tabs_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'mp_shortcut_test_aux.dart';
import 'th2_element_tree_test_aux.dart';
import 'th_test_aux.dart';

/// Files not included in the project
/// (`docs/plans/2026-12-13-unincluded-project-files.md`), §4.4: the project
/// tree's _Not included in the project_ section and the ways to include its
/// files.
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

    /// Synchronous, so the scans finish inside the fake async zone.
    unincluded.scanner = (String folder) async =>
        THProjectUnincludedFilesAux.scanSync(folder);
    if (unincluded.isSectionCollapsed) {
      unincluded.toggleSectionCollapsed();
    }
    messages = <String>[];
    MPDialogAux.showMessage = messages.add;
    addTearDown(() {
      MPDialogAux.showMessage = MPDialogAux.showSnackBar;
      unincluded.scanner = THProjectUnincludedFilesAux.scan;
    });
    project = TH2TreeTestProject.create();
    project.write(
      'loose.th2',
      th2TreeValidContents
          .replaceAll('scrap s1', 'scrap loose1')
          .replaceAll('scrap s2', 'scrap loose2'),
    );
    Directory(project.pathOf('sections')).createSync();
    project.write(p.join('sections', 'extra.th'), 'survey extra\nendsurvey\n');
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
    await tester.runAsync(unincluded.refresh);
    await tester.pump();
  }

  Finder fileRow(String name) =>
      find.byKey(ValueKey('THProjectUnincludedFileRow|${pathOf(name)}'));

  Finder menuEntry(String key) =>
      find.byKey(ValueKey('THProjectTreeRowContextMenu$key'));

  Future<void> rightClick(WidgetTester tester, Finder finder) async {
    await tester.tap(finder, buttons: kSecondaryButton);
    await tester.pump();
    await tester.pump();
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

  THDataFileNode caveNode() =>
      locator.thProjectController.nodeByCanonicalPath(pathOf('cave.th'))!
          as THDataFileNode;

  testWidgets('the section lists the files not included, dimmed and italic, '
      'with a tooltip, and collapses', (WidgetTester tester) async {
    await openTree(tester);

    expect(find.text('Not included in the project (2)'), findsOneWidget);
    expect(fileRow('loose.th2'), findsOneWidget);
    expect(fileRow(p.join('sections', 'extra.th')), findsOneWidget);
    expect(find.text('sections/extra.th'), findsOneWidget);

    final Text label = tester.widget<Text>(find.text('loose.th2'));

    expect(label.style?.fontStyle, FontStyle.italic);
    expect(
      find.byTooltip(
        RegExp(
          "\nNot included in the project: Therion doesn't read this file\\.\$",
        ),
      ),
      findsNWidgets(2),
    );

    await tester.tap(
      find.byKey(const ValueKey('THProjectUnincludedHeaderRow')),
    );
    await tester.pump();

    expect(find.text('Not included in the project (2)'), findsOneWidget);
    expect(fileRow('loose.th2'), findsNothing);

    await tester.tap(
      find.byKey(const ValueKey('THProjectUnincludedHeaderRow')),
    );
    await tester.pump();

    expect(fileRow('loose.th2'), findsOneWidget);
  });

  testWidgets('no section when every file is included', (
    WidgetTester tester,
  ) async {
    File(project.pathOf('loose.th2')).deleteSync();
    Directory(project.pathOf('sections')).deleteSync(recursive: true);
    await openTree(tester);

    expect(
      find.byKey(const ValueKey('THProjectUnincludedHeaderRow')),
      findsNothing,
    );
  });

  testWidgets('the filter also filters the section', (
    WidgetTester tester,
  ) async {
    await openTree(tester);

    locator.thProjectTreeUIController.setFilterText('extra');
    await tester.pump();

    expect(fileRow(p.join('sections', 'extra.th')), findsOneWidget);
    expect(fileRow('loose.th2'), findsNothing);

    locator.thProjectTreeUIController.setFilterText('nothing-matches');
    await tester.pump();

    expect(
      find.byKey(const ValueKey('THProjectUnincludedHeaderRow')),
      findsNothing,
    );
  });

  testWidgets('tapping a .th2 row opens it, and it is not repeated under '
      'the open files outside the project', (WidgetTester tester) async {
    await openTree(tester);

    await tester.tap(fileRow('loose.th2'));
    await settle(tester);

    expect(
      locator.mpGeneralController.allOpenFiles,
      contains(pathOf('loose.th2')),
    );
    expect(
      find.byKey(const ValueKey('TH2OutsideProjectHeaderRow')),
      findsNothing,
    );
    expect(fileRow('loose.th2'), findsOneWidget);
    expect(
      find.byKey(
        ValueKey(
          'THProjectTreeNodeChevron|${unincludedFileRowId(pathOf('loose.th2'))}',
        ),
      ),
      findsOneWidget,
    );
    expect(
      locator.thProjectTreeUIController.isExpanded(
        unincludedFileRowId(pathOf('loose.th2')),
      ),
      isTrue,
    );
    expect(
      locator.thProjectController.activeSelectedNodeId,
      unincludedFileRowId(pathOf('loose.th2')),
    );
  });

  testWidgets('tapping a .th row only selects it', (WidgetTester tester) async {
    await openTree(tester);

    await tester.tap(fileRow(p.join('sections', 'extra.th')));
    await tester.pump();

    expect(
      locator.thProjectController.activeSelectedNodeId,
      unincludedFileRowId(pathOf(p.join('sections', 'extra.th'))),
    );
    expect(locator.mpGeneralController.allOpenFiles, isEmpty);
  });

  testWidgets('the + button includes the file at its default place and the '
      'row leaves the section', (WidgetTester tester) async {
    await openTree(tester);

    final TestGesture mouse = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
    );

    await mouse.addPointer(location: tester.getCenter(fileRow('loose.th2')));
    addTearDown(mouse.removePointer);
    await tester.pump();

    final Finder button = find.byKey(
      ValueKey('THProjectUnincludedIncludeButton|${pathOf('loose.th2')}'),
    );

    expect(button, findsOneWidget);
    expect(find.byTooltip('Include in cave.th'), findsOneWidget);

    await tester.tap(button);
    await settle(tester);

    expect(
      locator.thProjectController.nodeByCanonicalPath(pathOf('loose.th2')),
      isA<TH2FileNode>(),
    );
    expect(
      locator.thProjectController
          .textContentSnapshot(pathOf('cave.th'))
          .content,
      contains('input loose.th2'),
    );
    expect(fileRow('loose.th2'), findsNothing);
    expect(find.text('Not included in the project (1)'), findsOneWidget);
    expect(
      locator.thProjectController.activeSelectedNodeId,
      locator.thProjectController.nodeByCanonicalPath(pathOf('loose.th2'))!.id,
    );
  });

  testWidgets('the row menu names the default place and lists the others', (
    WidgetTester tester,
  ) async {
    await openTree(tester);

    final String rowId = unincludedFileRowId(pathOf('loose.th2'));

    await rightClick(tester, fileRow('loose.th2'));

    expect(find.text('Include in cave.th'), findsOneWidget);
    expect(menuEntry('IncludeIn|$rowId'), findsOneWidget);

    await tester.tap(menuEntry('IncludeIn|$rowId'));
    await tester.pump();

    final THProjectNode root = locator.thProjectController.projectRootNode!;
    final THProjectNode cave = caveNode();

    /// A .th2 file never goes into the configuration file.
    expect(menuEntry('IncludeIn|$rowId|${root.id}'), findsNothing);
    expect(menuEntry('IncludeIn|$rowId|${cave.id}'), findsOneWidget);
    expect(find.text('survey cave (cave.th)'), findsOneWidget);

    await tester.tap(menuEntry('IncludeIn|$rowId|${cave.id}'));
    await settle(tester);

    expect(
      locator.thProjectController
          .textContentSnapshot(pathOf('cave.th'))
          .content,
      contains('input loose.th2'),
    );
  });

  testWidgets('a .th file can go into the configuration file', (
    WidgetTester tester,
  ) async {
    await openTree(tester);

    final String rowId = unincludedFileRowId(
      pathOf(p.join('sections', 'extra.th')),
    );
    final THProjectNode root = locator.thProjectController.projectRootNode!;

    await rightClick(tester, fileRow(p.join('sections', 'extra.th')));
    await tester.tap(menuEntry('IncludeIn|$rowId'));
    await tester.pump();
    await tester.tap(menuEntry('IncludeIn|$rowId|${root.id}'));
    await settle(tester);

    expect(
      locator.thProjectController
          .textContentSnapshot(pathOf('thconfig'))
          .content,
      'source cave.th\nsource sections/extra.th\n',
    );
  });

  testWidgets('Include existing file submenus whose line would go into the '
      'configuration file list only .th files', (WidgetTester tester) async {
    await openTree(tester);

    final THProjectNode root = locator.thProjectController.projectRootNode!;

    await rightClick(
      tester,
      find.byKey(ValueKey('THProjectTreeNodeWidget|${root.id}')),
    );
    await tester.tap(menuEntry('IncludeExistingInside|${root.id}'));
    await tester.pump();

    expect(
      menuEntry(
        'IncludeExistingInside|${root.id}|'
        '${pathOf(p.join('sections', 'extra.th'))}',
      ),
      findsOneWidget,
    );
    expect(
      menuEntry('IncludeExistingInside|${root.id}|${pathOf('loose.th2')}'),
      findsNothing,
    );
  });

  testWidgets('a project row offers Include existing file submenus that '
      'include at their anchor', (WidgetTester tester) async {
    await openTree(tester);

    final THProjectNode a = th2NodeOf(project, 'a.th2');

    await rightClick(
      tester,
      find.byKey(ValueKey('THProjectTreeNodeWidget|${a.id}')),
    );

    expect(menuEntry('IncludeExistingBefore|${a.id}'), findsOneWidget);
    expect(menuEntry('IncludeExistingAfter|${a.id}'), findsOneWidget);
    expect(menuEntry('IncludeExistingInside|${a.id}'), findsNothing);

    await tester.tap(menuEntry('IncludeExistingAfter|${a.id}'));
    await tester.pump();
    await tester.tap(
      menuEntry('IncludeExistingAfter|${a.id}|${pathOf('loose.th2')}'),
    );
    await settle(tester);

    expect(
      locator.thProjectController
          .textContentSnapshot(pathOf('cave.th'))
          .content,
      'survey cave\n  input a.th2\n  input loose.th2\n  input b.th2\n'
      'endsurvey\n',
    );
  });

  testWidgets('More… appears past the limit and opens the list', (
    WidgetTester tester,
  ) async {
    for (int i = 0; i < mpProjectUnincludedMenuMaxItems; i++) {
      project.write('more$i.th2', '');
    }
    await openTree(tester);

    final THProjectNode cave = caveNode();

    await rightClick(
      tester,
      find.byKey(ValueKey('THProjectTreeNodeWidget|${cave.id}')),
    );
    await tester.tap(menuEntry('IncludeExistingInside|${cave.id}'));
    await tester.pump();
    await tester.ensureVisible(
      menuEntry('IncludeExistingInsideMore|${cave.id}'),
    );
    await tester.pump();
    await tester.tap(menuEntry('IncludeExistingInsideMore|${cave.id}'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Include existing file'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey<String>('MPUnincludedFilePickerFilter')),
      'extra',
    );
    await tester.pump();

    final Finder extra = find.byKey(
      ValueKey<String>(
        'MPUnincludedFilePicker|${pathOf(p.join('sections', 'extra.th'))}',
      ),
    );

    expect(extra, findsOneWidget);
    expect(
      find.byKey(
        ValueKey<String>('MPUnincludedFilePicker|${pathOf('loose.th2')}'),
      ),
      findsNothing,
    );

    await tester.tap(extra);
    await tester.pump();
    await tester.tap(
      find.byKey(const ValueKey<String>('MPUnincludedFilePickerInclude')),
    );
    await settle(tester);

    expect(
      locator.thProjectController
          .textContentSnapshot(pathOf('cave.th'))
          .content,
      contains('input sections/extra.th'),
    );
  });

  testWidgets('the list dialog includes every checked file, in list order, '
      'in one edit', (WidgetTester tester) async {
    await openTree(tester);

    final THProjectNode cave = caveNode();

    await rightClick(
      tester,
      find.byKey(ValueKey('THProjectTreeNodeWidget|${cave.id}')),
    );
    await tester.tap(menuEntry('IncludeExistingInside|${cave.id}'));
    await tester.pump();

    expect(find.text('Choose several…'), findsOneWidget);

    await tester.tap(menuEntry('IncludeExistingInsideMore|${cave.id}'));
    await tester.pump();
    await tester.pump();

    final Finder include = find.byKey(
      const ValueKey<String>('MPUnincludedFilePickerInclude'),
    );

    expect(tester.widget<ElevatedButton>(include).onPressed, isNull);

    await tester.tap(
      find.byKey(const ValueKey<String>('MPUnincludedFilePickerSelectAll')),
    );
    await tester.pump();

    expect(find.text('Include 2 files'), findsOneWidget);

    await tester.tap(include);
    await settle(tester);

    expect(
      locator.thProjectController
          .textContentSnapshot(pathOf('cave.th'))
          .content,
      'survey cave\n  input a.th2\n  input b.th2\n  input loose.th2\n'
      '  input sections/extra.th\nendsurvey\n',
    );
    expect(fileRow('loose.th2'), findsNothing);
    expect(fileRow(p.join('sections', 'extra.th')), findsNothing);
  });

  testWidgets('Ctrl+click adds rows to the selection and takes them out; '
      'neither opens a tab', (WidgetTester tester) async {
    await openTree(tester);

    final String loose = pathOf('loose.th2');
    final String extra = pathOf(p.join('sections', 'extra.th'));

    await tester.tap(fileRow(p.join('sections', 'extra.th')));
    await tester.pump();
    await tester.sendKeyDownEvent(MPShortcutTestAux.mainModifier);
    await tester.tap(fileRow('loose.th2'));
    await tester.sendKeyUpEvent(MPShortcutTestAux.mainModifier);
    await tester.pump();

    expect(
      unincluded.selectedPathsFor(
        locator.thProjectController.activeSelectedNodeId,
      ),
      <String>[loose, extra],
    );
    expect(locator.mpGeneralController.allOpenFiles, isEmpty);
    expect(
      tester.widget<Material>(fileRow(p.join('sections', 'extra.th'))).color,
      isNot(Colors.transparent),
    );

    await tester.sendKeyDownEvent(MPShortcutTestAux.mainModifier);
    await tester.tap(fileRow(p.join('sections', 'extra.th')));
    await tester.sendKeyUpEvent(MPShortcutTestAux.mainModifier);
    await tester.pump();

    expect(
      unincluded.selectedPathsFor(
        locator.thProjectController.activeSelectedNodeId,
      ),
      <String>[loose],
    );
    expect(
      tester.widget<Material>(fileRow(p.join('sections', 'extra.th'))).color,
      Colors.transparent,
    );
  });

  testWidgets('Shift+click selects a range; a plain click selects one row', (
    WidgetTester tester,
  ) async {
    project.write('middle.th2', '');
    await openTree(tester);

    await tester.tap(fileRow('loose.th2'));
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.tap(fileRow(p.join('sections', 'extra.th')));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();

    expect(
      unincluded.selectedPathsFor(
        locator.thProjectController.activeSelectedNodeId,
      ),
      <String>[
        pathOf('loose.th2'),
        pathOf('middle.th2'),
        pathOf(p.join('sections', 'extra.th')),
      ],
    );

    await tester.tap(fileRow('middle.th2'));
    await tester.pump();

    expect(
      unincluded.selectedPathsFor(
        locator.thProjectController.activeSelectedNodeId,
      ),
      <String>[pathOf('middle.th2')],
    );

    // A plain click on a .th2 row opens it: let its load finish.
    await settleTH2Loads(tester);
  });

  testWidgets('the + button of a selected row includes every selected file '
      'that shares its default place in one edit', (WidgetTester tester) async {
    await openTree(tester);

    await tester.tap(fileRow('loose.th2'));
    await tester.pump();
    await tester.sendKeyDownEvent(MPShortcutTestAux.mainModifier);
    await tester.tap(fileRow(p.join('sections', 'extra.th')));
    await tester.sendKeyUpEvent(MPShortcutTestAux.mainModifier);
    await tester.pump();

    expect(find.byTooltip('Include 2 files in cave.th'), findsNWidgets(2));

    await tester.tap(
      find.byKey(
        ValueKey('THProjectUnincludedIncludeButton|${pathOf('loose.th2')}'),
      ),
    );
    await settle(tester);

    expect(
      locator.thProjectController
          .textContentSnapshot(pathOf('cave.th'))
          .content,
      'survey cave\n  input a.th2\n  input b.th2\n  input loose.th2\n'
      '  input sections/extra.th\nendsurvey\n',
    );
    expect(
      find.byKey(const ValueKey('THProjectUnincludedHeaderRow')),
      findsNothing,
    );
    expect(
      locator.thProjectController.activeSelectedNodeId,
      locator.thProjectController
          .nodeByCanonicalPath(pathOf(p.join('sections', 'extra.th')))!
          .id,
    );
  });

  testWidgets('the menu of a selected row includes each selected file at its '
      'own default place when the places differ', (WidgetTester tester) async {
    project.write(
      'cave.th',
      'survey cave\n  input a.th2\n  input b.th2\n'
          '  input sections/inner.th\nendsurvey\n',
    );
    project.write(p.join('sections', 'inner.th'), 'survey inner\nendsurvey\n');
    project.write(p.join('sections', 'near.th2'), '');
    await openTree(tester);

    await tester.tap(fileRow('loose.th2'));
    await tester.pump();
    await tester.sendKeyDownEvent(MPShortcutTestAux.mainModifier);
    await tester.tap(fileRow(p.join('sections', 'near.th2')));
    await tester.sendKeyUpEvent(MPShortcutTestAux.mainModifier);
    await tester.pump();
    await rightClick(tester, fileRow(p.join('sections', 'near.th2')));

    expect(
      find.text('Include 2 files, each at its default place'),
      findsOneWidget,
    );

    await tester.tap(find.text('Include 2 files, each at its default place'));
    await settle(tester);

    expect(
      locator.thProjectController
          .textContentSnapshot(pathOf('cave.th'))
          .content,
      contains('input loose.th2'),
    );
    expect(
      locator.thProjectController
          .textContentSnapshot(pathOf(p.join('sections', 'inner.th')))
          .content,
      'survey inner\n  input near.th2\nendsurvey\n',
    );
    expect(fileRow('loose.th2'), findsNothing);
    expect(fileRow(p.join('sections', 'near.th2')), findsNothing);
  });

  testWidgets('Include in… of a selected row lists the places every '
      'selected file can go and includes them all there', (
    WidgetTester tester,
  ) async {
    await openTree(tester);

    final String rowId = unincludedFileRowId(
      pathOf(p.join('sections', 'extra.th')),
    );
    final THProjectNode root = locator.thProjectController.projectRootNode!;
    final THProjectNode cave = caveNode();

    await tester.tap(fileRow('loose.th2'));
    await tester.pump();
    await tester.sendKeyDownEvent(MPShortcutTestAux.mainModifier);
    await tester.tap(fileRow(p.join('sections', 'extra.th')));
    await tester.sendKeyUpEvent(MPShortcutTestAux.mainModifier);
    await tester.pump();
    await rightClick(tester, fileRow(p.join('sections', 'extra.th')));
    await tester.tap(menuEntry('IncludeIn|$rowId'));
    await tester.pump();

    /// The .th2 file of the selection never goes into the configuration
    /// file, so no file of it does.
    expect(menuEntry('IncludeIn|$rowId|${root.id}'), findsNothing);
    expect(find.text('Include 2 files in cave.th'), findsWidgets);

    await tester.tap(menuEntry('IncludeIn|$rowId|${cave.id}'));
    await settle(tester);

    expect(
      locator.thProjectController
          .textContentSnapshot(pathOf('cave.th'))
          .content,
      contains('  input loose.th2\n  input sections/extra.th\n'),
    );
  });

  testWidgets('the menu of a row outside the selection acts on that row '
      'only', (WidgetTester tester) async {
    project.write('other.th2', '');
    await openTree(tester);

    await tester.tap(fileRow('loose.th2'));
    await tester.pump();
    await tester.sendKeyDownEvent(MPShortcutTestAux.mainModifier);
    await tester.tap(fileRow('other.th2'));
    await tester.sendKeyUpEvent(MPShortcutTestAux.mainModifier);
    await tester.pump();
    await rightClick(tester, fileRow(p.join('sections', 'extra.th')));

    expect(find.text('Include in cave.th'), findsOneWidget);

    // A plain click on a .th2 row opens it: let its load finish.
    await settleTH2Loads(tester);
  });

  testWidgets('a drawing whose scrap ids are taken asks first; Cancel '
      'changes nothing', (WidgetTester tester) async {
    await openTree(tester);

    final String taken = THProjectNewFileAux.scrapIDsIn(pathOf('a.th2')).first;

    project.write('loose.th2', 'encoding UTF-8\nscrap $taken\nendscrap\n');

    await rightClick(tester, fileRow('loose.th2'));
    await tester.tap(find.text('Include in cave.th'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Scrap IDs already used'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey<String>('MPIncludeScrapClashCancel')),
    );
    await settle(tester);

    expect(locator.thProjectController.dirtyFilePaths, isEmpty);
    expect(fileRow('loose.th2'), findsOneWidget);
  });

  testWidgets('including a file deleted meanwhile says so and drops it', (
    WidgetTester tester,
  ) async {
    await openTree(tester);

    File(project.pathOf('loose.th2')).deleteSync();
    await rightClick(tester, fileRow('loose.th2'));
    await tester.tap(find.text('Include in cave.th'));
    await settle(tester);

    expect(messages, <String>['loose.th2 no longer exists.']);
    expect(fileRow('loose.th2'), findsNothing);
  });

  testWidgets('the truncated row shows when the scan stopped early', (
    WidgetTester tester,
  ) async {
    unincluded.scanner = (String folder) async =>
        THProjectUnincludedFilesAux.scanSync(folder, maxEntries: 1);
    await openTree(tester);

    expect(
      find.byKey(const ValueKey('THProjectUnincludedTruncatedRow')),
      findsOneWidget,
    );
    expect(find.text('Not every folder was searched'), findsOneWidget);
  });

  testWidgets('the heading menu refreshes the list', (
    WidgetTester tester,
  ) async {
    await openTree(tester);

    project.write('late.th2', '');
    await rightClick(
      tester,
      find.byKey(const ValueKey('THProjectUnincludedHeaderRow')),
    );
    await tester.tap(find.byKey(const ValueKey('THProjectUnincludedRefresh')));
    await settle(tester);

    expect(fileRow('late.th2'), findsOneWidget);
    expect(find.text('Not included in the project (3)'), findsOneWidget);
  });
}
