// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/mp_file_location_aux.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/auxiliary/mp_new_project_file_aux.dart';
import 'package:mapiah/src/auxiliary/th_project_tree_visible_row.dart';
import 'package:mapiah/src/auxiliary/th_project_unincluded_files_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_project_unincluded_files_controller.dart';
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
/// Ctrl+click (Cmd+click on macOS) adds the row to the selection or takes
/// it out, and Shift+click selects a range, without opening anything.
/// The `+` button, shown on hover and on the selected rows, and the first
/// menu entry include the file at its default place; _Include in…_ lists
/// the others. On a row of a selection of several files, they act on all
/// of them. See `docs/plans/2026-12-13-unincluded-project-files.md`,
/// decisions 4 to 7, and
/// `docs/plans/2026-12-13-include-several-unincluded-files.md`.
class THProjectUnincludedFileRowWidget extends StatefulWidget {
  final THProjectUnincludedFileRow row;

  /// The selected files of the section, in list order
  /// ([THProjectUnincludedFilesController.selectedPathsFor]).
  final List<String> selection;

  /// The files of the section the tree shows, in order, for Shift+click
  /// ranges.
  final List<String> shownPaths;

  const THProjectUnincludedFileRowWidget({
    super.key,
    required this.row,
    required this.selection,
    required this.shownPaths,
  });

  @override
  State<THProjectUnincludedFileRowWidget> createState() =>
      _THProjectUnincludedFileRowWidgetState();
}

/// What the `+` button and the first menu entry of a row do: include
/// [paths] in [target], or each at its own default place when [target] is
/// null. [label] names it; null when no file has a default place.
class _THProjectUnincludedDefaultInclude {
  final List<String> paths;

  final THProjectNode? target;

  final String? label;

  const _THProjectUnincludedDefaultInclude({
    required this.paths,
    required this.target,
    required this.label,
  });
}

