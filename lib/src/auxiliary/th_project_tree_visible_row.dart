// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/th_project_folder_tree_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';

/// One visible row of the project sidebar tree.
///
/// Every row has a fixed height, [extent], so the tree can scroll to rows
/// it hasn't built yet. A new row kind must keep its widget at that height.
sealed class THProjectTreeVisibleRow {
  const THProjectTreeVisibleRow();

  /// The height of the row's widget.
  double get extent => mpProjectTreeRowHeight;

  /// Indentation level of the row.
  int get depth;

  /// Stable identity of the row, used for keys and expansion state.
  String get rowId;
}

/// Heading for canvas tabs without a file node in the loaded project.
final class TH2OutsideProjectHeaderRow extends THProjectTreeVisibleRow {
  const TH2OutsideProjectHeaderRow();

  @override
  int get depth => 0;

  @override
  String get rowId => 'th2:outside-project';

  @override
  double get extent => mpProjectTreeOutsideProjectHeaderHeight;
}

/// Heading of the section of `.th` and `.th2` files in the project folder
/// that the project doesn't read. See
/// `docs/plans/2026-12-13-unincluded-project-files.md`, decision 4.
final class THProjectUnincludedHeaderRow extends THProjectTreeVisibleRow {
  /// How many files the section lists.
  final int count;

  final bool isExpanded;

  const THProjectUnincludedHeaderRow({
    required this.count,
    required this.isExpanded,
  });

  @override
  int get depth => 0;

  @override
  String get rowId => 'unincluded:header';

  @override
  double get extent => mpProjectTreeOutsideProjectHeaderHeight;
}

/// The row id of a file the project doesn't read.
String unincludedFileRowId(String path) => '$_unincludedFileRowIdPrefix$path';

/// The path of the not-included file whose row is [rowId], or null when
/// [rowId] is another kind of row.
String? unincludedPathOfRowId(String rowId) =>
    rowId.startsWith(_unincludedFileRowIdPrefix)
    ? rowId.substring(_unincludedFileRowIdPrefix.length)
    : null;

const String _unincludedFileRowIdPrefix = 'unincluded:';

/// A `.th` or `.th2` file in the project folder that the project doesn't
/// read.
final class THProjectUnincludedFileRow extends THProjectTreeVisibleRow {
  /// The file's canonical path.
  final String path;

  /// The path relative to the project folder, with `/` separators.
  final String label;

  /// Whether the row has element rows to show: an open `.th2` file.
  final bool isExpandable;

  final bool isExpanded;

  const THProjectUnincludedFileRow({
    required this.path,
    required this.label,
    required this.isExpandable,
    required this.isExpanded,
  });

  @override
  int get depth => 1;

  @override
  String get rowId => unincludedFileRowId(path);
}

/// The last row of the section when the folder scan stopped early.
final class THProjectUnincludedTruncatedRow extends THProjectTreeVisibleRow {
  const THProjectUnincludedTruncatedRow();

  @override
  int get depth => 1;

  @override
  String get rowId => 'unincluded:truncated';
}

/// Consecutive rows of the same height: [count] rows of [extent] each, from
/// the one at [firstIndex].
typedef THProjectTreeRowRun = ({int firstIndex, int count, double extent});

/// Splits [rows] into the longest runs of rows of the same height, in order.
List<THProjectTreeRowRun> projectTreeRowRuns(
  List<THProjectTreeVisibleRow> rows,
) {
  final List<THProjectTreeRowRun> runs = <THProjectTreeRowRun>[];
  int firstIndex = 0;

  for (int i = 1; i <= rows.length; i++) {
    if ((i < rows.length) && (rows[i].extent == rows[firstIndex].extent)) {
      continue;
    }

    runs.add((
      firstIndex: firstIndex,
      count: i - firstIndex,
      extent: rows[firstIndex].extent,
    ));
    firstIndex = i;
  }

  return runs;
}

/// The top of the row at [index] of [rows], below [leadingExtent] of other
/// content at the start of the list.
double projectTreeRowTopOffset(
  List<THProjectTreeVisibleRow> rows,
  int index, {
  double leadingExtent = 0,
}) {
  double offset = leadingExtent;

  for (int i = 0; i < index; i++) {
    offset += rows[i].extent;
  }

  return offset;
}

String standaloneTH2FileRowId(String tabKey) => 'standalone:$tabKey';

/// A row showing a [THProjectNode] of the project parser's tree.
final class THProjectTreeNodeRow extends THProjectTreeVisibleRow {
  final THProjectNode node;

