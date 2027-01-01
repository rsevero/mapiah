// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mapiah/src/widgets/mp_workspace_window_scope.dart';

/// Draggable splitter between the project-tree sidebar and the tab workspace.
class THProjectTreeResizeDividerWidget extends StatelessWidget {
  /// The sidebar's width as shown, narrower than its own in a narrow window:
  /// a drag starts from it. Null for the sidebar's own width.
  final double? shownSidebarWidth;

  const THProjectTreeResizeDividerWidget({super.key, this.shownSidebarWidth});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      child: GestureDetector(
        key: const ValueKey('THProjectTreeResizeDivider'),
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: (DragUpdateDetails details) {
          MPWorkspaceWindowScope.of(context, listen: false).setSidebarWidth(
            (shownSidebarWidth ??
                    MPWorkspaceWindowScope.of(
                      context,
                      listen: false,
                    ).sidebarWidth) +
                details.delta.dx,
          );
        },
        onDoubleTap: () {
          MPWorkspaceWindowScope.of(context, listen: false).setSidebarCollapsed(
            !MPWorkspaceWindowScope.of(
              context,
              listen: false,
            ).isSidebarCollapsed,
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
