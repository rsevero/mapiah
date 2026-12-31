// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_platform.dart';
import 'package:mapiah/src/auxiliary/th_id_aux.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/types/mp_button_type.dart';

import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show GlobalKey, NavigatorState;
import 'package:mapiah/src/auxiliary/mp_copy_element_result.dart';
import 'package:mapiah/src/auxiliary/th_project_tree_visible_row.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_unsaved_changes_guard.dart';
import 'package:mapiah/src/controllers/mp_window_host.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_project_tree_ui_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/th2_edit_mode.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_project/th2_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_file_node.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mobx/mobx.dart';
import 'package:path/path.dart' as p;

part 'mp_general_controller.g.dart';

/// Whether [filename] belongs to a `.th2` canvas tab, as opposed to a
/// `thconfig`/`.th` text-editor tab. In-memory new files (see
/// [mpNewFilePrefix]) have no `.th2` extension yet but are always canvas
/// tabs, matching `MPGeneralControllerBase._normalizeFilename`'s own
/// special-casing of that prefix.
bool isTH2Tab(String filename) =>
    filename.startsWith(mpNewFilePrefix) ||
    (p.extension(filename).toLowerCase() == '.th2');

class MPGeneralController = MPGeneralControllerBase with _$MPGeneralController;

abstract class MPGeneralControllerBase with Store {
  int _nextMPIDForElements = mpFirstMPIDForElements;
  int _nextMPIDForTH2Files = mpFirstMPIDForTH2Files;

  String _lastAccessedDirectory = '';

  String get lastAccessedDirectory => _lastAccessedDirectory;

  /// The main window: always the first of [windows], never removed.
  final MPWorkspaceWindowController _mainWindow = MPWorkspaceWindowController(
    windowID: mpMainWorkspaceWindowID,
  );

  int _nextWorkspaceWindowID = mpMainWorkspaceWindowID + 1;

  /// Every workspace window, the main one first, then the others in the
  /// order they were created. A file has a tab in at most one of them.
  @readonly
  late ObservableList<MPWorkspaceWindowController> _windows =
      ObservableList<MPWorkspaceWindowController>.of(
        <MPWorkspaceWindowController>[_mainWindow],
      );

  /// The window that last had the user's attention: the one new tabs open
  /// in, and whose active tab the project tree follows.
  @readonly
  late MPWorkspaceWindowController _activeWindow = _mainWindow;

  final HashMap<String, TH2FileEditController> _t2hFileEditControllers =
      HashMap<String, TH2FileEditController>();

  /// Bumped whenever the set of TH2 controllers or their keys changes, so
  /// observers of [getTH2FileEditControllerIfExists] see creation, removal,
  /// rename, reset and Reload replacement.
  @readonly
  int _th2ControllersRevision = 0;

  /// The same for the text editor controllers.
  @readonly
  int _textEditorControllersRevision = 0;

  final HashMap<String, THTextEditorController> _textEditorControllers =
      HashMap<String, THTextEditorController>();

  List<String> _availableEncodings = ['ASCII', 'UTF-8'];

  /// Global clipboard for copy/paste operations.
  @readonly
  List<MPCopyElementWithChildren>? _clipboard;

  MPGeneralControllerBase() {
    Future<void>.microtask(() async {
      await updateAvailableEncodingsList();
    });
  }

  set lastAccessedDirectory(String value) {
    if (!value.endsWith('/')) {
      value += '/';
    }
    _lastAccessedDirectory = value;
  }

  MPWorkspaceWindowController get mainWindow => _mainWindow;

  /// Every open file: the main window's tabs, then each other window's, in
  /// the order the windows were created.
  @computed
  List<String> get allOpenFiles => <String>[
    for (final MPWorkspaceWindowController window in _windows)
      ...window.openFileOrder,
  ];

  /// The window whose tabs hold [filename], or `null` when it has no tab.
  MPWorkspaceWindowController? windowForFile(String filename) {
    final String normalizedFilename = _normalizeFilename(filename);

    for (final MPWorkspaceWindowController window in _windows) {
      if (window.hasTab(normalizedFilename)) {
        return window;
      }
    }

    return null;
  }

  /// Creates a workspace window with no tab, after the existing ones. It
  /// doesn't become active. Its sidebar starts as wide as [sourceWindow]'s
  /// (the active window's by default), the window it comes from.
  @action
  MPWorkspaceWindowController addWorkspaceWindow({
    MPWorkspaceWindowController? sourceWindow,
  }) {
    final MPWorkspaceWindowController window = MPWorkspaceWindowController(
      windowID: _nextWorkspaceWindowID++,
      initialSidebarWidth: (sourceWindow ?? _activeWindow).sidebarWidth,
    );

    _windows.add(window);

    return window;
  }

  /// The navigator of the window that shows [filename], for dialogs and
  /// messages about it: the active window's when the file has no tab.
  GlobalKey<NavigatorState> navigatorKeyForFile(String filename) =>
      (windowForFile(filename) ?? _activeWindow).navigatorKey;

  /// Removes [window], which isn't the main one, from [windows], makes the
  /// main window active if [window] was, and asks the host to close it.
  @action
  void _removeWorkspaceWindow(MPWorkspaceWindowController window) {
    if (window.isMainWindow || !_windows.remove(window)) {
      return;
    }

    if (_activeWindow == window) {
      _activeWindow = _mainWindow;

      final String? activeFilename = _mainWindow.activeFilename;

      if (activeFilename != null) {
        _syncProjectTreeSelectionToActiveTab(activeFilename);
      }
    }

    window.dispose();

    final MPWindowHost host = MPLocator().mpWindowHost;

    if (host.supportsMultipleWindows) {
      host.destroy(window);
    }
  }

