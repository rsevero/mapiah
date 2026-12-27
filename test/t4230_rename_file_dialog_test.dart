// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/auxiliary/mp_therion_runner.dart';
import 'package:mapiah/src/auxiliary/mp_version_check_aux.dart';
import 'package:mapiah/src/controllers/mp_menu_bar_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_project_undo_result.dart';
import 'package:mapiah/src/elements/th_project/th_missing_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/widgets/mp_rename_file_dialog_widget.dart';
import 'package:material_ui/material_ui.dart';

import 'mp_shortcut_test_aux.dart';
import 'th2_element_tree_test_aux.dart';
import 'th_test_aux.dart';

const String _cave =
    'survey cave\n'
    '  input a.th2\n'
    '  input b.th2\n'
    '  input missing.th\n'
    'endsurvey\n';

/// _Rename file…_, step 6 (`docs/plans/2026-12-27-rename-project-file.md`):
/// the dialog and its entry points.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final THProjectController controller = locator.thProjectController;
  late TH2TreeTestProject project;

  setUp(() async {
    locator.appLocalizations = AppLocalizationsEn();
    await locator.mpSettingsController.initialized;
    MPTextToUser.initialize();

    /// The check for updates fails in tests, and its dialog would cover the
    /// window.
    await claimUpdateCheck(
      prefs: locator.mpSettingsController.prefs,
      now: DateTime.now().toUtc(),
      ignorePause: true,
    );
    controller.closeProject();
    locator.mpGeneralController.reset();
    locator.thProjectTreeUIController.setFilterText('');
    locator.thProjectTreeUIController.expandedNodeIds.clear();
    locator.mpGeneralController.mainWindow.setSidebarCollapsed(false);
    project = TH2TreeTestProject.create();
    project.write('cave.th', _cave);
  });

  tearDown(() {
    MPTherionRunner.runningCountForTesting = 0;
    controller.closeProject();
    locator.mpGeneralController.reset();
    project.delete();
  });

  String pathOf(String name) =>
      THProjectPathResolver.canonicalize(project.pathOf(name));

  bool exists(String name) => File(project.pathOf(name)).existsSync();

  THProjectNode nodeOf(String name) =>
      controller.nodeByCanonicalPath(pathOf(name))!;

  T findNode<T extends THProjectNode>() =>
      controller.projectRootNode!.withDescendants().whereType<T>().first;

  Finder part(String name) =>
      find.byKey(ValueKey<String>('MPRenameFileDialog$name'));

  Finder entry(THProjectNode node) =>
      find.byKey(ValueKey('THProjectTreeRowContextMenuRenameFile|${node.id}'));

  TextField field(WidgetTester tester) =>
      tester.widget<TextField>(part('NewName'));

  bool canRename(WidgetTester tester) =>
      tester.widget<ButtonStyleButton>(part('Rename')).onPressed != null;

  Future<void> open(
    WidgetTester tester, {
    GlobalKey<NavigatorState>? navigatorKey,
  }) async {
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildTH2TreeTestApp(navigatorKey: navigatorKey));
    await openTH2TreeProject(tester, project);
    for (final THProjectNode node
        in controller.projectRootNode!.withDescendants()) {
      locator.thProjectTreeUIController.expand(node.id);
    }
    await settleTH2Loads(tester);
    await tester.pumpAndSettle();
  }

  Future<void> openMenu(WidgetTester tester, THProjectNode node) async {
    await tester.tap(
      find.byKey(ValueKey('THProjectTreeNodeWidget|${node.id}')).first,
      buttons: kSecondaryButton,
    );
    await tester.pumpAndSettle();
  }

  Future<void> openDialog(WidgetTester tester, String name) async {
    final THProjectNode node = nodeOf(name);

    await openMenu(tester, node);
    await tester.tap(entry(node));
    await tester.pumpAndSettle();
    expect(part('NewName'), findsOneWidget);
  }

  Future<void> type(WidgetTester tester, String name) async {
    await tester.enterText(part('NewName'), name);
    await tester.pumpAndSettle();
  }

  testWidgets('on configuration, .th and .th2 rows only', (
    WidgetTester tester,
  ) async {
    await open(tester);

    for (final (THProjectNode node, Matcher matcher)
        in <(THProjectNode, Matcher)>[
          (controller.projectRootNode!, findsOneWidget),
          (nodeOf('cave.th'), findsOneWidget),
          (nodeOf('a.th2'), findsOneWidget),
          (findNode<THSurveyNode>(), findsNothing),
          (findNode<THMissingFileNode>(), findsNothing),
        ]) {
      await openMenu(tester, node);
      expect(entry(node), matcher, reason: node.id);
      await tester.tapAt(const Offset(1500, 1100));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('lists the changes, and Enter renames', (
    WidgetTester tester,
  ) async {
    await open(tester);
    await openDialog(tester, 'a.th2');
    expect(find.text('Rename a.th2'), findsOneWidget);
    expect(field(tester).controller!.text, 'a');
    expect(
      field(tester).controller!.selection,
      const TextSelection(baseOffset: 0, extentOffset: 1),
    );
    expect(field(tester).decoration!.suffixText, '.th2');
    expect(field(tester).decoration!.errorText, isNull);
    expect(canRename(tester), isFalse);
    expect(part('Preview'), findsNothing);

    await type(tester, 'new');
    expect(
      find.text('a.th2 is renamed to new.th2 on disk at once.'),
      findsOneWidget,
    );
    expect(find.text('1 change:'), findsOneWidget);
    expect(find.text('cave.th:2  input new.th2'), findsOneWidget);
    expect(find.textContaining('stay unsaved'), findsOneWidget);
    expect(exists('a.th2'), isTrue);

    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settleTH2Tree(tester, until: () => exists('new.th2'));
    await settleTH2Tree(
      tester,
      until: () => find.byType(MPRenameFileDialogWidget).evaluate().isEmpty,
    );
    await tester.pumpAndSettle();
    expect(find.byType(MPRenameFileDialogWidget), findsNothing);
    expect(exists('a.th2'), isFalse);
    expect(controller.dirtyFilePaths, <String>{pathOf('cave.th')});
    expect(File(project.pathOf('cave.th')).readAsStringSync(), _cave);
  });

  testWidgets('the root file: its whole name, and no lines', (
    WidgetTester tester,
  ) async {
    await open(tester);
    await openDialog(tester, 'thconfig');
    expect(field(tester).decoration!.suffixText, isEmpty);
    await type(tester, 'cave.thconfig');
    expect(part('Preview'), findsOneWidget);
    expect(find.textContaining('change:'), findsNothing);
    expect(find.textContaining('stay unsaved'), findsNothing);
    await tester.tap(part('Rename'));
    await settleTH2Tree(
      tester,
      until: () => find.byType(MPRenameFileDialogWidget).evaluate().isEmpty,
    );
    await tester.pumpAndSettle();
    expect(controller.rootConfigPath, pathOf('cave.thconfig'));
  });

  testWidgets('says why a name is refused', (WidgetTester tester) async {
    await open(tester);
    await openDialog(tester, 'a.th2');

    for (final (String name, String error) in <(String, String)>[
      ('', 'Type a name.'),
      ('b', 'This folder, or the project, already has'),
      ('x/y', "A file can't have this name."),
      ('a', "This is already the file's name."),
    ]) {
      await type(tester, name);
      expect(
        field(tester).decoration!.errorText,
        startsWith(error),
        reason: name,
      );
      expect(canRename(tester), isFalse, reason: name);
      expect(part('Preview'), findsNothing, reason: name);
    }
    await type(tester, 'c');
    expect(field(tester).decoration!.errorText, isNull);
    expect(canRename(tester), isTrue);
  });

  testWidgets('a name taken after it was typed is refused, with the reason', (
    WidgetTester tester,
  ) async {
    await open(tester);
    await openDialog(tester, 'a.th2');
    await type(tester, 'c');
    project.write('c.th2', '# another\n');
    await tester.tap(part('Rename'));
    await tester.pumpAndSettle();
    expect(field(tester).decoration!.errorText, startsWith('This folder'));
    expect(canRename(tester), isFalse);
    expect(File(project.pathOf('c.th2')).readAsStringSync(), '# another\n');
  });

  testWidgets('not while Therion is running, nor its undo', (
    WidgetTester tester,
  ) async {
    await open(tester);
    await openDialog(tester, 'a.th2');
    await type(tester, 'c');
    MPTherionRunner.runningCountForTesting = 1;
    await tester.tap(part('Rename'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(part('Error')).data,
      contains('Therion is running'),
    );
    expect(exists('a.th2'), isTrue);

    MPTherionRunner.runningCountForTesting = 0;
    await tester.tap(part('Rename'));
    await settleTH2Tree(tester, until: () => exists('c.th2'));
    await settleTH2Tree(tester, until: () => !controller.isParsing);
    await tester.pumpAndSettle();
    MPTherionRunner.runningCountForTesting = 1;

    final THProjectUndoResult undone = (await tester.runAsync(
      () => controller.undoProjectCommand(
        controller.nextUndoGroup(redo: false)!,
        redo: false,
      ),
    ))!;

    expect(undone.status, THProjectUndoStatus.notNow);
    expect(exists('c.th2'), isTrue);
  });

  /// Presses the keys of _Rename file…_, twice before the next frame.
  Future<void> pressKeys(WidgetTester tester) async {
    final List<LogicalKeyboardKey> modifiers = <LogicalKeyboardKey>[
      MPShortcutTestAux.mainModifier,
      LogicalKeyboardKey.shiftLeft,
    ];

    for (final LogicalKeyboardKey modifier in modifiers) {
      await tester.sendKeyDownEvent(modifier);
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
    for (final LogicalKeyboardKey modifier in modifiers.reversed) {
      await tester.sendKeyUpEvent(modifier);
    }
    await tester.pumpAndSettle();
  }

  testWidgets('its keys rename the file of the active tab, if it is of the '
      'project', (WidgetTester tester) async {
    await open(tester);
    await pressKeys(tester);
    expect(part('NewName'), findsNothing, reason: 'no tab');

    project.write('outside.th2', th2TreeValidContents);
    locator.mpGeneralController.addFileTab(pathOf('outside.th2'));
    await settleTH2Loads(tester);
    await tester.pumpAndSettle();
    await pressKeys(tester);
    expect(part('NewName'), findsNothing, reason: 'not of the project');

    locator.mpGeneralController.addFileTab(pathOf('b.th2'));
    await settleTH2Loads(tester);
    await tester.pumpAndSettle();
    await pressKeys(tester);
    expect(find.text('Rename b.th2'), findsOneWidget);
    await tester.tap(part('Cancel'));
    await tester.pumpAndSettle();

    /// From the text of a file, which stays as it is.
    await tester.runAsync(
      () => locator.mpGeneralController
          .getTextEditorController(pathOf('cave.th'))
          .loadFile(pathOf('cave.th')),
    );
    locator.mpGeneralController.addFileTab(pathOf('cave.th'));
    await tester.pumpAndSettle();
    await tester.showKeyboard(find.byType(EditableText).last);
    await tester.pumpAndSettle();
    await pressKeys(tester);
    expect(find.text('Rename cave.th'), findsOneWidget);
    await tester.tap(part('Cancel'));
    await tester.pumpAndSettle();
    expect(
      locator.mpGeneralController
          .getTextEditorController(pathOf('cave.th'))
          .content,
      _cave,
    );
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('its keys also work in a project opened from a .th file', (
    WidgetTester tester,
  ) async {
    await open(tester);
    await tester.runAsync(() => controller.openProject(pathOf('cave.th')));
    locator.mpGeneralController.addFileTab(pathOf('b.th2'));
    await settleTH2Loads(tester);
    await tester.pumpAndSettle();
    await pressKeys(tester);
    expect(find.text('Rename b.th2'), findsOneWidget);
    await tester.tap(part('Cancel'));
    await tester.pumpAndSettle();
  });

  testWidgets('the project tree shows its keys for the file of the active '
      'tab only', (WidgetTester tester) async {
    await open(tester);
    locator.mpGeneralController.addFileTab(pathOf('b.th2'));
    await settleTH2Loads(tester);
    await tester.pumpAndSettle();

    for (final (String name, Matcher matcher) in <(String, Matcher)>[
      ('b.th2', findsOneWidget),
      ('a.th2', findsNothing),
    ]) {
      await openMenu(tester, nodeOf(name));
      expect(entry(nodeOf(name)), findsOneWidget);
      expect(find.text(MPShortcut.renameFile.label), matcher, reason: name);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
    }
  });

  testWidgets('the menu bar of macOS renames the file of the active tab', (
    WidgetTester tester,
  ) async {
    PlatformMenuItem item() => MPMenuBarController()
        .buildMenus()
        .whereType<PlatformMenu>()
        .singleWhere((PlatformMenu menu) => menu.label == 'Project')
        .menus
        .expand((PlatformMenuItem group) => group.members)
        .singleWhere((PlatformMenuItem item) => item.label == 'Rename file…');

    /// The menus act on the window, found by its key.
    await open(
      tester,
      navigatorKey: locator.mpGeneralController.mainWindow.navigatorKey,
    );
    expect(item().onSelected, isNull, reason: 'no tab');
    expect(
      item().shortcut,
      isA<SingleActivator>()
          .having(
            (SingleActivator a) => a.trigger,
            'key',
            LogicalKeyboardKey.keyN,
          )
          .having((SingleActivator a) => a.meta, 'meta', isTrue)
          .having((SingleActivator a) => a.shift, 'shift', isTrue),
    );

    project.write('outside.th2', th2TreeValidContents);
    locator.mpGeneralController.addFileTab(pathOf('outside.th2'));
    await settleTH2Loads(tester);
    await tester.pumpAndSettle();
    expect(item().onSelected, isNull, reason: 'not of the project');

    locator.mpGeneralController.addFileTab(pathOf('b.th2'));
    await settleTH2Loads(tester);
    await tester.pumpAndSettle();
    item().onSelected!();
    await tester.pumpAndSettle();
    expect(find.text('Rename b.th2'), findsOneWidget);
    expect(item().onSelected, isNull, reason: 'a dialog is open');
    await tester.tap(part('Cancel'));
    await tester.pumpAndSettle();
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
