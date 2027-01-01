// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

// Flutter's multi-window API is experimental: see
// `docs/plans/2026-12-07-detachable-tabs.md`, section 3.2.
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: implementation_imports

import 'package:flutter/src/widgets/_window.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/multi_window/mp_flutter_window_host.dart';
import 'package:mapiah/src/multi_window/mp_gtk_panel_frame.dart';
import 'package:mapiah/src/multi_window/mp_panel_border_widget.dart';
import 'package:mapiah/src/multi_window/mp_win32_panel_frame.dart';
import 'package:mapiah/src/multi_window/mp_window_first_size_widget.dart';
import 'package:material_ui/material_ui.dart';

/// The root widget of the Mapiah Multiwindow build: every window [host]
/// shows, each in its own view, with the widget [buildWindow] gives for it,
/// then every panel, with [buildPanel]'s.
class MPMultiWindowRoot extends StatelessWidget {
  final MPFlutterWindowHost host;
  final Widget Function(MPWorkspaceWindowController window) buildWindow;
  final Widget Function(MPFlutterPanel panel) buildPanel;

  const MPMultiWindowRoot({
    super.key,
    required this.host,
    required this.buildWindow,
    required this.buildPanel,
  });

  /// A sub-panel is measured whatever its window's size, so it doesn't wait
  /// for it.
  Widget _buildDialogPanel(MPFlutterPanel panel) {
    final Widget app = buildPanel(panel);

    if (panel.isContentSized) {
      return app;
    }

    final MPPanelFrame? frame = panel.frame;
    final Widget content = MPWindowFirstSizeWidget(child: app);

    return (frame is MPGtkPanelFrame)
        ? MPPanelBorderWidget(onResize: frame.resize, child: content)
        : content;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: host,
      builder: (BuildContext context, Widget? child) {
        return ViewCollection(
          views: <Widget>[
            for (final MPFlutterWindow shown in host.windows)
              Window(
                key: ValueKey<int>(shown.window.windowID),
                controller: shown.controller,
                child: MPWindowFirstSizeWidget(
                  child: buildWindow(shown.window),
                ),
              ),
            for (final MPFlutterPanel panel in host.panels)
              switch (panel.kind) {
                MPPanelKind.dialog => DialogWindow(
                  key: ValueKey<String>('MPPanel${panel.panelID}'),
                  controller: panel.controller as DialogWindowController,
                  child: _buildDialogPanel(panel),
                ),
                MPPanelKind.satellite => SatelliteWindow(
                  key: ValueKey<String>('MPPanel${panel.panelID}'),
                  controller: panel.controller as SatelliteWindowController,
                  child: buildPanel(panel),
                ),
                MPPanelKind.popup => PopupWindow(
                  key: ValueKey<String>('MPPanel${panel.panelID}'),
                  controller: panel.controller as PopupWindowController,
                  child: ClipRRect(
                    borderRadius: mpPanelBorderRadius,
                    child: buildPanel(panel),
                  ),
                ),
              },
          ],
        );
      },
    );
  }
}
