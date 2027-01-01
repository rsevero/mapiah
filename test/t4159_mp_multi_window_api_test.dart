// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

// Flutter's multi-window API is experimental: see
// `docs/plans/2026-12-07-detachable-tabs.md`, section 3.2.
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: implementation_imports

import 'package:flutter/src/foundation/_features.dart';
import 'package:flutter/src/widgets/_window.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The Mapiah Multiwindow build depends on Flutter's experimental
/// multi-window API, which may change in any Flutter upgrade. This test
/// names every part of it Mapiah uses, so an upgrade that removes or changes
/// one fails `flutter analyze` and `flutter test` instead of the release.
/// See `docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md`.
void main() {
  test('the multi-window API Mapiah uses exists', () {
    final bool wasWindowingEnabled = isWindowingEnabled;

    isWindowingEnabled = wasWindowingEnabled;

    final WindowController Function({
      required Size size,
      BoxConstraints? constraints,
      String? title,
      WindowControllerDelegate? delegate,
    })
    createController = WindowController.new;
    final Window Function({
      Key? key,
      required WindowController controller,
      required Widget child,
    })
    createWindow = Window.new;
    final ViewCollection Function({Key? key, required List<Widget> views})
    createViewCollection = ViewCollection.new;
    final void Function(Widget app) run = runWidget;

    void useController(WindowController controller) {
      controller.setTitle('');
      controller.activate();
      controller.setSize(Size.zero);
      controller.setMaximized(false);
      controller.destroy();
      final bool isActivated = controller.isActivated;
      final bool isMaximized = controller.isMaximized;
      final Size contentSize = controller.contentSize;

      expect(<Object>[isActivated, isMaximized, contentSize], isNotEmpty);
    }

    final WindowControllerDelegate delegate = WindowControllerDelegate();

    expect(<Object>[
      createController,
      createWindow,
      createViewCollection,
      run,
      useController,
      delegate.onWindowCloseRequested,
      delegate.onWindowDestroyed,
    ], hasLength(7));
  });
}
