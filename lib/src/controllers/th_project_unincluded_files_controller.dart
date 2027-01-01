// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th_project_tree_visible_row.dart';
import 'package:mapiah/src/auxiliary/th_project_unincluded_files_aux.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mobx/mobx.dart';
import 'package:path/path.dart' as p;

part 'th_project_unincluded_files_controller.g.dart';

/// Scans [rootFolder] for `.th` and `.th2` files.
typedef THProjectUnincludedScanner =
    Future<THProjectUnincludedScanResult> Function(String rootFolder);

class THProjectUnincludedFilesController = THProjectUnincludedFilesControllerBase
    with _$THProjectUnincludedFilesController;

/// The `.th` and `.th2` files in the open project's folder and subfolders
/// that the project doesn't read, for the project tree's _Not included in
/// the project_ section. See
/// `docs/plans/2026-12-13-unincluded-project-files.md`, decisions 1 to 3.
abstract class THProjectUnincludedFilesControllerBase with Store {
  /// The canonical paths of the files not included, sorted by their path
  /// relative to the project folder.
  @observable
  ObservableList<String> paths = ObservableList<String>();

  /// Whether the last scan stopped at its entry limit.
  @observable
  bool truncated = false;

  /// Whether the user collapsed the section. It starts expanded.
  @observable
  bool isSectionCollapsed = false;

  /// The files selected together in the section, for the actions that take
  /// several. They count as selected only while the project tree's selected
  /// row ([THProjectController.activeSelectedNodeId]) is one of them: see
  /// [selectedPathsFor]. See
  /// `docs/plans/2026-12-13-include-several-unincluded-files.md`.
  @observable
  ObservableSet<String> selectedPaths = ObservableSet<String>();

  /// The file a Shift+click range starts from: the last one clicked without
  /// Shift.
  String? _rangeAnchorPath;

  /// What [scanner] starts as, and what [resetForTesting] restores. The
  /// tests (`test/flutter_test_config.dart`) make it
  /// [THProjectUnincludedFilesAux.scanSync], in the test's own isolate: a
  /// scan in another isolate can still be listing a test's temporary folder
  /// when the test deletes it, which Windows refuses.
  @visibleForTesting
  static THProjectUnincludedScanner defaultScanner =
      THProjectUnincludedFilesAux.scan;

  /// What scans the project folder. Tests replace it.
  @visibleForTesting
  THProjectUnincludedScanner scanner = defaultScanner;

  THProjectController? _projectControllerOverride;

  /// Every `.th` and `.th2` file the last scan found, included or not.
  List<String> _found = <String>[];

  /// The project folder the last scan looked at.
  String _scannedFolder = '';

  /// The project's file set the last scan was started for.
  String _fileSetKey = '';

  bool _isRefreshScheduled = false;

  Future<void>? _refreshInFlight;

  /// The [refresh] calls not finished yet, those waiting for an earlier
  /// scan included.
  int _pendingRefreshCount = 0;

  THProjectUnincludedFilesControllerBase({
    THProjectController? projectController,
  }) : _projectControllerOverride = projectController;

  THProjectController get _projectController =>
      _projectControllerOverride ??= MPLocator().thProjectController;

  /// The open project's folder, or empty with no project.
  String get projectFolder {
    final String root = _projectController.rootConfigPath;

    return root.isEmpty ? '' : p.dirname(root);
  }

  /// Called by [source] whenever its tree, and so its set of files, may
  /// have changed. Takes the files the project now reads out of the list at
  /// once, and scans the folder again, after the current microtasks, when
  /// the project folder or its set of files changed.
  void projectFilesChanged(THProjectController source) {
    if (!identical(source, _projectController)) {
      return;
    }

    final String folder = projectFolder;

    if (folder.isEmpty) {
      _clear();

      return;
    }

    if (folder != _scannedFolder) {
      _found = <String>[];
      _scannedFolder = folder;
      _setResult(const <String>[], truncated: false);
    } else {
      _applyFilter();
    }

    final List<String> files = source.projectOwnedCanonicalPaths.toList()
      ..sort();
    final String key = '$folder\n${files.join('\n')}';

    if (key == _fileSetKey) {
      return;
    }

    _fileSetKey = key;
    _scheduleRefresh();
  }

