// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/th_project_folder_tree_aux.dart';
import 'package:mapiah/src/auxiliary/th_project_tree_visible_row.dart';
import 'package:mapiah/src/elements/th_project/th2_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';

export 'package:mapiah/src/auxiliary/th_project_tree_visible_row.dart';

/// The rows a `.th2` file contributes below its file row, and, while a filter
/// is active, whether any of its scraps or elements matched.
typedef TH2ElementRowsResult = ({
  List<THProjectTreeVisibleRow> rows,
  bool hasMatch,
});

/// Builds the rows below an expanded (or, while filtering, matching) `.th2`
/// file row. [depth] is the depth of the file row itself.
typedef TH2ElementRowsCallback = TH2ElementRowsResult Function(
  TH2FileNode node,
  int depth, {
  required bool filterActive,
});

/// Flattens a project tree into the visible rows for [THProjectTreeWidget].
///
/// The walk is depth-first. Without filtering it honors [isExpanded]. With an
/// active filter it shows only nodes whose label matches [matchesFilter] or
/// that have a matching descendant, auto-expanding ancestors without changing
/// the caller's expansion set. [th2ElementRowsFor], when given, supplies the
/// element and status rows of `.th2` files; it is called at most once per
/// file per flattening. [childrenOf] gives the nodes to show below another
/// one, and [rootDepth] is the depth of [root]'s row.
List<THProjectTreeVisibleRow> flattenVisibleNodes({
  required THProjectNode root,
  required bool Function(THProjectNode node) isExpanded,
  required bool Function(THProjectNode node) matchesFilter,
  bool filterActive = false,
  TH2ElementRowsCallback? th2ElementRowsFor,
  List<THProjectNode> Function(THProjectNode node) childrenOf = _allChildrenOf,
  int rootDepth = 0,
}) {
  if (!filterActive) {
    return _flattenWithoutFilter(
      root: root,
      isExpanded: isExpanded,
      th2ElementRowsFor: th2ElementRowsFor,
      childrenOf: childrenOf,
      rootDepth: rootDepth,
    );
  }

  final Map<TH2FileNode, TH2ElementRowsResult> th2Results =
      <TH2FileNode, TH2ElementRowsResult>{};

  TH2ElementRowsResult? th2ResultFor(TH2FileNode node, int depth) {
    if (th2ElementRowsFor == null) {
      return null;
    }

    return th2Results.putIfAbsent(
      node,
      () => th2ElementRowsFor(node, depth, filterActive: true),
    );
  }

  final Map<THProjectNode, bool> subtreeMatches = _collectSubtreeMatches(
    root,
    matchesFilter,
    th2ResultFor,
    childrenOf,
    rootDepth,
  );
  final List<THProjectTreeVisibleRow> visibleRows = <THProjectTreeVisibleRow>[];

  void visit(THProjectNode node, int depth) {
    if (subtreeMatches[node] != true) {
      return;
    }

    visibleRows.add(THProjectTreeNodeRow(node: node, depth: depth));

    if (node is TH2FileNode) {
      visibleRows.addAll(
        th2ResultFor(node, depth)?.rows ?? const <THProjectTreeVisibleRow>[],
      );

      return;
    }

    for (final THProjectNode child in childrenOf(node)) {
      visit(child, depth + 1);
    }
  }

  visit(root, rootDepth);

  return visibleRows;
}

List<THProjectTreeVisibleRow> _flattenWithoutFilter({
  required THProjectNode root,
  required bool Function(THProjectNode node) isExpanded,
  TH2ElementRowsCallback? th2ElementRowsFor,
  required List<THProjectNode> Function(THProjectNode node) childrenOf,
  required int rootDepth,
}) {
  final List<THProjectTreeVisibleRow> visibleRows = <THProjectTreeVisibleRow>[];

  void visit(THProjectNode node, int depth) {
    visibleRows.add(THProjectTreeNodeRow(node: node, depth: depth));

    if (!isExpanded(node)) {
      return;
    }

    if ((node is TH2FileNode) && (th2ElementRowsFor != null)) {
      visibleRows.addAll(
        th2ElementRowsFor(node, depth, filterActive: false).rows,
      );

      return;
    }

    for (final THProjectNode child in childrenOf(node)) {
      visit(child, depth + 1);
    }
  }

  visit(root, rootDepth);

  return visibleRows;
}