  /// A window other than the main one closes when its last tab goes.
  void _removeWorkspaceWindowIfEmpty(MPWorkspaceWindowController window) {
    if (!window.isMainWindow && window.openFileOrder.isEmpty) {
      _removeWorkspaceWindow(window);
    }
  }

  /// Moves [filename]'s tab into a new window, which the host shows. Returns
  /// the new window, or `null` when the file has no tab or the host shows
  /// only one window.
  Future<MPWorkspaceWindowController?> detachFileTab(String filename) async {
    final MPWindowHost host = MPLocator().mpWindowHost;
    final MPWorkspaceWindowController? sourceWindow = windowForFile(filename);

    if (!host.supportsMultipleWindows || (sourceWindow == null)) {
      return null;
    }

    final MPWorkspaceWindowController window = addWorkspaceWindow(
      sourceWindow: sourceWindow,
    );

    moveFileTab(filename: filename, targetWindow: window);
    await host.openWindow(window);

    return window;
  }

  /// Closes [window]'s tabs, one at a time, as the tab close button does,
  /// asking about each file with unsaved changes. _Cancel_ stops there and
  /// keeps the window with its remaining tabs. Otherwise the window goes,
  /// and the host closes it. Returns whether it was closed. The main window
  /// can't be closed this way, and nothing is closed when the host shows
  /// only one window.
  Future<bool> closeWorkspaceWindow(MPWorkspaceWindowController window) async {
    if (!MPLocator().mpWindowHost.supportsMultipleWindows ||
        window.isMainWindow ||
        !_windows.contains(window)) {
      return false;
    }

    for (final String filename in List<String>.of(window.openFileOrder)) {
      if (!await MPLocator().mpUnsavedChangesGuard.closeFileTab(filename)) {
        return false;
      }

      /// A tab without a controller has nothing to close it.
      if (window.hasTab(filename)) {
        removeFileTab(filename: filename);
      }
    }

    if (_windows.contains(window)) {
      _removeWorkspaceWindow(window);
    }

    return true;
  }

  @action
  void setActiveWindow(MPWorkspaceWindowController window) {
    if (!_windows.contains(window)) {
      return;
    }

    _activeWindow = window;
  }

  void _clearOverlayWindowsOf(String? filename) {
    if ((filename == null) || !isTH2Tab(filename)) {
      return;
    }

    _t2hFileEditControllers[filename]?.overlayWindowController
        .clearOverlayWindows();
  }

  void _clearActiveTabOverlayWindows(MPWorkspaceWindowController window) {
    _clearOverlayWindowsOf(window.activeFilename);
  }

  /// Returns the canonical path of [filename] (absolute and normalized, no
  /// symlink resolution or case folding), the same definition the project
  /// tree uses. Empty and new-file names are returned unchanged.
  String _normalizeFilename(String filename) {
    if (filename.isEmpty || filename.startsWith(mpNewFilePrefix)) {
      return filename;
    }

    return THProjectPathResolver.canonicalize(p.absolute(filename));
  }

  @action
  void _bumpTH2ControllersRevision() {
    _th2ControllersRevision++;
  }

  @action
  void _bumpTextEditorControllersRevision() {
    _textEditorControllersRevision++;
  }

  /// Whether any file of [window] has unsaved changes. The files without a
  /// tab, such as those a project command changed, count as the main
  /// window's. Tracked by MobX.
  bool hasUnsavedFilesIn(MPWorkspaceWindowController window) {
    // Tracked reads: registry changes must rerun observers of this.
    _th2ControllersRevision;
    _textEditorControllersRevision;

    bool isInWindow(String filename) =>
        (windowForFile(filename) ?? _mainWindow) == window;

    return _t2hFileEditControllers.entries.any(
          (MapEntry<String, TH2FileEditController> entry) =>
              entry.value.hasUnsavedChanges && isInWindow(entry.key),
        ) ||
        _textEditorControllers.entries.any(
          (MapEntry<String, THTextEditorController> entry) =>
              entry.value.isDirty && isInWindow(entry.key),
        ) ||
        MPLocator().thProjectController.dirtyFilePaths.any(isInWindow);
  }

  /// Whether [filename] has an open tab.
  bool hasOpenTab(String filename) =>
      allOpenFiles.contains(_normalizeFilename(filename));

