// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

// Flutter's multi-window API is experimental: see
// `docs/plans/2026-12-07-detachable-tabs.md`, section 3.2.
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: implementation_imports

import 'package:flutter/src/widgets/_window_linux.dart' show WindowDragEdge;
import 'package:flutter/widgets.dart';
import 'package:mapiah/src/constants/mp_constants.dart';

/// The border of a panel's window without the system's title bar on Linux,
/// where such a window has none: rounded corners and a thin line around [child],
/// and edges and corners that resize the window, through [onResize].
class MPPanelBorderWidget extends StatelessWidget {
  final ValueChanged<WindowDragEdge> onResize;
  final Widget child;

  const MPPanelBorderWidget({
    super.key,
    required this.onResize,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    const double edge = mpPanelResizeEdgeSize;
    const double corner = mpPanelResizeCornerSize;

    /// Above the app of the panel, so there is no text direction yet.
    return Stack(
      alignment: Alignment.topLeft,
      textDirection: TextDirection.ltr,
      fit: StackFit.expand,
      children: <Widget>[
        ClipRRect(borderRadius: mpPanelBorderRadius, child: child),
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: mpPanelBorderColor),
              borderRadius: mpPanelBorderRadius,
            ),
          ),
        ),
        Positioned(
          left: corner,
          right: corner,
          top: 0,
          height: edge,
          child: _buildEdge(WindowDragEdge.north),
        ),
        Positioned(
          left: corner,
          right: corner,
          bottom: 0,
          height: edge,
          child: _buildEdge(WindowDragEdge.south),
        ),
        Positioned(
          left: 0,
          top: corner,
          bottom: corner,
          width: edge,
          child: _buildEdge(WindowDragEdge.west),
        ),
        Positioned(
          right: 0,
          top: corner,
          bottom: corner,
          width: edge,
          child: _buildEdge(WindowDragEdge.east),
        ),
        Positioned(
          left: 0,
          top: 0,
          width: corner,
          height: corner,
          child: _buildEdge(WindowDragEdge.northWest),
        ),
        Positioned(
          right: 0,
          top: 0,
          width: corner,
          height: corner,
          child: _buildEdge(WindowDragEdge.northEast),
        ),
        Positioned(
          left: 0,
          bottom: 0,
          width: corner,
          height: corner,
          child: _buildEdge(WindowDragEdge.southWest),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          width: corner,
          height: corner,
          child: _buildEdge(WindowDragEdge.southEast),
        ),
      ],
    );
  }

  Widget _buildEdge(WindowDragEdge edge) {
    return MouseRegion(
      cursor: switch (edge) {
        WindowDragEdge.north ||
        WindowDragEdge.south => SystemMouseCursors.resizeUpDown,
        WindowDragEdge.west ||
        WindowDragEdge.east => SystemMouseCursors.resizeLeftRight,
        WindowDragEdge.northWest ||
        WindowDragEdge.southEast => SystemMouseCursors.resizeUpLeftDownRight,
        WindowDragEdge.northEast ||
        WindowDragEdge.southWest => SystemMouseCursors.resizeUpRightDownLeft,
      },
      child: Listener(
        key: ValueKey<WindowDragEdge>(edge),
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) => onResize(edge),
      ),
    );
  }
}
