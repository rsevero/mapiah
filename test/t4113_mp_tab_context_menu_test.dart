// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';
import 'dart:ui' show ViewFocusDirection, ViewFocusEvent, ViewFocusState;

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/mp_window_host.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/widgets/mp_file_tab_widget.dart';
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

  /// The scheduler's phase at each change of the native windows. On Windows
  /// they can start a frame at once, which fails in the middle of another
  /// one: the phase must be idle.
  final List<SchedulerPhase> phases = <SchedulerPhase>[];

  void _recordPhase() {
    phases.add(SchedulerBinding.instance.schedulerPhase);
  }

  @override
  bool get supportsMultipleWindows => true;

  @override
  Future<void> openWindow(
    MPWorkspaceWindowController window, {
    Size? size,
  }) async {
    _recordPhase();
    opened.add(window);
  }

  @override
  void updateTitle(MPWorkspaceWindowController window) {}

  @override
  void toggleFullScreen(MPWorkspaceWindowController window) {}

  @override
  void activate(MPWorkspaceWindowController window) {
    _recordPhase();
  }

  @override
  void destroy(MPWorkspaceWindowController window) {
    _recordPhase();
  }

  @override
  bool get supportsDetachedPanels => false;

  @override
  MPPanelHandle openPanel({
    required MPWorkspaceWindowController owner,
    required String title,
    required Size size,
    Rect? anchorRect,
    required WidgetBuilder builder,
    required VoidCallback onClosed,
  }) {
    throw UnimplementedError();
  }

  @override
  bool get supportsSubPanels => false;

  @override
  MPPanelHandle openSubPanel({
    required MPPanelHandle parent,
    required Rect anchorRect,
    required WidgetBuilder builder,
    required VoidCallback onClosed,
  }) {
    throw UnimplementedError();
  }
}