  /// The files with unsaved changes, with or without a tab, in the order the
  /// unsaved-changes guard asks about them: the project's files in project
  /// tree order (`THProjectController.projectFileOrder`), then the files
  /// outside the project that have a tab, in tab order, as the tree's
  /// "Outside project" section lists them, then any others by path. With
  /// [among], only those files.
  List<MPUnsavedFile> unsavedFiles({Iterable<String>? among}) {
    final Set<String>? targets = among?.map(_normalizeFilename).toSet();
    final Map<String, MPUnsavedFile> found = <String, MPUnsavedFile>{};

    for (final MapEntry<String, TH2FileEditController> entry
        in _t2hFileEditControllers.entries) {
      if (entry.value.hasUnsavedChanges) {
        found[entry.key] = MPUnsavedFile(filename: entry.key, isTH2: true);
      }
    }

    for (final MapEntry<String, THTextEditorController> entry
        in _textEditorControllers.entries) {
      if (entry.value.isDirty) {
        found[entry.key] = MPUnsavedFile(filename: entry.key, isTH2: false);
      }
    }

    /// Project text files changed without a tab, as by _Equate stations…_
    /// or _Include new file_.
    for (final String path in MPLocator().thProjectController.dirtyFilePaths) {
      final String filename = _normalizeFilename(path);

      if (!filename.toLowerCase().endsWith(mpTH2FileExtension)) {
        found.putIfAbsent(
          filename,
          () => MPUnsavedFile(filename: filename, isTH2: false),
        );
      }
    }

    if (targets != null) {
      found.removeWhere((String filename, _) => !targets.contains(filename));
    }

    final List<String> projectOrder =
        MPLocator().thProjectController.projectFileOrder;
    final Set<String> projectFiles = projectOrder.toSet();
    final List<String> ordered = <String>[
      for (final String filename in projectOrder)
        if (found.containsKey(filename)) filename,
      for (final String filename in allOpenFiles)
        if (found.containsKey(filename) && !projectFiles.contains(filename))
          filename,
    ];
    final Set<String> listed = ordered.toSet();
    final List<String> others =
        found.keys
            .where((String filename) => !listed.contains(filename))
            .toList()
          ..sort();

    return <MPUnsavedFile>[
      for (final String filename in <String>[...ordered, ...others])
        found[filename]!,
    ];
  }

  TH2FileEditController? prepareTH2FileForTreeEdit(String th2FilePath) {
    final TH2FileEditController? controller = prepareTH2FileForTreeOptions(
      th2FilePath,
    );
    controller?.stateController.onButtonPressed(MPButtonType.select);
    return controller;
  }

  /// The file's controller with its tab active, for a tree action that
  /// edits it; `null` when it can't be edited, as in text mode.
  TH2FileEditController? prepareTH2FileForTreeOptions(String th2FilePath) {
    final TH2FileEditController? controller = getTH2FileEditControllerIfExists(
      th2FilePath,
    );
    if (controller == null ||
        !controller.isFileLoaded ||
        controller.isBroken ||
        controller.loadError != null ||
        (controller.editMode == TH2EditMode.text)) {
      return null;
    }
    addFileTab(th2FilePath);
    return controller;
  }

  /// The file's controller with its tab active, for a tree action that only
  /// reads it, such as Copy in text mode; `null` when it isn't loaded.
  TH2FileEditController? prepareTH2FileForTreeRead(String th2FilePath) {
    final TH2FileEditController? controller = getTH2FileEditControllerIfExists(
      th2FilePath,
    );
    if (controller == null ||
        !controller.isFileLoaded ||
        controller.isBroken ||
        controller.loadError != null) {
      return null;
    }
    addFileTab(th2FilePath);
    return controller;
  }

  /// Opens the `.th2` file [path] in a canvas tab, or activates its tab,
  /// without opening or closing a project, and records it in the recent list
  /// when it exists. Shared by the file picker, the recent list and the
  /// command line. See `docs/plans/2026-12-09-open-loose-th-th2-files.md`,
  /// decisions 2 and 5.
  void openStandaloneTH2File(String path) {
    final String normalizedFilename = _normalizeFilename(path);

    getTH2FileEditController(filename: normalizedFilename);
    addFileTab(normalizedFilename);

    if (File(normalizedFilename).existsSync()) {
      MPLocator().mpRecentProjectsController.recordOpened(normalizedFilename);
    }
  }

  /// Whether the active tab is a loose file: a `.th2` outside the open
  /// project (new files included), or a file of a project opened from a
  /// `.th`, which has no configuration file. Therion can't run for it. See
  /// `docs/plans/2026-12-09-open-loose-th-th2-files.md`, decision 7.
  bool isActiveTabLooseFile(MPWorkspaceWindowController window) {
    final String? tab = window.activeFilename;

    if (tab == null) {
      return false;
    }

    final THProjectController projectController =
        MPLocator().thProjectController;

    /// Read so an observer also follows the tree's replacements, which
    /// change [THProjectController.nodeByCanonicalPath]'s answers.
    projectController.projectRootNode;

    if (projectController.nodeByCanonicalPath(tab) == null) {
      return isTH2Tab(tab);
    }

    return !projectController.hasConfigRoot;
  }

  /// Opens [filename]'s tab in [window] (the active window by default) and
  /// makes it active there. A file that already has a tab, in any window,
  /// isn't opened again: its tab becomes active instead, in its own window.
  /// Either way the file's window becomes the active window and is asked to
  /// focus the tab, also when it was already active, so a click on a file
  /// gives it keyboard focus.
  @action
  void addFileTab(String filename, {MPWorkspaceWindowController? window}) {
    final String normalizedFilename = _normalizeFilename(filename);
    final MPWorkspaceWindowController targetWindow =
        windowForFile(normalizedFilename) ?? window ?? _activeWindow;

    _clearActiveTabOverlayWindows(targetWindow);

    if (!targetWindow.hasTab(normalizedFilename)) {
      targetWindow.insertTab(normalizedFilename);
      MPLocator().mpTelemetryController.recordTH2Opened(normalizedFilename);
    }

    targetWindow.setActiveFilename(normalizedFilename);
    _activateWindowIfInactive(targetWindow);
    _syncProjectTreeSelectionToActiveTab(normalizedFilename);
    targetWindow.requestTabFocus();
  }