Map<THProjectNode, bool> _collectSubtreeMatches(
  THProjectNode root,
  bool Function(THProjectNode node) matchesFilter,
  TH2ElementRowsResult? Function(TH2FileNode node, int depth) th2ResultFor,
  List<THProjectNode> Function(THProjectNode node) childrenOf,
  int rootDepth,
) {
  final Map<THProjectNode, bool> result = <THProjectNode, bool>{};

  bool visit(THProjectNode node, int depth) {
    bool hasMatch = matchesFilter(node);

    if ((node is TH2FileNode) &&
        (th2ResultFor(node, depth)?.hasMatch ?? false)) {
      hasMatch = true;
    }

    for (final THProjectNode child in childrenOf(node)) {
      if (visit(child, depth + 1)) {
        hasMatch = true;
      }
    }

    result[node] = hasMatch;

    return hasMatch;
  }

  visit(root, rootDepth);

  return result;
}

List<THProjectNode> _allChildrenOf(THProjectNode node) => node.children;

/// What a row shows below it in the project tree by folder: what is written
/// in its file. The files it reads are in their own folders.
List<THProjectNode> childrenInsideFile(THProjectNode node) => node.children
    .where((THProjectNode child) => child is! THProjectFileNode)
    .toList();

/// Flattens the project's [folders] into the visible rows of the project
/// tree by folder. See `docs/plans/2027-01-01-project-file-locations.md`,
/// decisions 5 to 11.
///
/// The other parameters are those of [flattenVisibleNodes]. With an active
/// filter, a folder whose label matches [matchesFilterText] shows all its
/// files, except the top ones, in which every file is.
List<THProjectTreeVisibleRow> flattenProjectFolders({
  required List<THProjectFolder> folders,
  required bool Function(THProjectFolder folder) isFolderExpanded,
  required bool Function(THProjectNode node) isExpanded,
  required bool Function(THProjectNode node) matchesFilter,
  required bool Function(String text) matchesFilterText,
  bool filterActive = false,
  TH2ElementRowsCallback? th2ElementRowsFor,
}) {
  List<THProjectTreeVisibleRow> rowsOfFile(
    THProjectFileNode file,
    int depth, {
    required bool isInMatchingFolder,
  }) {
    final List<THProjectTreeVisibleRow> rows = flattenVisibleNodes(
      root: file,
      isExpanded: isExpanded,
      matchesFilter: matchesFilter,
      filterActive: filterActive,
      th2ElementRowsFor: th2ElementRowsFor,
      childrenOf: childrenInsideFile,
      rootDepth: depth,
    );

    return (rows.isEmpty && isInMatchingFolder)
        ? <THProjectTreeVisibleRow>[
            THProjectTreeNodeRow(node: file, depth: depth),
          ]
        : rows;
  }

  List<THProjectTreeVisibleRow> rowsOfFolder(
    THProjectFolder folder,
    int depth, {
    required bool isInMatchingFolder,
  }) {
    final bool isMatching =
        filterActive &&
        (isInMatchingFolder ||
            ((depth > 0) && matchesFilterText(folder.label)));
    final bool showsContents = filterActive || isFolderExpanded(folder);
    final List<THProjectTreeVisibleRow> contents = <THProjectTreeVisibleRow>[
      if (showsContents) ...<THProjectTreeVisibleRow>[
        for (final THProjectFolder child in folder.folders)
          ...rowsOfFolder(child, depth + 1, isInMatchingFolder: isMatching),
        for (final THProjectFileNode file in folder.files)
          ...rowsOfFile(file, depth + 1, isInMatchingFolder: isMatching),
      ],
    ];

    if (filterActive && contents.isEmpty) {
      return const <THProjectTreeVisibleRow>[];
    }

    return <THProjectTreeVisibleRow>[
      THProjectFolderRow(
        folder: folder,
        depth: depth,
        isExpanded: showsContents,
      ),
      ...contents,
    ];
  }

  return <THProjectTreeVisibleRow>[
    for (final THProjectFolder folder in folders)
      ...rowsOfFolder(folder, 0, isInMatchingFolder: false),
  ];
}