/// Detachable file tabs, phase 3A, step 5
/// (`docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md`):
/// the tab context menu, which moves tabs between windows.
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
    tempDir = Directory.systemTemp.createTempSync('mapiah_t4113_');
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
  String openTextFile(String name, {MPWorkspaceWindowController? window}) {
    final String path = THProjectPathResolver.canonicalize(
      p.absolute(p.join(tempDir.path, name)),
    );

    File(path).writeAsStringSync('survey $name\nendsurvey\n');
    general.getTextEditorController(path);
    general.addFileTab(path, window: window ?? main);

    return path;
  }

  Future<void> pumpWindow(
    WidgetTester tester, {
    MPWorkspaceWindowController? window,
  }) async {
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
        home: MPWorkspaceWindowWidget(window: window ?? main),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Right-clicks the tab labeled [label].
  Future<void> rightClickTab(WidgetTester tester, String label) async {
    await tester.tap(find.text(label), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
  }

  MenuItemButton menuItem(WidgetTester tester, String text) =>
      tester.widget<MenuItemButton>(find.widgetWithText(MenuItemButton, text));

  /// Moves the mouse over the open menu's _Move to window_, without a click.
  Future<void> hoverMoveToWindow(WidgetTester tester) async {
    final TestGesture mouse = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
    );

    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('Move to window')));
    await tester.pumpAndSettle();
  }

  /// The frame of the open menu with the item [text].
  void expectRoundedMenu(WidgetTester tester, String text) {
    final Iterable<Material> materials = tester.widgetList<Material>(
      find.ancestor(of: find.text(text), matching: find.byType(Material)),
    );

    expect(
      materials.where(
        (Material material) =>
            material.shape ==
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(mpTabContextMenuCornerRadius),
            ),
      ),
      isNotEmpty,
    );
  }

  testWidgets('the menu and the Move to window list have rounded corners', (
    WidgetTester tester,
  ) async {
    openTextFile('a.th');
    openTextFile('b.th', window: general.addWorkspaceWindow());
    openTextFile('c.th', window: general.addWorkspaceWindow());

    await pumpWindow(tester);
    await rightClickTab(tester, 'a');

    expectRoundedMenu(tester, 'Move to new window');

    await hoverMoveToWindow(tester);

    expectRoundedMenu(tester, 'b.th');
  });

  testWidgets('in the main window: Move to new window detaches the tab', (
    WidgetTester tester,
  ) async {
    final String a = openTextFile('a.th');
    final String b = openTextFile('b.th');

    await pumpWindow(tester);
    await rightClickTab(tester, 'b');

    expect(find.text('Move to new window'), findsOneWidget);
    expect(find.text('Move to main window'), findsNothing);
    expect(find.text('Move to window'), findsNothing);

    await tester.tap(find.text('Move to new window'));
    await tester.pumpAndSettle();

    expect(general.windows, hasLength(2));
    expect(general.windows.last.openFileOrder, <String>[b]);
    expect(main.openFileOrder, <String>[a]);
    expect(host.opened, <MPWorkspaceWindowController>[general.windows.last]);
    expect(host.phases, isNotEmpty);
    expect(host.phases, everyElement(SchedulerPhase.idle));
  });

  /// TODO.md: "th and thconfig files should also be detachable as the th2
  /// ones": the .th tabs of the other tests, and a .thconfig one here.
  testWidgets('a .thconfig tab moves to a new window too', (
    WidgetTester tester,
  ) async {
    final String a = openTextFile('a.th');
    final String config = openTextFile('thconfig');

    await pumpWindow(tester);

    /// By the tab's file: an earlier test file in the same process can
    /// leave other widgets labeled "thconfig".
    await tester.tap(
      find.byWidgetPredicate(
        (Widget widget) =>
            (widget is MPFileTabWidget) && (widget.filename == config),
      ),
      buttons: kSecondaryButton,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move to new window'));
    await tester.pumpAndSettle();

    expect(general.windows, hasLength(2));
    expect(general.windows.last.openFileOrder, <String>[config]);
    expect(main.openFileOrder, <String>[a]);
  });

  testWidgets('in a secondary window: Move to main window brings the tab '
      'back; its only tab can\'t move to a new window', (
    WidgetTester tester,
  ) async {
    final MPWorkspaceWindowController second = general.addWorkspaceWindow();
    final String a = openTextFile('a.th');
    final String b = openTextFile('b.th', window: second);

    await pumpWindow(tester, window: second);
    await rightClickTab(tester, 'b');

    expect(menuItem(tester, 'Move to new window').enabled, isFalse);
    expect(find.text('Move to window'), findsNothing);

    await tester.tap(find.text('Move to main window'));
    await tester.pumpAndSettle();

    expect(main.openFileOrder, <String>[a, b]);
    expect(general.windows, <MPWorkspaceWindowController>[main]);
    expect(host.phases, isNotEmpty);
    expect(host.phases, everyElement(SchedulerPhase.idle));
  });

  testWidgets('in the main window with one secondary window: Move to window '
      'moves the tab into it', (WidgetTester tester) async {
    final MPWorkspaceWindowController second = general.addWorkspaceWindow();
    final String a = openTextFile('a.th');
    final String b = openTextFile('b.th', window: second);

    await pumpWindow(tester);
    await rightClickTab(tester, 'a');

    expect(find.text('Move to main window'), findsNothing);

    await hoverMoveToWindow(tester);
    await tester.tap(find.text('b.th'));
    await tester.pumpAndSettle();

    expect(main.openFileOrder, isEmpty);
    expect(second.openFileOrder, <String>[b, a]);
    expect(general.windows, <MPWorkspaceWindowController>[main, second]);
  });

  testWidgets('with more than two windows: Move to window lists the others', (
    WidgetTester tester,
  ) async {
    final MPWorkspaceWindowController second = general.addWorkspaceWindow();
    final MPWorkspaceWindowController third = general.addWorkspaceWindow();

    openTextFile('a.th');

    final String b = openTextFile('b.th', window: second);
    final String c = openTextFile('c.th', window: third);

    await pumpWindow(tester, window: second);
    await rightClickTab(tester, 'b');
    await hoverMoveToWindow(tester);

    /// The list opens next to the menu, which stays open.
    expect(find.text('Move to new window'), findsOneWidget);
    expect(find.text('Main window'), findsOneWidget);
    expect(find.text('c.th'), findsOneWidget);
    expect(find.text('b.th'), findsNothing);

    await tester.tap(find.text('c.th'));
    await tester.pumpAndSettle();

    expect(third.openFileOrder, <String>[c, b]);
    expect(general.windows, <MPWorkspaceWindowController>[main, third]);
    expect(host.phases, isNotEmpty);
    expect(host.phases, everyElement(SchedulerPhase.idle));
  });

  group('when its window loses the focus', () {
    void sendUnfocused(WidgetTester tester, int viewId) {
      tester.binding.handleViewFocusChanged(
        ViewFocusEvent(
          viewId: viewId,
          state: ViewFocusState.unfocused,
          direction: ViewFocusDirection.undefined,
        ),
      );
    }

    Future<void> openMenuWithList(WidgetTester tester) async {
      openTextFile('a.th');
      openTextFile('b.th', window: general.addWorkspaceWindow());
      await pumpWindow(tester);
      await rightClickTab(tester, 'a');
      await hoverMoveToWindow(tester);

      expect(find.text('Move to new window'), findsOneWidget);
    }

    testWidgets('the menu and its list close, without taking the focus back', (
      WidgetTester tester,
    ) async {
      await openMenuWithList(tester);

      sendUnfocused(tester, tester.view.viewId);
      await tester.pumpAndSettle();

      expect(find.text('Move to new window'), findsNothing);
      expect(find.text('Move to window'), findsNothing);
      expect(
        FocusManager.instance.primaryFocus,
        FocusManager.instance.rootScope,
        reason: 'a focus in this window would bring it back to the front',
      );
    });

    testWidgets(
      'on Linux, where Flutter tells nothing of the focus, they close '
      'when the system activates another window',
      (WidgetTester tester) async {
        await openMenuWithList(tester);
        addTearDown(() => general.mainWindow.isActivatedBySystem.value = true);

        general.mainWindow.isActivatedBySystem.value = false;
        await tester.pumpAndSettle();

        expect(find.text('Move to new window'), findsNothing);
        expect(find.text('Move to window'), findsNothing);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.linux),
    );

    testWidgets('on Linux they close when another app is activated', (
      WidgetTester tester,
    ) async {
      await openMenuWithList(tester);
      addTearDown(() {
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
      });

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pumpAndSettle();

      expect(find.text('Move to new window'), findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

    testWidgets('not when another window does', (WidgetTester tester) async {
      await openMenuWithList(tester);

      sendUnfocused(tester, tester.view.viewId + 1);
      await tester.pumpAndSettle();

      expect(find.text('Move to new window'), findsOneWidget);
    });
  });

  testWidgets(
    'only the entries of the file with a single window host, and no debug button',
    (WidgetTester tester) async {
      mpLocator.mpWindowHost = const MPSingleWindowHost();
      openTextFile('a.th');
      openTextFile('b.th');

      await pumpWindow(tester);
      await rightClickTab(tester, 'b');

      expect(find.text('Move to new window'), findsNothing);
      expect(find.byType(MenuItemButton), findsNWidgets(2));
      expect(find.text('Copy path'), findsOneWidget);
      expect(find.text('Open containing folder'), findsOneWidget);
      expect(
        find.byKey(
          const ValueKey<String>('MPWorkspaceWindowMoveToNewWindowButton'),
        ),
        findsNothing,
      );
    },
  );

  group('dropping a tab on the tab bar', () {
    const ValueKey<String> markerKey = ValueKey<String>(
      'MPWorkspaceWindowTabDropMarker',
    );
    late String a;
    late String b;
    late String c;

    Future<TestGesture> dragTabTo(
      WidgetTester tester,
      String label,
      Offset Function() target,
    ) async {
      a = openTextFile('a.th');
      b = openTextFile('b.th');
      c = openTextFile('c.th');
      await pumpWindow(tester);

      final Offset start = tester.getCenter(find.text(label));
      final Offset end = target();
      final TestGesture gesture = await tester.startGesture(start);

      /// Starts the drag, still over the dragged tab: over another one, the
      /// marker's space would move the target.
      await gesture.moveBy(const Offset(0, kTouchSlop + 1));
      await tester.pump();

      expect(find.byKey(markerKey), findsNothing);

      await gesture.moveTo(end);
      await tester.pump();

      return gesture;
    }

    Finder tab(String label) => find.widgetWithText(MPFileTabWidget, label);

    testWidgets('after the last tab moves it to the end', (
      WidgetTester tester,
    ) async {
      final TestGesture gesture = await dragTabTo(
        tester,
        'a',
        () => Offset(1200, tester.getCenter(tab('c')).dy),
      );

      expect(
        tester.getCenter(find.byKey(markerKey)).dx,
        greaterThan(tester.getCenter(tab('c')).dx),
      );

      await gesture.up();
      await tester.pumpAndSettle();

      expect(main.openFileOrder, <String>[b, c, a]);
      expect(find.byKey(markerKey), findsNothing);
      expect(general.windows, <MPWorkspaceWindowController>[main]);
    });

    /// The places next to the dragged tab leave it where it is.
    testWidgets('no marker at the end for the last tab', (
      WidgetTester tester,
    ) async {
      final TestGesture gesture = await dragTabTo(
        tester,
        'c',
        () => Offset(1200, tester.getCenter(tab('c')).dy),
      );

      expect(find.byKey(markerKey), findsNothing);

      await gesture.up();
      await tester.pumpAndSettle();

      expect(main.openFileOrder, <String>[a, b, c]);
      expect(general.windows, <MPWorkspaceWindowController>[main]);
    });

    testWidgets('over the next and previous tabs, the marker shows on their '
        'far side', (WidgetTester tester) async {
      final TestGesture gesture = await dragTabTo(
        tester,
        'b',
        () => tester.getCenter(tab('c')),
      );

      expect(
        tester.getCenter(find.byKey(markerKey)).dx,
        greaterThan(tester.getCenter(tab('c')).dx),
      );

      await gesture.moveTo(tester.getCenter(tab('a')));
      await tester.pump();

      expect(
        tester.getCenter(find.byKey(markerKey)).dx,
        lessThan(tester.getCenter(tab('a')).dx),
      );

      await gesture.up();
      await tester.pumpAndSettle();

      expect(main.openFileOrder, <String>[b, a, c]);
    });

    testWidgets('on the last tab moves it to the end, where the marker shows', (
      WidgetTester tester,
    ) async {
      final TestGesture gesture = await dragTabTo(
        tester,
        'a',
        () => tester.getCenter(tab('c')),
      );

      expect(
        tester.getCenter(find.byKey(markerKey)).dx,
        greaterThan(tester.getCenter(tab('c')).dx),
      );

      await gesture.up();
      await tester.pumpAndSettle();

      expect(main.openFileOrder, <String>[b, c, a]);
    });

    testWidgets('on the first tab moves it to the beginning', (
      WidgetTester tester,
    ) async {
      final TestGesture gesture = await dragTabTo(
        tester,
        'c',
        () => tester.getCenter(tab('a')),
      );

      expect(
        tester.getCenter(find.byKey(markerKey)).dx,
        lessThan(tester.getCenter(tab('a')).dx),
      );

      await gesture.up();
      await tester.pumpAndSettle();

      expect(main.openFileOrder, <String>[c, a, b]);
    });
  });

  group('dragging a tab out of the window (phase 3A, step 6)', () {
    testWidgets('a release outside the window detaches the tab', (
      WidgetTester tester,
    ) async {
      final String a = openTextFile('a.th');
      final String b = openTextFile('b.th');

      await pumpWindow(tester);
      await tester.drag(find.text('b'), const Offset(0, 2000));
      await tester.pumpAndSettle();

      expect(general.windows, hasLength(2));
      expect(general.windows.last.openFileOrder, <String>[b]);
      expect(main.openFileOrder, <String>[a]);
    });

    testWidgets('a release inside the window, off the tab bar, does nothing', (
      WidgetTester tester,
    ) async {
      final String a = openTextFile('a.th');
      final String b = openTextFile('b.th');

      await pumpWindow(tester);
      await tester.drag(find.text('b'), const Offset(0, 300));
      await tester.pumpAndSettle();

      expect(general.windows, <MPWorkspaceWindowController>[main]);
      expect(main.openFileOrder, <String>[a, b]);
    });

    testWidgets('the only tab of a secondary window stays', (
      WidgetTester tester,
    ) async {
      final MPWorkspaceWindowController second = general.addWorkspaceWindow();
      final String b = openTextFile('b.th', window: second);

      await pumpWindow(tester, window: second);
      await tester.drag(find.text('b'), const Offset(0, 2000));
      await tester.pumpAndSettle();

      expect(general.windows, <MPWorkspaceWindowController>[main, second]);
      expect(second.openFileOrder, <String>[b]);
    });

    testWidgets('with a single window host, nothing happens', (
      WidgetTester tester,
    ) async {
      mpLocator.mpWindowHost = const MPSingleWindowHost();

      final String a = openTextFile('a.th');
      final String b = openTextFile('b.th');

      await pumpWindow(tester);
      await tester.drag(find.text('b'), const Offset(0, 2000));
      await tester.pumpAndSettle();

      expect(general.windows, <MPWorkspaceWindowController>[main]);
      expect(main.openFileOrder, <String>[a, b]);
    });
  });
}
