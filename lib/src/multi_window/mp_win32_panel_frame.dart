// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:ffi' as ffi;

/// The frame of a panel's native window without the system's title bar.
abstract interface class MPPanelFrame {
  /// Starts moving the window with the mouse, from where both are now.
  void startMove();

  /// Moves the window as much as the mouse moved since [startMove].
  void move();
}

/// The frame of a panel's native window on Windows, without the system's
/// title bar: Flutter's multi-window API has no option for it there. The
/// window keeps the border that resizes it, or gets a thin line when it can't
/// be resized; the panel's own title row moves
/// it, through [startMove] and [move]. See
/// `docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md`.
///
/// Only call it on Windows.
class MPWin32PanelFrame implements MPPanelFrame {
  /// `GWL_STYLE`.
  static const int _styleIndex = -16;

  /// `WS_CAPTION | WS_SYSMENU | WS_MAXIMIZEBOX`.
  static const int _titleBarStyle = 0x00C00000 | 0x00080000 | 0x00010000;

  /// `WS_THICKFRAME`: the border that resizes a window.
  static const int _resizeBorderStyle = 0x00040000;

  /// `WS_BORDER`, part of `WS_CAPTION`: a thin line around the window.
  static const int _lineBorderStyle = 0x00800000;

  /// `WS_POPUP`: Windows gives a title bar to any other top-level window.
  static const int _popupStyle = 0x80000000;

  /// `GWL_EXSTYLE`.
  static const int _extendedStyleIndex = -20;

  static const int _noSize = 0x0001;
  static const int _noMove = 0x0002;
  static const int _noZOrder = 0x0004;
  static const int _noActivate = 0x0010;
  static const int _frameChanged = 0x0020;

  /// Marks [move]'s moves for `windows/runner/panel_move_filter.cpp`, which
  /// refuses Flutter's own, of a panel along with its parent window. It has no
  /// other effect together with [_noZOrder].
  static const int _noOwnerZOrder = 0x0200;

  /// `RECT`: left, top, right and bottom.
  static const int _rectLength = 4;

  /// `POINT`: x and y.
  static const int _pointLength = 2;

  static const int _int32Bytes = 4;

  /// `DWMWA_WINDOW_CORNER_PREFERENCE` and `DWMWCP_ROUND`.
  static const int _cornerPreferenceAttribute = 33;
  static const int _roundCorners = 2;

  /// `LPTR`: fixed memory, set to zero.
  static const int _zeroedMemory = 0x0040;

  static final ffi.DynamicLibrary _user32 = ffi.DynamicLibrary.open(
    'user32.dll',
  );
  static final ffi.DynamicLibrary _kernel32 = ffi.DynamicLibrary.open(
    'kernel32.dll',
  );

