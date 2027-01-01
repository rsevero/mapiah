// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

// Flutter's multi-window API is experimental: see
// `docs/plans/2026-12-07-detachable-tabs.md`, section 3.2.
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: implementation_imports
import 'package:flutter/foundation.dart';
import 'package:flutter/src/widgets/_window.dart' show BaseWindowController;
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_settings_controller.dart';
import 'package:mapiah/src/controllers/mp_window_placement_controller.dart';
import 'package:mapiah/src/controllers/types/mp_window_placement.dart';
import 'package:mapiah/src/multi_window/mp_window_controller_platform.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'auxiliary/mp_fake_window_controller.dart';

/// Detachable file tabs, phase 3A, step 3
/// (`docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md`):
/// the Multiwindow build's main window goes through
/// `MPWindowPlacementController`, over `MPWindowControllerPlatform`, here
/// with fake native windows.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const Rect display = Rect.fromLTWH(0, 0, 1920, 1080);

  late List<MPFakeWindowController> destroyOrder;
  late List<BaseWindowController> secondaries;
  late int exitCount;
  late int hideCount;
  late MPWindowControllerPlatform platform;
  late MPFakeWindowController mainController;

  setUp(() {
    destroyOrder = <MPFakeWindowController>[];
    secondaries = <BaseWindowController>[];
    exitCount = 0;
    hideCount = 0;
    platform = MPWindowControllerPlatform(
      secondaryControllers: () => secondaries,
      displayBounds: () => <Rect>[display],
      exitApplication: () async => exitCount++,
      hideApplication: () async {
        expect(destroyOrder, isEmpty);
        hideCount++;
      },
    );
    mainController = MPFakeWindowController(
      size: const Size(1000, 700),
      delegate: MPMainWindowDelegate(platform),
      destroyOrder: destroyOrder,
    );
    platform.mainController = mainController;
  });

  group('the platform window', () {
    test('has no position: its bounds are its size at the origin', () async {
      expect(platform.canSetPosition, isFalse);
      expect(await platform.getBounds(), Offset.zero & const Size(1000, 700));
    });

    test('maximizes, unmaximizes and resizes the main window', () async {
      await platform.maximize();

      expect(await platform.isMaximized(), isTrue);

      await platform.unmaximize();

      expect(await platform.isMaximized(), isFalse);

      await platform.setSize(const Size(800, 600));
      await platform.setBounds(const Rect.fromLTWH(50, 60, 640, 480));

      expect(mainController.calls, <String>[
        'setMaximized true',
        'setMaximized false',
        'setSize ${const Size(800, 600)}',
        'setSize ${const Size(640, 480)}',
      ]);
      expect(await platform.isFullScreen(), isFalse);

      mainController.isFullscreenValue = true;

      expect(await platform.isFullScreen(), isTrue);
    });

    test('gives the displays it was given', () async {
      expect(await platform.getDisplayBounds(), <Rect>[display]);
    });

    test('the main window\'s close button calls the close handler', () async {
      int closeRequests = 0;

      platform.setCloseHandler(() async => closeRequests++);
      mainController.delegate!.onWindowCloseRequested(mainController);

      /// Not from the system's own call, whose microtasks would wait for
      /// Flutter's next event: from a timer.
      await Future<void>.microtask(() {});
      expect(closeRequests, 0);
      await pumpEventQueue();

      expect(closeRequests, 1);
      expect(mainController.isDestroyed, isFalse);
    });

    test('closing the application destroys the secondary windows first, '
        'then the main one, and exits once', () async {
      final MPFakeWindowController second = MPFakeWindowController(
        size: const Size(500, 400),
        destroyOrder: destroyOrder,
      );
      final MPFakeWindowController third = MPFakeWindowController(
        size: const Size(500, 400),
        destroyOrder: destroyOrder,
      );

      secondaries.addAll(<MPFakeWindowController>[second, third]);
      await platform.closeApplication();

      expect(destroyOrder, <MPFakeWindowController>[
        second,
        third,
        mainController,
      ]);
      expect(exitCount, 1);
    });

    test('closing the application destroys panels too, before the main '
        'window', () async {
      final MPFakeDialogWindowController panel = MPFakeDialogWindowController(
        size: const Size(300, 200),
      );

      secondaries.add(panel);
      await platform.closeApplication();

      expect(panel.isDestroyed, isTrue);
      expect(destroyOrder, <MPFakeWindowController>[mainController]);
      expect(exitCount, 1);
    });

    test('a main window the system destroys exits the application once', () {
      mainController.destroy();
      mainController.delegate!.onWindowDestroyed();

      expect(exitCount, 1);
    });
  });

  group('the initial size', () {
    test('is never smaller than the minimum, also when saved so', () {
      expect(
        MPWindowControllerPlatform.initialSizeFor(
          MPWindowPlacement.windowed(
            bounds: const Rect.fromLTWH(0, 0, 900, 150),
          ),
        ),
        Size(900, mpMinWindowSize.height),
      );
    });

    test('is the saved size, or the default when maximized', () {
      expect(
        MPWindowControllerPlatform.initialSizeFor(
          MPWindowPlacement.windowed(
            bounds: const Rect.fromLTWH(10, 20, 900, 650),
          ),
        ),
        const Size(900, 650),
      );
      expect(
        MPWindowControllerPlatform.initialSizeFor(
          const MPWindowPlacement.maximized(),
        ),
        mpMultiWindowMainWindowSize,
      );
    });
  });

  group('with MPWindowPlacementController', () {
    late MPSettingsController settings;
    late MPWindowPlacementController placement;
    late List<bool> confirmAnswers;

    setUp(() async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      settings = MPSettingsController();
      await settings.initialized;
      confirmAnswers = <bool>[];
      placement = MPWindowPlacementController(
        settingsController: settings,
        platformWindow: platform,
        onError: (String message, Object error, StackTrace _) =>
            fail('$message: $error'),
      );
      placement.confirmClose = () async => confirmAnswers.removeAt(0);
    });

    test('restores a saved size', () async {
      await settings.setWindowPlacement(
        MPWindowPlacement.windowed(
          bounds: const Rect.fromLTWH(10, 20, 900, 650),
        ),
      );
      await placement.initialize();

      expect(mainController.calls, <String>[
        'setMaximized false',
        'setSize ${const Size(900, 650)}',
      ]);
    });

    test('restores a maximized window', () async {
      await placement.initialize();

      expect(mainController.calls, <String>['setMaximized true']);
    });

    test('closing the main window saves its size, keeping the last real '
        'position, and quits', () async {
      await settings.setWindowPlacement(
        MPWindowPlacement.windowed(
          bounds: const Rect.fromLTWH(10, 20, 900, 650),
        ),
      );
      await placement.initialize();
      mainController.setSize(const Size(1100, 800));
      confirmAnswers.add(true);
      mainController.delegate!.onWindowCloseRequested(mainController);
      await pumpEventQueue();

      expect(
        settings.windowPlacement.bounds,
        const Rect.fromLTWH(10, 20, 1100, 800),
      );
      expect(mainController.isDestroyed, isTrue);
      expect(exitCount, 1);
    });

    test('a maximized main window is saved maximized', () async {
      await settings.setWindowPlacement(
        MPWindowPlacement.windowed(
          bounds: const Rect.fromLTWH(10, 20, 900, 650),
        ),
      );
      await placement.initialize();
      mainController.setMaximized(true);
      confirmAnswers.add(true);
      await placement.saveAndClose();

      expect(settings.windowPlacement.isMaximized, isTrue);
    });

    test('on macOS the windows hide before they close', () async {
      for (final TargetPlatform targetPlatform in TargetPlatform.values) {
        debugDefaultTargetPlatformOverride = targetPlatform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        hideCount = 0;
        await platform.hide();

        expect(
          hideCount,
          (targetPlatform == TargetPlatform.macOS) ? 1 : 0,
          reason: '$targetPlatform',
        );
      }

      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      hideCount = 0;
      await placement.initialize();
      confirmAnswers.add(true);
      await placement.saveAndClose();

      expect(hideCount, 1);
      expect(destroyOrder, <MPFakeWindowController>[mainController]);
      expect(exitCount, 1);
    });

    test('Cancel keeps every window', () async {
      final MPFakeWindowController second = MPFakeWindowController(
        size: const Size(500, 400),
        destroyOrder: destroyOrder,
      );

      secondaries.add(second);
      await placement.initialize();
      confirmAnswers.add(false);
      mainController.delegate!.onWindowCloseRequested(mainController);
      await pumpEventQueue();

      expect(destroyOrder, isEmpty);
      expect(exitCount, 0);
    });
  });
}
