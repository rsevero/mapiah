// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:ui' show Size;

import 'package:mapiah/src/auxiliary/mp_window_title.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';

/// What shows the workspace windows: a thin layer between the model
/// (`MPGeneralController`'s windows) and the platform, so the model can be
/// tested with a fake and the experimental multi-window API is touched in
/// one place. See section 4.3 of `docs/plans/2026-12-07-detachable-tabs.md`.
abstract interface class MPWindowHost {
  /// Whether a window other than the main one can be shown. When `false`,
  /// detaching a tab and closing a window do nothing.
  bool get supportsMultipleWindows;

  /// Shows [window], a new window of the model, with an optional [size].
  Future<void> openWindow(MPWorkspaceWindowController window, {Size? size});

  void setTitle(MPWorkspaceWindowController window, String title);

  /// Brings [window] to the front.
  void activate(MPWorkspaceWindowController window);

  /// Closes [window], already removed from the model.
  void destroy(MPWorkspaceWindowController window);
}

/// The host of a single window, the main one: Mapiah's regular build.
class MPSingleWindowHost implements MPWindowHost {
  const MPSingleWindowHost();

  @override
  bool get supportsMultipleWindows => false;

  @override
  Future<void> openWindow(MPWorkspaceWindowController window, {Size? size}) {
    throw UnsupportedError('A single window host opens no other window.');
  }

  @override
  void setTitle(MPWorkspaceWindowController window, String title) {
    unawaited(mpSetWindowTitleIfAvailable(title));
  }

  /// The only window is always the one in front.
  @override
  void activate(MPWorkspaceWindowController window) {}

  @override
  void destroy(MPWorkspaceWindowController window) {
    throw UnsupportedError('A single window host closes no window.');
  }
}
