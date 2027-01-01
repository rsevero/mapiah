// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_settings_controller.dart';
import 'package:mapiah/src/controllers/th_project_tree_ui_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mobx/mobx.dart';

part 'mp_workspace_window_controller.g.dart';

/// The state of one workspace window: its tabs, in order, which one is
/// active, and its own sidebar (collapsed or not, width, and whether it shows
/// the project tree or the project search). A file has a tab in at most one window, a rule
/// `MPGeneralController` keeps, since it is the one that adds, moves and
/// removes tabs across windows. See
/// `docs/plans/2026-12-09-detachable-tabs-phase1-per-window-tab-model.md`.
///
/// Filenames here are already normalized by `MPGeneralController`.
///
/// The tab `@action`s change only this window's list. Only
/// `MPGeneralController` calls them, since it also keeps the file
/// controllers, the project tree selection and the overlay windows in step
/// with the tabs. The sidebar `@action`s are for this window's widgets.
class MPWorkspaceWindowController = MPWorkspaceWindowControllerBase
    with _$MPWorkspaceWindowController;

abstract class MPWorkspaceWindowControllerBase with Store {
  /// [initialSidebarWidth] is the sidebar width of a new window, usually the
  /// width of the window it came from. The main window ignores it: it loads
  /// its width from the settings, and saves it there when it changes.
  /// [settingsController] defaults to `MPLocator().mpSettingsController`,
  /// read only when the main window first needs it.
  MPWorkspaceWindowControllerBase({
    required this.windowID,
    double? initialSidebarWidth,
    MPSettingsController? settingsController,
  }) : _initialSidebarWidth = initialSidebarWidth,
       _settingsControllerOverride = settingsController;

  final int windowID;

  final double? _initialSidebarWidth;

  final MPSettingsController? _settingsControllerOverride;

  MPSettingsController get _settingsController =>
      _settingsControllerOverride ?? MPLocator().mpSettingsController;

  Timer? _sidebarWidthPersistTimer;

  /// The navigator of this window, for dialogs and messages about its files.
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  /// Whether the system has this window as its active one, set by a host that
  /// shows several native windows. Always true with any other host, which
  /// has just one window and doesn't tell.
  final ValueNotifier<bool> isActivatedBySystem = ValueNotifier<bool>(true);

  /// Moves the keyboard focus to the pane so many panes after the one that
  /// has it, or before it when negative. Set by the window's widget, for the
  /// overlay windows, which aren't inside of it.
  void Function(int offset)? moveToPane;

  /// What a command of the window does now, or null when it doesn't apply.
  /// Set by the window's widget, for the menu bar of macOS.
  VoidCallback? Function(MPShortcut command)? commandAction;

  @readonly
  ObservableList<String> _openFileOrder = ObservableList<String>();

  @readonly
  int _activeTabIndex = 0;

  /// Increased each time this window's active tab should get keyboard focus,
  /// also when that tab was already active. The window's widget reacts to it
  /// and focuses the tab, so the model itself stays free of UI.
  @readonly
  int _focusRequest = 0;

  /// Not persisted: the sidebar always starts expanded.
  @readonly
  bool _isSidebarCollapsed = false;

  /// Whether the sidebar shows the project tree or the project search. The
  /// search's query, options and results are shared by every window, in
  /// `THProjectSearchController`, as the project tree is.
  @readonly
  THProjectSidebarMode _sidebarMode = THProjectSidebarMode.tree;

  /// Increased every time the project search is (re)requested in this
  /// window, even when it is already visible. This window's
  /// `THProjectSearchWidget` consumes each new value to focus and select its
  /// query field, which keeps focus-node ownership in widget state.
  @readonly
  int _projectSearchFocusRequestGeneration = 0;

  /// Loaded on first read, so the main window, created with
  /// `MPGeneralController`, doesn't read the settings while `MPLocator` is
  /// still being built.
  @readonly
  late double _sidebarWidth = _clampSidebarWidth(
    isMainWindow
        ? _settingsController.getDoubleWithDefault(
            MPSettingID.ProjectTree_SidebarWidth,
          )
        : (_initialSidebarWidth ?? mpProjectTreeSidebarDefaultWidth),
  );

  bool get isMainWindow => windowID == mpMainWorkspaceWindowID;

  /// The active tab's file, or `null` when the window has no tab.
  @computed
  String? get activeFilename =>
      ((_activeTabIndex >= 0) && (_activeTabIndex < _openFileOrder.length))
      ? _openFileOrder[_activeTabIndex]
      : null;

  bool hasTab(String filename) => _openFileOrder.contains(filename);

  /// Adds a tab for [filename] at [index] (clamped; the end when `null`),
  /// keeping the active tab on the same file. Does nothing when the window
  /// already has a tab for it. Only `MPGeneralController` calls it.
  @action
  void insertTab(String filename, {int? index}) {
    if (_openFileOrder.contains(filename)) {
      return;
    }

    final int insertAt = (index == null)
        ? _openFileOrder.length
        : index.clamp(0, _openFileOrder.length);
    final bool hadTabs = _openFileOrder.isNotEmpty;

    _openFileOrder.insert(insertAt, filename);

    if (hadTabs && (insertAt <= _activeTabIndex)) {
      _activeTabIndex++;
    }
  }

