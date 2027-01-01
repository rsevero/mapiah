// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'package:flutter/foundation.dart' show setEquals;
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th_file_move_aux.dart';
import 'package:mapiah/src/auxiliary/th_project_folder_tree_aux.dart';
import 'package:mapiah/src/auxiliary/th_project_tree_flatten_aux.dart';
import 'package:mapiah/src/auxiliary/th_project_unincluded_files_aux.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/types/mp_project_tree_view.dart';
import 'package:mapiah/src/controllers/types/th2_edit_mode.dart';
import 'package:mapiah/src/controllers/types/th_project_tree_reveal_request.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_project/th2_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_missing_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mobx/mobx.dart';

part 'th_project_tree_ui_controller.g.dart';

class THProjectTreeUIController = THProjectTreeUIControllerBase
    with _$THProjectTreeUIController;

/// Which content a window's project sidebar shows. Each
/// `MPWorkspaceWindowController` keeps its own; `THProjectSearchController`
/// never changes it.
enum THProjectSidebarMode { tree, projectSearch }

/// UI-only view state for the project tree, shared by every window's sidebar.
///
/// Expansion and filtering state live here rather than in
/// [THProjectController] so the parsing/re-parsing pipeline never mutates or
/// observes view concerns. The sidebar's layout (collapsed, width, mode) is
/// each window's own, in `MPWorkspaceWindowController`.
abstract class THProjectTreeUIControllerBase with Store {
  /// The expanded rows of the tree by project structure.
  @observable
  ObservableSet<String> expandedNodeIds = ObservableSet<String>();

  /// The expanded files, and rows inside them, of the tree by folder. They
  /// start collapsed.
  @observable
  ObservableSet<String> expandedNodeIdsByFolder = ObservableSet<String>();

  /// The ids of the collapsed folders of the tree by folder. Folders start
  /// expanded.
  @observable
  ObservableSet<String> collapsedFolderIds = ObservableSet<String>();

  @observable
  ObservableSet<String> expandedStandaloneTH2FileIds = ObservableSet<String>();

  /// Row ids (`th2el:<canonicalPath>:<mpID>`) of the TH2 scrap rows the user
  /// expanded. Scraps start collapsed, so expanding a file shows only its
  /// scraps, and only the exception is stored. Kept
  /// apart from [expandedNodeIds] so default expansion never sees TH2 ids.
  @observable
  ObservableSet<String> expandedTH2ScrapIds = ObservableSet<String>();

  @observable
  String filterText = '';

  /// The missing file whose notice the drawing area shows, set when its tree
  /// row is clicked. The notice shows only while that row stays selected.
  @observable
  THMissingFileNode? missingFileNotice;

  /// The latest request for the tree to scroll to rows, published when the
  /// active tab's selection changes. The tree widget consumes it.
  @observable
  THProjectTreeRevealRequest? treeRevealRequest;

  int _treeRevealGeneration = 0;

  late final THProjectController _projectController;

  late final ReactionDisposer _projectRootReaction;

  late final ReactionDisposer _selectionRevealReaction;

  late final ReactionDisposer _viewReaction;

  THProjectTreeUIControllerBase({THProjectController? projectController}) {
    _projectController = projectController ?? MPLocator().thProjectController;
    _projectRootReaction = reaction<THProjectFileNode?>(
      (_) => _projectController.projectRootNode,
      _handleProjectRootChanged,
    );
    _handleProjectRootChanged(_projectController.projectRootNode);

    _selectionRevealReaction = reaction<_TH2SelectionSnapshot?>(
      (_) => _activeTH2SelectionSnapshot(),
      (_TH2SelectionSnapshot? snapshot) {
        if (snapshot != null) {
          revealTH2Selection(snapshot.th2FilePath);
        }
      },
    );
    _viewReaction = reaction<MPProjectTreeView>(
      (_) => _view.value,
      (_) => _revealSelectedRow(),
    );
  }

  /// How the tree is shown. Kept computed by [_viewReaction], so reading it
  /// for each row is cheap.
  final Computed<MPProjectTreeView> _view = Computed<MPProjectTreeView>(
    () => MPLocator().mpProjectTreeViewController.view,
  );

  bool get isByFolder => _view.value == MPProjectTreeView.folder;

