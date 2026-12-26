// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The modifiers of the platform a test runs as, set with
/// `TargetPlatformVariant`.
class MPShortcutTestAux {
  static bool get _isMacOS => defaultTargetPlatform == TargetPlatform.macOS;

  /// Command on macOS, Ctrl on the others.
  static LogicalKeyboardKey get mainModifier =>
      _isMacOS ? LogicalKeyboardKey.metaLeft : LogicalKeyboardKey.controlLeft;

  /// The one that isn't the main modifier: Control on macOS, and Super or the
  /// Windows key on the others.
  static LogicalKeyboardKey get otherModifier =>
      _isMacOS ? LogicalKeyboardKey.controlLeft : LogicalKeyboardKey.metaLeft;
}
