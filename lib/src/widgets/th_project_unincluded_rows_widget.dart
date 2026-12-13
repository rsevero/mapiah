// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/mp_new_project_file_aux.dart';
import 'package:mapiah/src/auxiliary/th_project_tree_visible_row.dart';
import 'package:mapiah/src/auxiliary/th_project_unincluded_files_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_workspace_window_scope.dart';
import 'package:mapiah/src/widgets/th_project_tree_row_context_menu_widget.dart';
import 'package:material_ui/material_ui.dart';

/// The heading of the _Not included in the project_ section: tap to
/// collapse or expand it; its menu has _Refresh_. See
/// `docs/plans/2026-12-13-unincluded-project-files.md`, decision 4.
class THProjectUnincludedHeaderWidget extends StatelessWidget {
  final THProjectUnincludedHeaderRow row;

  const THProjectUnincludedHeaderWidget({super.key, required this.row});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = AppLocalizations.of(context);
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return THProjectTreeRowContextMenuWidget(
      rowId: row.rowId,
      menuChildrenBuilder: () => <Widget>[
        MenuItemButton(
          key: const ValueKey('THProjectUnincludedRefresh'),
          leadingIcon: const Icon(Icons.refresh),
          onPressed: () =>
              unawaited(mpLocator.thProjectUnincludedFilesController.refresh()),
          child: Text(appLocalizations.projectTreeUnincludedRefresh),
        ),
      ],
      child: InkWell(
        key: const ValueKey('THProjectUnincludedHeaderRow'),
        onTap:
            mpLocator.thProjectUnincludedFilesController.toggleSectionCollapsed,
        child: SizedBox(
          height: row.extent,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: mpProjectTreeOutsideProjectHeaderPadding,
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  row.isExpanded ? Icons.expand_more : Icons.chevron_right,
                  size: mpSmallIconSize,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    appLocalizations.projectTreeUnincludedHeader(row.count),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The row shown when the folder scan stopped early.
class THProjectUnincludedTruncatedWidget extends StatelessWidget {
  final THProjectUnincludedTruncatedRow row;

  const THProjectUnincludedTruncatedWidget({super.key, required this.row});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const ValueKey('THProjectUnincludedTruncatedRow'),
      height: row.extent,
      child: Padding(
        padding: const EdgeInsets.only(
          left: (mpProjectTreeIndent * 2) + mpSmallIconSize,
        ),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            AppLocalizations.of(context).projectTreeUnincludedTruncated,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontStyle: FontStyle.italic,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

/// A `.th` or `.th2` file the project doesn't read: dimmed and italic, with
/// a tooltip. A tap opens a `.th2` file in a canvas tab; a `.th` file only
/// gets selected, since an editor outside the project couldn't save it.
/// The `+` button, shown on hover and on the selected row, and the first
/// menu entry include it at its default place; _Include in…_ lists the
/// others. See `docs/plans/2026-12-13-unincluded-project-files.md`,
/// decisions 4 to 7.
class THProjectUnincludedFileRowWidget extends StatefulWidget {
  final THProjectUnincludedFileRow row;

  final bool isSelected;

  const THProjectUnincludedFileRowWidget({
    super.key,
    required this.row,
    required this.isSelected,
  });

  @override
  State<THProjectUnincludedFileRowWidget> createState() =>
      _THProjectUnincludedFileRowWidgetState();
}

class _THProjectUnincludedFileRowWidgetState
    extends State<THProjectUnincludedFileRowWidget> {
  bool _isHovered = false;

  THProjectUnincludedFileRow get row => widget.row;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = AppLocalizations.of(context);
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final Color dimmed = colorScheme.onSurface.withValues(
      alpha: mpProjectUnincludedRowOpacity,
    );
    final bool isTH2 =
        MPNewProjectFileAux.typeOfPath(row.path) == MPNewProjectFileType.th2;
    final bool showsButton = _isHovered || widget.isSelected;

    return THProjectTreeRowContextMenuWidget(
      key: ValueKey('THProjectTreeRowContextMenu|${row.rowId}'),
      rowId: row.rowId,
      menuChildrenBuilder: () => _menuChildren(context, appLocalizations),
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: Material(
          key: ValueKey('THProjectUnincludedFileRow|${row.path}'),
          color: widget.isSelected
              ? colorScheme.secondaryContainer
              : Colors.transparent,
          child: InkWell(
            onTap: () => _onTap(context),
            child: Tooltip(
              message: appLocalizations.projectTreeUnincludedTooltip,
              child: SizedBox(
                height: mpProjectTreeRowHeight,
                child: Row(
                  children: <Widget>[
                    const SizedBox(width: mpProjectTreeIndent),
                    _buildExpandControl(colorScheme),
                    Icon(
                      isTH2 ? Icons.draw_outlined : Icons.description_outlined,
                      size: mpSmallIconSize,
                      color: dimmed,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        row.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: dimmed,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                    if (showsButton) _buildIncludeButton(appLocalizations),
                    const SizedBox(width: 4),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExpandControl(ColorScheme colorScheme) {
    if (!row.isExpandable) {
      return const SizedBox(width: mpSmallIconSize);
    }

    return GestureDetector(
      key: ValueKey('THProjectTreeNodeChevron|${row.rowId}'),
      behavior: HitTestBehavior.opaque,
      onTap: () =>
          mpLocator.thProjectTreeUIController.toggleExpanded(row.rowId),
      child: SizedBox(
        width: mpSmallIconSize,
        height: mpProjectTreeRowHeight,
        child: Icon(
          row.isExpanded ? Icons.expand_more : Icons.chevron_right,
          size: mpSmallIconSize,
          color: colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _buildIncludeButton(AppLocalizations appLocalizations) {
    final THProjectController controller = mpLocator.thProjectController;
    final THProjectNode? target = controller.isParsing
        ? null
        : THProjectUnincludedFilesAux.defaultIncludeTarget(
            controller,
            row.path,
          );

    return IconButton(
      key: ValueKey('THProjectUnincludedIncludeButton|${row.path}'),
      icon: const Icon(Icons.add),
      iconSize: mpSmallIconSize,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(
        minWidth: mpProjectTreeRowHeight,
        minHeight: mpProjectTreeRowHeight,
      ),
      tooltip: (target == null)
          ? null
          : appLocalizations.projectTreeIncludeIn(_targetLabel(target)),
      onPressed: (target == null) ? null : () => _include(target),
    );
  }

  List<Widget> _menuChildren(
    BuildContext context,
    AppLocalizations appLocalizations,
  ) {
    final THProjectController controller = mpLocator.thProjectController;
    final bool isParsing = controller.isParsing;
    final THProjectNode? target =
        THProjectUnincludedFilesAux.defaultIncludeTarget(controller, row.path);
    final List<THProjectNode> targets =
        THProjectUnincludedFilesAux.insideTargets(controller, row.path);

    return <Widget>[
      MenuItemButton(
        key: ValueKey('THProjectTreeRowContextMenuIncludeDefault|${row.rowId}'),
        leadingIcon: const Icon(Icons.add),
        onPressed: (isParsing || (target == null))
            ? null
            : () => _include(target),
        child: Text(
          (target == null)
              ? appLocalizations.projectTreeIncludeInMenu
              : appLocalizations.projectTreeIncludeIn(_targetLabel(target)),
        ),
      ),
      SubmenuButton(
        key: ValueKey('THProjectTreeRowContextMenuIncludeIn|${row.rowId}'),
        menuChildren: <Widget>[
          for (final THProjectNode node in targets)
            MenuItemButton(
              key: ValueKey(
                'THProjectTreeRowContextMenuIncludeIn|${row.rowId}|${node.id}',
              ),
              onPressed: isParsing ? null : () => _include(node),
              child: Text(_targetLabel(node)),
            ),
        ],
        child: Text(appLocalizations.projectTreeIncludeInMenu),
      ),
    ];
  }

  String _targetLabel(THProjectNode node) =>
      THProjectUnincludedFilesAux.targetLabel(
        node,
        mpLocator.thProjectUnincludedFilesController.projectFolder,
        mpLocator.appLocalizations,
      );

  void _include(THProjectNode target) {
    unawaited(
      MPDialogAux.includeExistingProjectFile(
        context,
        node: target,
        anchor: MPIncludeAnchor.inside,
        path: row.path,
      ),
    );
  }

  void _onTap(BuildContext context) {
    mpLocator.thProjectController.selectNode(row.rowId);

    if (MPNewProjectFileAux.typeOfPath(row.path) != MPNewProjectFileType.th2) {
      return;
    }

    mpLocator.mpGeneralController.getTH2FileEditController(filename: row.path);
    mpLocator.mpGeneralController.addFileTab(
      row.path,
      window: MPWorkspaceWindowScope.of(context, listen: false),
    );
  }
}