  /// The expanded rows of the tree as it is shown now.
  ObservableSet<String> get _shownExpandedNodeIds =>
      isByFolder ? expandedNodeIdsByFolder : expandedNodeIds;

  /// The project's files in their folders, or empty with no project.
  List<THProjectFolder> get projectFolders {
    final THProjectFileNode? root = _projectController.projectRootNode;

    return (root == null)
        ? const <THProjectFolder>[]
        : THProjectFolderTreeAux.build(
            root.withDescendants().whereType<THProjectFileNode>(),
            ignoresCase: THProjectUnincludedFilesAux.ignoresCase,
          );
  }

  /// The rows below [node]'s in the tree as it is shown now.
  List<THProjectNode> childrenShownBelow(THProjectNode node) =>
      isByFolder ? childrenInsideFile(node) : node.children;

  /// The ids of the rows above [node]'s in the tree as it is shown now.
  List<String> _rowIdsAbove(THProjectNode node) {
    final List<String> rowIds = <String>[];
    THProjectNode current = node;

    while (!isByFolder || (current is! THProjectFileNode)) {
      final THProjectNode? parent = current.parent;

      if (parent == null) {
        return rowIds;
      }

      rowIds.add(parent.id);
      current = parent;
    }

    for (final THProjectFolder folder in THProjectFolderTreeAux.foldersAbove(
      projectFolders,
      current,
    )) {
      rowIds.add(projectFolderRowId(folder.path));
    }

    return rowIds;
  }

  /// Once the tree is shown the other way, shows there the selected row.
  @action
  void _revealSelectedRow() {
    final String? rowId = _projectController.activeSelectedNodeId;

    if (rowId == null) {
      return;
    }

    final THProjectNode? node = _projectController.nodeById(rowId);

    if (node != null) {
      expandAncestorsOf(node);
    }

    revealRows(<String>[rowId]);
  }

  /// Cancels the reactions.
  ///
  /// The production controller is a long-lived singleton, but tests use this
  /// to avoid leaking timers between cases.
  void dispose() {
    _projectRootReaction();
    _selectionRevealReaction();
    _viewReaction();
  }

  /// Shows the selection of the TH2 file at [th2FilePath] in the tree: its
  /// selected points, lines and areas or, when there are none, its selected
  /// scraps. Expands only what is needed (the file row, the project nodes
  /// above it and, unless the user's settings say otherwise, the scraps
  /// holding selected elements), never collapses anything, and publishes a
  /// [treeRevealRequest] for the rows. A scrap that stays collapsed is shown
  /// in place of its selected elements.
  @action
  void revealTH2Selection(String th2FilePath) {
    final TH2FileEditController? controller = _revealableController(
      th2FilePath,
    );

    if (controller == null) {
      return;
    }

    final TH2File th2File = controller.th2File;
    final Set<int> selectedMPIDs = controller
        .selectionController
        .mpSelectedElementsLogical
        .keys
        .toSet();
    final bool expandsScraps =
        MPLocator().mpSettingsController.expandScrapsOfSelectedElements;
    final List<String> rowIds = <String>[];
    final List<String> scrapRowIdsToExpand = <String>[];

    for (final int scrapMPID in th2File.childrenMPIDs) {
      final THElement? scrap = th2File.tryElementByMPID(scrapMPID);

      if (scrap is! THScrap) {
        continue;
      }

      final String scrapRowId = th2ElementTreeRowId(
        th2FilePath: th2FilePath,
        elementMPID: scrapMPID,
      );
      final List<String> selectedChildRowIds = <String>[];

      for (final int childMPID in scrap.childrenMPIDs) {
        if (!selectedMPIDs.contains(childMPID)) {
          continue;
        }

        final THElement? child = th2File.tryElementByMPID(childMPID);

        if ((child is THPoint) || (child is THLine) || (child is THArea)) {
          selectedChildRowIds.add(
            th2ElementTreeRowId(
              th2FilePath: th2FilePath,
              elementMPID: childMPID,
            ),
          );
        }
      }

      if (selectedChildRowIds.isEmpty) {
        continue;
      }

      if (expandsScraps) {
        scrapRowIdsToExpand.add(scrapRowId);
      }

      if (expandsScraps || !isTH2ScrapCollapsed(scrapRowId)) {
        rowIds.addAll(selectedChildRowIds);
      } else {
        rowIds.add(scrapRowId);
      }
    }

    if (rowIds.isEmpty) {
      for (final int scrapMPID
          in controller.selectionController.selectedScrapMPIDsInFileOrder) {
        rowIds.add(
          th2ElementTreeRowId(th2FilePath: th2FilePath, elementMPID: scrapMPID),
        );
      }
    }

    if (rowIds.isEmpty) {
      return;
    }

    _expandTH2FileRow(th2FilePath);

    expandedTH2ScrapIds.addAll(scrapRowIdsToExpand);
    revealRows(rowIds);
  }

