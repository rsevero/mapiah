// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
@TestOn('windows')
library;

import 'dart:ffi' as ffi;
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/multi_window/mp_win32_panel_frame.dart';

typedef _Window = ffi.Pointer<ffi.Void>;

/// `WS_OVERLAPPEDWINDOW`, without the minimize button, as Flutter's satellite
/// windows.
const int _satelliteStyle = 0x00CF0000 & ~0x00020000;
const int _captionStyle = 0x00C00000;
const int _resizeBorderStyle = 0x00040000;
const int _lineBorderStyle = 0x00800000;

/// The real thing: a hidden native window, never shown.
void main() {
  /// `@TestOn` has no effect in the shards of scripts/test_fast.sh, which import
  /// this file: without this, it would load Windows libraries on any platform.
  if (!Platform.isWindows) {
    return;
  }

  final ffi.DynamicLibrary user32 = ffi.DynamicLibrary.open('user32.dll');
  final ffi.DynamicLibrary kernel32 = ffi.DynamicLibrary.open('kernel32.dll');
  final ffi.Pointer<ffi.Int32> Function(int, int) allocate = kernel32
      .lookupFunction<
        ffi.Pointer<ffi.Int32> Function(ffi.Uint32, ffi.IntPtr),
        ffi.Pointer<ffi.Int32> Function(int, int)
      >('LocalAlloc');
  final int Function(_Window) destroy = user32
      .lookupFunction<ffi.Int32 Function(_Window), int Function(_Window)>(
        'DestroyWindow',
      );
  final int Function(_Window, int) getStyle = user32
      .lookupFunction<
        ffi.IntPtr Function(_Window, ffi.Int32),
        int Function(_Window, int)
      >('GetWindowLongPtrW');

  late _Window window;
  late ffi.Pointer<ffi.Int32> memory;

  List<int> rectOf(String function) {
    user32.lookupFunction<
      ffi.Int32 Function(_Window, ffi.Pointer<ffi.Int32>),
      int Function(_Window, ffi.Pointer<ffi.Int32>)
    >(function)(window, memory);

    return <int>[for (int i = 0; i < 4; i++) memory[i]];
  }

  setUp(() {
    /// Zeroed, with room for a RECT and the class name.
    memory = allocate(0x0040, 64);

    final ffi.Pointer<ffi.Uint16> className = (memory + 8).cast<ffi.Uint16>();
    const String name = 'STATIC';

    for (int i = 0; i < name.length; i++) {
      className[i] = name.codeUnitAt(i);
    }

    window =
        user32.lookupFunction<
          _Window Function(
            ffi.Uint32,
            ffi.Pointer<ffi.Uint16>,
            ffi.Pointer<ffi.Uint16>,
            ffi.Uint32,
            ffi.Int32,
            ffi.Int32,
            ffi.Int32,
            ffi.Int32,
            _Window,
            _Window,
            _Window,
            _Window,
          ),
          _Window Function(
            int,
            ffi.Pointer<ffi.Uint16>,
            ffi.Pointer<ffi.Uint16>,
            int,
            int,
            int,
            int,
            int,
            _Window,
            _Window,
            _Window,
            _Window,
          )
        >('CreateWindowExW')(
          0,
          className,
          ffi.nullptr,
          _satelliteStyle,
          100,
          120,
          400,
          300,
          ffi.nullptr,
          ffi.nullptr,
          ffi.nullptr,
          ffi.nullptr,
        );
    expect(window, isNot(ffi.nullptr));
  });

  tearDown(() {
    destroy(window);
    kernel32.lookupFunction<
      ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Int32>),
      ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Int32>)
    >('LocalFree')(memory);
  });

  test('takes the title bar off, keeping the content\'s size and the border '
      'that resizes', () {
    final List<int> contentBefore = rectOf('GetClientRect');
    final List<int> windowBefore = rectOf('GetWindowRect');

    expect(getStyle(window, -16) & _captionStyle, _captionStyle);
    expect(MPWin32PanelFrame.withoutTitleBar(window), isNotNull);

    final List<int> windowAfter = rectOf('GetWindowRect');

    expect(getStyle(window, -16) & _captionStyle, 0);
    expect(getStyle(window, -16) & _resizeBorderStyle, _resizeBorderStyle);
    expect(rectOf('GetClientRect'), contentBefore);
    expect(windowAfter.take(2), windowBefore.take(2));
    expect(windowAfter[3], lessThan(windowBefore[3]));
  });

  test('a window that can\'t be resized gets a thin line around it', () {
    user32.lookupFunction<
      ffi.IntPtr Function(_Window, ffi.Int32, ffi.IntPtr),
      int Function(_Window, int, int)
    >('SetWindowLongPtrW')(window, -16, _satelliteStyle & ~_resizeBorderStyle);

    expect(MPWin32PanelFrame.withoutTitleBar(window), isNotNull);
    expect(getStyle(window, -16) & _captionStyle, _lineBorderStyle);
    expect(getStyle(window, -16) & _resizeBorderStyle, 0);
  });

  test('moves as much as the mouse, keeping its size', () {
    final MPWin32PanelFrame frame = MPWin32PanelFrame.withoutTitleBar(window)!;
    final List<int> before = rectOf('GetWindowRect');

    frame.moveForCursor(0, 0);
    expect(rectOf('GetWindowRect'), before, reason: 'not started');

    frame.startMove();
    frame.moveForCursor(500, 500);

    final List<int> first = rectOf('GetWindowRect');

    frame.moveForCursor(530, 480);

    expect(rectOf('GetWindowRect'), <int>[
      first[0] + 30,
      first[1] - 20,
      first[2] + 30,
      first[3] - 20,
    ]);
    expect(first[2] - first[0], before[2] - before[0]);
    expect(first[3] - first[1], before[3] - before[1]);
  });

  test('a window that doesn\'t exist has no frame', () {
    expect(MPWin32PanelFrame.withoutTitleBar(ffi.nullptr), isNull);
  });
}