  /// Removes the tab of [filename] and returns whether there was one. The
  /// active tab stays on the same file when another tab is removed. When
  /// the active tab is removed, the one that takes its place becomes active,
  /// or the one before it when it was the last. Only `MPGeneralController`
  /// calls it.
  @action
  bool removeTab(String filename) {
    final int index = _openFileOrder.indexOf(filename);

    if (index < 0) {
      return false;
    }

    _openFileOrder.removeAt(index);

    if (_openFileOrder.isEmpty) {
      _activeTabIndex = 0;
    } else if (index < _activeTabIndex) {
      _activeTabIndex--;
    } else if (_activeTabIndex >= _openFileOrder.length) {
      _activeTabIndex = _openFileOrder.length - 1;
    }

    return true;
  }

  /// Makes the tab at [index] active. Does nothing for an index out of
  /// range. Only `MPGeneralController` calls it.
  @action
  void setActiveTabIndex(int index) {
    if ((index < 0) || (index >= _openFileOrder.length)) {
      return;
    }

    _activeTabIndex = index;
  }

  /// Makes the tab of [filename] active. Does nothing when the window has no
  /// tab for it. Only `MPGeneralController` calls it.
  @action
  void setActiveFilename(String filename) {
    setActiveTabIndex(_openFileOrder.indexOf(filename));
  }

  /// Puts the tabs in [newOrder], keeping the active tab on the same file.
  /// Does nothing unless [newOrder] has exactly this window's files. Only
  /// `MPGeneralController` calls it.
  @action
  void reorderTabs(List<String> newOrder) {
    if ((newOrder.length != _openFileOrder.length) ||
        !newOrder.toSet().containsAll(_openFileOrder)) {
      return;
    }

    final String? currentActiveFilename = activeFilename;

    _openFileOrder
      ..clear()
      ..addAll(newOrder);

    if (currentActiveFilename != null) {
      _activeTabIndex = newOrder.indexOf(currentActiveFilename);
    }
  }

  /// Renames the tab of [oldFilename] to [newFilename], in the same place,
  /// and returns whether there was one. Only `MPGeneralController` calls it.
  @action
  bool renameTab(String oldFilename, String newFilename) {
    final int index = _openFileOrder.indexOf(oldFilename);

    if (index < 0) {
      return false;
    }

    _openFileOrder[index] = newFilename;

    return true;
  }

  /// Asks the window's widget to focus the active tab. `MPGeneralController`
  /// calls it, and the main window's page after the startup dialogs.
  @action
  void requestTabFocus() {
    _focusRequest++;
  }

  /// Removes every tab. Only `MPGeneralController` calls it.
  @action
  void clearTabs() {
    _openFileOrder.clear();
    _activeTabIndex = 0;
  }

  /// Shows the project search in this window's sidebar, expanding it, and
  /// asks for a fresh focus of its query field, even when the search was
  /// already visible.
  @action
  void showProjectSearch() {
    setSidebarCollapsed(false);
    _sidebarMode = THProjectSidebarMode.projectSearch;
    _projectSearchFocusRequestGeneration++;
  }

  /// Returns this window's sidebar to the project tree. The search's query,
  /// options and results stay in `THProjectSearchController`.
  @action
  void showTree() {
    _sidebarMode = THProjectSidebarMode.tree;
  }

  /// Shows the project tree the other way, by folder or by project structure,
  /// in all windows, and shows the tree in this one.
  @action
  void toggleProjectTreeView() {
    MPLocator().mpProjectTreeViewController.toggle();
    setSidebarCollapsed(false);
    showTree();
  }

  @action
  void setSidebarCollapsed(bool collapsed) {
    _isSidebarCollapsed = collapsed;
  }

  /// Sets the sidebar width, clamped to its bounds. The main window saves it
  /// in the settings after a short pause.
  @action
  void setSidebarWidth(double width) {
    final double clampedWidth = _clampSidebarWidth(width);

    if (_sidebarWidth == clampedWidth) {
      return;
    }

    _sidebarWidth = clampedWidth;

    if (isMainWindow) {
      _scheduleSidebarWidthPersistence();
    }
  }

  /// Cancels a pending save of the sidebar width.
  void dispose() {
    _sidebarWidthPersistTimer?.cancel();
  }

  double _clampSidebarWidth(double width) => width
      .clamp(mpProjectTreeSidebarMinWidth, mpProjectTreeSidebarMaxWidth)
      .toDouble();

  void _scheduleSidebarWidthPersistence() {
    _sidebarWidthPersistTimer?.cancel();
    _sidebarWidthPersistTimer = Timer(
      const Duration(milliseconds: mpProjectTreeUIPersistDebounceMilliseconds),
      () {
        _settingsController.setDouble(
          MPSettingID.ProjectTree_SidebarWidth,
          _sidebarWidth,
        );
      },
    );
  }
}
