// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_settings_controller.dart';
import 'package:mapiah/src/controllers/mp_window_placement_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/mp_window_placement.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:window_manager/window_manager.dart';

class _FakePlatformWindow implements MPPlatformWindow {
  final List<String> calls = <String>[];
  bool maximized = false;
  bool fullScreen = false;
  Rect bounds = const Rect.fromLTWH(10, 20, 800, 600);
  List<Rect> displayBounds = <Rect>[const Rect.fromLTWH(0, 0, 1920, 1080)];
  Future<void> Function()? closeHandler;

  /// False simulates Wayland, where a client can't place its own window.
  @override
  bool canSetPosition = true;

  @override
  Future<void> closeApplication() async {
    calls.add('closeApplication');
  }

  @override
  Future<void> ensureInitialized() async {
    calls.add('ensureInitialized');
  }

  @override
  Future<Rect> getBounds() async {
    calls.add('getBounds');

    return bounds;
  }

  @override
  Future<List<Rect>> getDisplayBounds() async {
    calls.add('getDisplayBounds');

    return displayBounds;
  }

  @override
  Future<bool> isFullScreen() async {
    calls.add('isFullScreen');

    return fullScreen;
  }

  @override
  Future<bool> isMaximized() async {
    calls.add('isMaximized');

    return maximized;
  }

  @override
  Future<void> maximize() async {
    calls.add('maximize');
    maximized = true;
  }

  @override
  Future<void> hide() async {
    calls.add('hide');
  }

  @override
  void setCloseHandler(Future<void> Function() closeHandler) {
    calls.add('setCloseHandler');
    this.closeHandler = closeHandler;
  }

  @override
  Future<void> setBounds(Rect bounds) async {
    calls.add('setBounds');
    this.bounds = bounds;
  }

  @override
  Future<void> setSize(Size size) async {
    calls.add('setSize');
    bounds = bounds.topLeft & size;
  }

  @override
  Future<void> setPreventClose(bool preventClose) async {
    calls.add('setPreventClose:$preventClose');
  }

