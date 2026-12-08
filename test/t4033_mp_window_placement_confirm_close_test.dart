// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:ui' show AppExitResponse;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/controllers/mp_settings_controller.dart';
import 'package:mapiah/src/controllers/mp_window_placement_controller.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Records the window operations the controller asks for.
class _FakePlatformWindow implements MPPlatformWindow {
  final List<String> calls = <String>[];

  Rect bounds = const Rect.fromLTWH(10, 20, 800, 600);

  @override
  bool get canSetPosition => true;

  @override
  Future<void> closeApplication() async => calls.add('closeApplication');

  @override
  Future<void> ensureInitialized() async => calls.add('ensureInitialized');

  @override
  Future<Rect> getBounds() async {
    calls.add('getBounds');

    return bounds;
  }

  @override
  Future<List<Rect>> getDisplayBounds() async => <Rect>[
    const Rect.fromLTWH(0, 0, 1920, 1080),
  ];

  @override
  Future<void> hide() async => calls.add('hide');

  @override
  Future<bool> isFullScreen() async => false;

  @override
  Future<bool> isMaximized() async => false;

  @override
  Future<void> maximize() async => calls.add('maximize');

  @override
  void setCloseHandler(Future<void> Function() closeHandler) {}

  @override
  Future<void> setBounds(Rect bounds) async => calls.add('setBounds');

  @override
  Future<void> setPreventClose(bool preventClose) async {}

  @override
  Future<void> setSize(Size size) async => calls.add('setSize');

  @override
  Future<void> unmaximize() async => calls.add('unmaximize');
}

/// Unsaved-changes guard plan, phase 4 (§3.3, §4.4): quitting asks first,
/// whether it comes as a window close or as an app exit request, and asks
/// once per quit.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MPSettingsController settingsController;
  late _FakePlatformWindow platformWindow;
  late MPWindowPlacementController controller;
  late List<String> errors;
  late int confirmCalls;
  late List<bool> confirmAnswers;

  setUp(() async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    settingsController = MPSettingsController();
    await settingsController.initialized;
    platformWindow = _FakePlatformWindow();
    errors = <String>[];
    confirmCalls = 0;
    confirmAnswers = <bool>[];
    controller = MPWindowPlacementController(
      settingsController: settingsController,
      platformWindow: platformWindow,
      onError: (String message, Object _, StackTrace _) => errors.add(message),
    );
    controller.confirmClose = () async {
      confirmCalls++;

      return confirmAnswers.removeAt(0);
    };
  });

  group('closing the window', () {
    test('a refused close neither saves the placement nor closes, and a '
        'later close works', () async {
      confirmAnswers.addAll(<bool>[false, true]);

      await controller.saveAndClose();

      expect(platformWindow.calls, isEmpty);
      expect(settingsController.windowPlacement.isMaximized, isTrue);

      await controller.saveAndClose();

      expect(confirmCalls, 2);
      expect(platformWindow.calls, <String>[
        'getBounds',
        'hide',
        'closeApplication',
      ]);
      expect(settingsController.windowPlacement.bounds, platformWindow.bounds);
    });

    test('a confirmed close behaves as before', () async {
      confirmAnswers.add(true);

      await controller.saveAndClose();

      expect(confirmCalls, 1);
      expect(platformWindow.calls, <String>[
        'getBounds',
        'hide',
        'closeApplication',
      ]);
    });

    test('a second close while asking is ignored', () async {
      final Completer<bool> answer = Completer<bool>();

      controller.confirmClose = () {
        confirmCalls++;

        return answer.future;
      };

      final Future<void> first = controller.saveAndClose();

      await controller.saveAndClose();

      expect(confirmCalls, 1);
      expect(platformWindow.calls, isEmpty);

      answer.complete(true);
      await first;

      expect(platformWindow.calls.last, 'closeApplication');
    });

    test('a question that throws keeps the window open', () async {
      controller.confirmClose = () async => throw StateError('no dialog');

      await controller.saveAndClose();

      expect(platformWindow.calls, isEmpty);
      expect(errors, hasLength(1));
    });

    test('without confirmClose the window closes as before', () async {
      controller.confirmClose = null;

      await controller.saveAndClose();

      expect(platformWindow.calls.last, 'closeApplication');
    });
  });

  group('ending the auto save session on quit', () {
    test('a confirmed close and a confirmed exit request end it, before '
        'the window closes', () async {
      final List<String> order = <String>[];

      controller.onQuitConfirmed = () async {
        order.add('endSession:${platformWindow.calls.length}');
      };
      confirmAnswers.add(true);

      await controller.saveAndClose();

      expect(order, <String>['endSession:0']);
      expect(platformWindow.calls.last, 'closeApplication');
    });

    test('a refused quit leaves it running', () async {
      int calls = 0;

      controller.onQuitConfirmed = () async => calls++;
      confirmAnswers.addAll(<bool>[false, false]);

      await controller.saveAndClose();
      expect(await controller.handleExitRequest(), AppExitResponse.cancel);

      expect(calls, 0);
    });

    test('an exit request ends it once, and a failure still quits', () async {
      int calls = 0;

      controller.onQuitConfirmed = () async {
        calls++;
        throw StateError('disk gone');
      };
      confirmAnswers.add(true);

      expect(await controller.handleExitRequest(), AppExitResponse.exit);
      expect(await controller.handleExitRequest(), AppExitResponse.exit);

      expect(calls, 1);
      expect(errors, <String>['Failed to end the auto save session']);
      expect(platformWindow.calls, <String>['getBounds']);
    });
  });

  group('an app exit request (Cmd+Q, the Dock, the last window closing)', () {
    test('confirmed: saves the placement and lets the app exit', () async {
      confirmAnswers.add(true);

      expect(await controller.handleExitRequest(), AppExitResponse.exit);

      expect(confirmCalls, 1);
      expect(platformWindow.calls, <String>['getBounds']);
      expect(settingsController.windowPlacement.bounds, platformWindow.bounds);
    });

    test('refused: cancels and saves nothing', () async {
      confirmAnswers.add(false);

      expect(await controller.handleExitRequest(), AppExitResponse.cancel);

      expect(platformWindow.calls, isEmpty);
      expect(settingsController.windowPlacement.isMaximized, isTrue);
    });

    test(
      'while a window close is asking, it cancels without asking again',
      () async {
        final Completer<bool> answer = Completer<bool>();

        controller.confirmClose = () {
          confirmCalls++;

          return answer.future;
        };

        final Future<void> close = controller.saveAndClose();

        expect(await controller.handleExitRequest(), AppExitResponse.cancel);
        expect(confirmCalls, 1);

        answer.complete(true);
        await close;
      },
    );

    test(
      'after a confirmed window close, it exits without asking again',
      () async {
        confirmAnswers.add(true);

        await controller.saveAndClose();

        expect(await controller.handleExitRequest(), AppExitResponse.exit);
        expect(confirmCalls, 1);
      },
    );

    test('after a confirmed exit request, a window close closes without '
        'asking again', () async {
      confirmAnswers.add(true);

      expect(await controller.handleExitRequest(), AppExitResponse.exit);

      platformWindow.calls.clear();
      await controller.saveAndClose();

      expect(confirmCalls, 1);
      expect(platformWindow.calls, <String>['hide', 'closeApplication']);
    });
  });
}