  /// Asks the tree to scroll to the first of [rowIds] it shows.
  @action
  void revealRows(List<String> rowIds) {
    _treeRevealGeneration++;
    treeRevealRequest = THProjectTreeRevealRequest(
      rowIds: rowIds,
      generation: _treeRevealGeneration,
    );
  }

  /// The controller of [th2FilePath] when its selection can be shown in the
  /// tree: loaded, valid and on the canvas, not in text mode.
  TH2FileEditController? _revealableController(String th2FilePath) {
    final TH2FileEditController? controller = MPLocator().mpGeneralController
        .getTH2FileEditControllerIfExists(th2FilePath);

    if ((controller == null) ||
        controller.isDisposed ||
        !controller.isFileLoaded ||
        controller.isBroken ||
        (controller.loadError != null) ||
        (controller.editMode == TH2EditMode.text)) {
      return null;
    }

    return controller;
  }

  /// What the selection reveal reaction watches: the active window's active
  /// TH2 tab and its selection, or `null` when there is nothing to show.
  _TH2SelectionSnapshot? _activeTH2SelectionSnapshot() {
    final String? th2FilePath =
        MPLocator().mpGeneralController.activeWindow.activeFilename;

    if ((th2FilePath == null) || !isTH2Tab(th2FilePath)) {
      return null;
    }

    final TH2FileEditController? controller = _revealableController(
      th2FilePath,
    );

    if (controller == null) {
      return null;
    }

    return _TH2SelectionSnapshot(
      th2FilePath: th2FilePath,
      selectedMPIDs: controller
          .selectionController
          .mpSelectedElementsLogical
          .keys
          .toSet(),
      selectedScrapMPIDs: controller.selectionController.selectedScrapMPIDs
          .toSet(),
    );
  }

  /// Expands the row of the TH2 file at [th2FilePath]: the project file row
  /// and its ancestors, or the standalone row of a file outside the project.
  void _expandTH2FileRow(String th2FilePath) {
    final THProjectFileNode? node = _projectController.nodeByCanonicalPath(
      th2FilePath,
    );

    if (node is TH2FileNode) {
      expandAncestorsOf(node);
      _shownExpandedNodeIds.add(node.id);

      return;
    }

    if (node == null) {
      expand(
        MPLocator().thProjectUnincludedFilesController.rowIdForFileOutsideTree(
          th2FilePath,
        ),
      );
    }
  }

  /// Shows, in the drawing area, that [node]'s file doesn't exist.
  @action
  void showMissingFileNotice(THMissingFileNode node) {
    missingFileNotice = node;
  }

  @action
  void dismissMissingFileNotice() {
    missingFileNotice = null;
  }

  /// The missing file whose notice the drawing area shows now: the one of
  /// [missingFileNotice] while its row is still the selected one.
  THMissingFileNode? get visibleMissingFileNotice {
    final THMissingFileNode? notice = missingFileNotice;

    if ((notice == null) ||
        (_projectController.activeSelectedNodeId != notice.id)) {
      return null;
    }

    return notice;
  }

  @action
  void toggleExpanded(String nodeId) {
    if (nodeId.startsWith('standalone:')) {
      if (!expandedStandaloneTH2FileIds.add(nodeId)) {
        expandedStandaloneTH2FileIds.remove(nodeId);
      }
      return;
    }
    if (isExpanded(nodeId)) {
      collapse(nodeId);
    } else {
      expand(nodeId);
    }
  }

  @action
  void expand(String nodeId) {
    if (nodeId.startsWith('standalone:')) {
      expandedStandaloneTH2FileIds.add(nodeId);
    } else if (isProjectFolderRowId(nodeId)) {
      collapsedFolderIds.remove(nodeId);
    } else {
      _shownExpandedNodeIds.add(nodeId);
    }
  }