  @override
  Future<void> unmaximize() async {
    calls.add('unmaximize');
    maximized = false;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('window placement defaults to maximized', () async {
    final MPSettingsController settingsController = MPSettingsController();

    await settingsController.initialized;

    expect(settingsController.windowPlacement.isMaximized, isTrue);
    expect(settingsController.windowPlacement.bounds, isNull);
    expect(
      settingsController.getStringWithDefault(
        MPSettingID.Internal_WindowPlacement,
      ),
      MPWindowPlacement.maximizedSettingValue,
    );
  });

  test('windowed placement round-trips through its setting value', () {
    const Rect bounds = Rect.fromLTWH(-120, 45, 1280, 720);
    final MPWindowPlacement placement = MPWindowPlacement.windowed(
      bounds: bounds,
    );

    final MPWindowPlacement? restored = MPWindowPlacement.tryParse(
      placement.toSettingValue(),
    );

    expect(restored, isNotNull);
    expect(restored!.isMaximized, isFalse);
    expect(restored.bounds, bounds);
  });

  test('malformed window placement is rejected', () {
    expect(MPWindowPlacement.tryParse('not-json'), isNull);
    expect(
      MPWindowPlacement.tryParse('{"left":0,"top":0,"width":0,"height":720}'),
      isNull,
    );
    expect(
      MPWindowPlacement.tryParse(
        '{"left":0,"top":0,"width":"wide","height":720}',
      ),
      isNull,
    );
  });

  test('window lifecycle applies the default maximized placement', () async {
    final MPSettingsController settingsController = MPSettingsController();
    final _FakePlatformWindow platformWindow = _FakePlatformWindow();

    await settingsController.initialized;

    final MPWindowPlacementController controller = MPWindowPlacementController(
      settingsController: settingsController,
      platformWindow: platformWindow,
      onError: (String _, Object _, StackTrace _) {},
    );

    await controller.initialize();

    expect(platformWindow.maximized, isTrue);
    expect(platformWindow.closeHandler, isNotNull);
    expect(platformWindow.calls, <String>[
      'ensureInitialized',
      'setCloseHandler',
      'setPreventClose:true',
      'maximize',
    ]);
  });

  test('window lifecycle restores saved normal bounds', () async {
    const Rect savedBounds = Rect.fromLTWH(25, 35, 1024, 768);
    final MPSettingsController settingsController = MPSettingsController();
    final _FakePlatformWindow platformWindow = _FakePlatformWindow()
      ..maximized = true;

    await settingsController.initialized;
    await settingsController.setWindowPlacement(
      MPWindowPlacement.windowed(bounds: savedBounds),
    );

    final MPWindowPlacementController controller = MPWindowPlacementController(
      settingsController: settingsController,
      platformWindow: platformWindow,
      onError: (String _, Object _, StackTrace _) {},
    );

    await controller.initialize();

    expect(platformWindow.maximized, isFalse);
    expect(platformWindow.bounds, savedBounds);
    expect(
      platformWindow.calls,
      containsAllInOrder(<String>[
        'ensureInitialized',
        'setCloseHandler',
        'setPreventClose:true',
        'getDisplayBounds',
        'unmaximize',
        'setBounds',
      ]),
    );
  });

  test(
    'window lifecycle maximizes placement from a disconnected display',
    () async {
      const Rect savedBounds = Rect.fromLTWH(2200, 100, 1024, 768);
      final MPSettingsController settingsController = MPSettingsController();
      final _FakePlatformWindow platformWindow = _FakePlatformWindow();

      await settingsController.initialized;
      await settingsController.setWindowPlacement(
        MPWindowPlacement.windowed(bounds: savedBounds),
      );

      final MPWindowPlacementController controller =
          MPWindowPlacementController(
            settingsController: settingsController,
            platformWindow: platformWindow,
            onError: (String _, Object _, StackTrace _) {},
          );

      await controller.initialize();

      expect(platformWindow.maximized, isTrue);
      expect(platformWindow.bounds, isNot(savedBounds));
      expect(
        platformWindow.calls,
        containsAllInOrder(<String>[
          'ensureInitialized',
          'setCloseHandler',
          'setPreventClose:true',
          'getDisplayBounds',
          'maximize',
        ]),
      );
      expect(platformWindow.calls, isNot(contains('setBounds')));
    },
  );

  test('partly visible placement remains compatible', () {
    const Rect savedBounds = Rect.fromLTWH(-30, 100, 1024, 768);
    final List<Rect> displayBounds = <Rect>[
      const Rect.fromLTWH(0, 0, 1920, 1080),
    ];

    expect(
      MPWindowPlacementController.isPlacementCompatibleWithDisplays(
        savedBounds,
        displayBounds,
      ),
      isTrue,
    );
  });

  test('placement larger than the current desktop is incompatible', () {
    const Rect savedBounds = Rect.fromLTWH(0, 0, 2560, 1440);
    final List<Rect> displayBounds = <Rect>[
      const Rect.fromLTWH(0, 0, 1920, 1080),
    ];

    expect(
      MPWindowPlacementController.isPlacementCompatibleWithDisplays(
        savedBounds,
        displayBounds,
      ),
      isFalse,
    );
  });

  test('closing a normal window persists its bounds', () async {
    const Rect closingBounds = Rect.fromLTWH(-50, 75, 1440, 900);
    final MPSettingsController settingsController = MPSettingsController();
    final _FakePlatformWindow platformWindow = _FakePlatformWindow()
      ..bounds = closingBounds;

    await settingsController.initialized;

    final MPWindowPlacementController controller = MPWindowPlacementController(
      settingsController: settingsController,
      platformWindow: platformWindow,
      onError: (String _, Object _, StackTrace _) {},
    );

    await controller.saveAndClose();

    final MPSettingsController reloadedSettingsController =
        MPSettingsController();

    await reloadedSettingsController.initialized;

    expect(settingsController.windowPlacement.isMaximized, isFalse);
    expect(settingsController.windowPlacement.bounds, closingBounds);
    expect(reloadedSettingsController.windowPlacement.isMaximized, isFalse);
    expect(reloadedSettingsController.windowPlacement.bounds, closingBounds);
    expect(platformWindow.calls, <String>[
      'isMaximized',
      'isFullScreen',
      'getBounds',
      'hide',
      'closeApplication',
    ]);
  });

  test('closing a maximized window persists maximized state', () async {
    final MPSettingsController settingsController = MPSettingsController();
    final _FakePlatformWindow platformWindow = _FakePlatformWindow()
      ..maximized = true;

    await settingsController.initialized;

    final MPWindowPlacementController controller = MPWindowPlacementController(
      settingsController: settingsController,
      platformWindow: platformWindow,
      onError: (String _, Object _, StackTrace _) {},
    );

    await controller.saveAndClose();

    expect(settingsController.windowPlacement.isMaximized, isTrue);
    expect(platformWindow.calls, <String>[
      'isMaximized',
      'hide',
      'closeApplication',
    ]);
  });

  test('desktop shutdown force closes the native window', () async {
    final _FakeNativeWindow window = _FakeNativeWindow();
    bool exited = false;
    final MPWindowManagerPlatform platformWindow = MPWindowManagerPlatform(
      currentWindowProvider: () => window,
      exitApplication: () async {
        exited = true;
      },
    );

    await platformWindow.ensureInitialized();
    await platformWindow.setPreventClose(true);
    await platformWindow.closeApplication();

    expect(window.closeCount, 1);
    expect(exited, isFalse);

    // The close request that closeApplication starts is not cancelled.
    final _FakeEventRequest request = _FakeEventRequest();

    window.emit(WindowCloseRequestedEvent(windowId: 1, request: request));

    expect(request.isCancelled, isFalse);
  });

  test('desktop shutdown exits when the window cannot close', () async {
    final _FakeNativeWindow window = _FakeNativeWindow()..closes = false;
    bool exited = false;
    final MPWindowManagerPlatform platformWindow = MPWindowManagerPlatform(
      currentWindowProvider: () => window,
      exitApplication: () async {
        exited = true;
      },
    );

    await platformWindow.ensureInitialized();
    await platformWindow.closeApplication();

    expect(window.closeCount, 1);
    expect(exited, isTrue);
  });

  test('a user close request is cancelled and handled', () async {
    final _FakeNativeWindow window = _FakeNativeWindow();
    int closeHandlerCount = 0;
    final MPWindowManagerPlatform platformWindow = MPWindowManagerPlatform(
      currentWindowProvider: () => window,
      exitApplication: () async {},
    );

    await platformWindow.ensureInitialized();
    platformWindow.setCloseHandler(() async {
      closeHandlerCount++;
    });
    await platformWindow.setPreventClose(true);

    final _FakeEventRequest request = _FakeEventRequest();

    window.emit(WindowCloseRequestedEvent(windowId: 1, request: request));

    expect(request.isCancelled, isTrue);
    expect(closeHandlerCount, 1);
  });

  test(
    'without positioning, the saved size is restored, not the position',
    () async {
      const Rect savedBounds = Rect.fromLTWH(25, 35, 1024, 768);
      final MPSettingsController settingsController = MPSettingsController();
      final _FakePlatformWindow platformWindow = _FakePlatformWindow()
        ..canSetPosition = false
        ..maximized = true
        ..bounds = const Rect.fromLTWH(0, 0, 800, 600);

      await settingsController.initialized;
      await settingsController.setWindowPlacement(
        MPWindowPlacement.windowed(bounds: savedBounds),
      );

      final MPWindowPlacementController controller =
          MPWindowPlacementController(
            settingsController: settingsController,
            platformWindow: platformWindow,
            onError: (String _, Object _, StackTrace _) {},
          );

      await controller.initialize();

      expect(platformWindow.maximized, isFalse);
      expect(platformWindow.bounds.size, savedBounds.size);
      expect(platformWindow.calls, isNot(contains('setBounds')));
      expect(
        platformWindow.calls,
        containsAllInOrder(<String>[
          'getDisplayBounds',
          'unmaximize',
          'setSize',
        ]),
      );
    },
  );

  test(
    'without positioning, a saved size that no display fits maximizes',
    () async {
      final MPSettingsController settingsController = MPSettingsController();
      final _FakePlatformWindow platformWindow = _FakePlatformWindow()
        ..canSetPosition = false;

      await settingsController.initialized;
      await settingsController.setWindowPlacement(
        MPWindowPlacement.windowed(
          bounds: const Rect.fromLTWH(0, 0, 2560, 1440),
        ),
      );

      final MPWindowPlacementController controller =
          MPWindowPlacementController(
            settingsController: settingsController,
            platformWindow: platformWindow,
            onError: (String _, Object _, StackTrace _) {},
          );

      await controller.initialize();

      expect(platformWindow.maximized, isTrue);
      expect(platformWindow.calls, isNot(contains('setSize')));
    },
  );

  test('without positioning, closing saves the size and keeps the last real '
      'position', () async {
    final MPSettingsController settingsController = MPSettingsController();
    final _FakePlatformWindow platformWindow = _FakePlatformWindow()
      ..canSetPosition = false
      // What GTK reports on Wayland: the real size, a made-up position.
      ..bounds = const Rect.fromLTWH(0, 0, 711, 859);

    await settingsController.initialized;
    await settingsController.setWindowPlacement(
      MPWindowPlacement.windowed(
        bounds: const Rect.fromLTWH(300, 200, 1024, 768),
      ),
    );

    final MPWindowPlacementController controller = MPWindowPlacementController(
      settingsController: settingsController,
      platformWindow: platformWindow,
      onError: (String _, Object _, StackTrace _) {},
    );

    await controller.saveAndClose();

    expect(
      settingsController.windowPlacement.bounds,
      const Rect.fromLTWH(300, 200, 711, 859),
    );
  });

  test('without positioning and no saved position, closing saves the size at '
      'the origin', () async {
    final MPSettingsController settingsController = MPSettingsController();
    final _FakePlatformWindow platformWindow = _FakePlatformWindow()
      ..canSetPosition = false
      ..bounds = const Rect.fromLTWH(0, 0, 711, 859);

    await settingsController.initialized;

    final MPWindowPlacementController controller = MPWindowPlacementController(
      settingsController: settingsController,
      platformWindow: platformWindow,
      onError: (String _, Object _, StackTrace _) {},
    );

    await controller.saveAndClose();

    expect(
      settingsController.windowPlacement.bounds,
      const Rect.fromLTWH(0, 0, 711, 859),
    );
  });

  group('MPWindowManagerPlatform.isWaylandBackend', () {
    test('a Wayland display without GDK_BACKEND is Wayland', () {
      expect(
        MPWindowManagerPlatform.isWaylandBackend(<String, String>{
          'WAYLAND_DISPLAY': 'wayland-1',
          'DISPLAY': ':0',
        }),
        isTrue,
      );
    });

    test('GDK_BACKEND=x11 runs under X11 even in a Wayland session', () {
      expect(
        MPWindowManagerPlatform.isWaylandBackend(<String, String>{
          'WAYLAND_DISPLAY': 'wayland-1',
          'GDK_BACKEND': 'x11',
        }),
        isFalse,
      );
    });

    test('GDK_BACKEND\'s first choice decides', () {
      expect(
        MPWindowManagerPlatform.isWaylandBackend(<String, String>{
          'WAYLAND_DISPLAY': 'wayland-1',
          'GDK_BACKEND': 'wayland,x11',
        }),
        isTrue,
      );
      expect(
        MPWindowManagerPlatform.isWaylandBackend(<String, String>{
          'WAYLAND_DISPLAY': 'wayland-1',
          'GDK_BACKEND': 'x11,wayland',
        }),
        isFalse,
      );
    });

    test('an X11 session is not Wayland', () {
      expect(
        MPWindowManagerPlatform.isWaylandBackend(<String, String>{
          'DISPLAY': ':0',
        }),
        isFalse,
      );
    });
  });

  test('the window has a minimum size, also for a smaller saved one', () async {
    final _FakeNativeWindow window = _FakeNativeWindow();
    final MPWindowManagerPlatform platformWindow = MPWindowManagerPlatform(
      currentWindowProvider: () => window,
      exitApplication: () async {},
    );

    await platformWindow.ensureInitialized();

    expect(
      window.received[const Symbol('minimumSize=')],
      mpMinWindowSize.toNative(),
    );

    await platformWindow.setBounds(const Rect.fromLTWH(10, 20, 900, 150));

    expect(
      window.received[const Symbol('bounds=')],
      Rect.fromLTWH(10, 20, 900, mpMinWindowSize.height).toNative(),
    );

    await platformWindow.setSize(const Size(100, 700));

    expect(
      window.received[#setSize],
      Size(mpMinWindowSize.width, 700).toNative(),
    );
  });

  test('initialization fails without a native window', () async {
    final MPWindowManagerPlatform platformWindow = MPWindowManagerPlatform(
      currentWindowProvider: () => null,
      exitApplication: () async {},
    );

    await expectLater(platformWindow.ensureInitialized(), throwsStateError);
  });
}

class _FakeNativeWindow implements Window {
  final List<FutureOr<void> Function(WindowEvent)> _listeners =
      <FutureOr<void> Function(WindowEvent)>[];
  bool closes = true;
  int closeCount = 0;

  /// The value each other member was last set to, or called with first.
  final Map<Symbol, Object?> received = <Symbol, Object?>{};

  void emit(WindowEvent event) {
    for (final FutureOr<void> Function(WindowEvent) listener in _listeners) {
      listener(event);
    }
  }

  @override
  ListenerId addListener(FutureOr<void> Function(WindowEvent) callback) {
    _listeners.add(callback);

    return _listeners.length;
  }

  @override
  bool close() {
    closeCount++;

    return closes;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.isSetter || (invocation.memberName == #setSize)) {
      received[invocation.memberName] = invocation.positionalArguments.first;

      return null;
    }

    return super.noSuchMethod(invocation);
  }
}

class _FakeEventRequest implements EventRequest {
  bool _isCancelled = false;

  @override
  bool get isCancelled => _isCancelled;

  @override
  bool cancel() {
    _isCancelled = true;

    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
