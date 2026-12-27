// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mobx/mobx.dart';
import 'package:native_mouse_cursor/native_mouse_cursor.dart';

/// A mouse cursor drawn by Mapiah. It only names the cursor: the canvas shows
/// what [MPCustomMouseCursorAux.resolve] returns for it.
class MPCustomMouseCursor extends MouseCursor {
  final String id;

  /// The cursor shown while the custom one isn't available.
  final SystemMouseCursor fallback;

  const MPCustomMouseCursor({required this.id, required this.fallback});

  @override
  MouseCursorSession createSession(int device) =>
      // A cursor that stands for another one has to create its session.
      // ignore: invalid_use_of_protected_member
      fallback.createSession(device);

  @override
  String get debugDescription => 'MPCustomMouseCursor($id)';
}

/// Trial of the native_mouse_cursor package, with a single cursor.
class MPCustomMouseCursorAux {
  static const MPCustomMouseCursor addPoint = MPCustomMouseCursor(
    id: 'mapiah_add_point',
    fallback: SystemMouseCursors.precise,
  );

  static final Observable<int> _readyCount = Observable<int>(0);

  /// Creates the cursors. Until it is called, as in the tests and in the
  /// Multiwindow build, [resolve] returns the fallbacks.
  static void register({required double devicePixelRatio}) {
    _configure(devicePixelRatio);
    NativeMouseCursor.draw(
      addPoint.id,
      size: const Size.square(mpCustomMouseCursorSize),
      painter: _paintAddPoint,
      shadow: null,
      hotspot: mpCustomMouseCursorHotspot,
    );
  }

  /// Creates the cursors again when the scale of the screen changes.
  static void updateDevicePixelRatio(double devicePixelRatio) {
    if (NativeMouseCursor.has(addPoint.id)) {
      _configure(devicePixelRatio);
    }
  }

  /// The cursor to show for [cursor]. Inside an `Observer`, it is worked out
  /// again when the custom cursors become available.
  static MouseCursor resolve(MouseCursor cursor) {
    _readyCount.value;

    return (cursor is MPCustomMouseCursor)
        ? NativeMouseCursor.get(cursor.id, fallback: cursor.fallback)
        : cursor;
  }

  static void _configure(double devicePixelRatio) {
    NativeMouseCursor.configure(
      devicePixelRatio: devicePixelRatio,
      onReady: () => runInAction(() => _readyCount.value++),
    );
  }

  /// A cross with a dot at its lower right, black with a white border so it is
  /// visible on light and dark drawings.
  static void _paintAddPoint(Canvas canvas, Size size) {
    const Offset center = mpCustomMouseCursorCrossCenter;
    const Offset horizontal = Offset(mpCustomMouseCursorCrossArm, 0);
    const Offset vertical = Offset(0, mpCustomMouseCursorCrossArm);
    final Paint border = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..strokeWidth = mpCustomMouseCursorBorderStrokeWidth
      ..strokeCap = StrokeCap.square;
    final Paint line = Paint()
      ..color = const Color(0xFF000000)
      ..strokeWidth = mpCustomMouseCursorStrokeWidth;

    for (final Paint paint in <Paint>[border, line]) {
      canvas.drawLine(center - horizontal, center + horizontal, paint);
      canvas.drawLine(center - vertical, center + vertical, paint);
    }

    canvas.drawCircle(
      mpCustomMouseCursorBadgeCenter,
      mpCustomMouseCursorBadgeRadius + mpCustomMouseCursorStrokeWidth,
      border,
    );
    canvas.drawCircle(
      mpCustomMouseCursorBadgeCenter,
      mpCustomMouseCursorBadgeRadius,
      line,
    );
  }
}
