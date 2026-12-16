// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

// Flutter's multi-window API is experimental: see
// `docs/plans/2026-12-07-detachable-tabs.md`, section 3.2.
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: implementation_imports

import 'dart:io';

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/src/widgets/_window.dart';
import 'package:flutter/src/widgets/_window_positioner.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/mp_window_host.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/multi_window/mp_flutter_window_host.dart';
import 'package:mapiah/src/multi_window/mp_test_panel_widget.dart';
import 'package:mapiah/src/widgets/mp_workspace_window_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'auxiliary/mp_fake_window_controller.dart';

class _FakePathProviderPlatform extends PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async {
    return '/tmp';
  }
}

/// Detachable file tabs, phase 3A, step 7A
/// (`docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md`):
/// the debug-only test panel, which checks the window kinds overlay
/// windows will pop out into.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = _FakePathProviderPlatform();

  final MPLocator mpLocator = MPLocator();
  final MPGeneralController general = mpLocator.mpGeneralController;

  late Directory tempDir;
  late MPWorkspaceWindowController main;
  late MPFlutterWindowHost host;
  late List<MPFakeDialogWindowController> dialogs;
  late List<MPFakeSatelliteWindowController> satellites;

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    general.reset();
    mpLocator.thProjectController.closeProject();
    await mpLocator.mpSettingsController.initialized;
    mpLocator.mpSettingsController.setBool(
      MPSettingID.Main_TelemetryConsent,
      false,
    );
    tempDir = Directory.systemTemp.createTempSync('mapiah_t4114_');
    main = general.mainWindow;
    dialogs = <MPFakeDialogWindowController>[];
    satellites = <MPFakeSatelliteWindowController>[];
    host = MPFlutterWindowHost(
      createDialog:
          ({
            required Size size,
            String? title,
            required DialogWindowControllerDelegate delegate,
          }) {
            final MPFakeDialogWindowController controller =
                MPFakeDialogWindowController(
                  size: size,
                  title: title,
                  delegate: delegate,
                );

            dialogs.add(controller);

            return controller;
          },
      createSatellite:
          ({
            required BaseWindowController parent,
            required WindowPositioner initialPositioner,
            Rect? initialAnchorRect,
            required Size size,
            String? title,
            required SatelliteWindowControllerDelegate delegate,
          }) {
            final MPFakeSatelliteWindowController controller =
                MPFakeSatelliteWindowController(
                  parent: parent,
                  initialPositioner: initialPositioner,
                  size: size,
                  title: title,
                  delegate: delegate,
                );

            satellites.add(controller);

            return controller;
          },
    );
    host.addMainWindow(
      main,
      MPFakeWindowController(size: const Size(1280, 720)),
    );
    mpLocator.mpWindowHost = host;
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    mpLocator.mpWindowHost = const MPSingleWindowHost();
    general.reset();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  String openTextFile(String name) {
    final String path = THProjectPathResolver.canonicalize(
      p.absolute(p.join(tempDir.path, name)),
    );

    File(path).writeAsStringSync('survey $name\nendsurvey\n');
    general.getTextEditorController(path);
    general.addFileTab(path, window: main);

    return path;
  }

  Future<void> pump(WidgetTester tester, Widget home) async {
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
        home: home,
      ),
    );
    await tester.pumpAndSettle();
  }

  const ValueKey<String> buttonKey = ValueKey<String>('MPTestPanelButton');

  testWidgets('the button opens a test panel in a modeless dialog window', (
    WidgetTester tester,
  ) async {
    openTextFile('a.th');

    await pump(tester, MPWorkspaceWindowWidget(window: main));
    await tester.tap(find.byKey(buttonKey));
    await tester.pumpAndSettle();

    expect(find.text('Test panel: satellite window'), findsNothing);

    await tester.tap(find.text('Test panel: dialog window'));
    await tester.pumpAndSettle();

    expect(dialogs, hasLength(1));
    expect(dialogs.single.parent, isNull);
    expect(dialogs.single.title, 'Test panel');
    expect(host.panels.single.owner, main);
    expect(host.panels.single.kind, MPPanelKind.dialog);
  });

  testWidgets('on Windows it also offers a satellite window', (
    WidgetTester tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    openTextFile('a.th');

    await pump(tester, MPWorkspaceWindowWidget(window: main));
    await tester.tap(find.byKey(buttonKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Test panel: satellite window'));
    await tester.pumpAndSettle();

    expect(satellites, hasLength(1));
    expect(host.panels.single.kind, MPPanelKind.satellite);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('no button with a single window host', (
    WidgetTester tester,
  ) async {
    mpLocator.mpWindowHost = const MPSingleWindowHost();
    openTextFile('a.th');

    await pump(tester, MPWorkspaceWindowWidget(window: main));

    expect(find.byKey(buttonKey), findsNothing);
  });

  testWidgets('the panel follows its window\'s active file', (
    WidgetTester tester,
  ) async {
    openTextFile('a.th');

    await pump(tester, MPTestPanelWidget(host: host, window: main));

    expect(find.text('File: a.th'), findsOneWidget);

    openTextFile('b.th');
    await tester.pumpAndSettle();

    expect(find.text('File: b.th'), findsOneWidget);
    expect(find.text('Type here'), findsOneWidget);
    expect(find.text('Test popup'), findsOneWidget);
    expect(find.text('Close'), findsOneWidget);
  });
}