  /// Makes [window] the active window and, when it wasn't, asks the host to
  /// bring it to the front: a click on a file or tab shown in another window
  /// activates that window (phase 3A, decision 7).
  void _activateWindowIfInactive(MPWorkspaceWindowController window) {
    if (window == _activeWindow) {
      return;
    }

    _activeWindow = window;
    MPLocator().mpWindowHost.activate(window);
  }

  @action
  void removeFileTab({required String filename}) {
    final String normalizedFilename = _normalizeFilename(filename);
    final MPWorkspaceWindowController? window = windowForFile(
      normalizedFilename,
    );

    if (window != null) {
      final String? previousActiveFilename = window.activeFilename;

      window.removeTab(normalizedFilename);
      MPLocator().mpTelemetryController.recordTH2Closed(normalizedFilename);

      /// Ends a text session before the retention decision, so a reopened
      /// tab shows the canvas.
      if (isTH2Tab(normalizedFilename)) {
        _t2hFileEditControllers[normalizedFilename]?.onTabClosed();
      }

      if (!shouldKeepTablessTH2Controller(normalizedFilename)) {
        removeFileController(filename: normalizedFilename);
      }

      final String? activeFilename = window.activeFilename;

      if (activeFilename == null) {
        if (MPLocator().thProjectController.activeSelectedNodeId ==
            MPLocator().thProjectUnincludedFilesController
                .rowIdForFileOutsideTree(normalizedFilename)) {
          MPLocator().thProjectController.clearSelection();
        }
      } else {
        if (window == _activeWindow) {
          _syncProjectTreeSelectionToActiveTab(activeFilename);
        }

        /// The tab that takes the closed one's place gets keyboard focus.
        if (activeFilename != previousActiveFilename) {
          window.requestTabFocus();
        }
      }

      _removeWorkspaceWindowIfEmpty(window);
    }
  }

  /// Whether the TH2 controller of [filename] survives its tab closing: a
  /// saved project file whose sidebar row is expanded keeps its controller
  /// tab-less, so the tree keeps its rows, MPIDs, collapsed scraps and
  /// selection, and a failed load is not retried automatically.
  bool shouldKeepTablessTH2Controller(String filename) {
    final String normalizedFilename = _normalizeFilename(filename);

    if (!isTH2Tab(normalizedFilename) ||
        normalizedFilename.startsWith(mpNewFilePrefix)) {
      return false;
    }

    final TH2FileEditController? controller =
        _t2hFileEditControllers[normalizedFilename];

    if ((controller == null) || controller.hasUnsavedChanges) {
      return false;
    }

    return MPLocator().thProjectTreeUIController.isTH2FileRowExpandedInAnyView(
      normalizedFilename,
    );
  }

  /// Starts the tab-less tree load of [filename] when its controller is
  /// missing, or neither loaded nor loading and never failed. Opens no tab,
  /// activates nothing and dirties nothing. At most one parse per controller.
  void ensureTH2FileLoaded(String filename) {
    final TH2FileEditController controller = getTH2FileEditController(
      filename: filename,
    );

    if (controller.isFileLoaded ||
        controller.isLoading ||
        (controller.loadError != null)) {
      return;
    }

    unawaited(
      controller.load().then<void>(
        (_) {},
        onError: (Object error, StackTrace stackTrace) {
          // Already logged by the load and recorded in its loadError, which
          // the tree shows; handled here so it is not an unhandled error.
        },
      ),
    );
  }

  /// Makes the tab at [index] of [window] (the active window by default)
  /// active, makes [window] the active window and asks it to focus the tab,
  /// also when the tab was already active, so a click on a tab gives it
  /// keyboard focus.
  @action
  void setActiveTab(int index, {MPWorkspaceWindowController? window}) {
    final MPWorkspaceWindowController targetWindow = window ?? _activeWindow;

    if ((index < 0) || (index >= targetWindow.openFileOrder.length)) {
      return;
    }

    /// Close all overlay windows on the outgoing tab before switching.
    if (targetWindow.activeTabIndex != index) {
      _clearActiveTabOverlayWindows(targetWindow);
    }

    targetWindow.setActiveTabIndex(index);
    _activateWindowIfInactive(targetWindow);
    _syncProjectTreeSelectionToActiveTab(targetWindow.activeFilename!);
    targetWindow.requestTabFocus();
  }

  /// Moves [filename]'s tab from its window to [targetWindow], at
  /// [targetIndex] (the end when `null`), active there, and makes
  /// [targetWindow] the active window. The file's controller isn't touched,
  /// so its undo history, selection, zoom and edit mode stay. Its overlay
  /// windows, and those of the tab it replaces as the target's active tab,
  /// are closed first, as on a tab switch.
  @action
  void moveFileTab({
    required String filename,
    required MPWorkspaceWindowController targetWindow,
    int? targetIndex,
  }) {
    final String normalizedFilename = _normalizeFilename(filename);
    final MPWorkspaceWindowController? sourceWindow = windowForFile(
      normalizedFilename,
    );

    if ((sourceWindow == null) || !_windows.contains(targetWindow)) {
      return;
    }

    _clearOverlayWindowsOf(normalizedFilename);
    _clearActiveTabOverlayWindows(targetWindow);

    final String? sourceActiveFilename = sourceWindow.activeFilename;

    sourceWindow.removeTab(normalizedFilename);
    targetWindow.insertTab(normalizedFilename, index: targetIndex);
    targetWindow.setActiveFilename(normalizedFilename);
    _activeWindow = targetWindow;
    _syncProjectTreeSelectionToActiveTab(normalizedFilename);
    targetWindow.requestTabFocus();

    if ((sourceWindow != targetWindow) &&
        (sourceWindow.activeFilename != null) &&
        (sourceWindow.activeFilename != sourceActiveFilename)) {
      sourceWindow.requestTabFocus();
    }

    if (sourceWindow != targetWindow) {
      _removeWorkspaceWindowIfEmpty(sourceWindow);
    }
  }

