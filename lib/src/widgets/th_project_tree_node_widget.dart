// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:collection/collection.dart' show mergeSort;
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/mp_file_location_aux.dart';
import 'package:mapiah/src/auxiliary/mp_new_project_file_aux.dart';
import 'package:mapiah/src/auxiliary/mp_project_undo_aux.dart';
import 'package:mapiah/src/auxiliary/th2_file_problem_text_aux.dart';
import 'package:mapiah/src/auxiliary/th2_file_warning_aux.dart';
import 'package:mapiah/src/auxiliary/th2_file_warning_text_aux.dart';
import 'package:mapiah/src/auxiliary/th_project_parse_error_text_aux.dart';
import 'package:mapiah/src/auxiliary/th_project_unincluded_files_aux.dart';
import 'package:mapiah/src/auxiliary/th_text_editor_diagnostic.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/types/th2_edit_mode.dart';
import 'package:mapiah/src/controllers/th_project_new_file_aux.dart';
import 'package:mapiah/src/controllers/th_project_tree_ui_controller.dart';
import 'package:mapiah/src/controllers/th_project_unincluded_files_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/elements/th_project/th2_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_centreline_node.dart';
import 'package:mapiah/src/elements/th_project/th_config_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_data_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_map_node.dart';
import 'package:mapiah/src/elements/th_project/th_missing_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_parse_error.dart';
import 'package:mapiah/src/elements/th_project/th_scrap_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/elements/th_station_index/th_written_join.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_problem.dart';
import 'package:mapiah/src/widgets/th_project_tree_node_icon_widget.dart';
import 'package:mapiah/src/widgets/th_project_tree_row_context_menu_widget.dart';
import 'package:mapiah/src/widgets/th2_element_tree_drag_controller.dart';
import 'package:mapiah/src/widgets/th2_element_tree_row_widget.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/types/mp_button_type.dart';
import 'package:mapiah/src/widgets/th_text_editor_diagnostic_marker_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mapiah/src/widgets/mp_workspace_window_scope.dart';

/// One visible project-tree row.
class THProjectTreeNodeWidget extends StatelessWidget {
  final THProjectNode node;

  final int depth;

  final bool isSelected;

  final bool isDirty;

  final TH2ElementTreeDragController? dragController;

