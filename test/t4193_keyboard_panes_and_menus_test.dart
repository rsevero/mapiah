// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/controllers/types/mp_window_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/widgets/mp_workspace_window_widget.dart';
import 'package:mapiah/src/widgets/th_project_tree_node_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th2_file_tabs_page_test_aux.dart';
import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

/// F6, F10 and the keys of the right-click menu.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();

  setUp(() async {
    await TH2TextModeTestAux.setUp();
  });

  tearDown(() {
    locator.thProjectController.closeProject();
    locator.mpGeneralController.reset();
  });

  void setView(WidgetTester tester) {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  /// Opens a project with a survey file, open in a tab, and returns the
  /// file's controller.
  Future<THTextEditorController> pumpProject(WidgetTester tester) async {
    setView(tester);

    final Directory directory = TH2TextModeTestAux.tempDirectory();
    final String configPath = p.join(directory.path, 'cave.thconfig');
    final String surveyPath = THProjectPathResolver.canonicalize(
      p.join(directory.path, 'cave.th'),
    );
    final MPWorkspaceWindowController window =
        locator.mpGeneralController.mainWindow;

    File(configPath).writeAsStringSync('source cave.th\n');
    File(surveyPath).writeAsStringSync('survey cave\nendsurvey\n');
    await tester.runAsync(
      () => locator.thProjectController.openProject(configPath),
    );

    final THTextEditorController controller = locator.mpGeneralController
        .getTextEditorController(surveyPath);

    await tester.runAsync(() => controller.loadFile(surveyPath));
    locator.mpGeneralController.addFileTab(surveyPath, window: window);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: MPWorkspaceWindowWidget(window: window),
      ),
    );
    await tester.pumpAndSettle();
    controller.textFieldFocusNode.requestFocus();
    await tester.pumpAndSettle();

    return controller;
  }

  Future<void> press(
    WidgetTester tester,
    LogicalKeyboardKey key, {
    LogicalKeyboardKey? modifier,
  }) async {
    if (modifier != null) {
      await tester.sendKeyDownEvent(modifier);
    }
    await tester.sendKeyEvent(key);
    if (modifier != null) {
      await tester.sendKeyUpEvent(modifier);
    }
    await tester.pumpAndSettle();
  }

  Future<void> pressContextMenu(WidgetTester tester) =>
      defaultTargetPlatform == TargetPlatform.macOS
      ? press(
          tester,
          LogicalKeyboardKey.enter,
          modifier: LogicalKeyboardKey.controlLeft,
        )
      : press(
          tester,
          LogicalKeyboardKey.f10,
          modifier: LogicalKeyboardKey.shiftLeft,
        );

  THProjectTreeNodeWidget? focusedRow() => FocusManager
      .instance
      .primaryFocus
      ?.context
      ?.findAncestorWidgetOfExactType<THProjectTreeNodeWidget>();

  testWidgets(
    'F6 goes between the text and the tree, whose rows the arrows choose',
    (WidgetTester tester) async {
      final THTextEditorController controller = await pumpProject(tester);

      await press(tester, LogicalKeyboardKey.f6);
      expect(focusedRow(), isNotNull);

      final String firstRow = focusedRow()!.node.id;

      await press(tester, LogicalKeyboardKey.arrowUp);
      await press(tester, LogicalKeyboardKey.f6);
      expect(controller.textFieldFocusNode.hasFocus, isTrue);

      /// The tree remembers its row.
      await press(
        tester,
        LogicalKeyboardKey.f6,
        modifier: LogicalKeyboardKey.shiftLeft,
      );
      expect(focusedRow(), isNotNull);
      expect(focusedRow()!.node.id, isNot(firstRow));
    },
    variant: TargetPlatformVariant.desktop(),
  );

  testWidgets(
    'the menu of a row opens with its first item focused, and gives the '
    'focus back',
    (WidgetTester tester) async {
      await pumpProject(tester);
      await press(tester, LogicalKeyboardKey.f6);

      final String row = focusedRow()!.node.id;

      await pressContextMenu(tester);
      expect(find.byType(SubmenuButton), findsWidgets);
      expect(
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<SubmenuButton>(),
        isNotNull,
      );

      await press(tester, LogicalKeyboardKey.escape);
      expect(find.byType(SubmenuButton), findsNothing);
      expect(focusedRow()?.node.id, row);
    },
    variant: TargetPlatformVariant.desktop(),
  );

  testWidgets('the menu of a text works with the keyboard', (
    WidgetTester tester,
  ) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async => call.method == 'Clipboard.hasStrings'
          ? <String, dynamic>{'value': true}
          : null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    final THTextEditorController controller = await pumpProject(tester);
    final EditableTextState field = tester.state<EditableTextState>(
      find.descendant(
        of: find.byKey(const ValueKey('THTextEditorWidget|TextField')),
        matching: find.byType(EditableText),
      ),
    );

    field.userUpdateTextEditingValue(
      field.textEditingValue.copyWith(
        selection: const TextSelection(baseOffset: 0, extentOffset: 6),
      ),
      SelectionChangedCause.keyboard,
    );
    await tester.pumpAndSettle();
    await pressContextMenu(tester);
    expect(find.text('Toggle comment'), findsOneWidget);

    /// The first item is Cut.
    await press(tester, LogicalKeyboardKey.enter);
    expect(controller.content, ' cave\nendsurvey\n');
    expect(controller.textFieldFocusNode.hasFocus, isTrue);

    /// The project reads the edited text again after a while.
    await tester.pump(
      const Duration(
        milliseconds:
            mpTextEditorReparseDebounceMilliseconds +
            mpProjectReparseDebounceMilliseconds,
      ),
    );
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('F10 opens the main menu, but not on macOS', (
    WidgetTester tester,
  ) async {
    await pumpProject(tester);
    await press(tester, LogicalKeyboardKey.f10);

    expect(
      find.byWidgetPredicate((Widget widget) => widget is PopupMenuItem),
      defaultTargetPlatform == TargetPlatform.macOS
          ? findsNothing
          : findsWidgets,
    );
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('F6 reaches the option window that the keys opened', (
    WidgetTester tester,
  ) async {
    setView(tester);

    final TH2FileEditController controller = locator.mpGeneralController
        .getTH2FileEditController(
          filename: THTestAux.testPath('2025-10-07-002-point.th2'),
        );

    await tester.runAsync(controller.load);
    await tester.pumpWidget(
      buildTH2FileTabsPageTestApp(th2FileEditController: controller),
    );
    await tester.pumpAndSettle();
    controller.th2FileFocusNode.requestFocus();
    await tester.pumpAndSettle();

    await pressContextMenu(tester);
    expect(
      controller.overlayWindowController.getIsOverlayWindowShown(
        MPWindowType.defaultOptions,
      ),
      isTrue,
    );

    final FocusNode pane =
        controller.overlayWindowController.paneFocusNodes.single;

    expect(pane.hasFocus, isFalse);
    await press(tester, LogicalKeyboardKey.f6);
    expect(pane.hasFocus, isTrue);

    /// From the option window, back to the drawing.
    await press(
      tester,
      LogicalKeyboardKey.f6,
      modifier: LogicalKeyboardKey.shiftLeft,
    );
    expect(controller.th2FileFocusNode.hasPrimaryFocus, isTrue);

    await press(tester, LogicalKeyboardKey.f6);
    await press(tester, LogicalKeyboardKey.escape);
    expect(controller.overlayWindowController.paneFocusNodes, isEmpty);
    expect(controller.th2FileFocusNode.hasPrimaryFocus, isTrue);
  }, variant: TargetPlatformVariant.desktop());
}