  /// Selects and reveals [filename]'s project-tree node, if any, so the
  /// tree stays in sync with whichever tab is active — via tree clicks, tab
  /// clicks, drag reorder, or `removeFileTab`'s "select the next tab"
  /// fallback. A TH2 file's own row is expanded too, down to the scrap
  /// level: its scraps keep their own expanded state. A `.th2` file outside
  /// the project selects and expands its standalone row.
  void _syncProjectTreeSelectionToActiveTab(String filename) {
    final THProjectTreeUIController uiController =
        MPLocator().thProjectTreeUIController;

    /// The tab is what the drawing area shows now, even when its file isn't
    /// in the project and the tree selection stays on a missing file.
    uiController.dismissMissingFileNotice();

    final THProjectFileNode? node = MPLocator().thProjectController
        .nodeByCanonicalPath(filename);

    if (node == null) {
      if (isTH2Tab(filename)) {
        final String standaloneRowId = MPLocator()
            .thProjectUnincludedFilesController
            .rowIdForFileOutsideTree(filename);

        MPLocator().thProjectController.selectNode(standaloneRowId);
        uiController.expand(standaloneRowId);
      }
      return;
    }

    MPLocator().thProjectController.selectNode(node.id);
    uiController.expandAncestorsOf(node);

    if (node is TH2FileNode) {
      uiController.expand(node.id);
    }
  }

  /// Puts [window]'s tabs (the active window's by default) in [newOrder],
  /// keeping its active tab on the same file.
  @action
  void reorderFileTabs(
    List<String> newOrder, {
    MPWorkspaceWindowController? window,
  }) {
    (window ?? _activeWindow).reorderTabs(newOrder);
  }

  int nextMPIDForElements() {
    return _nextMPIDForElements++;
  }

  int nextMPIDForTH2Files() {
    return _nextMPIDForTH2Files--;
  }

  /// Get the current clipboard content.
  List<MPCopyElementWithChildren>? getClipboard() {
    return _clipboard;
  }

  /// Set the clipboard content.
  @action
  void setClipboard(List<MPCopyElementWithChildren>? copyResult) {
    _clipboard = copyResult;
  }

  /// Check if clipboard has content.
  @computed
  bool get hasClipboardContent =>
      (_clipboard != null) && _clipboard!.isNotEmpty;

  /// Reset the Mapiah ID for elements to the first value.
  /// Should only be used for tests.
  @action
  void reset() {
    _nextMPIDForElements = mpFirstMPIDForElements;
    _nextMPIDForTH2Files = mpFirstMPIDForTH2Files;
    final List<TH2FileEditController> th2Controllers = _t2hFileEditControllers
        .values
        .toList();
    _t2hFileEditControllers.clear();
    for (final TH2FileEditController controller in th2Controllers) {
      controller.dispose();
    }
    if (th2Controllers.isNotEmpty) {
      _bumpTH2ControllersRevision();
    }

    for (final THTextEditorController controller
        in _textEditorControllers.values) {
      controller.dispose();
    }
    _textEditorControllers.clear();
    _bumpTextEditorControllersRevision();

    _windows
      ..clear()
      ..add(_mainWindow);
    _mainWindow.clearTabs();
    _activeWindow = _mainWindow;
    _nextWorkspaceWindowID = mpMainWorkspaceWindowID + 1;
    _clipboard = null;
  }

  THTextEditorController? getTextEditorControllerIfExists(String filename) {
    final String normalizedFilename = _normalizeFilename(filename);

    return _textEditorControllers[normalizedFilename];
  }

  THTextEditorController getTextEditorController(String filename) {
    final String normalizedFilename = _normalizeFilename(filename);

    final THTextEditorController? existing =
        _textEditorControllers[normalizedFilename];

    // Defensive: Mapiah is single-project and every lifecycle transition
    // disposes the outgoing project's editor tabs via [closeProjectFileTabs],
    // but a controller that escaped that cleanup (retained reference, direct
    // controller-level reset) must never be rebound to the replacement
    // project. Replace a stale project-bound entry before its buffer is
    // handed out again.
    if ((existing != null) &&
        existing.isProjectBound &&
        !existing.matchesCurrentProject()) {
      existing.dispose();
      _textEditorControllers.remove(normalizedFilename);
    }

    final THTextEditorController? current =
        _textEditorControllers[normalizedFilename];

    if (current != null) {
      return current;
    }

    final THTextEditorController created = THTextEditorController();

    _textEditorControllers[normalizedFilename] = created;
    _bumpTextEditorControllersRevision();

    return created;
  }

