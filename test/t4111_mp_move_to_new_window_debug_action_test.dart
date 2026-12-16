// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/mp_window_host.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/widgets/mp_workspace_window_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _FakePathProviderPlatform extends PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async {
    return '/tmp';
  }
}

/// A host that shows several windows, recording the ones it opens.
class _FakeMultiWindowHost implements MPWindowHost {
  final List<MPWorkspaceWindowController> opened =
      <MPWorkspaceWindowController>[];

  @override
  bool get supportsMultipleWindows => true;

  @override
  Future<void> openWindow(
    MPWorkspaceWindowController window, {
    Size? size,
  }) async {
    opened.add(window);
  }

  @override
  void setTitle(MPWorkspaceWindowController window, String title) {}

  @override
  void activate(MPWorkspaceWindowController window) {}

  @override
  void destroy(MPWorkspaceWindowController window) {}
}

const ValueKey<String> _buttonKey = ValueKey<String>(
  'MPWorkspaceWindowMoveToNewWindowButton',
);

/// Detachable file tabs, phase 3A, step 2
/// (`docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md`):
/// the temporary _Move to new window_ action of debug builds, until step 5
/// adds the tab context menu. Tests run as debug builds.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = _FakePathProviderPlatform();

  final MPLocator mpLocator = MPLocator();
  final MPGeneralController general = mpLocator.mpGeneralController;

  late Directory tempDir;
  late MPWorkspaceWindowController main;
  late _FakeMultiWindowHost host;

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    general.reset();
    mpLocator.thProjectController.closeProject();
    await mpLocator.mpSettingsController.initialized;
    mpLocator.mpSettingsController.setBool(
      MPSettingID.Main_TelemetryConsent,
      false,
    );
    tempDir = Directory.systemTemp.createTempSync('mapiah_t4111_');
    main = general.mainWindow;
    host = _FakeMultiWindowHost();
    mpLocator.mpWindowHost = host;
  });

  tearDown(() {
    mpLocator.mpWindowHost = const MPSingleWindowHost();
    general.reset();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  /// A text file with a registered editor controller, opened in the main
  /// window.
  String openTextFile(String name) {
    final String path = THProjectPathResolver.canonicalize(
      p.absolute(p.join(tempDir.path, name)),
    );

    File(path).writeAsStringSync('survey $name\nendsurvey\n');
    general.getTextEditorController(path);
    general.addFileTab(path, window: main);

    return path;
  }

  Future<void> pumpMainWindow(
    WidgetTester tester, {
    double width = 1280,
  }) async {
    tester.view.physicalSize = Size(width, 720);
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
        home: MPWorkspaceWindowWidget(window: main),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the app bar button moves the active tab to a new window', (
    WidgetTester tester,
  ) async {
    final String a = openTextFile('a.th');
    final String b = openTextFile('b.th');

    await pumpMainWindow(tester);

    expect(find.byKey(_buttonKey), findsOneWidget);
    expect(find.byTooltip('Move to new window'), findsOneWidget);

    await tester.tap(find.byKey(_buttonKey));
    await tester.pumpAndSettle();

    expect(general.windows, hasLength(2));
    expect(general.windows.last.openFileOrder, <String>[b]);
    expect(main.openFileOrder, <String>[a]);
    expect(host.opened, <MPWorkspaceWindowController>[general.windows.last]);
  });

  testWidgets('the compact menu has it too', (WidgetTester tester) async {
    final String a = openTextFile('a.th');

    await pumpMainWindow(tester, width: 500);
    await tester.tap(
      find.byKey(const ValueKey<String>('TH2FileTabsPageMoreActionsButton')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move to new window'));
    await tester.pumpAndSettle();

    expect(general.windows, hasLength(2));
    expect(general.windows.last.openFileOrder, <String>[a]);
  });

  testWidgets('not shown with a single window host, nor without a tab', (
    WidgetTester tester,
  ) async {
    await pumpMainWindow(tester);

    expect(find.byKey(_buttonKey), findsNothing);

    mpLocator.mpWindowHost = const MPSingleWindowHost();
    openTextFile('a.th');
    await pumpMainWindow(tester);

    expect(find.byKey(_buttonKey), findsNothing);
  });
}
