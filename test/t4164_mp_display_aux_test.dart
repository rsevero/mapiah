// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_display_aux.dart';
import 'package:mapiah/src/controllers/mp_window_placement_controller.dart';

void main() {
  test('on Windows and macOS the size of a screen is in physical pixels', () {
    expect(
      MPDisplayAux.logicalSizeFor(
        size: const Size(3840, 2160),
        devicePixelRatio: 2,
        isLinux: false,
      ),
      const Size(1920, 1080),
    );
  });

  test('on Linux it is already in logical pixels, so a window larger than '
      'half of a screen with scale 2 comes back with its size', () {
    final Size screen = MPDisplayAux.logicalSizeFor(
      size: const Size(2328, 1310),
      devicePixelRatio: 2,
      isLinux: true,
    );

    expect(screen, const Size(2328, 1310));
    expect(
      MPWindowPlacementController.isPlacementCompatibleWithDisplays(
        const Rect.fromLTWH(0, 0, 583, 712),
        <Rect>[Offset.zero & screen],
      ),
      isTrue,
    );
  });
}
