// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/pages/th2_file_tabs_page.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:mapiah/src/widgets/mp_popped_out_overlay_window_scope.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'mp_shortcut_test_aux.dart';
import 'th_test_aux.dart';

class _FakePathProviderPlatform extends PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async {
    return '/tmp';
  }
}

/// The drawing area tells which keys it used, so that no other widget, nor the
/// system, acts on them too. `sendKeyDownEvent` and the others return it.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = _FakePathProviderPlatform();

  final MPLocator mpLocator = MPLocator();
  int rerunCount = 0;

  Future<TH2FileEditController> openFile(
    WidgetTester tester, {
    String? filename,
  }) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final TH2FileEditController controller = mpLocator.mpGeneralController
        .getTH2FileEditController(
          filename: filename ?? THTestAux.testPath('2025-10-07-002-point.th2'),
        );

    await tester.runAsync(controller.load);
    mpLocator.mpSettingsController.setBool(
      MPSettingID.Main_TelemetryConsent,
      false,
    );
    mpLocator.mpGeneralController.addFileTab(controller.filename);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: TH2FileTabsPage(
          rerunTherionForOpenProject: (BuildContext context) async {
            rerunCount++;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    return controller;
  }

  setUp(() {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    mpLocator.thProjectController.closeProject();
    rerunCount = 0;
  });

  tearDown(() {
    mpLocator.thProjectController.closeProject();
  });

  testWidgets('a key the drawing area uses is used while held, too', (
    WidgetTester tester,
  ) async {
    final TH2FileEditController controller = await openFile(tester);

    expect(await tester.sendKeyDownEvent(LogicalKeyboardKey.keyP), isTrue);
    expect(
      controller.stateController.state.type,
      MPTH2FileEditStateType.addPoint,
    );
    expect(await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyP), isTrue);
    expect(await tester.sendKeyUpEvent(LogicalKeyboardKey.keyP), isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('a key without a use is left to the others', (
    WidgetTester tester,
  ) async {
    await openFile(tester);

    expect(await tester.sendKeyDownEvent(LogicalKeyboardKey.keyY), isFalse);
    expect(await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyY), isFalse);
    expect(await tester.sendKeyUpEvent(LogicalKeyboardKey.keyY), isFalse);

    /// With nothing to undo, Ctrl+Z does nothing.
    await tester.sendKeyDownEvent(MPShortcutTestAux.mainModifier);
    expect(await tester.sendKeyDownEvent(LogicalKeyboardKey.keyZ), isFalse);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyZ);
    await tester.sendKeyUpEvent(MPShortcutTestAux.mainModifier);
    await tester.pumpAndSettle();
  });

  testWidgets('the shortcuts of the window still work', (
    WidgetTester tester,
  ) async {
    await openFile(tester);

    final Finder searchField = find.byKey(
      const ValueKey<String>('THProjectSearchWidget|QueryField'),
    );

    expect(searchField, findsNothing);
    await tester.sendKeyDownEvent(MPShortcutTestAux.mainModifier);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    expect(await tester.sendKeyDownEvent(LogicalKeyboardKey.keyF), isTrue);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyF);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyUpEvent(MPShortcutTestAux.mainModifier);
    await tester.pumpAndSettle();

    expect(searchField, findsOneWidget);
    mpLocator.mpGeneralController.mainWindow.showTree();
  });

  testWidgets('T runs Therion once: the window does not run it again', (
    WidgetTester tester,
  ) async {
    late final Directory projectDirectory;

    /// A drawing of an open project: Therion never runs for a loose file.
    await tester.runAsync(() async {
      projectDirectory = await Directory.systemTemp.createTemp('t4187_');

      final File configFile = File(p.join(projectDirectory.path, 'thconfig'));

      await configFile.writeAsString('source cave.th\n');
      await File(p.join(projectDirectory.path, 'cave.th'))
          .writeAsString('survey cave\n  input drawing.th2\nendsurvey\n');
      await File(THTestAux.testPath('2025-10-07-002-point.th2'))
          .copy(p.join(projectDirectory.path, 'drawing.th2'));
      await mpLocator.thProjectController.openProject(configFile.path);
    });
    addTearDown(() => projectDirectory.deleteSync(recursive: true));

    await openFile(
      tester,
      filename: p.join(projectDirectory.path, 'drawing.th2'),
    );
    expect(
      mpLocator.mpGeneralController.isActiveTabLooseFile(
        mpLocator.mpGeneralController.mainWindow,
      ),
      isFalse,
    );

    /// Looking for Therion would start a process.
    mpLocator.mpSettingsController.setTherionAvailableForTesting(true);
    addTearDown(
      mpLocator.mpSettingsController.clearTherionAvailabilityOverrideForTesting,
    );

    expect(await tester.sendKeyDownEvent(LogicalKeyboardKey.keyT), isTrue);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyT);

    /// The drawing area opens the run dialog itself. No frame is drawn here,
    /// as the dialog would start Therion.
    expect(rerunCount, 0);
  });

  testWidgets('leaving the selection window zoom uses only Esc', (
    WidgetTester tester,
  ) async {
    final TH2FileEditController controller = await openFile(tester);

    for (final (LogicalKeyboardKey key, bool isUsed)
        in <(LogicalKeyboardKey, bool)>[
          (LogicalKeyboardKey.escape, true),
          (LogicalKeyboardKey.keyY, false),
        ]) {
      controller.stateController.setState(
        MPTH2FileEditStateType.selectionWindowZoom,
      );
      expect(await tester.sendKeyDownEvent(key), isUsed);
      await tester.sendKeyUpEvent(key);
      expect(
        controller.stateController.state.type,
        isNot(MPTH2FileEditStateType.selectionWindowZoom),
      );
    }
    await tester.pumpAndSettle();
  });

  testWidgets('a popped-out panel tells the same', (WidgetTester tester) async {
    final TH2FileEditController controller = await openFile(tester);

    await tester.pumpWidget(
      MaterialApp(
        home: MPPanelKeyForwardingWidget(
          actuator: controller.stateController,
          child: const SizedBox.expand(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(await tester.sendKeyDownEvent(LogicalKeyboardKey.keyP), isTrue);
    expect(await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyP), isTrue);
    expect(await tester.sendKeyUpEvent(LogicalKeyboardKey.keyP), isTrue);
    expect(await tester.sendKeyDownEvent(LogicalKeyboardKey.keyY), isFalse);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyY);
  });
}
