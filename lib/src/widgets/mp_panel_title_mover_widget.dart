// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/widgets.dart';
import 'package:mapiah/src/auxiliary/mp_mouse_cursor_aux.dart';
import 'package:mapiah/src/controllers/mp_window_host.dart';

/// The title in a [panel], which moves the panel's window where the system
/// gives it no title bar: with the main button, as a title bar, or with the
/// secondary one, as in the drawing area. Elsewhere it is only [child].
class MPPanelTitleMoverWidget extends StatefulWidget {
  final MPPanelHandle? panel;
  final Widget child;

  const MPPanelTitleMoverWidget({
    super.key,
    required this.panel,
    required this.child,
  });

  @override
  State<MPPanelTitleMoverWidget> createState() =>
      _MPPanelTitleMoverWidgetState();
}

class _MPPanelTitleMoverWidgetState extends State<MPPanelTitleMoverWidget> {
  /// Whether a mouse button is down on the title.
  bool _isMovingPanel = false;

  @override
  Widget build(BuildContext context) {
    final MPPanelHandle? panel = widget.panel;

    if ((panel == null) || !panel.isMovedByContent) {
      return widget.child;
    }

    return MouseRegion(
      cursor: _isMovingPanel ? MPMouseCursorAux.moving : MPMouseCursorAux.move,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) {
          _setIsMovingPanel(true);
          panel.startMove();
        },
        onPointerMove: (_) => panel.move(),
        onPointerUp: (_) => _setIsMovingPanel(false),
        onPointerCancel: (_) => _setIsMovingPanel(false),
        child: widget.child,
      ),
    );
  }

  void _setIsMovingPanel(bool isMovingPanel) {
    if (!mounted || (isMovingPanel == _isMovingPanel)) {
      return;
    }

    setState(() => _isMovingPanel = isMovingPanel);
  }
}
