// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_typing_pause.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/th2_element_tree_aux.dart';
import 'package:mapiah/src/auxiliary/th_project_parse_error_text_aux.dart';
import 'package:mapiah/src/auxiliary/th_project_folder_tree_aux.dart';
import 'package:mapiah/src/auxiliary/th_project_tree_flatten_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_tree_ui_controller.dart';
import 'package:mapiah/src/controllers/th_project_unincluded_files_controller.dart';
import 'package:mapiah/src/auxiliary/th_project_unincluded_files_aux.dart';
import 'package:mapiah/src/controllers/types/th_project_tree_reveal_request.dart';
import 'package:mapiah/src/elements/th_project/th2_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_parse_error.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/th2_element_tree_row_widget.dart';
import 'package:mapiah/src/widgets/th2_element_tree_drag_controller.dart';
import 'package:mapiah/src/widgets/th_project_folder_row_widget.dart';
import 'package:mapiah/src/widgets/th_project_tree_node_widget.dart';
import 'package:mapiah/src/widgets/th_project_tree_recent_projects_widget.dart';
import 'package:mapiah/src/widgets/th_project_unincluded_rows_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobx/mobx.dart';
import 'package:path/path.dart' as p;
import 'package:mapiah/src/widgets/mp_workspace_window_scope.dart';

/// The project-tree side column shown next to the tab workspace.
class THProjectTreeWidget extends StatefulWidget {
  final MPPickProjectAndRunTherion? pickProjectAndRunTherion;

  final MPNewProject? newProject;

  /// Opens a project of the recent projects list;
  /// [MPDialogAux.openRecentProject] by default.
  final MPOpenRecentProject? openRecentProject;

  const THProjectTreeWidget({
    super.key,
    this.pickProjectAndRunTherion,
    this.newProject,
    this.openRecentProject,
  });

  @override
  State<THProjectTreeWidget> createState() => _THProjectTreeWidgetState();
}

class _THProjectTreeWidgetState extends State<THProjectTreeWidget> {
  final TH2ElementTreeDragController _dragController =
      TH2ElementTreeDragController();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _scrollViewportKey = GlobalKey();
  final GlobalKey _emptyStateKey = GlobalKey();

  /// The rows of the last build, for scrolling to a row.
  List<THProjectTreeVisibleRow> _visibleRows = <THProjectTreeVisibleRow>[];

  /// Whether the last build put the empty state above the rows.
  bool _hasLeadingEmptyState = false;

  /// The empty state's height when it was last laid out. It is the first
  /// item of the list, so it was laid out before the list could scroll
  /// past it.
  double _emptyStateExtent = 0;

  /// The generation of the last [THProjectTreeRevealRequest] handled. A new
  /// state starts at 0, so a tree shown again scrolls to the latest one.
  int _handledRevealGeneration = 0;

  late final ReactionDisposer _revealReaction;

  @override
  void initState() {
    super.initState();
    _dragController.scrollController = _scrollController;
    _dragController.viewportKey = _scrollViewportKey;
    _revealReaction = reaction<int?>(
      (_) => mpLocator.thProjectTreeUIController.treeRevealRequest?.generation,
      (_) => _scheduleReveal(),
    );
    _scheduleReveal();
  }

