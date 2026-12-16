// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

// Flutter's multi-window API is experimental: see
// `docs/plans/2026-12-07-detachable-tabs.md`, section 3.2.
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: implementation_imports

import 'dart:collection';
import 'dart:io';
import 'dart:ui' show Display;

import 'package:flutter/src/widgets/_window.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/mp_unsaved_changes_guard.dart';
import 'package:mapiah/src/controllers/mp_window_host.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/multi_window/mp_flutter_window_host.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

/// A native window that exists only in the test.
class _FakeWindowController extends WindowController {
  Size _size;
  String _title;
  final WindowControllerDelegate? delegate;
  bool _isDestroyed = false;
  int destroyCount = 0;

  _FakeWindowController({required Size size, String? title, this.delegate})
    : _size = size,
      _title = title ?? '',
      super.empty();

  @override
  Size get contentSize => _size;

  @override
  void destroy() {
    destroyCount++;

    if (_isDestroyed) {
      return;
    }

    _isDestroyed = true;
    delegate?.onWindowDestroyed();
  }

  @override
  bool get isDestroyed => _isDestroyed;

  @override
  String get title => _title;

  @override
  bool get isActivated => false;

  @override
  bool get isMaximized => false;

  @override
  bool get isMinimized => false;

  @override
  bool get isFullscreen => false;

  @override
  void setSize(Size size) {
    _size = size;
  }

  @override
  void setConstraints(BoxConstraints constraints) {}

  @override
  void setTitle(String title) {
    _title = title;
  }

  @override
  void activate() {}

  @override
  void setMaximized(bool maximized) {}

  @override
  void setMinimized(bool minimized) {}

  @override
  void setFullscreen(bool fullscreen, {Display? display}) {}
}