  const THProjectTreeNodeWidget({
    super.key,
    required this.node,
    required this.depth,
    required this.isSelected,
    required this.isDirty,
    this.dragController,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool isExpanded = mpLocator.thProjectTreeUIController.isExpanded(
      node.id,
    );
    final List<THProjectParseError> nodeErrors = _errorsForNode(node);

    final THProjectNode currentNode = node;
    final Widget row = Material(
      key: ValueKey('THProjectTreeNodeWidget|${node.id}'),
      color: isSelected ? colorScheme.secondaryContainer : Colors.transparent,
      child: InkWell(
        onTap: () => _onTap(context),
        child: SizedBox(
          height: mpProjectTreeRowHeight,
          child: Row(
            children: <Widget>[
              SizedBox(width: depth * mpProjectTreeIndent),
              _buildExpandControl(context, isExpanded),
              Expanded(child: _buildIconAndLabel()),
              if (currentNode is TH2FileNode)
                _buildTH2StatusBadge(context, currentNode),
              if (isDirty) _buildDirtyDot(context),
              if (nodeErrors.isNotEmpty) _buildErrorDot(context, nodeErrors),
              const SizedBox(width: mpProjectTreeRowEndPadding),
            ],
          ),
        ),
      ),
    );

    final AppLocalizations appLocalizations = AppLocalizations.of(context);

    final Widget content = THProjectTreeRowContextMenuWidget(
      key: ValueKey('THProjectTreeRowContextMenu|${node.id}'),
      rowId: node.id,
      menuChildrenBuilder: () => _rowMenuChildren(context, appLocalizations),
      child: row,
    );
    if ((currentNode is! TH2FileNode) || (dragController == null)) {
      return content;
    }
    return TH2ElementTreeDropTarget(
      controller: dragController!,
      rowId: node.id,
      th2FilePath: currentNode.absolutePath,
      targetMPID: null,
      collapsedScrap: false,
      expanded: isExpanded,
      child: content,
    );
  }

  /// The row's icon and name. On a file's row, they have its path as tooltip;
  /// the badges and dots after them have their own.
  Widget _buildIconAndLabel() {
    final THProjectNode currentNode = node;
    final Widget iconAndLabel = Row(
      children: <Widget>[
        THProjectTreeNodeIconWidget(node: currentNode),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            currentNode.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    if (currentNode is! THProjectFileNode) {
      return iconAndLabel;
    }

    return Tooltip(
      key: ValueKey('THProjectTreeNodePathTooltip|${node.id}'),
      message: currentNode.absolutePath,
      child: iconAndLabel,
    );
  }

  /// The row's right-click menu: a `.th2` file's own entries, then the
  /// entries that add new files. Empty opens no menu.
  List<Widget> _rowMenuChildren(BuildContext context, AppLocalizations l10n) {
    final THProjectNode currentNode = node;
    final List<Widget> children = (currentNode is TH2FileNode)
        ? <Widget>[..._menuChildren(currentNode, l10n)]
        : <Widget>[];
    final List<Widget> newFileChildren = _newFileMenuChildren(context, l10n);

    if (children.isNotEmpty && newFileChildren.isNotEmpty) {
      children.add(const Divider());
    }

    children.addAll(newFileChildren);

    final Widget? equate = _equateMenuItem(context, l10n);

    if (equate != null) {
      if (children.isNotEmpty) {
        children.add(const Divider());
      }

      children.add(equate);
    }

    final Widget? join = _joinMenuItem(context, l10n);

    if (join != null) {
      if (children.isNotEmpty && (equate == null)) {
        children.add(const Divider());
      }

      children.add(join);
    }

    final Widget? joins = _joinsMenuItem(context, l10n);

    if (joins != null) {
      children.add(joins);
    }

    final Widget? fixStation = _fixStationMenuItem(context, l10n);

    if (fixStation != null) {
      children.add(fixStation);
    }

    final Widget? renameFile = _renameFileMenuItem(context, l10n);

    if (renameFile != null) {
      if (children.isNotEmpty && (equate == null) && (join == null)) {
        children.add(const Divider());
      }

      children.add(renameFile);
    }

    final Widget? renameScrap = _renameScrapMenuItem(context, l10n);

    if (renameScrap != null) {
      children.add(renameScrap);
    }

    final Widget? renameStation = _renameStationMenuItem(context, l10n);

    if (renameStation != null) {
      children.add(renameStation);
    }

    final Widget? renameSurvey = _renameSurveyMenuItem(context, l10n);

    if (renameSurvey != null) {
      children.add(renameSurvey);
    }

    final Widget? coordinateSystems = _coordinateSystemsMenuItem(context, l10n);

    if (coordinateSystems != null) {
      children.add(coordinateSystems);
    }

    final List<Widget> projectUndo = _projectUndoMenuItems();

    if (projectUndo.isNotEmpty) {
      children
        ..add(const Divider())
        ..addAll(projectUndo);
    }

    if (currentNode is THProjectFileNode) {
      if (children.isNotEmpty) {
        children.add(const Divider());
      }

      children.addAll(
        MPFileLocationAux.menuItems(
          rowId: currentNode.id,
          path: currentNode.absolutePath,
          appLocalizations: l10n,
        ),
      );
    }

    /// _Remove from project_, on rows with an include line of their own. See
    /// `docs/plans/2026-12-13-remove-from-project.md`, decisions 1 and 9.
    if (!currentNode.id.startsWith('standalone:') &&
        (THProjectNewFileAux.removalPlan(
              mpLocator.thProjectController,
              currentNode,
            ) !=
            null)) {
      if (children.isNotEmpty) {
        children.add(const Divider());
      }

      children.add(
        MenuItemButton(
          key: ValueKey(
            'THProjectTreeRowContextMenuRemoveFromProject|${node.id}',
          ),
          onPressed: mpLocator.thProjectController.isParsing
              ? null
              : () => unawaited(
                  MPDialogAux.removeFileFromProject(context, currentNode),
                ),
          child: Text(l10n.projectTreeRemoveFromProject),
        ),
      );
    }

    return children;
  }

  /// _Equate stations…_, on survey, centreline and `.th` file rows and on
  /// the project's root row (`.th` file rows asked by the user on
  /// 2026-12-16); null on other rows. See
  /// `docs/plans/2026-12-13-project-commands-equate-and-cs.md`, decision 1.
  Widget? _equateMenuItem(BuildContext context, AppLocalizations l10n) {
    final THProjectNode currentNode = node;
    final bool isRoot = identical(
      currentNode,
      mpLocator.thProjectController.projectRootNode,
    );
    final bool offersEquate =
        !currentNode.id.startsWith('standalone:') &&
        (isRoot ||
            (currentNode is THSurveyNode) ||
            (currentNode is THCentrelineNode) ||
            (currentNode is THDataFileNode));

    if (!offersEquate) {
      return null;
    }

    return MenuItemButton(
      key: ValueKey('THProjectTreeRowContextMenuEquate|${node.id}'),
      onPressed: mpLocator.thProjectController.isParsing
          ? null
          : () => unawaited(
              MPDialogAux.equateStations(context, node: currentNode),
            ),
      trailingIcon: Text(MPShortcut.equateStations.label),
      child: Text(l10n.projectTreeEquateStations),
    );
  }

  /// _Join…_, on survey and `.th` file rows, on the rows of scraps written
  /// in `.th` files and on the project's root row; null on other rows. The
  /// scraps, points and lines of `.th2` files have it in the element tree.
  /// See `docs/plans/2026-12-22-join-command.md`, phase 3.
  Widget? _joinMenuItem(BuildContext context, AppLocalizations l10n) {
    final THProjectNode currentNode = node;
    final bool isRoot = identical(
      currentNode,
      mpLocator.thProjectController.projectRootNode,
    );
    final bool offersJoin =
        !currentNode.id.startsWith('standalone:') &&
        (isRoot ||
            (currentNode is THSurveyNode) ||
            (currentNode is THScrapNode) ||
            (currentNode is THDataFileNode));

    if (!offersJoin) {
      return null;
    }

    return MenuItemButton(
      key: ValueKey('THProjectTreeRowContextMenuJoin|${node.id}'),
      onPressed: mpLocator.thProjectController.isParsing
          ? null
          : () => unawaited(MPDialogAux.join(context, node: currentNode)),
      trailingIcon: Text(MPShortcut.join.label),
      child: Text(l10n.projectTreeJoin),
    );
  }

  /// _Joins…_, on the project's root row, for all its `join` lines, and on
  /// survey rows, for those written in the survey; null on other rows. Its
  /// keys, which are for the whole project, show only on the root row. See
  /// `docs/plans/2026-12-22-join-command.md`, phase 5.
  Widget? _joinsMenuItem(BuildContext context, AppLocalizations l10n) {
    final THProjectNode currentNode = node;
    final bool isRoot = identical(
      currentNode,
      mpLocator.thProjectController.projectRootNode,
    );

    if (currentNode.id.startsWith('standalone:') ||
        (!isRoot && (currentNode is! THSurveyNode))) {
      return null;
    }

    return MenuItemButton(
      key: ValueKey('THProjectTreeRowContextMenuJoins|${node.id}'),
      onPressed: mpLocator.thProjectController.isParsing
          ? null
          : () {
              /// Looked up now, as an edit rebuilds the tree and this row
              /// may be gone when a line is shown.
              final MPWorkspaceWindowController window =
                  MPWorkspaceWindowScope.of(context, listen: false);

              unawaited(
                MPDialogAux.joins(
                  context,
                  survey: (currentNode is THSurveyNode) ? currentNode : null,
                  onShow: (THWrittenJoin written) => showJoin(window, written),
                ),
              );
            },
      trailingIcon: isRoot ? Text(MPShortcut.joins.label) : null,
      child: Text(l10n.projectTreeJoins),
    );
  }

  /// _Fix station…_, on the same rows as _Equate stations…_: survey,
  /// centreline and `.th` file rows and the project's root row; null on
  /// other rows. See
  /// `docs/plans/2026-12-16-fix-station-dialog.md`, decision 1.
  Widget? _fixStationMenuItem(BuildContext context, AppLocalizations l10n) {
    final THProjectNode currentNode = node;
    final bool isRoot = identical(
      currentNode,
      mpLocator.thProjectController.projectRootNode,
    );
    final bool offersFix =
        !currentNode.id.startsWith('standalone:') &&
        (isRoot ||
            (currentNode is THSurveyNode) ||
            (currentNode is THCentrelineNode) ||
            (currentNode is THDataFileNode));

    if (!offersFix) {
      return null;
    }

    return MenuItemButton(
      key: ValueKey('THProjectTreeRowContextMenuFix|${node.id}'),
      onPressed: mpLocator.thProjectController.isParsing
          ? null
          : () => unawaited(MPDialogAux.fixStation(context, node: currentNode)),
      trailingIcon: Text(MPShortcut.fixStation.label),
      child: Text(l10n.projectTreeFixStation),
    );
  }

  /// _Rename file…_, on configuration, `.th` and `.th2` file rows; null on
  /// other rows, and on files that are missing or not included. See
  /// `docs/plans/2026-12-27-rename-project-file.md`, decision 1.
  Widget? _renameFileMenuItem(BuildContext context, AppLocalizations l10n) {
    final THProjectNode currentNode = node;

    if (currentNode.id.startsWith('standalone:') ||
        (currentNode is! THProjectFileNode) ||
        !THProjectControllerBase.isRenameableNode(currentNode)) {
      return null;
    }

    return MenuItemButton(
      key: ValueKey('THProjectTreeRowContextMenuRenameFile|${node.id}'),
      onPressed: mpLocator.thProjectController.isParsing
          ? null
          : () => unawaited(
              MPDialogAux.renameFile(
                context,
                filePath: currentNode.absolutePath,
              ),
            ),
      trailingIcon: Text(MPShortcut.renameFile.label),
      child: Text(l10n.projectTreeRenameFile),
    );
  }

  /// _Rename scrap…_, on the rows of scraps written in `.th` files, on `.th`
  /// and `.th2` file rows and on the project's root row; null on other rows.
  /// The scraps of `.th2` files have it in the element tree. See
  /// `docs/plans/2026-12-25-rename-scrap.md`, decision 1.
  Widget? _renameScrapMenuItem(BuildContext context, AppLocalizations l10n) {
    final THProjectNode currentNode = node;
    final bool isRoot = identical(
      currentNode,
      mpLocator.thProjectController.projectRootNode,
    );
    final bool offersRename =
        !currentNode.id.startsWith('standalone:') &&
        (isRoot ||
            (currentNode is THScrapNode) ||
            (currentNode is THDataFileNode) ||
            (currentNode is TH2FileNode));

    if (!offersRename) {
      return null;
    }

    return MenuItemButton(
      key: ValueKey('THProjectTreeRowContextMenuRenameScrap|${node.id}'),
      onPressed: mpLocator.thProjectController.isParsing
          ? null
          : () =>
                unawaited(MPDialogAux.renameScrap(context, node: currentNode)),
      trailingIcon: Text(MPShortcut.renameScrap.label),
      child: Text(l10n.projectTreeRenameScrap),
    );
  }

  /// _Rename station…_, on survey, centreline, `.th` file and `.th2` file
  /// rows and the project's root row; null on other rows. See
  /// `docs/plans/2026-12-16-rename-station.md`, decision 1.
  Widget? _renameStationMenuItem(BuildContext context, AppLocalizations l10n) {
    final THProjectNode currentNode = node;
    final bool isRoot = identical(
      currentNode,
      mpLocator.thProjectController.projectRootNode,
    );
    final bool offersRename =
        !currentNode.id.startsWith('standalone:') &&
        (isRoot ||
            (currentNode is THSurveyNode) ||
            (currentNode is THCentrelineNode) ||
            (currentNode is THDataFileNode) ||
            (currentNode is TH2FileNode));

    if (!offersRename) {
      return null;
    }

    return MenuItemButton(
      key: ValueKey('THProjectTreeRowContextMenuRenameStation|${node.id}'),
      onPressed: mpLocator.thProjectController.isParsing
          ? null
          : () => unawaited(
              MPDialogAux.renameStation(context, node: currentNode),
            ),
      trailingIcon: Text(MPShortcut.renameStation.label),
      child: Text(l10n.projectTreeRenameStation),
    );
  }

  /// _Rename survey…_, on survey and `.th` file rows and the project's root
  /// row; null on other rows. From a survey row, the dialog starts with its
  /// survey. See `docs/plans/2026-12-21-rename-survey.md`, decision 1.
  Widget? _renameSurveyMenuItem(BuildContext context, AppLocalizations l10n) {
    final THProjectNode currentNode = node;
    final bool isRoot = identical(
      currentNode,
      mpLocator.thProjectController.projectRootNode,
    );
    final bool offersRename =
        !currentNode.id.startsWith('standalone:') &&
        (isRoot ||
            (currentNode is THSurveyNode) ||
            (currentNode is THDataFileNode));

    if (!offersRename) {
      return null;
    }

    return MenuItemButton(
      key: ValueKey('THProjectTreeRowContextMenuRenameSurvey|${node.id}'),
      onPressed: mpLocator.thProjectController.isParsing
          ? null
          : () => unawaited(
              MPDialogAux.renameSurvey(
                context,
                survey: (currentNode is THSurveyNode) ? currentNode : null,
              ),
            ),
      trailingIcon: Text(MPShortcut.renameSurvey.label),
      child: Text(l10n.projectTreeRenameSurvey),
    );
  }

  /// _Coordinate systems…_, on the project's root row only; null on other
  /// rows. See `docs/plans/2026-12-13-project-commands-equate-and-cs.md`,
  /// decision 1.
  Widget? _coordinateSystemsMenuItem(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    final THProjectNode currentNode = node;

    if (currentNode.id.startsWith('standalone:') ||
        !identical(
          currentNode,
          mpLocator.thProjectController.projectRootNode,
        )) {
      return null;
    }

    return MenuItemButton(
      key: ValueKey('THProjectTreeRowContextMenuCoordinateSystems|${node.id}'),
      onPressed: mpLocator.thProjectController.isParsing
          ? null
          : () => unawaited(MPDialogAux.coordinateSystems(context)),
      trailingIcon: Text(MPShortcut.coordinateSystems.label),
      child: Text(l10n.projectTreeCoordinateSystems),
    );
  }

  /// The undo and redo of the last project command that changed several files,
  /// on the project's root row only, as it may have left no tab open.
  /// Disabled when one of its files changed since. See
  /// `docs/plans/2026-12-26-project-undo.md`, decision 6.
  List<Widget> _projectUndoMenuItems() {
    final THProjectController project = mpLocator.thProjectController;

    if (!identical(node, project.projectRootNode)) {
      return const <Widget>[];
    }

    final List<Widget> items = <Widget>[];

    for (final bool redo in <bool>[false, true]) {
      final MPProjectUndoItem? item = MPProjectUndoAux.lastCommandItem(
        redo: redo,
      );

      if (item != null) {
        items.add(
          MenuItemButton(
            key: ValueKey(
              'THProjectTreeRowContextMenu${redo ? 'Redo' : 'Undo'}Command|'
              '${node.id}',
            ),
            onPressed: item.onSelected,
            child: Text(item.label),
          ),
        );
      }
    }

    return items;
  }

  /// _Include new file before/inside/after_, each with a `.th` and a `.th2`
  /// item, for the anchors the row offers, and _Create file_ on a missing
  /// `.th` or `.th2` file. See
  /// `docs/plans/2026-12-11-new-files-in-project.md`, decisions 1 to 3.
  List<Widget> _newFileMenuChildren(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    final THProjectNode currentNode = node;

    if (currentNode.id.startsWith('standalone:')) {
      return const <Widget>[];
    }

    final bool isParsing = mpLocator.thProjectController.isParsing;

    /// A `.th2` file has no anchor whose line would go into a configuration
    /// file, so such a submenu offers only `.th` files.
    final Map<MPNewProjectFileType, Set<MPIncludeAnchor>> anchorsByType =
        <MPNewProjectFileType, Set<MPIncludeAnchor>>{
          for (final MPNewProjectFileType type in MPNewProjectFileType.values)
            type: THProjectNewFileAux.anchorsForType(
              mpLocator.thProjectController,
              currentNode,
              type,
            ),
        };
    final List<Widget> children = <Widget>[];

    for (final MPIncludeAnchor anchor in MPIncludeAnchor.values) {
      final Set<MPNewProjectFileType> types = <MPNewProjectFileType>{
        for (final MPNewProjectFileType type in MPNewProjectFileType.values)
          if (anchorsByType[type]!.contains(anchor)) type,
      };

      if (types.isEmpty) {
        continue;
      }

      final String keyName = switch (anchor) {
        MPIncludeAnchor.before => 'IncludeBefore',
        MPIncludeAnchor.inside => 'IncludeInside',
        MPIncludeAnchor.after => 'IncludeAfter',
      };
      final String label = switch (anchor) {
        MPIncludeAnchor.before => l10n.projectTreeIncludeNewFileBefore,
        MPIncludeAnchor.inside => l10n.projectTreeIncludeNewFileInside,
        MPIncludeAnchor.after => l10n.projectTreeIncludeNewFileAfter,
      };

      MenuItemButton item(
        MPNewProjectFileType type,
        String typeKey,
        String text,
      ) => MenuItemButton(
        key: ValueKey('THProjectTreeRowContextMenu$keyName$typeKey|${node.id}'),
        onPressed: isParsing
            ? null
            : () => unawaited(
                MPDialogAux.newProjectFile(
                  context,
                  node: currentNode,
                  anchor: anchor,
                  type: type,
                ),
              ),
        child: Text(text),
      );

      children.add(
        SubmenuButton(
          key: ValueKey('THProjectTreeRowContextMenu$keyName|${node.id}'),
          menuChildren: <Widget>[
            if (types.contains(MPNewProjectFileType.th))
              item(MPNewProjectFileType.th, 'TH', l10n.projectTreeNewTHFile),
            if (types.contains(MPNewProjectFileType.th2))
              item(MPNewProjectFileType.th2, 'TH2', l10n.projectTreeNewTH2File),
          ],
          child: Text(label),
        ),
      );

      final Widget? existing = _includeExistingSubmenu(
        context,
        l10n,
        anchor: anchor,
        keyName: keyName,
        isParsing: isParsing,
        types: types,
      );

      if (existing != null) {
        children.add(existing);
      }
    }

    if ((currentNode is THMissingFileNode) &&
        (MPNewProjectFileAux.typeOfPath(currentNode.absolutePath) != null)) {
      children.add(
        MenuItemButton(
          key: ValueKey('THProjectTreeRowContextMenuCreateMissing|${node.id}'),
          onPressed: isParsing
              ? null
              : () => unawaited(
                  MPDialogAux.createMissingProjectFile(context, currentNode),
                ),
          child: Text(l10n.projectTreeCreateMissingFile),
        ),
      );
    }

    return children;
  }

  /// _Include existing file before/inside/after_: the files in the project
  /// folder that the project doesn't read, up to
  /// [mpProjectUnincludedMenuMaxItems], then _More…_. Null when there are
  /// none. See `docs/plans/2026-12-13-unincluded-project-files.md`,
  /// decision 7.
  Widget? _includeExistingSubmenu(
    BuildContext context,
    AppLocalizations l10n, {
    required MPIncludeAnchor anchor,
    required String keyName,
    required bool isParsing,
    required Set<MPNewProjectFileType> types,
  }) {
    final THProjectUnincludedFilesController unincluded =
        mpLocator.thProjectUnincludedFilesController;
    final List<String> paths = unincluded.paths
        .where(
          (String path) => types.contains(MPNewProjectFileAux.typeOfPath(path)),
        )
        .toList();

    if (paths.isEmpty) {
      return null;
    }

    final String folder = unincluded.projectFolder;
    final String existingKey = keyName.replaceFirst(
      'Include',
      'IncludeExisting',
    );
    final String label = switch (anchor) {
      MPIncludeAnchor.before => l10n.projectTreeIncludeExistingFileBefore,
      MPIncludeAnchor.inside => l10n.projectTreeIncludeExistingFileInside,
      MPIncludeAnchor.after => l10n.projectTreeIncludeExistingFileAfter,
    };

    return SubmenuButton(
      key: ValueKey('THProjectTreeRowContextMenu$existingKey|${node.id}'),
      menuChildren: <Widget>[
        for (final String path in paths.take(mpProjectUnincludedMenuMaxItems))
          MenuItemButton(
            key: ValueKey(
              'THProjectTreeRowContextMenu$existingKey|${node.id}|$path',
            ),
            onPressed: isParsing
                ? null
                : () => unawaited(
                    MPDialogAux.includeExistingProjectFile(
                      context,
                      node: node,
                      anchor: anchor,
                      path: path,
                    ),
                  ),
            child: Text(
              THProjectUnincludedFilesAux.relativeLabel(folder, path),
            ),
          ),

        /// The list dialog: for the files past the limit, or to include
        /// several at once.
        if (paths.length > 1)
          MenuItemButton(
            key: ValueKey(
              'THProjectTreeRowContextMenu${existingKey}More|${node.id}',
            ),
            onPressed: isParsing
                ? null
                : () => unawaited(
                    MPDialogAux.pickAndIncludeExistingProjectFile(
                      context,
                      node: node,
                      anchor: anchor,
                      paths: paths,
                    ),
                  ),
            child: Text(
              (paths.length > mpProjectUnincludedMenuMaxItems)
                  ? l10n.projectTreeIncludeExistingMore
                  : l10n.projectTreeIncludeExistingChooseSeveral,
            ),
          ),
      ],
      child: Text(label),
    );
  }

  List<Widget> _menuChildren(TH2FileNode fileNode, AppLocalizations l10n) {
    final List<Widget> reload =
        THProjectTreeRowContextMenuWidget.reloadMenuChildrenIfBrokenOrFailed(
          rowId: node.id,
          th2FilePath: fileNode.absolutePath,
          appLocalizations: l10n,
        );
    if (reload.isNotEmpty) {
      return reload;
    }
    final TH2FileEditController? controller = mpLocator.mpGeneralController
        .getTH2FileEditControllerIfExists(fileNode.absolutePath);
    if (controller == null || !controller.isFileLoaded) {
      return const <Widget>[];
    }
    final bool allVisible = controller.hideElementController.allScrapsVisible;
    final bool isTextMode = controller.editMode == TH2EditMode.text;
    return <Widget>[
      MenuItemButton(
        onPressed: isTextMode
            ? null
            : () {
                final TH2FileEditController? edit = mpLocator
                    .mpGeneralController
                    .prepareTH2FileForTreeEdit(fileNode.absolutePath);
                if (edit == null) {
                  return;
                }
                whenTreeCanvasReady(edit, (BuildContext _) {
                  edit.stateController.onButtonPressed(MPButtonType.addScrap);
                });
              },
        trailingIcon: Text(MPShortcut.addScrap.label),
        child: Text(l10n.th2ElementTreeAddScrap),
      ),
      const Divider(),
      MenuItemButton(
        onPressed: controller.th2File.scrapMPIDs.length > 1
            ? controller.hideElementController.toggleAllScrapsVisibility
            : null,
        child: Text(
          allVisible
              ? l10n.th2FileEditPageToggleAllScrapsVisibilityHideOthersTooltip
              : l10n.th2FileEditPageToggleAllScrapsVisibilityShowAllTooltip,
        ),
      ),
      const Divider(),
      MenuItemButton(
        key: ValueKey('THProjectTreeRowContextMenuCreateAllTHIDs|${node.id}'),
        onPressed:
            !isTextMode && controller.elementEditController.canCreateTHIDs()
            ? () {
                final TH2FileEditController? edit = mpLocator
                    .mpGeneralController
                    .prepareTH2FileForTreeEdit(fileNode.absolutePath);
                edit?.elementEditController.prepareCreateTHIDs();
              }
            : null,
        child: Text(l10n.th2ElementTreeCreateAllTHIDs),
      ),

      /// The way back to the broken file on disk, until its fix is saved.
      if (controller.hasUnsavedBaseline) ...<Widget>[
        const Divider(),
        THProjectTreeRowContextMenuWidget.reloadMenuItem(
          rowId: node.id,
          th2FilePath: fileNode.absolutePath,
          appLocalizations: l10n,
        ),
      ],
    ];
  }

  /// The broken badge (problem count), load-error mark or warning badge
  /// (count of lines Therion reads differently) of a `.th2` file row. It
  /// observes the file's controller on its own, so it also updates while the
  /// row is collapsed.
  Widget _buildTH2StatusBadge(BuildContext context, TH2FileNode th2Node) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final AppLocalizations appLocalizations = AppLocalizations.of(context);

    return Observer(
      builder: (_) {
        final TH2FileEditController? controller = mpLocator.mpGeneralController
            .getTH2FileEditControllerIfExists(th2Node.absolutePath);

        if (controller == null) {
          return const SizedBox.shrink();
        }

        if (controller.loadError != null) {
          return Tooltip(
            key: ValueKey('THProjectTreeNodeLoadErrorBadge|${node.id}'),
            message: appLocalizations.th2ElementTreeLoadError,
            child: Icon(
              Icons.error_outline,
              size: mpSmallIconSize,
              color: colorScheme.error,
            ),
          );
        }

        if (!controller.isFileLoaded) {
          return const SizedBox.shrink();
        }

        if (!controller.isBroken) {
          return _buildTH2WarningBadge(
            colorScheme,
            appLocalizations,
            controller,
          );
        }

        final List<TH2FileProblem> problems = controller.problems;

        return Tooltip(
          key: ValueKey('THProjectTreeNodeBrokenBadge|${node.id}'),
          message: _brokenBadgeTooltip(appLocalizations, problems),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: colorScheme.error,
              borderRadius: BorderRadius.circular(mpProjectTreeRowHeight),
            ),
            child: Text(
              '${problems.length}',
              style: TextStyle(color: colorScheme.onError),
            ),
          ),
        );
      },
    );
  }

