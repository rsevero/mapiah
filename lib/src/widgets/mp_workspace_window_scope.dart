// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/widgets.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';

/// Lets the widgets of a workspace window find their window: its sidebar,
/// its tabs and its shortcuts act on that window, not on the active one.
/// `MPWorkspaceWindowWidget` puts it above each window's subtree.
class MPWorkspaceWindowScope extends InheritedWidget {
  const MPWorkspaceWindowScope({
    super.key,
    required this.window,
    required super.child,
  });

  final MPWorkspaceWindowController window;

  /// The window of [context], or `null` outside every window's subtree,
  /// such as in a dialog's route. With [listen], [context] rebuilds when its
  /// window changes: pass `false` from event handlers, outside a build.
  static MPWorkspaceWindowController? maybeOf(
    BuildContext context, {
    bool listen = true,
  }) {
    final MPWorkspaceWindowScope? scope = listen
        ? context.dependOnInheritedWidgetOfExactType<MPWorkspaceWindowScope>()
        : context.getInheritedWidgetOfExactType<MPWorkspaceWindowScope>();

    return scope?.window;
  }

  /// The window of [context]. Outside every window's subtree, such as in a
  /// dialog's route or in a test that builds a sidebar widget on its own,
  /// the main window. [listen] as in [maybeOf].
  static MPWorkspaceWindowController of(
    BuildContext context, {
    bool listen = true,
  }) =>
      maybeOf(context, listen: listen) ??
      MPLocator().mpGeneralController.mainWindow;

  @override
  bool updateShouldNotify(MPWorkspaceWindowScope oldWidget) =>
      !identical(window, oldWidget.window);
}
