// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/widgets.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mobx/mobx.dart';

part 'mp_workspace_window_controller.g.dart';

/// The state of one workspace window: its tabs, in order, and which one is
/// active. A file has a tab in at most one window, a rule
/// `MPGeneralController` keeps, since it is the one that adds, moves and
/// removes tabs across windows. See
/// `docs/plans/2026-12-09-detachable-tabs-phase1-per-window-tab-model.md`.
///
/// Filenames here are already normalized by `MPGeneralController`.
///
/// The `@action`s change only this window's list. Only `MPGeneralController`
/// calls them, since it also keeps the file controllers, the project tree
/// selection and the overlay windows in step with the tabs.
class MPWorkspaceWindowController = MPWorkspaceWindowControllerBase
    with _$MPWorkspaceWindowController;

abstract class MPWorkspaceWindowControllerBase with Store {
  MPWorkspaceWindowControllerBase({required this.windowID});

  final int windowID;

  /// The navigator of this window, for dialogs and messages about its files.
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  @readonly
  ObservableList<String> _openFileOrder = ObservableList<String>();

  @readonly
  int _activeTabIndex = 0;

  /// Increased each time this window's active tab should get keyboard focus,
  /// also when that tab was already active. The window's widget reacts to it
  /// and focuses the tab, so the model itself stays free of UI.
  @readonly
  int _focusRequest = 0;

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

  /// Asks the window's widget to focus the active tab. Only
  /// `MPGeneralController` calls it.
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
}