  /// Removes and disposes every open canvas/text tab whose canonical path is
  /// in [canonicalPaths], cancelling editor timers. Shared non-UI cleanup
  /// boundary invoked by every non-no-op `THProjectController` lifecycle
  /// transition so direct `openProject` / `reloadProject` / `closeProject`
  /// calls cannot bypass tab cleanup. `.th2`/text tabs opened standalone,
  /// unrelated to the project, are left untouched.
  @action
  void closeProjectFileTabs(Iterable<String> canonicalPaths) {
    final Set<String> targets = canonicalPaths.map(_normalizeFilename).toSet();

    for (final String filename in List<String>.of(allOpenFiles)) {
      if (!targets.contains(filename)) {
        continue;
      }

      removeFileTab(filename: filename);
    }
  }

  /// The registered text-editor controller for [canonicalPath] if it is a safe
  /// target for a generic project save: bound to `(epoch, rootPath)` and
  /// currently representing [revision]. A different / stale / newer editor
  /// returns `null` and is left untouched.
  THTextEditorControllerHandle? textEditorHandleForProjectSave(
    String canonicalPath,
    int epoch,
    String rootPath,
    int revision,
  ) {
    final THTextEditorController? controller =
        _textEditorControllers[_normalizeFilename(canonicalPath)];

    if ((controller != null) &&
        controller.matchesProjectSaveRequest(epoch, rootPath, revision)) {
      return controller;
    }

    return null;
  }

  /// A sorted snapshot of the canonical paths of the registered `.th2`
  /// controllers whose file is a loaded project file that parsed as broken,
  /// or whose fix of a broken file wasn't saved yet: the file on disk, which
  /// Therion reads, is still broken. Controllers with a load error, valid
  /// files and files outside the loaded project are left out. Loads nothing.
  List<String> loadedBrokenProjectTH2FilePaths() {
    final THProjectController projectController =
        MPLocator().thProjectController;
    final List<String> paths = <String>[
      for (final MapEntry<String, TH2FileEditController> entry
          in _t2hFileEditControllers.entries)
        if (entry.value.isFileLoaded &&
            (entry.value.isBroken || entry.value.hasUnsavedBaseline) &&
            (entry.value.loadError == null) &&
            projectController.isProjectFile(entry.key))
          entry.key,
    ];

    paths.sort();

    return paths;
  }

  /// The registered controller for [filename], if any. Reads
  /// [th2ControllersRevision] first, so an observer rebuilds when the
  /// controller is created, replaced or removed.
  TH2FileEditController? getTH2FileEditControllerIfExists(String filename) {
    final String normalizedFilename = _normalizeFilename(filename);

    // Tracked read: registry changes must rerun observers of this lookup.
    _th2ControllersRevision;

    return _t2hFileEditControllers[normalizedFilename];
  }

  @action
  TH2FileEditController getTH2FileEditController({
    required String filename,
    Uint8List? fileBytes,
    bool forceNewController = false,
  }) {
    final String normalizedFilename = _normalizeFilename(filename);

    if (_t2hFileEditControllers.containsKey(normalizedFilename)) {
      if (forceNewController) {
        final TH2FileEditController oldController = _t2hFileEditControllers
            .remove(normalizedFilename)!;
        oldController.dispose();
      } else {
        return _t2hFileEditControllers[normalizedFilename]!;
      }
    }

    final TH2FileEditController createdController =
        TH2FileEditControllerBase.create(
          normalizedFilename,
          fileBytes: fileBytes,
        );

    _t2hFileEditControllers[normalizedFilename] = createdController;
    _bumpTH2ControllersRevision();

    return createdController;
  }

  /// Replaces a TH2 controller with a fresh load from disk.
  ///
  /// The replacement is one observable transition. Completion never adds,
  /// reopens or activates a tab: an open tab observes the replacement and a
  /// tab-less file stays tab-less.
  Future<TH2FileEditController> reloadTH2File(String filename) async {
    final TH2FileEditController controller = _replaceTH2ControllerForReload(
      _normalizeFilename(filename),
    );

    await controller.load();

    return controller;
  }

  /// Disposes the controller registered at [normalizedFilename], if any, and
  /// registers a new one, in one action.
  @action
  TH2FileEditController _replaceTH2ControllerForReload(
    String normalizedFilename,
  ) {
    removeFileController(filename: normalizedFilename);

    return getTH2FileEditController(
      filename: normalizedFilename,
      forceNewController: true,
    );
  }