  static final int Function(ffi.Pointer<ffi.Void>, int) _getStyle = _user32
      .lookupFunction<
        ffi.IntPtr Function(ffi.Pointer<ffi.Void>, ffi.Int32),
        int Function(ffi.Pointer<ffi.Void>, int)
      >('GetWindowLongPtrW');
  static final int Function(ffi.Pointer<ffi.Void>, int, int) _setStyle = _user32
      .lookupFunction<
        ffi.IntPtr Function(ffi.Pointer<ffi.Void>, ffi.Int32, ffi.IntPtr),
        int Function(ffi.Pointer<ffi.Void>, int, int)
      >('SetWindowLongPtrW');
  static final int Function(
    ffi.Pointer<ffi.Void>,
    ffi.Pointer<ffi.Void>,
    int,
    int,
    int,
    int,
    int,
  )
  _setPosition = _user32
      .lookupFunction<
        ffi.Int32 Function(
          ffi.Pointer<ffi.Void>,
          ffi.Pointer<ffi.Void>,
          ffi.Int32,
          ffi.Int32,
          ffi.Int32,
          ffi.Int32,
          ffi.Uint32,
        ),
        int Function(
          ffi.Pointer<ffi.Void>,
          ffi.Pointer<ffi.Void>,
          int,
          int,
          int,
          int,
          int,
        )
      >('SetWindowPos');
  static final int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Int32>)
  _getClientRect = _user32
      .lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Int32>),
        int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Int32>)
      >('GetClientRect');
  static final int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Int32>)
  _getWindowRect = _user32
      .lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Int32>),
        int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Int32>)
      >('GetWindowRect');
  static final int Function(ffi.Pointer<ffi.Void>) _getDpi = _user32
      .lookupFunction<
        ffi.Uint32 Function(ffi.Pointer<ffi.Void>),
        int Function(ffi.Pointer<ffi.Void>)
      >('GetDpiForWindow');
  static final int Function(ffi.Pointer<ffi.Int32>, int, int, int, int)
  _adjustRect = _user32
      .lookupFunction<
        ffi.Int32 Function(
          ffi.Pointer<ffi.Int32>,
          ffi.Uint32,
          ffi.Int32,
          ffi.Uint32,
          ffi.Uint32,
        ),
        int Function(ffi.Pointer<ffi.Int32>, int, int, int, int)
      >('AdjustWindowRectExForDpi');
  static final int Function(ffi.Pointer<ffi.Int32>) _getCursor = _user32
      .lookupFunction<
        ffi.Int32 Function(ffi.Pointer<ffi.Int32>),
        int Function(ffi.Pointer<ffi.Int32>)
      >('GetCursorPos');
  static final ffi.Pointer<ffi.Int32> Function(int, int) _allocate = _kernel32
      .lookupFunction<
        ffi.Pointer<ffi.Int32> Function(ffi.Uint32, ffi.IntPtr),
        ffi.Pointer<ffi.Int32> Function(int, int)
      >('LocalAlloc');
  static final ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Int32>) _free =
      _kernel32.lookupFunction<
        ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Int32>),
        ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Int32>)
      >('LocalFree');

  static final int Function(
    ffi.Pointer<ffi.Void>,
    int,
    ffi.Pointer<ffi.Int32>,
    int,
  )
  _setWindowAttribute = ffi.DynamicLibrary.open('dwmapi.dll')
      .lookupFunction<
        ffi.Int32 Function(
          ffi.Pointer<ffi.Void>,
          ffi.Uint32,
          ffi.Pointer<ffi.Int32>,
          ffi.Uint32,
        ),
        int Function(ffi.Pointer<ffi.Void>, int, ffi.Pointer<ffi.Int32>, int)
      >('DwmSetWindowAttribute');

  final ffi.Pointer<ffi.Void> _window;

  /// The mouse and the window's top left corner when the move started, in
  /// the screen's pixels.
  ({int cursorX, int cursorY, int left, int top})? _moveStart;

  MPWin32PanelFrame._(this._window);

  /// Takes the title bar off [window], keeping the size of its content, and
  /// returns its frame, or null, with the window as it was, when Windows
  /// refuses it.
  static MPWin32PanelFrame? withoutTitleBar(ffi.Pointer<ffi.Void> window) {
    final int oldStyle = _getStyle(window, _styleIndex);
    final List<int>? client = _readInts(
      _rectLength,
      (ffi.Pointer<ffi.Int32> rect) => _getClientRect(window, rect) != 0,
    );

    if ((oldStyle == 0) || (client == null)) {
      return null;
    }

    final int newStyle =
        (oldStyle & ~_titleBarStyle) |
        _popupStyle |
        (((oldStyle & _resizeBorderStyle) == 0) ? _lineBorderStyle : 0);
    final List<int>? frame = _readInts(_rectLength, (
      ffi.Pointer<ffi.Int32> rect,
    ) {
      for (int i = 0; i < _rectLength; i++) {
        rect[i] = client[i];
      }

      return _adjustRect(
            rect,
            newStyle,
            0,
            _getStyle(window, _extendedStyleIndex),
            _getDpi(window),
          ) !=
          0;
    });

    if (frame == null) {
      return null;
    }

    _setStyle(window, _styleIndex, newStyle);

    final bool isDone =
        _setPosition(
          window,
          ffi.nullptr,
          0,
          0,
          frame[2] - frame[0],
          frame[3] - frame[1],
          _noMove | _noZOrder | _noActivate | _frameChanged,
        ) !=
        0;

    if (!isDone) {
      _setStyle(window, _styleIndex, oldStyle);

      return null;
    }

    _askForRoundCorners(window);

    return MPWin32PanelFrame._(window);
  }

  /// Windows 11 doesn't always round a window without a title bar by itself.
  /// Windows 10, whose windows are all square, refuses it, which is no error.
  static void _askForRoundCorners(ffi.Pointer<ffi.Void> window) {
    _readInts(1, (ffi.Pointer<ffi.Int32> preference) {
      preference.value = _roundCorners;

      return _setWindowAttribute(
            window,
            _cornerPreferenceAttribute,
            preference,
            _int32Bytes,
          ) ==
          0;
    });
  }

  @override
  void startMove() {
    final List<int>? cursor = _readInts(
      _pointLength,
      (ffi.Pointer<ffi.Int32> point) => _getCursor(point) != 0,
    );
    final List<int>? rect = _readInts(
      _rectLength,
      (ffi.Pointer<ffi.Int32> rect) => _getWindowRect(_window, rect) != 0,
    );

    _moveStart = ((cursor == null) || (rect == null))
        ? null
        : (cursorX: cursor[0], cursorY: cursor[1], left: rect[0], top: rect[1]);
  }

  /// In the screen's pixels, as the window's own coordinates move with it.
  @override
  void move() {
    final List<int>? cursor = _readInts(
      _pointLength,
      (ffi.Pointer<ffi.Int32> point) => _getCursor(point) != 0,
    );

    if (cursor != null) {
      moveForCursor(cursor[0], cursor[1]);
    }
  }

  /// [move] with the mouse at [cursorX] and [cursorY].
  void moveForCursor(int cursorX, int cursorY) {
    final ({int cursorX, int cursorY, int left, int top})? start = _moveStart;

    if (start == null) {
      return;
    }

    _setPosition(
      _window,
      ffi.nullptr,
      start.left + cursorX - start.cursorX,
      start.top + cursorY - start.cursorY,
      0,
      0,
      _noSize | _noZOrder | _noActivate | _noOwnerZOrder,
    );
  }

  /// The [length] integers that [read] writes, or null when it fails.
  static List<int>? _readInts(
    int length,
    bool Function(ffi.Pointer<ffi.Int32>) read,
  ) {
    final ffi.Pointer<ffi.Int32> memory = _allocate(
      _zeroedMemory,
      length * _int32Bytes,
    );

    if (memory == ffi.nullptr) {
      return null;
    }

    try {
      return read(memory)
          ? <int>[for (int i = 0; i < length; i++) memory[i]]
          : null;
    } finally {
      _free(memory);
    }
  }
}
