// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/elements/th_project/th_file_rename_result.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/widgets/mp_project_undo_dialog.dart';
import 'package:mapiah/src/widgets/mp_workspace_window_widget.dart';
import 'package:mapiah/src/widgets/th_project_tree_node_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

const ValueKey<String> _all = ValueKey<String>('MPProjectUndoDialogAll');

const ValueKey<String> _onlyHere = ValueKey<String>(
  'MPProjectUndoDialogOnlyHere',
);

/// Ctrl+Z and Ctrl+Shift+Z in the project tree, for the last project command
/// (`docs/plans/2026-12-26-project-undo.md`).
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final THProjectController project = locator.thProjectController;
  late Directory directory;

  String inTemp(String name) => THProjectPathResolver.canonicalize(
    p.absolute(p.join(directory.path, name)),
  );

  bool exists(String name) => File(inTemp(name)).existsSync();

  setUp(() async {
    await TH2TextModeTestAux.setUp();
    directory = TH2TextModeTestAux.tempDirectory();
  });

  tearDown(() async {
    await locator.thProjectUnincludedFilesController.scansFinished();
    project.closeProject();
    locator.mpGeneralController.reset();
    locator.mpRecentProjectsController.clear();
  });

  Future<void> settle(WidgetTester tester) async {
    for (int i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  /// Opens a project whose root file was renamed from `thconfig` to `one`,
  /// with the tab of `cave.th` when [hasTab].
  Future<THTextEditorController?> open(
    WidgetTester tester, {
    bool hasTab = true,
  }) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final MPWorkspaceWindowController window =
        locator.mpGeneralController.mainWindow;
    THTextEditorController? tab;

    File(inTemp('thconfig')).writeAsStringSync('source cave.th\n');
    File(inTemp('cave.th')).writeAsStringSync('survey cave\nendsurvey\n');
    await tester.runAsync(() async {
      await project.openProject(inTemp('thconfig'));
      if (hasTab) {
        tab = locator.mpGeneralController.getTextEditorController(
          inTemp('cave.th'),
        );
        await tab!.loadFile(inTemp('cave.th'));
        locator.mpGeneralController.addFileTab(
          inTemp('cave.th'),
          window: window,
        );
      }
      expect(
        (await project.renameProjectFile(
          filePath: inTemp('thconfig'),
          newName: 'one',
        )).status,
        THFileRenameStatus.renamed,
      );
    });
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: locator.mpGeneralController.navigatorKeyForFile(
          inTemp('one'),
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: MPWorkspaceWindowWidget(window: window),
      ),
    );
    await settle(tester);

    return tab;
  }

  /// Ctrl+Z, or Ctrl+Shift+Z.
  Future<void> pressZ(WidgetTester tester, {bool redo = false}) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    if (redo) {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
    if (redo) {
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    }
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await settle(tester);
  }

  bool isTreeFocused() =>
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<THProjectTreeNodeWidget>() !=
      null;

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(
      const Duration(milliseconds: 3 * mpTextEditorReparseDebounceMilliseconds),
    );
  }

  final TargetPlatformVariant linux = TargetPlatformVariant.only(
    TargetPlatform.linux,
  );

  testWidgets('with the focus in the tree: asks, undoes and redoes, and the '
      'focus stays', (WidgetTester tester) async {
    await open(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.f6);
    await tester.pump();
    expect(isTreeFocused(), isTrue);

    await pressZ(tester);
    expect(
      find.text('one is renamed to thconfig on disk at once.'),
      findsOneWidget,
    );
    expect(find.byKey(_onlyHere), findsNothing);
    await tester.tap(find.byKey(_all));
    await settle(tester);
    expect(exists('thconfig'), isTrue);
    expect(exists('one'), isFalse);
    expect(isTreeFocused(), isTrue);

    await pressZ(tester, redo: true);
    await tester.tap(find.byKey(_all));
    await settle(tester);
    expect(exists('one'), isTrue);
    expect(project.rootConfigPath, inTemp('one'));
    await close(tester);
  }, variant: linux);

  testWidgets('with the focus in a text, or in the filter of the tree, the '
      'project is not undone', (WidgetTester tester) async {
    final THTextEditorController tab = (await open(tester))!;

    tab.textFieldFocusNode.requestFocus();
    await tester.pump();
    await pressZ(tester);
    expect(find.byType(MPProjectUndoDialog), findsNothing);

    await tester.tap(find.byKey(const ValueKey('THProjectTreeSearchField')));
    await tester.pump();
    await pressZ(tester);
    expect(find.byType(MPProjectUndoDialog), findsNothing);
    expect(exists('one'), isTrue);
    await close(tester);
  }, variant: linux);

  testWidgets('works with no file open', (WidgetTester tester) async {
    await open(tester, hasTab: false);
    await pressZ(tester);
    expect(find.byType(MPProjectUndoDialog), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);
    expect(find.byType(MPProjectUndoDialog), findsNothing);
    expect(exists('one'), isTrue);
    await close(tester);
  }, variant: linux);

  testWidgets('says why it can not be undone', (WidgetTester tester) async {
    await open(tester, hasTab: false);
    File(inTemp('thconfig')).writeAsStringSync('# another\n');
    await pressZ(tester);
    expect(find.byType(MPProjectUndoDialog), findsNothing);
    expect(find.textContaining("one couldn't be renamed"), findsOneWidget);
    await close(tester);
  }, variant: linux);

  testWidgets('the menu bar of macOS follows the focus', (
    WidgetTester tester,
  ) async {
    final MPWorkspaceWindowController window =
        locator.mpGeneralController.mainWindow;
    final THTextEditorController tab = (await open(tester))!;

    tab.textFieldFocusNode.requestFocus();
    await tester.pump();
    expect(window.commandAction?.call(MPShortcut.undo), isNull);

    await tester.sendKeyEvent(LogicalKeyboardKey.f6);
    await tester.pump();
    expect(window.commandAction?.call(MPShortcut.redo), isNull);
    window.commandAction!.call(MPShortcut.undo)!();
    await settle(tester);
    expect(find.byType(MPProjectUndoDialog), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);
    await close(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