  @action
  TH2FileEditController getTH2FileEditControllerForNewFile({
    required String scrapTHID,
    required List<THCommandOption> scrapOptions,
    required String encoding,
  }) {
    final TH2File th2File = TH2File();
    final int thFileMPID = th2File.mpID;
    final int filenameNumber = thFileMPID.abs();
    final String filename = '${mpNewFilePrefix}_$filenameNumber';
    final THEncoding thEncoding = THEncoding(
      parentMPID: thFileMPID,
      encoding: encoding,
    );
    final THScrap thScrap = THScrap(parentMPID: thFileMPID, thID: scrapTHID);
    final int thScrapMPID = thScrap.mpID;
    final THEndscrap thEndscrap = THEndscrap(
      parentMPID: thScrapMPID,
      scrapTHID: THIDAux.newEndscrapID(scrapTHID),
    );

    th2File.isNewFile = true;
    th2File.filename = filename;
    th2File.encoding = thEncoding.encoding;
    th2File.addElement(thEncoding);
    th2File.addElementToParent(thEncoding);
    th2File.addElement(thScrap);
    th2File.addElementToParent(thScrap);
    th2File.addElement(thEndscrap);
    thScrap.addElementToParent(
      thEndscrap,
      elementPositionInParent: mpAddChildAtEndOfParentChildrenList,
    );

    for (THCommandOption option in scrapOptions) {
      if (option.parentMPID != thScrapMPID) {
        option = option.copyWith(parentMPID: thScrapMPID);
      }
      thScrap.addUpdateOption(option);
    }

    if (_t2hFileEditControllers.containsKey(filename)) {
      throw Exception(
        'At MPGeneralController.getTH2FileEditControllerForNewFile: controller for new file $filename already exists',
      );
    }

    final TH2FileEditController createdController =
        TH2FileEditControllerBase.createFromNewTH2File(th2File);

    createdController.setActiveScrap(thScrapMPID);
    createdController.setFilename(filename);

    _t2hFileEditControllers[filename] = createdController;
    _bumpTH2ControllersRevision();

    return createdController;
  }

  /// Tells the open files that the project file [oldPath] is now [newPath],
  /// and the project's root [oldRootPath], [newRootPath], as every text tab
  /// of the project keeps its root. [renameFileController] then moves the
  /// file's own tab.
  @action
  void moveFileInControllers({
    required String oldPath,
    required String newPath,
    required String oldRootPath,
    required String newRootPath,
  }) {
    for (final THTextEditorController controller
        in _textEditorControllers.values) {
      controller.followFileMove(
        oldPath: oldPath,
        newPath: newPath,
        oldRootPath: oldRootPath,
        newRootPath: newRootPath,
      );
    }

    _t2hFileEditControllers[oldPath]?.setFilename(newPath);
  }

  /// Tells the open text tabs that the project's root [oldRootPath] is now
  /// [newRootPath], as each keeps the root of its project.
  @action
  void moveProjectRootInControllers({
    required String oldRootPath,
    required String newRootPath,
  }) {
    for (final THTextEditorController controller
        in _textEditorControllers.values) {
      controller.followRootMove(
        oldRootPath: oldRootPath,
        newRootPath: newRootPath,
      );
    }
  }

  /// Migrates a tab's registry entry (and, in its window's tab list, its
  /// display position — hence active index/selection, since the window's
  /// active tab index is an index into that list, not a filename) from
  /// [oldFilename] to
  /// [newFilename]. Used by both `TH2FileEditController.saveAsTH2File` and
  /// `THTextEditorController.saveAs`. The same controller *instance* moves
  /// to its new map key — it is never disposed or recreated — so any
  /// per-controller state (cursor/fold/scroll/find, overlay windows) is
  /// preserved automatically.
  @action
  void renameFileController({
    required String oldFilename,
    required String newFilename,
  }) {
    final String normalizedOldFilename = _normalizeFilename(oldFilename);
    final String normalizedNewFilename = _normalizeFilename(newFilename);
    final THProjectController project = MPLocator().thProjectController;
    final String? oldProjectId = project
        .nodeByCanonicalPath(normalizedOldFilename)
        ?.id;
    final String? newProjectId = project
        .nodeByCanonicalPath(normalizedNewFilename)
        ?.id;
    final String oldRowId =
        oldProjectId ?? standaloneTH2FileRowId(normalizedOldFilename);
    final String newRowId =
        newProjectId ?? standaloneTH2FileRowId(normalizedNewFilename);
    if (_t2hFileEditControllers.containsKey(normalizedOldFilename)) {
      MPLocator().thProjectTreeUIController.renameFileRows(
        normalizedOldFilename,
        normalizedNewFilename,
        oldProjectId,
        newProjectId,
      );
    }

    if (_t2hFileEditControllers.containsKey(normalizedOldFilename)) {
      final TH2FileEditController controller = _t2hFileEditControllers.remove(
        normalizedOldFilename,
      )!;

      _t2hFileEditControllers[normalizedNewFilename] = controller;
      _bumpTH2ControllersRevision();
      project.renameFileInUndoGroups(
        normalizedOldFilename,
        normalizedNewFilename,
      );

      // The dirty-mirroring reaction only fires when `canSave`
      // changes, and then uses the current filename, so it would never
      // remove the old path. Move the mark with the controller.
      if (project.dirtyFilePaths.remove(normalizedOldFilename)) {
        project.dirtyFilePaths.add(normalizedNewFilename);
      }
    }

    if (_textEditorControllers.containsKey(normalizedOldFilename)) {
      final THTextEditorController controller = _textEditorControllers.remove(
        normalizedOldFilename,
      )!;

      _textEditorControllers[normalizedNewFilename] = controller;
      _bumpTextEditorControllersRevision();
    }

    final MPWorkspaceWindowController? window = windowForFile(
      normalizedOldFilename,
    );

    if (window != null) {
      final bool wasActiveTab = window.activeFilename == normalizedOldFilename;

      window.renameTab(normalizedOldFilename, normalizedNewFilename);
      if ((project.activeSelectedNodeId == oldRowId) ||
          (wasActiveTab && (window == _activeWindow))) {
        project.selectNode(newRowId);
      }
    }
  }