  @action
  void collapse(String nodeId) {
    if (nodeId.startsWith('standalone:')) {
      expandedStandaloneTH2FileIds.remove(nodeId);
    } else if (isProjectFolderRowId(nodeId)) {
      collapsedFolderIds.add(nodeId);
    } else {
      _shownExpandedNodeIds.remove(nodeId);
    }
  }

  @action
  void toggleTH2ScrapCollapsed(String scrapRowId) {
    if (!expandedTH2ScrapIds.add(scrapRowId)) {
      expandedTH2ScrapIds.remove(scrapRowId);
    }
  }

  /// Expands or collapses the active scrap of the TH2 file at [th2FilePath].
  void toggleActiveTH2ScrapExpanded(String th2FilePath) {
    final TH2FileEditController? controller = _revealableController(
      th2FilePath,
    );

    if (controller == null) {
      return;
    }

    _toggleTH2ScrapsExpanded(
      controller: controller,
      scrapMPIDs: controller.th2File.scrapMPIDs
          .where((int mpID) => mpID == controller.activeScrapID)
          .toList(),
    );
  }

  /// Expands every scrap of the TH2 file at [th2FilePath] or, when all of
  /// them are expanded already, collapses them.
  void toggleAllTH2ScrapsExpanded(String th2FilePath) {
    final TH2FileEditController? controller = _revealableController(
      th2FilePath,
    );

    if (controller == null) {
      return;
    }

    _toggleTH2ScrapsExpanded(
      controller: controller,
      scrapMPIDs: controller.th2File.scrapMPIDs.toList(),
    );
  }

  /// Collapses the scraps [scrapMPIDs] when the tree shows all of them
  /// expanded. Otherwise expands them, with their file's row, as scraps under
  /// a collapsed file row look collapsed to the user. Then asks the tree to
  /// show the active scrap's row. Does nothing while the tree is filtered, as
  /// the filter decides then which rows show.
  @action
  void _toggleTH2ScrapsExpanded({
    required TH2FileEditController controller,
    required List<int> scrapMPIDs,
  }) {
    if (scrapMPIDs.isEmpty || filterText.isNotEmpty) {
      return;
    }

    final String th2FilePath = controller.th2File.filename;
    final List<String> scrapRowIds = scrapMPIDs
        .map(
          (int mpID) =>
              th2ElementTreeRowId(th2FilePath: th2FilePath, elementMPID: mpID),
        )
        .toList();
    final bool areAllShownExpanded =
        _isTH2FileRowShownExpanded(th2FilePath) &&
        !scrapRowIds.any(isTH2ScrapCollapsed);

    if (areAllShownExpanded) {
      expandedTH2ScrapIds.removeAll(scrapRowIds);
    } else {
      _expandTH2FileRow(th2FilePath);
      expandedTH2ScrapIds.addAll(scrapRowIds);
    }

    revealRows(<String>[
      th2ElementTreeRowId(
        th2FilePath: th2FilePath,
        elementMPID: controller.activeScrapID,
      ),
    ]);
  }

  /// Whether the row of the TH2 file at [th2FilePath], in the project or
  /// outside it, is expanded and under no collapsed project node.
  bool _isTH2FileRowShownExpanded(String th2FilePath) {
    final THProjectFileNode? node = _projectController.nodeByCanonicalPath(
      th2FilePath,
    );

    if (node != null) {
      return isTH2FileRowExpanded(th2FilePath) && _areAncestorsExpanded(node);
    }

    return isExpanded(
      MPLocator().thProjectUnincludedFilesController.rowIdForFileOutsideTree(
        th2FilePath,
      ),
    );
  }

  bool isTH2ScrapCollapsed(String scrapRowId) =>
      !expandedTH2ScrapIds.contains(scrapRowId);

  /// Whether the project TH2 file at [canonicalPath] has its row expanded in
  /// the tree by project structure or in the one by folder, whichever is
  /// shown now. `false` with no project or for a file outside it.
  bool isTH2FileRowExpandedInAnyView(String canonicalPath) {
    final THProjectFileNode? node = _projectController.nodeByCanonicalPath(
      canonicalPath,
    );

    return (node is TH2FileNode) &&
        (expandedNodeIds.contains(node.id) ||
            expandedNodeIdsByFolder.contains(node.id));
  }

