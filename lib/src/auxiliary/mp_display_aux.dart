// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:ui';

import 'package:mapiah/src/auxiliary/mp_platform.dart';

/// The size of a screen in the pixels window sizes are given in.
class MPDisplayAux {
  /// The size of [display] in logical pixels.
  static Size logicalSize(Display display) {
    return logicalSizeFor(
      size: display.size,
      devicePixelRatio: display.devicePixelRatio,
      isLinux: MPPlatform.isLinux,
    );
  }

  /// [Display.size] is in physical pixels, but Flutter's Linux embedder
  /// (`fl_display_monitor.cc`) fills it with GDK's monitor geometry, which is
  /// already in logical pixels: dividing it by [devicePixelRatio] there would
  /// make a screen with scale 2 half its size.
  static Size logicalSizeFor({
    required Size size,
    required double devicePixelRatio,
    required bool isLinux,
  }) {
    return isLinux ? size : size / devicePixelRatio;
  }
}