  /// The project file [oldPath] is now [newPath]: until the next scan, the
  /// old name isn't listed as a file the project doesn't read.
  void moveFile(String oldPath, String newPath) {
    _found = <String>[
      for (final String path in _found) (path == oldPath) ? newPath : path,
    ];
  }

  void _scheduleRefresh() {
    if (_isRefreshScheduled) {
      return;
    }

    _isRefreshScheduled = true;
    scheduleMicrotask(() {
      _isRefreshScheduled = false;
      unawaited(refresh());
    });
  }

  /// Forgets any scan in flight or scheduled and restores [scanner] to
  /// [defaultScanner]. A scan started inside a widget test's fake clock never
  /// finishes once that test ends, so without this every later [refresh] in
  /// the same test process would wait for it forever.
  @visibleForTesting
  void resetForTesting() {
    scanner = defaultScanner;
    _refreshInFlight = null;
    _isRefreshScheduled = false;
    _pendingRefreshCount = 0;
    _found = <String>[];
    _scannedFolder = '';
    _fileSetKey = '';
    selectedPaths = ObservableSet<String>();
    _rangeAnchorPath = null;
  }

  /// Scans the project folder again and updates the list, unless the
  /// project changed meanwhile. A call while a scan runs waits for it and
  /// then scans again.
  Future<void> refresh() async {
    _pendingRefreshCount++;

    try {
      final Future<void>? running = _refreshInFlight;

      if (running != null) {
        await running;
      }

      final Future<void> scan = _scan();

      _refreshInFlight = scan;

      try {
        await scan;
      } finally {
        if (identical(_refreshInFlight, scan)) {
          _refreshInFlight = null;
        }
      }
    } finally {
      _pendingRefreshCount--;
    }
  }