  @action
  void removeFileController({required String filename}) {
    final String normalizedFilename = _normalizeFilename(filename);

    final TH2FileEditController? controller = _t2hFileEditControllers.remove(
      normalizedFilename,
    );
    if (controller != null) {
      controller.dispose();
      MPLocator().thProjectTreeUIController.removeStandaloneFile(
        normalizedFilename,
      );
      _bumpTH2ControllersRevision();
    }

    final THTextEditorController? textController = _textEditorControllers
        .remove(normalizedFilename);

    if (textController != null) {
      textController.dispose();
      _bumpTextEditorControllersRevision();
    }
  }

  @action
  void disposeTablessTH2Controllers(Iterable<String> canonicalPaths) {
    final Set<String> targets = canonicalPaths.map(_normalizeFilename).toSet();
    bool disposedAny = false;
    for (final String path in List<String>.of(_t2hFileEditControllers.keys)) {
      if (!targets.contains(path) || hasOpenTab(path)) continue;
      final TH2FileEditController? controller = _t2hFileEditControllers.remove(
        path,
      );
      controller?.dispose();
      MPLocator().thProjectTreeUIController.removeExpandedScrapsForFile(path);
      disposedAny = true;
    }
    if (disposedAny) {
      _bumpTH2ControllersRevision();
    }
  }

  /// Every registered TH2 controller. Reads [th2ControllersRevision] first,
  /// so an observer reruns when a controller is created, replaced or
  /// removed.
  List<TH2FileEditController> get th2FileEditControllers {
    // Tracked read: registry changes must rerun observers of this list.
    _th2ControllersRevision;

    return List<TH2FileEditController>.unmodifiable(
      _t2hFileEditControllers.values,
    );
  }

  /// Triggers a complete redraw of every open TH2 drawing.
  void triggerAllOpenTH2FilesRedraw() {
    for (final TH2FileEditController controller
        in _t2hFileEditControllers.values) {
      controller.triggerAllElementsRedraw();
    }
  }

  List<String> getAvailableEncodings() {
    return _availableEncodings;
  }

  void addAvailableEncoding(String encoding) {
    final String newEncoding = encoding.trim().toUpperCase();

    if (newEncoding.isNotEmpty && !_availableEncodings.contains(newEncoding)) {
      _availableEncodings.add(newEncoding);
      _availableEncodings = MPTextToUser.getOrderedChoicesList(
        _availableEncodings,
      );
    }
  }

  Future<void> updateAvailableEncodingsList() async {
    try {
      final String therionExecutablePath =
          _resolveTherionExecutablePathForEncodingDiscovery();
      final ProcessResult result = await Process.run(
        therionExecutablePath,
        const [mpTherionPrintEncodingsArgument],
      );

      if (result.exitCode != 0) {
        return;
      }

      /// Switch expression doing type pattern matching on result.stdout
      /// (dynamic):
      /// * If stdout is already a String (String s => s), use it directly.
      /// * If it is raw bytes (List<int> bytes => utf8.decode(bytes)), decode
      ///   as UTF‑8.
      /// * Otherwise (_ => result.stdout.toString()), fall back to toString().
      /// Result: stdoutString is a normalized String regardless of the original
      /// stdout representation on different platforms.
      final String stdoutString = switch (result.stdout) {
        String s => s,
        List<int> bytes => utf8.decode(bytes),
        _ => result.stdout.toString(),
      };
      final List<String> encodings = _extractEncodingsFromTherionOutput(
        stdoutString,
      );

      for (final String encoding in encodings) {
        addAvailableEncoding(encoding);
      }
    } catch (_) {
      // Ignore (therion not installed or not in PATH)
    }
  }

  String _resolveTherionExecutablePathForEncodingDiscovery() {
    final String configuredTherionExecutablePath =
        _configuredTherionExecutablePath();
    final bool hasConfiguredTherionExecutablePath =
        configuredTherionExecutablePath.isNotEmpty;

    if (hasConfiguredTherionExecutablePath) {
      return configuredTherionExecutablePath;
    }

    return _defaultTherionExecutableCommandForCurrentPlatform();
  }

  String _configuredTherionExecutablePath() {
    final MPLocator mpLocator = MPLocator();
    final String configuredTherionExecutablePath = mpLocator
        .mpSettingsController
        .getStringWithDefault(MPSettingID.Therion_ExecutablePath)
        .trim();

    return configuredTherionExecutablePath;
  }

  String _defaultTherionExecutableCommandForCurrentPlatform() {
    final bool isWindowsPlatform = MPPlatform.isWindows;

    if (isWindowsPlatform) {
      return '$mpTherionExecutableName$mpWindowsExecutableExtension';
    }

    return mpTherionDefaultExecutableCommand;
  }

  List<String> _extractEncodingsFromTherionOutput(String output) {
    final Set<String> set = <String>{};
    final RegExp tokenRegExp = RegExp(r'^[A-Za-z0-9._\-]+$');

    for (final String rawLine in output.split(RegExp(r'[\r\n]+'))) {
      final String line = rawLine.trim();

      if (line.isEmpty) {
        continue;
      }

      for (final String token in line.split(RegExp(r'\s+'))) {
        final String t = token.trim();

        if (t.isEmpty) {
          continue;
        }
        if (tokenRegExp.hasMatch(t)) {
          set.add(t);
        }
      }
    }

    final List<String> list = MPTextToUser.getOrderedChoicesList(set);

    return list;
  }
}