  /// Whether the project TH2 file at [canonicalPath] has its row expanded in
  /// the tree as it is shown now. `false` with no project or for a file
  /// outside it.
  bool isTH2FileRowExpanded(String canonicalPath) {
    final THProjectFileNode? node = _projectController.nodeByCanonicalPath(
      canonicalPath,
    );

    return (node is TH2FileNode) && _shownExpandedNodeIds.contains(node.id);
  }

  /// Whether a tree load of [canonicalPath] may start now: the project that
  /// scheduled it ([projectEpoch], [rootConfigPath]) is still current and
  /// idle, no filter is active, and the file's row is expanded and visible.
  bool isTH2FileRowLoadEligible(
    String canonicalPath, {
    required int projectEpoch,
    required String rootConfigPath,
  }) {
    final bool isSameProject =
        (_projectController.projectEpoch == projectEpoch) &&
        (_projectController.rootConfigPath == rootConfigPath) &&
        (_projectController.projectRootNode != null);

    if (!isSameProject ||
        _projectController.isParsing ||
        filterText.isNotEmpty ||
        !isTH2FileRowExpanded(canonicalPath)) {
      return false;
    }

    final THProjectFileNode node = _projectController.nodeByCanonicalPath(
      canonicalPath,
    )!;

    return _areAncestorsExpanded(node);
  }

  /// Requests a tab-less load of the TH2 file at [canonicalPath] when
  /// [isTH2FileRowLoadEligible] allows it.
  void loadTH2FileIfEligible(
    String canonicalPath, {
    required int projectEpoch,
    required String rootConfigPath,
  }) {
    if (!isTH2FileRowLoadEligible(
      canonicalPath,
      projectEpoch: projectEpoch,
      rootConfigPath: rootConfigPath,
    )) {
      return;
    }

    MPLocator().mpGeneralController.ensureTH2FileLoaded(canonicalPath);
  }

  bool _areAncestorsExpanded(THProjectNode node) =>
      _rowIdsAbove(node).every(isExpanded);

  @action
  void expandAncestorsOf(THProjectNode node) {
    _rowIdsAbove(node).forEach(expand);
  }

  @action
  void setFilterText(String text) {
    if (filterText == text) {
      return;
    }

    filterText = text;
  }

  bool isExpanded(String nodeId) {
    if (nodeId.startsWith('standalone:')) {
      return expandedStandaloneTH2FileIds.contains(nodeId);
    }

    return isProjectFolderRowId(nodeId)
        ? !collapsedFolderIds.contains(nodeId)
        : _shownExpandedNodeIds.contains(nodeId);
  }

  @action
  void removeStandaloneFile(String tabKey) {
    expandedStandaloneTH2FileIds.remove('standalone:$tabKey');
    removeExpandedScrapsForFile(tabKey);
  }

  @action
  void removeExpandedScrapsForFile(String tabKey) {
    expandedTH2ScrapIds.removeWhere(
      (String id) => id.startsWith('th2el:$tabKey:'),
    );
  }

  @action
  void renameFileRows(
    String oldKey,
    String newKey,
    String? oldProjectId,
    String? newProjectId,
  ) {
    final String oldId = oldProjectId ?? 'standalone:$oldKey';
    final String newId = newProjectId ?? 'standalone:$newKey';
    if (isExpanded(oldId)) {
      expand(newId);
    }
    if (oldProjectId == null) {
      collapse(oldId);
    } else if (newProjectId != null) {
      /// Also in the way the tree isn't shown now.
      for (final ObservableSet<String> rowIds in <ObservableSet<String>>[
        expandedNodeIds,
        expandedNodeIdsByFolder,
      ]) {
        if (rowIds.contains(oldId)) {
          rowIds.add(newId);
        }
      }
    }
    final List<String> oldScraps = expandedTH2ScrapIds
        .where((String id) => id.startsWith('th2el:$oldKey:'))
        .toList();
    for (final String id in oldScraps) {
      expandedTH2ScrapIds.remove(id);
      expandedTH2ScrapIds.add(
        'th2el:$newKey:${id.substring('th2el:$oldKey:'.length)}',
      );
    }
  }

