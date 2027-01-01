// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The mouse cursor of the drawing area, which shows [cursor] and changes it
/// without drawing a frame.
///
/// A [MouseRegion] that gets another cursor asks for a frame just to notice
/// it, and on the desktop each frame draws the whole window again. So the
/// [MouseRegion] of the drawing area always has this same object, which tells
/// the system about each change by itself.
class MPCanvasMouseCursor extends MouseCursor {
  final ValueNotifier<MouseCursor> _cursor = ValueNotifier<MouseCursor>(
    SystemMouseCursors.basic,
  );

  /// The sessions of the mice over the drawing area, by their device.
  final Map<int, _MPCanvasMouseCursorSession> _sessions =
      <int, _MPCanvasMouseCursorSession>{};

  MouseCursor get cursor => _cursor.value;

  set cursor(MouseCursor newCursor) {
    if (newCursor == _cursor.value) {
      return;
    }

    _cursor.value = newCursor;

    for (final _MPCanvasMouseCursorSession session in _sessions.values) {
      session.showCursor();
    }
  }

  /// Stops changing the cursor of [device], which left the drawing area.
  /// Flutter doesn't dispose the session of a mouse that leaves the window.
  void removeDevice(int device) {
    _sessions.remove(device);
  }

  MouseCursorSession _createShownSession(int device) =>
      cursor.createSession(device);

  @override
  MouseCursorSession createSession(int device) =>
      _MPCanvasMouseCursorSession(this, device);

  @override
  String get debugDescription => 'MPCanvasMouseCursor($cursor)';
}

class _MPCanvasMouseCursorSession extends MouseCursorSession {
  final MPCanvasMouseCursor _canvasCursor;

  /// The session of the cursor being shown.
  MouseCursorSession? _shownSession;

  _MPCanvasMouseCursorSession(this._canvasCursor, int device)
    : super(_canvasCursor, device);

  void showCursor() {
    unawaited(_showCursor());
  }

  Future<void> _showCursor() {
    final MouseCursorSession newSession = _canvasCursor._createShownSession(
      device,
    );

    _shownSession?.dispose();
    _shownSession = newSession;

    return newSession.activate();
  }

  @override
  Future<void> activate() {
    _canvasCursor._sessions[device] = this;

    return _showCursor();
  }

  @override
  void dispose() {
    if (identical(_canvasCursor._sessions[device], this)) {
      _canvasCursor._sessions.remove(device);
    }
    _shownSession?.dispose();
    _shownSession = null;
  }
}