class _THProjectUnincludedFileRowWidgetState
    extends State<THProjectUnincludedFileRowWidget> {
  bool _isHovered = false;

  THProjectUnincludedFileRow get row => widget.row;

  bool get _isSelected => widget.selection.contains(row.path);

  /// The files the row's actions act on: the whole selection when the row
  /// is one of several selected, otherwise the row's file alone.
  List<String> get _actionPaths =>
      ((widget.selection.length > 1) && _isSelected)
      ? widget.selection
      : <String>[row.path];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = AppLocalizations.of(context);
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final Color dimmed = colorScheme.onSurface.withValues(
      alpha: mpProjectUnincludedRowOpacity,
    );
    final bool isTH2 =
        MPNewProjectFileAux.typeOfPath(row.path) == MPNewProjectFileType.th2;
    final bool showsButton = _isHovered || _isSelected;

    return THProjectTreeRowContextMenuWidget(
      key: ValueKey('THProjectTreeRowContextMenu|${row.rowId}'),
      rowId: row.rowId,
      menuChildrenBuilder: () => _menuChildren(context, appLocalizations),
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: Material(
          key: ValueKey('THProjectUnincludedFileRow|${row.path}'),
          color: _isSelected
              ? colorScheme.secondaryContainer
              : Colors.transparent,
          child: InkWell(
            onTap: () => _onTap(context),
            child: Tooltip(
              message:
                  '${row.path}$mpUnixLineBreak'
                  '${appLocalizations.projectTreeUnincludedTooltip}',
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
                    const SizedBox(width: mpProjectTreeRowEndPadding),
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
    final _THProjectUnincludedDefaultInclude? include =
        mpLocator.thProjectController.isParsing
        ? null
        : _defaultInclude(appLocalizations);
    final String? label = include?.label;

    return IconButton(
      key: ValueKey('THProjectUnincludedIncludeButton|${row.path}'),
      icon: const Icon(Icons.add),
      iconSize: mpSmallIconSize,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(
        minWidth: mpProjectTreeRowHeight,
        minHeight: mpProjectTreeRowHeight,
      ),
      tooltip: label,
      onPressed: (label == null) ? null : () => _includeAtDefault(include!),
    );
  }

  /// The `+` button's and the first menu entry's action for
  /// [_actionPaths]: all into their common default place, or, when the
  /// places differ, each into its own.
  _THProjectUnincludedDefaultInclude _defaultInclude(
    AppLocalizations appLocalizations,
  ) {
    final THProjectController controller = mpLocator.thProjectController;
    final List<String> paths = _actionPaths;
    final List<THProjectNode?> targets = paths
        .map(
          (String path) => THProjectUnincludedFilesAux.defaultIncludeTarget(
            controller,
            path,
          ),
        )
        .toList();
    final THProjectNode? first = targets.first;
    final bool isOnePlace =
        (first != null) &&
        targets.every((THProjectNode? target) => target?.id == first.id);

    if (isOnePlace) {
      return _THProjectUnincludedDefaultInclude(
        paths: paths,
        target: first,
        label: (paths.length == 1)
            ? appLocalizations.projectTreeIncludeIn(_targetLabel(first))
            : appLocalizations.projectTreeIncludeSeveralIn(
                paths.length,
                _targetLabel(first),
              ),
      );
    }

    final bool hasAnyPlace = targets.any(
      (THProjectNode? target) => target != null,
    );

    return _THProjectUnincludedDefaultInclude(
      paths: paths,
      target: null,
      label: hasAnyPlace
          ? appLocalizations.projectTreeIncludeSeveralAtDefaultPlaces(
              paths.length,
            )
          : null,
    );
  }

  /// The places every one of [paths] can go inside, in tree order.
  List<THProjectNode> _commonInsideTargets(List<String> paths) {
    final THProjectController controller = mpLocator.thProjectController;
    List<THProjectNode> common = THProjectUnincludedFilesAux.insideTargets(
      controller,
      paths.first,
    );

    for (final String path in paths.skip(1)) {
      final Set<String> ids = THProjectUnincludedFilesAux.insideTargets(
        controller,
        path,
      ).map((THProjectNode node) => node.id).toSet();

      common = common
          .where((THProjectNode node) => ids.contains(node.id))
          .toList();
    }

    return common;
  }

  List<Widget> _menuChildren(
    BuildContext context,
    AppLocalizations appLocalizations,
  ) {
    final bool isParsing = mpLocator.thProjectController.isParsing;
    final List<String> paths = _actionPaths;
    final _THProjectUnincludedDefaultInclude include = _defaultInclude(
      appLocalizations,
    );
    final String? label = include.label;
    final List<THProjectNode> targets = _commonInsideTargets(paths);

    return <Widget>[
      MenuItemButton(
        key: ValueKey('THProjectTreeRowContextMenuIncludeDefault|${row.rowId}'),
        leadingIcon: const Icon(Icons.add),
        onPressed: (isParsing || (label == null))
            ? null
            : () => _includeAtDefault(include),
        child: Text(label ?? appLocalizations.projectTreeIncludeInMenu),
      ),
      SubmenuButton(
        key: ValueKey('THProjectTreeRowContextMenuIncludeIn|${row.rowId}'),
        menuChildren: <Widget>[
          for (final THProjectNode node in targets)
            MenuItemButton(
              key: ValueKey(
                'THProjectTreeRowContextMenuIncludeIn|${row.rowId}|${node.id}',
              ),
              onPressed: isParsing ? null : () => _include(node, paths),
              child: Text(
                (paths.length == 1)
                    ? _targetLabel(node)
                    : appLocalizations.projectTreeIncludeSeveralIn(
                        paths.length,
                        _targetLabel(node),
                      ),
              ),
            ),
        ],
        child: Text(appLocalizations.projectTreeIncludeInMenu),
      ),
      const Divider(),
      ...MPFileLocationAux.menuItems(
        rowId: row.rowId,
        path: row.path,
        pathsToCopy: paths,
        appLocalizations: appLocalizations,
      ),
    ];
  }

  String _targetLabel(THProjectNode node) =>
      THProjectUnincludedFilesAux.targetLabel(
        node,
        mpLocator.thProjectUnincludedFilesController.projectFolder,
        mpLocator.appLocalizations,
      );

  void _includeAtDefault(_THProjectUnincludedDefaultInclude include) {
    final THProjectNode? target = include.target;

    if (target != null) {
      _include(target, include.paths);

      return;
    }

    unawaited(
      MPDialogAux.includeExistingProjectFilesAtDefaultPlaces(
        context,
        include.paths,
      ),
    );
  }

  void _include(THProjectNode target, List<String> paths) {
    unawaited(
      MPDialogAux.includeExistingProjectFiles(
        context,
        node: target,
        anchor: MPIncludeAnchor.inside,
        paths: paths,
      ),
    );
  }

  void _onTap(BuildContext context) {
    final THProjectUnincludedFilesController unincluded =
        mpLocator.thProjectUnincludedFilesController;

    if (MPInteractionAux.isMainModifierPressed()) {
      unincluded.toggleSelected(row.path);

      return;
    }

    if (MPInteractionAux.isShiftPressed()) {
      unincluded.selectRange(row.path, widget.shownPaths);

      return;
    }

    unincluded.selectOnly(row.path);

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