  @override
  final int depth;

  const THProjectTreeNodeRow({required this.node, required this.depth});

  @override
  String get rowId => node.id;
}

const String _folderRowIdPrefix = 'folder:';

/// The row id of the folder [path] of the project tree shown by folder.
String projectFolderRowId(String path) => '$_folderRowIdPrefix$path';

bool isProjectFolderRowId(String rowId) => rowId.startsWith(_folderRowIdPrefix);

/// A folder of the project tree shown by folder. See
/// `docs/plans/2027-01-01-project-file-locations.md`, decision 9.
final class THProjectFolderRow extends THProjectTreeVisibleRow {
  final THProjectFolder folder;

  @override
  final int depth;

  final bool isExpanded;

  const THProjectFolderRow({
    required this.folder,
    required this.depth,
    required this.isExpanded,
  });

  @override
  String get rowId => projectFolderRowId(folder.path);
}

/// The text of a TH2 element row: the localized kind and type[:subtype],
/// then an optional detail, then the Therion id exactly as stored, if any.
class TH2ElementTreeLabel {
  /// Localized kind and, for points, lines and areas, type[:subtype].
  final String primaryText;

  /// User data that identifies the element: a station's `-name`, or the
  /// `-text` of a label or remark point on one line. `null` when there is none.
  final String? detail;

  /// The Therion id shown verbatim, or `null` when the element has none.
  final String? thID;

  /// The full `-text` of a label or remark point, one `<br>` line per line,
  /// for the row tooltip. `null` when the row needs no tooltip.
  final String? tooltipText;

  const TH2ElementTreeLabel({
    required this.primaryText,
    this.detail,
    this.thID,
    this.tooltipText,
  });

  /// The plain row text used for filtering, semantics and drag feedback.
  String get plainText {
    return <String?>[
      primaryText,
      detail,
      thID,
    ].whereType<String>().where((String part) => part.isNotEmpty).join(' ');
  }
}

/// A row showing a scrap, point, line or area of a loaded valid `.th2` file.
final class TH2ElementTreeRow extends THProjectTreeVisibleRow {
  /// Canonical path of the file, equal to its `TH2FileNode.absolutePath`.
  final String th2FilePath;

  final int elementMPID;

  final THElementType elementType;

  @override
  final int depth;

  /// True only for scrap rows.
  final bool isExpandable;

  /// Always false for non-scrap rows.
  final bool isExpanded;

  final TH2ElementTreeLabel label;

  const TH2ElementTreeRow({
    required this.th2FilePath,
    required this.elementMPID,
    required this.elementType,
    required this.depth,
    required this.isExpandable,
    required this.isExpanded,
    required this.label,
  });

  @override
  String get rowId =>
      th2ElementTreeRowId(th2FilePath: th2FilePath, elementMPID: elementMPID);

  bool get isScrap => elementType == THElementType.scrap;
}

/// A row showing a `join` line of a loaded valid `.th2` file, which a click
/// shows in the file's text.
final class TH2JoinTreeRow extends THProjectTreeVisibleRow {
  /// Canonical path of the file, equal to its `TH2FileNode.absolutePath`.
  final String th2FilePath;

  final int elementMPID;

  @override
  final int depth;

  final TH2ElementTreeLabel label;

  const TH2JoinTreeRow({
    required this.th2FilePath,
    required this.elementMPID,
    required this.depth,
    required this.label,
  });

  @override
  String get rowId =>
      th2ElementTreeRowId(th2FilePath: th2FilePath, elementMPID: elementMPID);
}

/// The state a `.th2` file row shows instead of its element rows.
enum TH2FileStatusTreeRowKind { loading, loadError, broken }

/// A row telling that a `.th2` file is loading, failed to load or is broken.
final class TH2FileStatusTreeRow extends THProjectTreeVisibleRow {
  /// Canonical path of the file, equal to its `TH2FileNode.absolutePath`.
  final String th2FilePath;

  final TH2FileStatusTreeRowKind kind;

  @override
  final int depth;

  const TH2FileStatusTreeRow({
    required this.th2FilePath,
    required this.kind,
    required this.depth,
  });

  @override
  String get rowId => 'th2status:$th2FilePath:${kind.name}';
}

/// The row id of a TH2 element: canonical file path plus MPID.
String th2ElementTreeRowId({
  required String th2FilePath,
  required int elementMPID,
}) {
  return 'th2el:$th2FilePath:$elementMPID';
}
