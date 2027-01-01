// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_desktop_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_window_title.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/mp_window_host.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mobx/mobx.dart' show ReactionDisposer, reaction;
import 'package:path/path.dart' as p;

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

/// The windows' titles, their unsaved mark and the system's recent files:
/// step 11 of `docs/plans/2026-12-26-platform-changes-work-plan.md`.
void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final MPGeneralController general = locator.mpGeneralController;

  late Directory tempDir;
  late MPWorkspaceWindowController main;
  late List<MethodCall> calls;

  setUp(() async {
    await TH2TextModeTestAux.setUp();
    locator.appLocalizations = AppLocalizationsEn();
    tempDir = TH2TextModeTestAux.tempDirectory();
    main = general.mainWindow;
    calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(MPDesktopAux.channel, (
          MethodCall call,
        ) async {
          calls.add(call);

          return null;
        });
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(MPDesktopAux.channel, null);
  });

  String writeFile(String name, String content) {
    final String path = THProjectPathResolver.canonicalize(
      p.absolute(p.join(tempDir.path, name)),
    );

    File(path).writeAsStringSync(content);

    return path;
  }

  String openTextFile(String name) {
    final String path = writeFile(name, 'survey a\nendsurvey\n');

    general
      ..addFileTab(path)
      ..getTextEditorController(path);

    return path;
  }

  void setDirty(String path, {required bool isDirty}) {
    general.getTextEditorController(path).isDirty = isDirty;
  }

  group('title', () {
    for (final TargetPlatform platform in <TargetPlatform>[
      TargetPlatform.linux,
      TargetPlatform.windows,
    ]) {
      test('${platform.name}: file name, Mapiah and the unsaved mark', () {
        debugDefaultTargetPlatformOverride = platform;

        expect(MPWindowTitleAux.titleFor(main), 'Mapiah');

        final String a = openTextFile('a.th');

        expect(MPWindowTitleAux.titleFor(main), 'a.th - Mapiah');

        setDirty(a, isDirty: true);

        expect(MPWindowTitleAux.titleFor(main), '\u2022 a.th - Mapiah');
        expect(
          MPWindowTitleAux.multiWindowTitleFor(main),
          '\u2022 a.th — Main window — Mapiah Multiwindow (experimental)',
        );
      });
    }

    test('macOS: only the file name, without a mark', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;

      expect(MPWindowTitleAux.titleFor(main), 'Mapiah');

      setDirty(openTextFile('a.th'), isDirty: true);

      expect(MPWindowTitleAux.titleFor(main), 'a.th');
    });
  });

  group('unsaved mark', () {
    test('tells of any file of the window, not only of the active one', () {
      final String a = openTextFile('a.th');

      openTextFile('b.th');
      setDirty(a, isDirty: true);

      expect(MPWindowTitleAux.stateOf(main), (
        activeFilename: general.mainWindow.activeFilename,
        hasUnsavedFiles: true,
      ));
      expect(
        MPWindowTitleAux.titleFor(main),
        endsWith(
          defaultTargetPlatform == TargetPlatform.macOS
              ? 'b.th'
              : 'b.th - Mapiah',
        ),
      );
    });

    test('is of the window that has the file', () {
      final MPWorkspaceWindowController other = general.addWorkspaceWindow();
      final String a = openTextFile('a.th');

      general.moveFileTab(filename: a, targetWindow: other);
      setDirty(a, isDirty: true);

      expect(MPWindowTitleAux.stateOf(other).hasUnsavedFiles, isTrue);
      expect(MPWindowTitleAux.stateOf(main).hasUnsavedFiles, isFalse);
    });

    test('a changed file without a tab counts as the main window\'s', () {
      final MPWorkspaceWindowController other = general.addWorkspaceWindow();
      final String a = writeFile('a.th', 'survey a\nendsurvey\n');

      locator.thProjectController.dirtyFilePaths.add(a);
      addTearDown(() => locator.thProjectController.dirtyFilePaths.clear());

      expect(MPWindowTitleAux.stateOf(main).hasUnsavedFiles, isTrue);
      expect(MPWindowTitleAux.stateOf(other).hasUnsavedFiles, isFalse);
    });

    test('a reaction follows a text editor created after its tab', () {
      final String a = writeFile('a.th', 'survey a\nendsurvey\n');
      final List<bool> marks = <bool>[];
      final ReactionDisposer dispose = reaction<MPWindowTitleState>(
        (_) => MPWindowTitleAux.stateOf(main),
        (MPWindowTitleState state) => marks.add(state.hasUnsavedFiles),
      );

      addTearDown(dispose.call);
      general.addFileTab(a);
      setDirty(a, isDirty: true);
      setDirty(a, isDirty: false);
      setDirty(a, isDirty: true);
      general.removeFileTab(filename: a);

      expect(marks, <bool>[false, true, false, true, false]);
    });

    test('a drawing with changes counts', () async {
      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        'encoding utf-8\nscrap a\nendscrap\n',
      );

      expect(MPWindowTitleAux.stateOf(main).hasUnsavedFiles, isFalse);

      await TH2TextModeTestAux.enter(controller);
      TH2TextModeTestAux.edit(
        controller,
        'encoding utf-8\nscrap b\nendscrap\n',
      );

      expect(MPWindowTitleAux.stateOf(main).hasUnsavedFiles, isTrue);
    });
  });

  group('what the desktop is told', () {
    test('macOS: the dot on the close button', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      setDirty(openTextFile('a.th'), isDirty: true);
      const MPSingleWindowHost().updateTitle(main);
      await pumpEventQueue();

      expect(calls.single.method, MPDesktopAux.setDocumentEditedMethod);
      expect(calls.single.arguments, <String, Object?>{
        MPDesktopAux.isEditedKey: true,
        MPDesktopAux.windowKey: null,
      });
    });

    for (final TargetPlatform platform in <TargetPlatform>[
      TargetPlatform.linux,
      TargetPlatform.windows,
    ]) {
      test('${platform.name}: no dot', () async {
        debugDefaultTargetPlatformOverride = platform;
        const MPSingleWindowHost().updateTitle(main);
        await pumpEventQueue();

        expect(calls, isEmpty);
      });
    }

    for (final (TargetPlatform platform, bool isTold)
        in <(TargetPlatform, bool)>[
          (TargetPlatform.linux, true),
          (TargetPlatform.macOS, true),
          (TargetPlatform.windows, false),
        ]) {
      test('${platform.name}: recent files', () async {
        debugDefaultTargetPlatformOverride = platform;

        final String path = writeFile('a.th2', 'encoding utf-8\n');

        locator.mpRecentProjectsController.recordOpened(path);
        await pumpEventQueue();

        expect(
          calls.map((MethodCall call) => (call.method, call.arguments)),
          isTold
              ? <(String, Object?)>[(MPDesktopAux.addRecentFileMethod, path)]
              : isEmpty,
        );
      });
    }
  });
}
