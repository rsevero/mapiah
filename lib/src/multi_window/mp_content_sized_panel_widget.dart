// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:material_ui/material_ui.dart';

/// Gives [child], a panel's whole app, the size of its content: in a window
/// that fits its content, an app would otherwise take all the room it can.
class MPContentSizedPanelWidget extends StatelessWidget {
  final Widget child;

  const MPContentSizedPanelWidget({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: mpOverlayWindowMinWidth),
      child: IntrinsicWidth(
        stepWidth: mpContentSizedPanelStep,
        stepHeight: mpContentSizedPanelStep,
        child: child,
      ),
    );
  }
}
