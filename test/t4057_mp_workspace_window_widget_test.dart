// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'mp_shortcut_test_aux.dart';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/commands/mp_command.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/mp_window_type.dart';
import 'package:mapiah/src/elements/parts/th_position_part.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/widgets/mp_workspace_window_scope.dart';
import 'package:mapiah/src/widgets/mp_workspace_window_widget.dart';
import 'package:mapiah/src/widgets/th_project_tree_resize_divider_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _FakePathProviderPlatform extends PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async {
    return '/tmp';
  }
}

const String _th2 =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 1 1 station -id p1\n'
    'endscrap\n';

/// Detachable file tabs, phase 1, step 4
/// (`docs/plans/2026-12-09-detachable-tabs-phase1-per-window-tab-model.md`):
/// `MPWorkspaceWindowWidget` shows and acts on its own window, with a second
/// window created directly in the model.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = _FakePathProviderPlatform();

  final MPLocator mpLocator = MPLocator();
  final MPGeneralController general = mpLocator.mpGeneralController;

  late Directory tempDir;
  late MPWorkspaceWindowController main;
  late MPWorkspaceWindowController second;

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    general.reset();
    mpLocator.thProjectController.closeProject();
    await mpLocator.mpSettingsController.initialized;
    mpLocator.mpSettingsController.setBool(
      MPSettingID.Main_TelemetryConsent,
      false,
    );
    tempDir = Directory.systemTemp.createTempSync('mapiah_t4057_');
    main = general.mainWindow;
    second = general.addWorkspaceWindow();
  });

  tearDown(() {
    general.reset();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  String write(String name, String contents) {
    final String path = p.join(tempDir.path, name);

    File(path).writeAsStringSync(contents);

    return THProjectPathResolver.canonicalize(p.absolute(path));
  }

  /// A text file with a registered editor controller, not opened.
  String textFile(String name) {
    final String path = write(name, 'survey ${p.basename(name)}\nendsurvey\n');

    general.getTextEditorController(path);

    return path;
  }

  /// A loaded `.th2` file with an unsaved edit, not opened.
  Future<TH2FileEditController> editedTH2(
    WidgetTester tester,
    String name,
  ) async {
    final String path = write(name, _th2);
    final TH2FileEditController controller = general.getTH2FileEditController(
      filename: path,
    );

    await tester.runAsync(() async {
      await controller.load();
    });

    final int scrapMPID = controller.th2File.getScraps().first.mpID;

    controller.setActiveScrap(scrapMPID);
    controller.execute(
      MPAddPointCommand(
        newPoint: THPoint.pointTypeFromString(
          parentMPID: scrapMPID,
          pointTypeString: 'station',
          position: THPositionPart(coordinates: const Offset(5, 5)),
        ),
        posCommand: null,
      ),
    );

    return controller;
  }

  Future<void> pumpWindow(
    WidgetTester tester,
    MPWorkspaceWindowController window,
  ) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: MPWorkspaceWindowWidget(window: window),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// The window widget focuses a tab after the frame that follows the
  /// request.
  Future<void> pumpFocus(WidgetTester tester) async {
    await tester.pump();
    await tester.pump();
  }

  FocusNode textFocus(String path) =>
      general.getTextEditorControllerIfExists(path)!.textFieldFocusNode;

  testWidgets('shows only its own window\'s tabs, and gives its sidebar its '
      'window', (WidgetTester tester) async {
    general.addFileTab(textFile('alpha.th'), window: main);
    general.addFileTab(textFile('beta.th'), window: second);

    await pumpWindow(tester, second);

    expect(find.text('beta'), findsOneWidget);
    expect(find.text('alpha'), findsNothing);
    expect(
      MPWorkspaceWindowScope.of(
        tester.element(find.byType(THProjectTreeResizeDividerWidget)),
      ),
      same(second),
    );
  });

  testWidgets('a wide sidebar gives way in a narrow window, and widens again '
      'with it', (WidgetTester tester) async {
    double shownSidebarWidth() =>
        tester.getTopLeft(find.byType(THProjectTreeResizeDividerWidget)).dx;

    general.addFileTab(textFile('alpha.th'), window: second);
    second.setSidebarWidth(mpProjectTreeSidebarMaxWidth);
    await pumpWindow(tester, second);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    tester.view.physicalSize = const Size(1200, 700);
    await tester.pumpAndSettle();

    expect(shownSidebarWidth(), mpProjectTreeSidebarMaxWidth);

    tester.view.physicalSize = const Size(600, 700);
    await tester.pumpAndSettle();

    expect(
      shownSidebarWidth(),
      600 -
          mpProjectTreeMinimumWorkspaceWidth -
          mpProjectTreeResizeDividerWidth,
    );
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(1200, 700);
    await tester.pumpAndSettle();

    expect(shownSidebarWidth(), mpProjectTreeSidebarMaxWidth);
  });

  testWidgets('Ctrl+S saves its own active tab, not the main window\'s', (
    WidgetTester tester,
  ) async {
    final TH2FileEditController inMain = await editedTH2(tester, 'a.th2');
    final TH2FileEditController inSecond = await editedTH2(tester, 'b.th2');

    general.addFileTab(inMain.filename, window: main);
    general.addFileTab(inSecond.filename, window: second);

    await pumpWindow(tester, second);
    await pumpFocus(tester);

    await tester.sendKeyDownEvent(MPShortcutTestAux.mainModifier);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
    await tester.sendKeyUpEvent(MPShortcutTestAux.mainModifier);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();

    expect(inSecond.hasUnsavedChanges, isFalse);
    expect(inMain.hasUnsavedChanges, isTrue);
  });

  testWidgets('Ctrl+Shift+E saves every file with unsaved changes, not only '
      'the active tab', (WidgetTester tester) async {
    final TH2FileEditController first = await editedTH2(tester, 'a.th2');
    final TH2FileEditController second = await editedTH2(tester, 'b.th2');

    general.addFileTab(first.filename, window: main);
    general.addFileTab(second.filename, window: main);

    await pumpWindow(tester, main);
    await pumpFocus(tester);

    expect(
      find.byKey(const ValueKey<String>('MPWorkspaceWindowSaveAllButton')),
      findsOneWidget,
    );

    await tester.sendKeyDownEvent(MPShortcutTestAux.mainModifier);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyE);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
    await tester.sendKeyUpEvent(MPShortcutTestAux.mainModifier);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();

    expect(first.hasUnsavedChanges, isFalse);
    expect(second.hasUnsavedChanges, isFalse);
  });

  testWidgets('the app bar Save button is enabled for a text tab with '
      'unsaved changes', (WidgetTester tester) async {
    final String beta = textFile('beta.th');

    general.addFileTab(beta, window: main);

    await pumpWindow(tester, main);

    final Finder saveButton = find.widgetWithIcon(
      IconButton,
      Icons.save_outlined,
    );

    expect(tester.widget<IconButton>(saveButton).onPressed, isNull);

    general
        .getTextEditorControllerIfExists(beta)!
        .setContent('survey changed\nendsurvey\n');
    await tester.pump();

    expect(tester.widget<IconButton>(saveButton).onPressed, isNotNull);
  });

  testWidgets('clicking a tab focuses it', (WidgetTester tester) async {
    final String beta = textFile('beta.th');
    final String gamma = textFile('gamma.th');

    general.addFileTab(beta, window: second);
    general.addFileTab(gamma, window: second);

    await pumpWindow(tester, second);
    await tester.tap(find.text('beta'));
    await pumpFocus(tester);

    expect(second.activeFilename, beta);
    expect(textFocus(beta).hasFocus, isTrue);
  });

  testWidgets('with the focus elsewhere, clicking the already active tab, or '
      'opening its file as a tree row does, gives it the focus back', (
    WidgetTester tester,
  ) async {
    final String beta = textFile('beta.th');

    general.addFileTab(beta, window: second);

    await pumpWindow(tester, second);
    await pumpFocus(tester);

    expect(textFocus(beta).hasFocus, isTrue);

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();

    expect(textFocus(beta).hasFocus, isFalse);

    await tester.tap(find.text('beta'));
    await pumpFocus(tester);

    expect(textFocus(beta).hasFocus, isTrue);

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    general.addFileTab(beta, window: second);
    await pumpFocus(tester);

    expect(textFocus(beta).hasFocus, isTrue);
  });

  testWidgets('moving a tab to another window closes its overlay windows', (
    WidgetTester tester,
  ) async {
    final TH2FileEditController controller = general
        .getTH2FileEditControllerForNewFile(
          scrapTHID: 'scrap-move',
          scrapOptions: const [],
          encoding: mpDefaultEncoding,
        );

    general.addFileTab(controller.th2File.filename, window: main);

    await pumpWindow(tester, main);

    controller.overlayWindowController.setShowOverlayWindow(
      MPWindowType.defaultOptions,
      true,
    );
    await tester.pumpAndSettle();

    expect(controller.overlayWindowController.overlayWindows, isNotEmpty);

    general.moveFileTab(
      filename: controller.th2File.filename,
      targetWindow: second,
    );
    await tester.pumpAndSettle();

    expect(controller.overlayWindowController.overlayWindows, isEmpty);
    expect(second.openFileOrder, <String>[controller.th2File.filename]);
  });
}
