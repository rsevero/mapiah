// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/main.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:material_ui/material_ui.dart';

/// Draggable splitter between the project-tree sidebar and the tab workspace.
class THProjectTreeResizeDividerWidget extends StatelessWidget {
  const THProjectTreeResizeDividerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      child: GestureDetector(
        key: const ValueKey('THProjectTreeResizeDivider'),
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: (DragUpdateDetails details) {
          mpLocator.mpGeneralController.mainWindow.setSidebarWidth(
            mpLocator.mpGeneralController.mainWindow.sidebarWidth +
                details.delta.dx,
          );
        },
        onDoubleTap: () {
          mpLocator.mpGeneralController.mainWindow.setSidebarCollapsed(
            !mpLocator.mpGeneralController.mainWindow.isSidebarCollapsed,
          );
        },
        child: SizedBox(
          width: mpProjectTreeResizeDividerWidth,
          child: Center(
            child: Container(width: 1, color: colorScheme.outlineVariant),
          ),
        ),
      ),
    );
  }
}
