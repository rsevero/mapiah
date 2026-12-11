// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';

/// Detachable file tabs, phase 1, step 1
/// (`docs/plans/2026-12-09-detachable-tabs-phase1-per-window-tab-model.md`):
/// one window's tab list.
void main() {
  late MPWorkspaceWindowController window;

  setUp(() {
    window = MPWorkspaceWindowController(windowID: 1);
  });

  void openTabs(List<String> filenames) {
    for (final String filename in filenames) {
      window.insertTab(filename);
    }
  }

  test('a new window has no tab', () {
    expect(window.openFileOrder, isEmpty);
    expect(window.activeTabIndex, 0);
    expect(window.activeFilename, isNull);
    expect(window.focusRequest, 0);
  });

  test('only the main window ID makes a main window', () {
    expect(window.isMainWindow, isFalse);
    expect(
      MPWorkspaceWindowController(windowID: mpMainWorkspaceWindowID)
          .isMainWindow,
      isTrue,
    );
  });

  test('the first tab is active, and later ones leave it active', () {
    window.insertTab('a');

    expect(window.activeFilename, 'a');

    window.insertTab('b');

    expect(window.openFileOrder, <String>['a', 'b']);
    expect(window.activeFilename, 'a');
  });

  test('inserting a tab that is there already changes nothing', () {
    openTabs(<String>['a', 'b']);
    window.insertTab('a', index: 1);

    expect(window.openFileOrder, <String>['a', 'b']);
  });

  test('inserting before the active tab keeps it on the same file', () {
    openTabs(<String>['a', 'b']);
    window.setActiveFilename('b');
    window.insertTab('c', index: 0);

    expect(window.openFileOrder, <String>['c', 'a', 'b']);
    expect(window.activeFilename, 'b');
  });

  test('an index out of range inserts at the nearest end', () {
    openTabs(<String>['a']);
    window.insertTab('b', index: 9);
    window.insertTab('c', index: -3);

    expect(window.openFileOrder, <String>['c', 'a', 'b']);
  });

  test('removing a tab before the active one keeps the same file active', () {
    openTabs(<String>['a', 'b', 'c']);
    window.setActiveFilename('b');

    expect(window.removeTab('a'), isTrue);
    expect(window.activeFilename, 'b');
  });

  test('removing a tab after the active one keeps the same file active', () {
    openTabs(<String>['a', 'b', 'c']);
    window.setActiveFilename('b');
    window.removeTab('c');

    expect(window.activeFilename, 'b');
  });

  test('removing the active tab activates the one taking its place', () {
    openTabs(<String>['a', 'b', 'c']);
    window.setActiveFilename('b');
    window.removeTab('b');

    expect(window.activeFilename, 'c');
  });

  test('removing the active last tab activates the one before it', () {
    openTabs(<String>['a', 'b', 'c']);
    window.setActiveFilename('c');
    window.removeTab('c');

    expect(window.activeFilename, 'b');
  });

  test('removing the only tab leaves an empty window', () {
    openTabs(<String>['a']);
    window.removeTab('a');

    expect(window.openFileOrder, isEmpty);
    expect(window.activeTabIndex, 0);
    expect(window.activeFilename, isNull);
  });

  test('removing a file without a tab changes nothing', () {
    openTabs(<String>['a']);

    expect(window.removeTab('z'), isFalse);
    expect(window.openFileOrder, <String>['a']);
  });

  test('an active index out of range is ignored', () {
    openTabs(<String>['a', 'b']);
    window.setActiveTabIndex(1);
    window.setActiveTabIndex(2);
    window.setActiveTabIndex(-1);
    window.setActiveFilename('z');

    expect(window.activeFilename, 'b');
  });

  test('reordering keeps the active tab on the same file', () {
    openTabs(<String>['a', 'b', 'c']);
    window.setActiveFilename('a');
    window.reorderTabs(<String>['b', 'c', 'a']);

    expect(window.openFileOrder, <String>['b', 'c', 'a']);
    expect(window.activeFilename, 'a');
  });

  test('a reorder with other files changes nothing', () {
    openTabs(<String>['a', 'b']);
    window.reorderTabs(<String>['a']);
    window.reorderTabs(<String>['a', 'z']);

    expect(window.openFileOrder, <String>['a', 'b']);
  });

  test('renaming keeps the tab in place and active', () {
    openTabs(<String>['a', 'b']);
    window.setActiveFilename('a');

    expect(window.renameTab('a', 'x'), isTrue);
    expect(window.openFileOrder, <String>['x', 'b']);
    expect(window.activeFilename, 'x');
    expect(window.renameTab('z', 'y'), isFalse);
  });

  test('each focus request increases the counter', () {
    window.requestTabFocus();
    window.requestTabFocus();

    expect(window.focusRequest, 2);
  });

  test('clearing removes every tab', () {
    openTabs(<String>['a', 'b']);
    window.setActiveFilename('b');
    window.clearTabs();

    expect(window.openFileOrder, isEmpty);
    expect(window.activeTabIndex, 0);
  });
}