/// Detachable file tabs, phase 3A, step 2
/// (`docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md`):
/// the Multiwindow build's host opens and closes secondary windows, here
/// with fake native windows.
void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  const Size mainSize = Size(1000, 700);

  final MPLocator locator = MPLocator();
  final MPGeneralController general = locator.mpGeneralController;
  final MPUnsavedChangesGuard guard = locator.mpUnsavedChangesGuard;
  final MPUnsavedChangesPrompt? originalPrompt = guard.prompt;
  final Future<void> Function() originalWaitForFrame = guard.waitForFrame;

  late Directory tempDir;
  late List<_FakeWindowController> created;
  late MPFlutterWindowHost host;
  late _FakeWindowController mainController;
  late MPWorkspaceWindowController main;
  late Queue<MPUnsavedChangesDecision> answers;
  late int notifications;

  setUp(() async {
    await TH2TextModeTestAux.setUp();
    locator.appLocalizations = AppLocalizationsEn();
    tempDir = TH2TextModeTestAux.tempDirectory();
    created = <_FakeWindowController>[];
    host = MPFlutterWindowHost(
      createController:
          ({
            required Size size,
            String? title,
            required WindowControllerDelegate delegate,
          }) {
            final _FakeWindowController controller = _FakeWindowController(
              size: size,
              title: title,
              delegate: delegate,
            );

            created.add(controller);

            return controller;
          },
    );
    notifications = 0;
    host.addListener(() => notifications++);
    locator.mpWindowHost = host;
    main = general.mainWindow;
    mainController = _FakeWindowController(size: mainSize);
    host.addMainWindow(main, mainController);
    answers = Queue<MPUnsavedChangesDecision>();
    guard.waitForFrame = () async {};
    guard.prompt = (MPUnsavedFile file, {required bool offerSaveAll}) async =>
        answers.removeFirst();
  });

  tearDown(() {
    locator.mpWindowHost = const MPSingleWindowHost();
    guard.prompt = originalPrompt;
    guard.waitForFrame = originalWaitForFrame;
    general.reset();
  });

  /// A text file with a registered editor controller, opened in the main
  /// window.
  String openTextFile(String name, {bool dirty = false}) {
    final String path = THProjectPathResolver.canonicalize(
      p.absolute(p.join(tempDir.path, name)),
    );

    File(path).writeAsStringSync('survey $name\nendsurvey\n');
    general.getTextEditorController(path).isDirty = dirty;
    general.addFileTab(path);

    return path;
  }

  MPFlutterWindow? shownWindow(MPWorkspaceWindowController window) {
    for (final MPFlutterWindow shown in host.windows) {
      if (shown.window == window) {
        return shown;
      }
    }

    return null;
  }

  test('shows more than one window', () {
    expect(host.supportsMultipleWindows, isTrue);
  });

  group('openWindow', () {
    test('detaching a tab opens a native window the size of the source '
        'window, with the Multiwindow title', () async {
      openTextFile('a.th');

      final String b = openTextFile('b.th');
      final int notificationsBefore = notifications;
      final MPWorkspaceWindowController? window = await general.detachFileTab(
        b,
      );

      expect(window, isNotNull);
      expect(created, hasLength(1));
      expect(created.single.contentSize, mainSize);
      expect(created.single.title, 'Mapiah Multiwindow (experimental)');
      expect(shownWindow(window!)?.controller, same(created.single));
      expect(
        host.windows.map((MPFlutterWindow shown) => shown.window),
        <MPWorkspaceWindowController>[main, window],
      );
      expect(notifications, greaterThan(notificationsBefore));
    });

    test('a given size wins', () async {
      final MPWorkspaceWindowController window = general.addWorkspaceWindow();

      await host.openWindow(window, size: const Size(640, 480));

      expect(created.single.contentSize, const Size(640, 480));
    });

    test('with no source window shown, the default size', () async {
      final MPFlutterWindowHost bareHost = MPFlutterWindowHost(
        createController:
            ({
              required Size size,
              String? title,
              required WindowControllerDelegate delegate,
            }) {
              final _FakeWindowController controller = _FakeWindowController(
                size: size,
                title: title,
                delegate: delegate,
              );

              created.add(controller);

              return controller;
            },
      );

      await bareHost.openWindow(general.addWorkspaceWindow());

      expect(created.single.contentSize, mpMultiWindowMainWindowSize);
    });
  });

  group('closing a secondary window', () {
    test(
      'without unsaved files closes its tabs and the native window',
      () async {
        final String a = openTextFile('a.th');
        final MPWorkspaceWindowController window = (await general.detachFileTab(
          a,
        ))!;
        final _FakeWindowController controller = created.single;

        controller.delegate!.onWindowCloseRequested(controller);
        await pumpEventQueue();

        expect(general.windows, <MPWorkspaceWindowController>[main]);
        expect(general.allOpenFiles, isEmpty);
        expect(controller.isDestroyed, isTrue);
        expect(shownWindow(window), isNull);
        expect(shownWindow(main)?.controller, same(mainController));
        expect(mainController.isDestroyed, isFalse);
      },
    );

    test('Cancel keeps the window and its tab', () async {
      final String a = openTextFile('a.th', dirty: true);
      final MPWorkspaceWindowController window = (await general.detachFileTab(
        a,
      ))!;
      final _FakeWindowController controller = created.single;

      answers.add(MPUnsavedChangesDecision.cancel);
      controller.delegate!.onWindowCloseRequested(controller);
      await pumpEventQueue();

      expect(general.windows, <MPWorkspaceWindowController>[main, window]);
      expect(window.openFileOrder, <String>[a]);
      expect(controller.isDestroyed, isFalse);
      expect(shownWindow(window)?.controller, same(controller));
    });

    test('moving its last tab back closes the native window', () async {
      final String a = openTextFile('a.th');
      final MPWorkspaceWindowController window = (await general.detachFileTab(
        a,
      ))!;

      general.moveFileTab(filename: a, targetWindow: main);

      expect(created.single.isDestroyed, isTrue);
      expect(shownWindow(window), isNull);
      expect(main.openFileOrder, <String>[a]);
    });

    test('a native window destroyed by the system is forgotten once', () async {
      final String a = openTextFile('a.th');
      final MPWorkspaceWindowController window = (await general.detachFileTab(
        a,
      ))!;
      final _FakeWindowController controller = created.single;

      controller.destroy();

      expect(shownWindow(window), isNull);

      /// The model closing the window later doesn't destroy it again.
      general.moveFileTab(filename: a, targetWindow: main);

      expect(controller.destroyCount, 1);
    });
  });
}