  @override
  void dispose() {
    _revealReaction();
    _dragController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (_) {
        final AppLocalizations appLocalizations = AppLocalizations.of(context);
        final THProjectController projectController =
            mpLocator.thProjectController;
        final THProjectNode? root = projectController.projectRootNode;
        final bool isParsing = projectController.isParsing;
        final int projectEpoch = projectController.projectEpoch;
        final String rootConfigPath = projectController.rootConfigPath;
        final List<THProjectParseError> allDiagnostics =
            projectController.allDiagnostics;
        final Set<String> dirtyFilePaths = projectController.dirtyFilePaths
            .toSet();
        final String? activeSelectedNodeId =
            projectController.activeSelectedNodeId;
        final List<String> unincludedSelection = mpLocator
            .thProjectUnincludedFilesController
            .selectedPathsFor(activeSelectedNodeId);
        final bool filterActive =
            mpLocator.thProjectTreeUIController.filterText.isNotEmpty;
        final Set<String> pathsNeedingLoad = <String>{};
        final List<THProjectTreeVisibleRow> visibleRows = _buildVisibleRows(
          root,
          filterActive: filterActive,
          pathsNeedingLoad: pathsNeedingLoad,
        );

        _visibleRows = visibleRows;

        final List<String> shownUnincludedPaths = visibleRows
            .whereType<THProjectUnincludedFileRow>()
            .map((THProjectUnincludedFileRow row) => row.path)
            .toList();
        _hasLeadingEmptyState = root == null;

        if (pathsNeedingLoad.isNotEmpty && !filterActive && !isParsing) {
          _scheduleTH2Loads(
            pathsNeedingLoad,
            projectEpoch: projectEpoch,
            rootConfigPath: rootConfigPath,
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _buildHeader(
              context,
              appLocalizations,
              hasProject: rootConfigPath.isNotEmpty,
            ),
            if (_hasRowsToFilter(root)) const _THProjectTreeSearchField(),
            if (root == null && visibleRows.isEmpty)
              Expanded(
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    return SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: _buildEmptyState(context, appLocalizations),
                      ),
                    );
                  },
                ),
              )
            else ...<Widget>[
              if (isParsing) const LinearProgressIndicator(),
              if (allDiagnostics.isNotEmpty)
                _THProjectTreeErrorSummary(
                  errors: allDiagnostics,
                  appLocalizations: appLocalizations,
                ),
              Expanded(
                child: SizedBox(
                  key: _scrollViewportKey,

                  /// Lists of rows of the same height, which Flutter
                  /// scrolls to any row of without building the ones in
                  /// between.
                  child: CustomScrollView(
                    controller: _scrollController,
                    slivers: <Widget>[
                      if (root == null)
                        SliverToBoxAdapter(
                          child: KeyedSubtree(
                            key: _emptyStateKey,
                            child: _buildEmptyState(context, appLocalizations),
                          ),
                        ),
                      for (final THProjectTreeRowRun run in projectTreeRowRuns(
                        visibleRows,
                      ))
                        SliverFixedExtentList.builder(
                          itemExtent: run.extent,
                          itemCount: run.count,
                          itemBuilder: (BuildContext context, int index) =>
                              _buildRow(
                                visibleRows[run.firstIndex + index],
                                activeSelectedNodeId: activeSelectedNodeId,
                                dirtyFilePaths: dirtyFilePaths,
                                unincludedSelection: unincludedSelection,
                                shownUnincludedPaths: shownUnincludedPaths,
                              ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildRow(
    THProjectTreeVisibleRow row, {
    required String? activeSelectedNodeId,
    required Set<String> dirtyFilePaths,
    required List<String> unincludedSelection,
    required List<String> shownUnincludedPaths,
  }) {
    return switch (row) {
      THProjectTreeNodeRow nodeRow => THProjectTreeNodeWidget(
        node: nodeRow.node,
        depth: nodeRow.depth,
        isSelected: nodeRow.node.id == activeSelectedNodeId,
        isDirty: _isDirtyNode(nodeRow.node, dirtyFilePaths),
        dragController: _dragController,
      ),
      THProjectFolderRow folderRow => THProjectFolderRowWidget(row: folderRow),
      TH2ElementTreeRow _ => TH2ElementTreeRowWidget(
        row: row,
        dragController: _dragController,
      ),
      TH2JoinTreeRow _ => TH2ElementTreeRowWidget(row: row),
      TH2FileStatusTreeRow _ => TH2ElementTreeRowWidget(
        row: row,
        dragController: _dragController,
      ),
      THProjectUnincludedHeaderRow headerRow => THProjectUnincludedHeaderWidget(
        row: headerRow,
      ),
      THProjectUnincludedFileRow fileRow => THProjectUnincludedFileRowWidget(
        key: ValueKey<String>(fileRow.rowId),
        row: fileRow,
        selection: unincludedSelection,
        shownPaths: shownUnincludedPaths,
      ),
      THProjectUnincludedTruncatedRow truncatedRow =>
        THProjectUnincludedTruncatedWidget(row: truncatedRow),
      TH2OutsideProjectHeaderRow _ => SizedBox(
        key: const ValueKey('TH2OutsideProjectHeaderRow'),
        height: row.extent,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: mpProjectTreeOutsideProjectHeaderPadding,
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              AppLocalizations.of(context).th2ElementTreeOutsideProjectHeader,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    };
  }

  /// Flattens the tree. The TH2 callback runs inside the tree observer, so
  /// the rows follow controller creation, loads, reloads and structure
  /// changes. Files that need a tree load are added to [pathsNeedingLoad].
  List<THProjectTreeVisibleRow> _buildVisibleRows(
    THProjectNode? root, {
    required bool filterActive,
    required Set<String> pathsNeedingLoad,
  }) {
    final THProjectTreeUIController uiController =
        mpLocator.thProjectTreeUIController;
    final MPGeneralController general = mpLocator.mpGeneralController;

    bool isExpanded(THProjectNode node) => uiController.isExpanded(node.id);

    TH2ElementRowsResult th2ElementRowsFor(
      TH2FileNode node,
      int depth, {
      required bool filterActive,
    }) => TH2ElementTreeAux.rowsForFile(
      th2FilePath: node.absolutePath,
      controller: general.getTH2FileEditControllerIfExists(node.absolutePath),
      fileDepth: depth,
      filterActive: filterActive,
      matchesFilterText: uiController.matchesFilterText,
      isScrapCollapsed: uiController.isTH2ScrapCollapsed,
      onNeedsLoad: pathsNeedingLoad.add,
    );

    final List<THProjectTreeVisibleRow> rows = root == null
        ? <THProjectTreeVisibleRow>[]
        : uiController.isByFolder
        ? flattenProjectFolders(
            folders: uiController.projectFolders,
            isFolderExpanded: (THProjectFolder folder) =>
                uiController.isExpanded(projectFolderRowId(folder.path)),
            isExpanded: isExpanded,
            matchesFilter: uiController.matchesFilter,
            matchesFilterText: uiController.matchesFilterText,
            filterActive: filterActive,
            th2ElementRowsFor: th2ElementRowsFor,
          )
        : flattenVisibleNodes(
            root: root,
            isExpanded: isExpanded,
            matchesFilter: uiController.matchesFilter,
            filterActive: filterActive,
            th2ElementRowsFor: th2ElementRowsFor,
          );
    final Set<String> unincludedPaths = (root == null)
        ? const <String>{}
        : _addUnincludedRows(rows, filterActive: filterActive);
    final List<THProjectTreeVisibleRow> outsideRows =
        <THProjectTreeVisibleRow>[];
    for (final String tabKey in general.allOpenFiles) {
      if (!isTH2Tab(tabKey) ||
          mpLocator.thProjectController.nodeByCanonicalPath(tabKey) != null ||
          unincludedPaths.contains(tabKey)) {
        continue;
      }
      final TH2FileEditController? controller = general
          .getTH2FileEditControllerIfExists(tabKey);
      final String label = p.basenameWithoutExtension(tabKey);
      final TH2FileNode node = TH2FileNode(
        id: standaloneTH2FileRowId(tabKey),
        label: label,
        sourceFilePath: tabKey,
        absolutePath: tabKey,
        relativePathToProjectRoot: tabKey,
        lineNumber: 0,
        encoding: controller?.th2File.encoding ?? mpDefaultEncoding,
      );
      final TH2ElementRowsResult elements = TH2ElementTreeAux.rowsForFile(
        th2FilePath: tabKey,
        controller: controller,
        fileDepth: 1,
        filterActive: filterActive,
        matchesFilterText: uiController.matchesFilterText,
        isScrapCollapsed: uiController.isTH2ScrapCollapsed,
      );
      if (filterActive &&
          !uiController.matchesFilter(node) &&
          !elements.hasMatch) {
        continue;
      }
      outsideRows.add(THProjectTreeNodeRow(node: node, depth: 1));
      if (uiController.isExpanded(node.id) || filterActive) {
        outsideRows.addAll(elements.rows);
      }
    }
    if (outsideRows.isNotEmpty) {
      rows.add(const TH2OutsideProjectHeaderRow());
      rows.addAll(outsideRows);
    }
    return rows;
  }

  /// Adds the _Not included in the project_ section to [rows]: its heading,
  /// its file rows (with the element rows of open `.th2` files) and, when
  /// the scan stopped early, the truncated row. Returns every listed path,
  /// shown or not, so the open files outside the project skip them. See
  /// `docs/plans/2026-12-13-unincluded-project-files.md`, decision 4.
  Set<String> _addUnincludedRows(
    List<THProjectTreeVisibleRow> rows, {
    required bool filterActive,
  }) {
    final THProjectUnincludedFilesController unincluded =
        mpLocator.thProjectUnincludedFilesController;
    final THProjectTreeUIController uiController =
        mpLocator.thProjectTreeUIController;
    final List<String> paths = unincluded.paths.toList();
    final bool truncated = unincluded.truncated;
    final bool isSectionExpanded =
        !unincluded.isSectionCollapsed || filterActive;
    final String folder = unincluded.projectFolder;

    if (paths.isEmpty && !truncated) {
      return const <String>{};
    }

    final List<THProjectTreeVisibleRow> sectionRows =
        <THProjectTreeVisibleRow>[];

    for (final String path in paths) {
      final String label = THProjectUnincludedFilesAux.relativeLabel(
        folder,
        path,
      );
      final TH2FileEditController? controller = isTH2Tab(path)
          ? mpLocator.mpGeneralController.getTH2FileEditControllerIfExists(path)
          : null;
      final String rowId = unincludedFileRowId(path);
      final bool isExpanded =
          (controller != null) &&
          (uiController.isExpanded(rowId) || filterActive);
      final TH2ElementRowsResult? elements = (controller == null)
          ? null
          : TH2ElementTreeAux.rowsForFile(
              th2FilePath: path,
              controller: controller,
              fileDepth: 1,
              filterActive: filterActive,
              matchesFilterText: uiController.matchesFilterText,
              isScrapCollapsed: uiController.isTH2ScrapCollapsed,
            );

      if (filterActive &&
          !uiController.matchesFilterText(label) &&
          !(elements?.hasMatch ?? false)) {
        continue;
      }

      sectionRows.add(
        THProjectUnincludedFileRow(
          path: path,
          label: label,
          isExpandable: controller != null,
          isExpanded: isExpanded,
        ),
      );

      if (isExpanded && (elements != null)) {
        sectionRows.addAll(elements.rows);
      }
    }

    if (filterActive && sectionRows.isEmpty) {
      return paths.toSet();
    }

    rows.add(
      THProjectUnincludedHeaderRow(
        count: paths.length,
        isExpanded: isSectionExpanded,
      ),
    );

    if (isSectionExpanded) {
      rows.addAll(sectionRows);

      if (truncated && !filterActive) {
        rows.add(const THProjectUnincludedTruncatedRow());
      }
    }

    return paths.toSet();
  }

  /// Whether the tree has rows the filter field could filter: a project is
  /// loaded or a .th2 file outside it is open. The active filter text doesn't
  /// matter, so the field stays visible when it matches nothing.
  bool _hasRowsToFilter(THProjectNode? root) {
    if (root != null) {
      return true;
    }

    return mpLocator.mpGeneralController.allOpenFiles.any(
      (String tabKey) =>
          isTH2Tab(tabKey) &&
          mpLocator.thProjectController.nodeByCanonicalPath(tabKey) == null,
    );
  }

  /// Handles the latest reveal request after the next frame, once the rows
  /// reflect the expansion that came with it.
  void _scheduleReveal() {
    WidgetsBinding.instance.addPostFrameCallback((Duration _) {
      if (mounted) {
        _revealRequestedRows();
      }
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  /// Scrolls as little as needed to show the first requested row the tree
  /// shows: to the top of the viewport when it is above, to the bottom when
  /// below. A row the filter hides is not shown.
  void _revealRequestedRows() {
    final THProjectTreeRevealRequest? request =
        mpLocator.thProjectTreeUIController.treeRevealRequest;

    if ((request == null) ||
        (request.generation == _handledRevealGeneration) ||
        (_dragController.activePayload != null) ||
        !_scrollController.hasClients) {
      return;
    }

    _handledRevealGeneration = request.generation;

    final Set<String> requested = request.rowIds.toSet();
    final int index = _visibleRows.indexWhere(
      (THProjectTreeVisibleRow row) => requested.contains(row.rowId),
    );

    if (index < 0) {
      return;
    }

    final Size? emptyStateSize = _emptyStateKey.currentContext?.size;

    if (emptyStateSize != null) {
      _emptyStateExtent = emptyStateSize.height;
    }

    final double top = projectTreeRowTopOffset(
      _visibleRows,
      index,
      leadingExtent: _hasLeadingEmptyState ? _emptyStateExtent : 0,
    );
    final double bottom = top + _visibleRows[index].extent;
    final ScrollPosition position = _scrollController.position;
    final double pixels = position.pixels;
    final double target;

    if (top < pixels) {
      target = top;
    } else if (bottom > pixels + position.viewportDimension) {
      target = bottom - position.viewportDimension;
    } else {
      return;
    }

    final double clamped = target
        .clamp(position.minScrollExtent, position.maxScrollExtent)
        .toDouble();

    if (clamped != pixels) {
      _scrollController.jumpTo(clamped);
    }
  }

  /// Requests the loads after the frame, never during the build. Each
  /// request is revalidated against the captured project lifecycle and the
  /// current tree right before it runs.
  void _scheduleTH2Loads(
    Set<String> paths, {
    required int projectEpoch,
    required String rootConfigPath,
  }) {
    final List<String> candidates = paths.toList();

    WidgetsBinding.instance.addPostFrameCallback((Duration _) {
      if (!mounted) {
        return;
      }

      for (final String path in candidates) {
        mpLocator.thProjectTreeUIController.loadTH2FileIfEligible(
          path,
          projectEpoch: projectEpoch,
          rootConfigPath: rootConfigPath,
        );
      }
    });
  }

  bool _isDirtyNode(THProjectNode node, Set<String> dirtyFilePaths) {
    if (node is! THProjectFileNode) {
      return false;
    }

    return dirtyFilePaths.contains(node.absolutePath);
  }

  Widget _buildHeader(
    BuildContext context,
    AppLocalizations appLocalizations, {
    required bool hasProject,
  }) {
    return SizedBox(
      height: mpProjectTreeRowHeight,
      child: Row(
        children: <Widget>[
          IconButton(
            key: const ValueKey('THProjectTreeCollapseButton'),
            icon: const Icon(Icons.chevron_left),
            iconSize: mpSmallIconSize,
            padding: EdgeInsets.zero,
            style: mpProjectTreeHeaderIconButtonStyle,
            constraints: const BoxConstraints(
              minWidth: mpProjectTreeRowHeight,
              minHeight: mpProjectTreeRowHeight,
            ),
            onPressed: () {
              MPWorkspaceWindowScope.of(
                context,
                listen: false,
              ).setSidebarCollapsed(true);
            },
            tooltip: appLocalizations.projectTreeCollapseSidebarTooltip,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Tooltip(
              key: const ValueKey('THProjectTreeHeaderDrawingOrderTooltip'),
              message: appLocalizations.th2ElementTreeDrawingOrderTooltip,
              child: Text(
                appLocalizations.projectTreeTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          const SizedBox(width: 4),
          THProjectTreeRecentProjectsButton(
            openRecentProject: widget.openRecentProject,
          ),
          IconButton(
            key: const ValueKey('THProjectTreeSearchButton'),
            icon: const Icon(Icons.search),
            iconSize: mpSmallIconSize,
            padding: EdgeInsets.zero,
            style: mpProjectTreeHeaderIconButtonStyle,
            constraints: const BoxConstraints(
              minWidth: mpProjectTreeRowHeight,
              minHeight: mpProjectTreeRowHeight,
            ),
            onPressed: () => MPWorkspaceWindowScope.of(
              context,
              listen: false,
            ).showProjectSearch(),
            tooltip: MPShortcut.searchInFiles.tooltip(
              appLocalizations.projectSearchOpenTooltip,
            ),
          ),
          if (hasProject) _buildViewButton(appLocalizations),
          if (hasProject)
            IconButton(
              key: const ValueKey('THProjectTreeRefreshProjectButton'),
              icon: const Icon(Icons.refresh),
              iconSize: mpSmallIconSize,
              padding: EdgeInsets.zero,
              style: mpProjectTreeHeaderIconButtonStyle,
              constraints: const BoxConstraints(
                minWidth: mpProjectTreeRowHeight,
                minHeight: mpProjectTreeRowHeight,
              ),
              onPressed: () =>
                  unawaited(MPDialogAux.reloadOpenProject(context)),
              tooltip: appLocalizations.projectTreeRefreshProjectTooltip,
            ),
          if (hasProject)
            IconButton(
              key: const ValueKey('THProjectTreeCloseProjectButton'),
              icon: const Icon(Icons.close),
              iconSize: mpSmallIconSize,
              padding: EdgeInsets.zero,
              style: mpProjectTreeHeaderIconButtonStyle,
              constraints: const BoxConstraints(
                minWidth: mpProjectTreeRowHeight,
                minHeight: mpProjectTreeRowHeight,
              ),
              onPressed: () => unawaited(MPDialogAux.closeOpenProject(context)),
              tooltip: appLocalizations.projectTreeCloseProjectTooltip,
            ),
        ],
      ),
    );
  }

  /// Shows the tree the other way. Its icon and tooltip say which.
  Widget _buildViewButton(AppLocalizations appLocalizations) {
    final bool isByFolder = mpLocator.thProjectTreeUIController.isByFolder;

    return IconButton(
      key: const ValueKey('THProjectTreeViewButton'),
      icon: Icon(
        isByFolder ? Icons.account_tree_outlined : Icons.folder_outlined,
      ),
      iconSize: mpSmallIconSize,
      padding: EdgeInsets.zero,
      style: mpProjectTreeHeaderIconButtonStyle,
      constraints: const BoxConstraints(
        minWidth: mpProjectTreeRowHeight,
        minHeight: mpProjectTreeRowHeight,
      ),
      onPressed: mpLocator.mpProjectTreeViewController.toggle,
      tooltip: MPShortcut.toggleProjectTreeView.tooltip(
        isByFolder
            ? appLocalizations.projectTreeShowByProjectStructure
            : appLocalizations.projectTreeShowByFolder,
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    AppLocalizations appLocalizations,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(mpOverlayWindowPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(appLocalizations.projectTreeEmptyState),
            const SizedBox(height: mpButtonSpace),
            Tooltip(
              message: MPShortcut.openProject.tooltip(
                appLocalizations.projectTreeOpenProjectButton,
              ),
              child: OutlinedButton.icon(
                key: const ValueKey('THProjectTreeOpenProjectButton'),
                icon: const Icon(Icons.folder_open_outlined),
                label: Text(appLocalizations.projectTreeOpenProjectButton),
                onPressed: () => MPDialogAux.pickProjectFile(context),
              ),
            ),
            const SizedBox(height: mpButtonSpace),
            Tooltip(
              message: MPShortcut.newProject.tooltip(
                appLocalizations.projectTreeNewProjectButton,
              ),
              child: OutlinedButton.icon(
                key: const ValueKey('THProjectTreeNewProjectButton'),
                icon: const Icon(Icons.create_new_folder_outlined),
                label: Text(appLocalizations.projectTreeNewProjectButton),
                onPressed: () => unawaited(
                  (widget.newProject ?? MPDialogAux.newProject)(context),
                ),
              ),
            ),
            const SizedBox(height: mpButtonSpace),
            Tooltip(
              message: MPShortcut.openProjectAndRunTherion.tooltip(
                appLocalizations.projectTreeRunTherionButton,
              ),
              child: OutlinedButton.icon(
                key: const ValueKey('THProjectTreeRunTherionButton'),
                icon: const Icon(Icons.playlist_add_check_outlined),
                label: Text(appLocalizations.projectTreeRunTherionButton),
                onPressed: () {
                  final MPPickProjectAndRunTherion openProjectAndRunTherion =
                      widget.pickProjectAndRunTherion ??
                      MPDialogAux.pickProjectFileAndRunTherion;

                  openProjectAndRunTherion(context);
                },
              ),
            ),
            THProjectTreeRecentProjectsList(
              openRecentProject: widget.openRecentProject,
            ),
          ],
        ),
      ),
    );
  }
}

class _THProjectTreeSearchField extends StatefulWidget {
  const _THProjectTreeSearchField();

  @override
  State<_THProjectTreeSearchField> createState() =>
      _THProjectTreeSearchFieldState();
}

class _THProjectTreeSearchFieldState extends State<_THProjectTreeSearchField> {
  late final TextEditingController _textController;

  final MPTypingPause _typingPause = MPTypingPause();

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(
      text: mpLocator.thProjectTreeUIController.filterText,
    );
  }

  @override
  void dispose() {
    _typingPause.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = AppLocalizations.of(context);

    return TextField(
      key: const ValueKey('THProjectTreeSearchField'),
      controller: _textController,
      onChanged: _onChanged,
      decoration: InputDecoration(
        hintText: appLocalizations.projectTreeSearchHint,
        prefixIcon: const Icon(Icons.search),
        isDense: true,
      ),
    );
  }

  void _onChanged(String value) {
    _typingPause.schedule(
      () => mpLocator.thProjectTreeUIController.setFilterText(value),
    );
  }
}

class _THProjectTreeErrorSummary extends StatefulWidget {
  final List<THProjectParseError> errors;

  final AppLocalizations appLocalizations;

  const _THProjectTreeErrorSummary({
    required this.errors,
    required this.appLocalizations,
  });

  @override
  State<_THProjectTreeErrorSummary> createState() =>
      _THProjectTreeErrorSummaryState();
}

class _THProjectTreeErrorSummaryState
    extends State<_THProjectTreeErrorSummary> {
  bool _isExpanded = false;

  /// The text of [error] after its file, by its path from the project's
  /// folder, as many files of a project can have the same name.
  String _errorLine(THProjectParseError error) {
    final String message = THProjectParseErrorTextAux.userMessage(
      error,
      widget.appLocalizations,
    );
    final String folder =
        mpLocator.thProjectUnincludedFilesController.projectFolder;

    if (error.filePath.isEmpty) {
      return message;
    }

    return widget.appLocalizations.projectTreeErrorSummaryLine(
      folder.isEmpty
          ? error.filePath
          : THProjectUnincludedFilesAux.relativeLabel(folder, error.filePath),
      message,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: colorScheme.errorContainer,
      child: InkWell(
        onTap: () {
          setState(() {
            _isExpanded = !_isExpanded;
          });
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    Icons.error_outline,
                    size: mpSmallIconSize,
                    color: colorScheme.onErrorContainer,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      widget.appLocalizations.projectTreeErrorSummary(
                        widget.errors.length,
                      ),
                      style: TextStyle(color: colorScheme.onErrorContainer),
                    ),
                  ),
                  Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                    size: mpSmallIconSize,
                    color: colorScheme.onErrorContainer,
                  ),
                ],
              ),
              if (_isExpanded)
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxHeight: mpProjectTreeErrorSummaryMaxHeight,
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      widget.errors.map(_errorLine).join('\n'),
                      style: TextStyle(color: colorScheme.onErrorContainer),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