  /// The count of the lines of [controller]'s file that Therion reads
  /// differently, or nothing when there are none. Recomputed after every
  /// change of the model.
  Widget _buildTH2WarningBadge(
    ColorScheme colorScheme,
    AppLocalizations appLocalizations,
    TH2FileEditController controller,
  ) {
    // Read for MobX: the warnings follow the model, which every command
    // changes and a load or a return from text mode replaces.
    controller.structureRevision;
    controller.modelRevision;

    final List<TH2FileWarning> warnings = TH2FileWarningAux.warningsOf(
      controller.th2File,
    );

    if (warnings.isEmpty) {
      return const SizedBox.shrink();
    }

    final Color badgeColor = thTextEditorDiagnosticColor(
      THTextEditorDiagnosticSeverity.warning,
    );

    return Tooltip(
      key: ValueKey('THProjectTreeNodeWarningBadge|${node.id}'),
      message: _warningBadgeTooltip(appLocalizations, warnings),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: badgeColor,
          borderRadius: BorderRadius.circular(mpProjectTreeRowHeight),
        ),
        child: Text(
          '${warnings.length}',
          style: const TextStyle(color: Colors.black),
        ),
      ),
    );
  }

  /// The warning count, then the first warnings, each with its line, then
  /// how many were left out.
  String _warningBadgeTooltip(
    AppLocalizations appLocalizations,
    List<TH2FileWarning> warnings,
  ) {
    final List<String> lines = <String>[
      appLocalizations.th2ElementTreeWarningBadgeTooltip(warnings.length),
    ];
    final int shownCount =
        (warnings.length < mpTH2ElementTreeBadgeTooltipMaxProblems)
        ? warnings.length
        : mpTH2ElementTreeBadgeTooltipMaxProblems;

    for (final TH2FileWarning warning in warnings.take(shownCount)) {
      lines.add(
        appLocalizations.th2ElementTreeWarningLine(
          warning.sourceLine,
          TH2FileWarningTextAux.userMessage(warning.kind, appLocalizations),
        ),
      );
    }

    if (warnings.length > shownCount) {
      lines.add(
        appLocalizations.th2ElementTreeMoreProblems(
          warnings.length - shownCount,
        ),
      );
    }

    return lines.join('\n');
  }

  /// The problem count, then the first problems, then how many were left
  /// out.
  String _brokenBadgeTooltip(
    AppLocalizations appLocalizations,
    List<TH2FileProblem> problems,
  ) {
    final List<String> lines = <String>[
      appLocalizations.th2ElementTreeBrokenBadgeTooltip(problems.length),
    ];
    final int shownCount =
        (problems.length < mpTH2ElementTreeBadgeTooltipMaxProblems)
        ? problems.length
        : mpTH2ElementTreeBadgeTooltipMaxProblems;

    for (final TH2FileProblem problem in problems.take(shownCount)) {
      lines.add(
        appLocalizations.th2ElementTreeProblemLine(
          problem.lineNumber,
          TH2FileProblemTextAux.userMessage(problem.kind, appLocalizations),
        ),
      );
    }

    if (problems.length > shownCount) {
      lines.add(
        appLocalizations.th2ElementTreeMoreProblems(
          problems.length - shownCount,
        ),
      );
    }

    return lines.join('\n');
  }

  /// Toggles the row. Expanding a `.th2` file row requests its tab-less
  /// load and nothing else: no tab, no project-node selection.
  void _onChevronTap() {
    final THProjectTreeUIController uiController =
        mpLocator.thProjectTreeUIController;
    final THProjectNode currentNode = node;

    uiController.toggleExpanded(node.id);

    if ((currentNode is! TH2FileNode) || !uiController.isExpanded(node.id)) {
      return;
    }

    if (node.id.startsWith('standalone:')) {
      return;
    }
    uiController.loadTH2FileIfEligible(
      currentNode.absolutePath,
      projectEpoch: mpLocator.thProjectController.projectEpoch,
      rootConfigPath: mpLocator.thProjectController.rootConfigPath,
    );
  }

  void _onTap(BuildContext context) {
    mpLocator.thProjectController.selectNode(node.id);

    final THProjectNode tappedNode = node;

    if (tappedNode is TH2FileNode) {
      mpLocator.mpGeneralController.getTH2FileEditController(
        filename: tappedNode.absolutePath,
      );
      mpLocator.mpGeneralController.addFileTab(
        tappedNode.absolutePath,
        window: MPWorkspaceWindowScope.of(context, listen: false),
      );
    } else if ((tappedNode is THConfigFileNode) ||
        (tappedNode is THDataFileNode)) {
      _openTextEditorTab(
        context,
        (tappedNode as THProjectFileNode).absolutePath,
      );
    } else if ((tappedNode is THSurveyNode) ||
        (tappedNode is THCentrelineNode) ||
        (tappedNode is THMapNode) ||
        ((tappedNode is THScrapNode) && !tappedNode.isFromTH2File)) {
      _openTextEditorTab(
        context,
        tappedNode.sourceFilePath,
        lineNumber: tappedNode.lineNumber,
      );
    } else if (tappedNode is THMissingFileNode) {
      mpLocator.thProjectTreeUIController.showMissingFileNotice(tappedNode);
    }
    // THScrapNode.isFromTH2File (always false today): no-op.
  }

  /// Compiler diagnostics are attached only at text-editor file nodes
  /// ([THConfigFileNode]/[THDataFileNode]); logical nodes, [TH2FileNode], and
  /// [THMissingFileNode] keep showing only their own parse-time
  /// [THProjectNode.parseErrors].
  List<THProjectParseError> _errorsForNode(THProjectNode currentNode) {
    if ((currentNode is THConfigFileNode) || (currentNode is THDataFileNode)) {
      return <THProjectParseError>[
        ...currentNode.parseErrors,
        ...mpLocator.thProjectController.compilerErrorsForPath(
          (currentNode as THProjectFileNode).absolutePath,
        ),
      ];
    }

    return currentNode.parseErrors;
  }

  void _onErrorDotTap(
    BuildContext context,
    List<THProjectParseError> nodeErrors,
  ) {
    mpLocator.thProjectController.selectNode(node.id);

    if ((node is! THConfigFileNode) && (node is! THDataFileNode)) {
      return;
    }

    if (nodeErrors.isEmpty) {
      return;
    }

    final THProjectFileNode fileNode = node as THProjectFileNode;
    final List<THProjectParseError> compilerErrors = mpLocator
        .thProjectController
        .compilerErrorsForPath(fileNode.absolutePath);
    final int targetLine = compilerErrors.isNotEmpty
        ? compilerErrors.first.lineNumber
        : nodeErrors.first.lineNumber;

    _openTextEditorTab(context, fileNode.absolutePath, lineNumber: targetLine);
  }

  void _openTextEditorTab(
    BuildContext context,
    String filePath, {
    int? lineNumber,
  }) => _showTextLine(
    MPWorkspaceWindowScope.of(context, listen: false),
    filePath,
    lineNumber,
  );

  /// Shows a `join` line, in the text of its file.
  static void showJoin(
    MPWorkspaceWindowController window,
    THWrittenJoin written,
  ) {
    final int? th2MPID = written.th2MPID;

    if (th2MPID == null) {
      _showTextLine(window, written.filePath, written.join.lineNumber);

      return;
    }

    mpLocator.mpGeneralController.addFileTab(written.filePath, window: window);
    mpLocator.mpGeneralController
        .getTH2FileEditController(filename: written.filePath)
        .requestShowTextLineOf(th2MPID);
  }

  static void _showTextLine(
    MPWorkspaceWindowController window,
    String filePath,
    int? lineNumber,
  ) {
    final THTextEditorController controller = mpLocator.mpGeneralController
        .getTextEditorController(filePath);

    mpLocator.mpGeneralController.addFileTab(filePath, window: window);

    if (lineNumber != null) {
      controller.scrollToLine(lineNumber);
    }
  }

  /// A `.th2` file row always has a chevron: expanding it is what loads the
  /// file's elements.
  Widget _buildExpandControl(BuildContext context, bool isExpanded) {
    final bool hasRowsBelow = mpLocator.thProjectTreeUIController
        .childrenShownBelow(node)
        .isNotEmpty;

    if (!hasRowsBelow && (node is! TH2FileNode)) {
      return const SizedBox(width: mpSmallIconSize);
    }

    return GestureDetector(
      key: ValueKey('THProjectTreeNodeChevron|${node.id}'),
      behavior: HitTestBehavior.opaque,
      onTap: _onChevronTap,
      child: SizedBox(
        width: mpSmallIconSize,
        height: mpProjectTreeRowHeight,
        child: Icon(
          isExpanded ? Icons.expand_more : Icons.chevron_right,
          size: mpSmallIconSize,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _buildDirtyDot(BuildContext context) {
    return Tooltip(
      key: ValueKey('THProjectTreeNodeDirtyDot|${node.id}'),
      message: AppLocalizations.of(context).thProjectTreeDirtyDotTooltip,
      child: Container(
        width: mpProjectTreeStatusDotSize,
        height: mpProjectTreeStatusDotSize,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.tertiary,
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  /// How many errors and warnings [nodeErrors] holds, then the first ones
  /// by line, each with its line and message in the app's language, and how
  /// many more there are. A line-less one, as a file's own encoding warning,
  /// comes first, with no line.
  String _errorDotTooltip(
    AppLocalizations appLocalizations,
    List<THProjectParseError> nodeErrors,
  ) {
    final List<THProjectParseError> sortedErrors = List<THProjectParseError>.of(
      nodeErrors,
    );

    mergeSort(
      sortedErrors,
      compare: (THProjectParseError a, THProjectParseError b) =>
          a.lineNumber.compareTo(b.lineNumber),
    );

    final List<String> lines = <String>[
      appLocalizations.thProjectTreeErrorDotTooltip(sortedErrors.length),
    ];

    for (final THProjectParseError error in sortedErrors.take(
      mpProjectTreeErrorDotTooltipMaxErrors,
    )) {
      final String detail = THProjectParseErrorTextAux.userMessage(
        error,
        appLocalizations,
      );

      lines.add(
        (error.lineNumber > 0)
            ? appLocalizations.thProjectTreeErrorDotLine(
                error.lineNumber,
                detail,
              )
            : detail,
      );
    }

    final int moreCount =
        sortedErrors.length - mpProjectTreeErrorDotTooltipMaxErrors;

    if (moreCount > 0) {
      lines.add(appLocalizations.thProjectTreeErrorDotMore(moreCount));
    }

    return lines.join(mpUnixLineBreak);
  }

  Widget _buildErrorDot(
    BuildContext context,
    List<THProjectParseError> nodeErrors,
  ) {
    return GestureDetector(
      key: ValueKey('THProjectTreeNodeErrorDot|${node.id}'),
      onTap: () => _onErrorDotTap(context, nodeErrors),
      child: Tooltip(
        message: _errorDotTooltip(AppLocalizations.of(context), nodeErrors),
        child: Container(
          width: mpProjectTreeStatusDotSize,
          height: mpProjectTreeStatusDotSize,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.error,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
