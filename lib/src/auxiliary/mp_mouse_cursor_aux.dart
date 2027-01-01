// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class MPMouseCursorAux {
  /// The mouse cursor over a selected element, which can be dragged. Flutter
  /// has no [SystemMouseCursors.grab] on Windows, where it shows the plain
  /// arrow, so it is the four arrows there.
  static SystemMouseCursor get overSelected =>
      (defaultTargetPlatform == TargetPlatform.windows)
      ? SystemMouseCursors.move
      : SystemMouseCursors.grab;

  /// The mouse cursor over something the user can drag to move it. Flutter has
  /// no [SystemMouseCursors.move] on macOS, where it shows the plain arrow, so
  /// it is the open hand there.
  static SystemMouseCursor get move =>
      (defaultTargetPlatform == TargetPlatform.macOS)
      ? SystemMouseCursors.grab
      : SystemMouseCursors.move;

  /// The mouse cursor while the user drags it: the closed hand on macOS.
  static SystemMouseCursor get moving =>
      (defaultTargetPlatform == TargetPlatform.macOS)
      ? SystemMouseCursors.grabbing
      : SystemMouseCursors.move;
}
