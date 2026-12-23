// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_mouse_cursor_aux.dart';

void main() {
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('the move cursors are the hands on macOS only', () {
    for (final TargetPlatform platform in TargetPlatform.values) {
      debugDefaultTargetPlatformOverride = platform;

      expect(
        MPMouseCursorAux.move,
        (platform == TargetPlatform.macOS)
            ? SystemMouseCursors.grab
            : SystemMouseCursors.move,
        reason: '$platform',
      );
      expect(
        MPMouseCursorAux.moving,
        (platform == TargetPlatform.macOS)
            ? SystemMouseCursors.grabbing
            : SystemMouseCursors.move,
        reason: '$platform',
      );
    }
  });
}