  /// The expanded rows of the project file [oldPath], and those of what is
  /// in it, stay expanded once it is [newPath]. The selected row is
  /// `THProjectController`'s.
  @action
  void moveFileRows(String oldPath, String newPath) {
    for (final ObservableSet<String> rowIds in <ObservableSet<String>>[
      expandedNodeIds,
      expandedNodeIdsByFolder,
      expandedStandaloneTH2FileIds,
      expandedTH2ScrapIds,
    ]) {
      for (final String rowId in rowIds.toList()) {
        THFileMoveAux.movePath(
          rowIds,
          rowId,
          THFileMoveAux.movedRowId(rowId, oldPath, newPath),
        );
      }
    }
  }

  bool matchesFilter(THProjectNode node) => matchesFilterText(node.label);

  /// Applies a new project's normal default expansion before row migration.
  void ensureDefaultExpansionForProject(THProjectFileNode root) {
    _handleProjectRootChanged(root);
  }

  /// Case-insensitive substring match of the filter against a row's full
  /// label. Project rows and TH2 element rows both use it.
  bool matchesFilterText(String label) {
    if (filterText.isEmpty) {
      return true;
    }

    return label.toLowerCase().contains(filterText.toLowerCase());
  }

  @action
  void _handleProjectRootChanged(THProjectFileNode? root) {
    dismissMissingFileNotice();

    if (root == null) {
      expandedNodeIds.clear();
      expandedNodeIdsByFolder.clear();
      collapsedFolderIds.clear();
      final MPGeneralController general = MPLocator().mpGeneralController;
      final List<String> openTH2Keys = general.allOpenFiles
          .where(isTH2Tab)
          .toList();
      expandedTH2ScrapIds.removeWhere(
        (String id) =>
            !openTH2Keys.any((String key) => id.startsWith('th2el:$key:')),
      );

      return;
    }

    if (expandedNodeIds.isNotEmpty) {
      return;
    }

    final int? shallowestTH2Depth = _shallowestTH2FileDepth(root, 0);

    if (shallowestTH2Depth == null) {
      _expandNonTH2NodesUpToDepth(root, 0, _maximumDepth(root, 0));

      return;
    }

    _expandNonTH2NodesUpToDepth(root, 0, shallowestTH2Depth);
  }

  /// The smallest depth of any [TH2FileNode] under [node], or `null` when
  /// there is none. Walk order does not matter.
  int? _shallowestTH2FileDepth(THProjectNode node, int depth) {
    if (node is TH2FileNode) {
      return depth;
    }

    int? shallowestDepth;

    for (final THProjectNode child in node.children) {
      final int? childDepth = _shallowestTH2FileDepth(child, depth + 1);

      if ((childDepth != null) &&
          ((shallowestDepth == null) || (childDepth < shallowestDepth))) {
        shallowestDepth = childDepth;
      }
    }

    return shallowestDepth;
  }

  int _maximumDepth(THProjectNode node, int depth) {
    int deepestDepth = depth;

    for (final THProjectNode child in node.children) {
      final int childDepth = _maximumDepth(child, depth + 1);

      if (childDepth > deepestDepth) {
        deepestDepth = childDepth;
      }
    }

    return deepestDepth;
  }

  /// Expands every non-TH2 node whose depth is at most [maximumDepth]. TH2
  /// file rows are never expanded automatically: expanding one loads it.
  void _expandNonTH2NodesUpToDepth(
    THProjectNode node,
    int depth,
    int maximumDepth,
  ) {
    if ((depth > maximumDepth) || (node is TH2FileNode)) {
      return;
    }

    expandedNodeIds.add(node.id);

    for (final THProjectNode child in node.children) {
      _expandNonTH2NodesUpToDepth(child, depth + 1, maximumDepth);
    }
  }
}

/// The active TH2 tab and its selection, compared by value so that only real
/// selection changes rerun the tree reveal.
class _TH2SelectionSnapshot {
  final String th2FilePath;
  final Set<int> selectedMPIDs;
  final Set<int> selectedScrapMPIDs;

  const _TH2SelectionSnapshot({
    required this.th2FilePath,
    required this.selectedMPIDs,
    required this.selectedScrapMPIDs,
  });

  @override
  bool operator ==(Object other) =>
      (other is _TH2SelectionSnapshot) &&
      (other.th2FilePath == th2FilePath) &&
      setEquals(other.selectedMPIDs, selectedMPIDs) &&
      setEquals(other.selectedScrapMPIDs, selectedScrapMPIDs);

  @override
  int get hashCode =>
      Object.hash(th2FilePath, selectedMPIDs.length, selectedScrapMPIDs.length);
}