  /// Completes once no scan runs or is scheduled. A test that opens a
  /// project in a temporary folder waits for it before deleting the folder:
  /// a scan still listing it keeps it open, and Windows refuses to delete
  /// an open folder. Not for widget tests, whose fake clock never lets a
  /// scan started inside it finish.
  @visibleForTesting
  Future<void> scansFinished() async {
    while (_isRefreshScheduled || (_pendingRefreshCount > 0)) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  Future<void> _scan() async {
    final int epoch = _projectController.projectEpoch;
    final String root = _projectController.rootConfigPath;

    if (root.isEmpty) {
      return;
    }

    final String folder = p.dirname(root);
    final THProjectUnincludedScanResult result;

    try {
      result = await scanner(folder);
    } catch (error, stackTrace) {
      MPLocator().mpLog.e(
        '[THProjectUnincludedFilesController] scan failed for $folder',
        error: error,
        stackTrace: stackTrace,
      );

      return;
    }

    if ((epoch != _projectController.projectEpoch) ||
        (root != _projectController.rootConfigPath)) {
      return;
    }

    _found = result.paths;
    _scannedFolder = folder;
    _setResult(_unincluded(), truncated: result.truncated);
  }

  /// The tree row of the `.th2` file at [path], which isn't in the project
  /// tree: its row in this section when listed here, otherwise its row
  /// among the open files outside the project.
  String rowIdForFileOutsideTree(String path) => paths.contains(path)
      ? unincludedFileRowId(path)
      : standaloneTH2FileRowId(path);

  /// The selected files of the section, in list order, given the project
  /// tree's selected row [activeSelectedNodeId]: none when that row isn't a
  /// file of the section, only it when it isn't among [selectedPaths].
  List<String> selectedPathsFor(String? activeSelectedNodeId) {
    final String? activePath = (activeSelectedNodeId == null)
        ? null
        : unincludedPathOfRowId(activeSelectedNodeId);

    if ((activePath == null) || !paths.contains(activePath)) {
      return const <String>[];
    }

    if (!selectedPaths.contains(activePath)) {
      return <String>[activePath];
    }

    return paths.where(selectedPaths.contains).toList();
  }

  /// A click on the row of [path] without Ctrl, Cmd or Shift: it alone is
  /// selected, and Shift+click ranges start from it.
  @action
  void selectOnly(String path) {
    selectedPaths = ObservableSet<String>.of(<String>[path]);
    _rangeAnchorPath = path;
    _projectController.selectNode(unincludedFileRowId(path));
  }

  /// Ctrl+click (Cmd+click on macOS) on the row of [path]: adds it to the
  /// files selected or takes it out. Shift+click ranges start from it.
  @action
  void toggleSelected(String path) {
    final Set<String> selection = selectedPathsFor(
      _projectController.activeSelectedNodeId,
    ).toSet();

    _rangeAnchorPath = path;

    if (selection.remove(path)) {
      selectedPaths = ObservableSet<String>.of(selection);

      final String? remaining = paths
          .where(selection.contains)
          .toList()
          .lastOrNull;

      if (remaining == null) {
        _projectController.clearSelection();
      } else {
        _projectController.selectNode(unincludedFileRowId(remaining));
      }

      return;
    }

    selection.add(path);
    selectedPaths = ObservableSet<String>.of(selection);
    _projectController.selectNode(unincludedFileRowId(path));
  }

  /// Shift+click on the row of [path]: selects the files from the last one
  /// clicked without Shift to [path], as they are shown in [shownPaths].
  @action
  void selectRange(String path, List<String> shownPaths) {
    final String? anchor = _rangeAnchorPath;
    final int anchorIndex = (anchor == null) ? -1 : shownPaths.indexOf(anchor);
    final int index = shownPaths.indexOf(path);

    if ((anchorIndex < 0) || (index < 0)) {
      selectOnly(path);

      return;
    }

    final int first = (anchorIndex < index) ? anchorIndex : index;
    final int last = (anchorIndex < index) ? index : anchorIndex;

    selectedPaths = ObservableSet<String>.of(
      shownPaths.sublist(first, last + 1),
    );
    _projectController.selectNode(unincludedFileRowId(path));
  }

  @action
  void toggleSectionCollapsed() {
    isSectionCollapsed = !isSectionCollapsed;
  }

  /// Takes [path] out of the list, as when it turns out to be gone.
  @action
  void forget(String path) {
    _found.remove(path);
    paths.remove(path);
  }

  void _applyFilter() {
    final List<String> current = _unincluded();

    if ((current.length != paths.length) || !_sameOrder(current, paths)) {
      _setResult(current, truncated: truncated);
    }
  }

  bool _sameOrder(List<String> a, List<String> b) {
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) {
        return false;
      }
    }

    return true;
  }

  /// The found files the project doesn't read, sorted by relative path.
  List<String> _unincluded() {
    final Set<String> included = _projectController.projectOwnedCanonicalPaths
        .map(THProjectUnincludedFilesAux.comparisonKey)
        .toSet();
    final String folder = _scannedFolder;
    final List<String> result = _found
        .where(
          (String path) => !included.contains(
            THProjectUnincludedFilesAux.comparisonKey(path),
          ),
        )
        .toList();

    result.sort(
      (String a, String b) => THProjectUnincludedFilesAux.relativeLabel(
        folder,
        a,
      ).compareTo(THProjectUnincludedFilesAux.relativeLabel(folder, b)),
    );

    return result;
  }

  @action
  void _setResult(List<String> newPaths, {required bool truncated}) {
    paths = ObservableList<String>.of(newPaths);
    this.truncated = truncated;
  }

  @action
  void _clear() {
    _found = <String>[];
    _scannedFolder = '';
    _fileSetKey = '';
    isSectionCollapsed = false;
    selectedPaths = ObservableSet<String>();
    _rangeAnchorPath = null;
    _setResult(const <String>[], truncated: false);
  }
}
