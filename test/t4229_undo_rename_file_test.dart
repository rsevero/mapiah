// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_file_system.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_memory_file_system.dart';
import 'package:mapiah/src/auxiliary/mp_project_undo_aux.dart';
import 'package:mapiah/src/auxiliary/mp_project_undo_groups.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller_operations.dart';
import 'package:mapiah/src/controllers/th_project_undo_result.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/elements/th_project/th_file_rename_result.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/widgets/mp_project_undo_dialog.dart';
import 'package:mapiah/src/widgets/th_text_editor_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th2_text_mode_test_aux.dart';
import 'th_project_controller_operations_fake.dart';
import 'th_test_aux.dart';

/// A disk that, once told, refuses to rename files.
class _StubbornFileSystem extends MPMemoryFileSystem {
  bool isStubborn = false;

  @override
  void renameFileSync({required String source, required String destination}) {
    if (isStubborn) {
      throw FileSystemException('Cannot rename file', source);
    }

    super.renameFileSync(source: source, destination: destination);
  }
}

const String _config = 'source cave.th\nsource other.th\n';

const String _cave =
    'survey cave\n'
    '  input a.th2\n'
    'endsurvey\n';

const String _other = 'input a.th2\n';

const String _th2 =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 1 1 station -name 1\n'
    'endscrap\n';

const ValueKey<String> _textFieldKey = ValueKey<String>(
  'THTextEditorWidget|TextField',
);

const ValueKey<String> _all = ValueKey<String>('MPProjectUndoDialogAll');

const ValueKey<String> _onlyHere = ValueKey<String>(
  'MPProjectUndoDialogOnlyHere',
);

const ValueKey<String> _cancel = ValueKey<String>('MPProjectUndoDialogCancel');

final TargetPlatformVariant _linux = TargetPlatformVariant.only(
  TargetPlatform.linux,
);

/// Undoing and redoing the rename of a project file
/// (`docs/plans/2026-12-27-rename-project-file.md`, step 5).
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final THProjectController project = locator.thProjectController;
  final MPGeneralController general = locator.mpGeneralController;
  final MPFileSystem previousFileSystem = locator.mpFileSystem;

  late Directory tempDir;
  late FakeProjectOperations operations;

  String inTemp(String name) => THProjectPathResolver.canonicalize(
    p.absolute(p.join(tempDir.path, name)),
  );

  String read(String name) => File(inTemp(name)).readAsStringSync();

  bool exists(String name) => File(inTemp(name)).existsSync();

  String textOf(String name) =>
      project.textContentSnapshot(inTemp(name)).content;

  Future<void> openProject() async {
    File(inTemp('thconfig')).writeAsStringSync(_config);
    File(inTemp('cave.th')).writeAsStringSync(_cave);
    File(inTemp('other.th')).writeAsStringSync(_other);
    File(inTemp('a.th2')).writeAsStringSync(_th2);
    await project.openProject(inTemp('thconfig'));
  }

  Future<void> rename(String name, String newName) async => expect(
    (await project.renameProjectFile(
      filePath: inTemp(name),
      newName: newName,
    )).status,
    THFileRenameStatus.renamed,
  );

  /// Undoes, or redoes, the last command as the menus do.
  Future<THProjectUndoStatus> undo({bool redo = false}) async =>
      (await project.undoProjectCommand(
        project.nextUndoGroup(redo: redo)!,
        redo: redo,
      )).status;

  Future<THTextEditorController> openText(String name) async {
    final THTextEditorController editor = general.getTextEditorController(
      inTemp(name),
    );

    general.addFileTab(inTemp(name));
    await editor.loadFile(inTemp(name));

    return editor;
  }

  void type(String name, String content) => project.registerTextContentChange(
    canonicalPath: inTemp(name),
    content: content,
    expectedProjectEpoch: project.projectEpoch,
    expectedRootPath: project.rootConfigPath,
  );

  Future<void> reparse(String name) => project.flushPendingReparse(
    canonicalPath: inTemp(name),
    expectedRevision: project.textRevisionOf(inTemp(name)),
    expectedProjectEpoch: project.projectEpoch,
    expectedRootPath: project.rootConfigPath,
  );

  setUp(() async {
    await TH2TextModeTestAux.setUp();
    tempDir = TH2TextModeTestAux.tempDirectory();
    operations = FakeProjectOperations();
    project.setOperationsForTesting(operations.build());
  });

  tearDown(() async {
    await locator.thProjectUnincludedFilesController.scansFinished();
    project.closeProject();
    general.reset();
    locator.mpFileSystem = previousFileSystem;
    project.setOperationsForTesting(THProjectControllerOperations.defaults());
    locator.mpRecentProjectsController.clear();
  });

  group('undo, redo and undo again', () {
    test('two files that read it, one of them open', () async {
      await openProject();

      final THTextEditorController cave = await openText('cave.th');

      await rename('a.th2', 'b');
      expect(project.nextUndoGroup(redo: false)!.filePaths, <String>{
        inTemp('cave.th'),
        inTemp('other.th'),
      });
      operations.loadCount = 0;

      for (int i = 0; i < 2; i++) {
        expect(await undo(), THProjectUndoStatus.done);
        expect(exists('a.th2'), isTrue);
        expect(exists('b.th2'), isFalse);
        expect(cave.content, _cave);
        expect(textOf('other.th'), _other);
        expect(project.dirtyFilePaths, isEmpty);
        expect(project.nodeByCanonicalPath(inTemp('a.th2')), isNotNull);
        expect(project.projectErrors, isEmpty);
        expect(project.nextUndoGroup(redo: false), isNull);

        expect(await undo(redo: true), THProjectUndoStatus.done);
        expect(exists('a.th2'), isFalse);
        expect(exists('b.th2'), isTrue);
        expect(cave.content, _cave.replaceFirst('a.th2', 'b.th2'));
        expect(textOf('other.th'), 'input b.th2\n');
        expect(project.nextUndoGroup(redo: true), isNull);
      }

      /// Once each time, also after the editor's own pause.
      await Future<void>.delayed(
        const Duration(
          milliseconds: 3 * mpTextEditorReparseDebounceMilliseconds,
        ),
      );
      expect(operations.loadCount, 4);
    });

    test('after saving: the lines are unsaved edits again', () async {
      await openProject();
      await rename('a.th2', 'b');
      await project.saveProjectFile(inTemp('cave.th'));
      await project.saveProjectFile(inTemp('other.th'));
      expect(await undo(), THProjectUndoStatus.done);
      expect(exists('a.th2'), isTrue);
      expect(read('other.th'), 'input b.th2\n');
      expect(project.dirtyFilePaths, <String>{
        inTemp('cave.th'),
        inTemp('other.th'),
      });
    });

    test('no file reads it: the root file, renamed twice', () async {
      await openProject();
      await rename('thconfig', 'one');
      await rename('one', 'two');

      for (final (bool redo, String name) in <(bool, String)>[
        (false, 'one'),
        (false, 'thconfig'),
        (true, 'one'),
        (true, 'two'),
        (false, 'one'),
        (false, 'thconfig'),
      ]) {
        expect(await undo(redo: redo), THProjectUndoStatus.done);
        expect(project.rootConfigPath, inTemp(name));
        expect(read(name), _config);
      }
      expect(exists('one'), isFalse);
      expect(exists('two'), isFalse);
      expect(project.nextUndoGroup(redo: false), isNull);
    });

    test('a drawing with unsaved changes keeps them', () async {
      await openProject();

      final TH2FileEditController drawing = general.getTH2FileEditController(
        filename: inTemp('a.th2'),
      );

      await drawing.load();
      general.addFileTab(inTemp('a.th2'));
      await TH2TextModeTestAux.enter(drawing);
      TH2TextModeTestAux.edit(drawing, '$_th2# x\n');
      await rename('a.th2', 'b');
      expect(await undo(), THProjectUndoStatus.done);
      expect(drawing.filename, inTemp('a.th2'));
      expect(drawing.textEditController!.content, '$_th2# x\n');
      expect(general.allOpenFiles, <String>[inTemp('a.th2')]);
    });
  });

  group('can not be undone, and nothing changes', () {
    /// `a.th2` was renamed to `b.th2`, and stays so.
    void expectStillRenamed() {
      expect(exists('b.th2'), isTrue);
      expect(textOf('other.th'), contains('input b.th2'));
      expect(MPProjectUndoAux.lastCommandItem(redo: false)!.onSelected, isNull);
    }

    test('a file that reads it changed since', () async {
      await openProject();
      await rename('a.th2', 'b');
      expect(
        MPProjectUndoAux.lastCommandItem(redo: false)!.label,
        "Undo 'Rename file'",
      );
      expect(
        MPProjectUndoAux.lastCommandItem(redo: false)!.onSelected,
        isNotNull,
      );
      type('other.th', 'input b.th2\n# x\n');
      expect(await undo(), THProjectUndoStatus.blocked);
      expectStillRenamed();
    });

    test('another file reads the new name since', () async {
      await openProject();
      await rename('a.th2', 'b');
      type('thconfig', '${_config}source\n  input b.th2\nendsource\n');
      await reparse('thconfig');

      final MPProjectUndoGroup group = project.nextUndoGroup(redo: false)!;

      expect(project.filesBlockingUndoGroup(group, redo: false), <String>[
        inTemp('thconfig'),
      ]);
      expect(await undo(), THProjectUndoStatus.blocked);
      expectStillRenamed();
    });

    test('the old name is taken', () async {
      await openProject();
      await rename('a.th2', 'b');
      File(inTemp('a.th2')).writeAsStringSync('# another\n');
      expect(await undo(), THProjectUndoStatus.fileNotRenamed);
      expectStillRenamed();
      expect(read('a.th2'), '# another\n');
    });

    test('the disk refuses it, and later does not', () async {
      final _StubbornFileSystem disk = _StubbornFileSystem();

      disk
        ..createDirectorySync(tempDir.path, recursive: true)
        ..writeAsStringSync(inTemp('thconfig'), _config)
        ..writeAsStringSync(inTemp('cave.th'), _cave)
        ..writeAsStringSync(inTemp('other.th'), _other)
        ..writeAsStringSync(inTemp('a.th2'), _th2);
      locator.mpFileSystem = disk;
      project.setOperationsForTesting(THProjectControllerOperations.defaults());
      await project.openProject(inTemp('thconfig'));
      await rename('a.th2', 'b');
      disk.isStubborn = true;
      expect(await undo(), THProjectUndoStatus.fileNotRenamed);
      expect(textOf('other.th'), 'input b.th2\n');
      expect(project.nextUndoGroup(redo: false), isNotNull);

      disk.isStubborn = false;
      expect(await undo(), THProjectUndoStatus.done);
      expect(disk.fileExistsSync(inTemp('a.th2')), isTrue);
    });
  });

  test('after Save as of the renamed file, whose old file stays, the rename '
      'can not be undone', () async {
    await openProject();
    await rename('cave.th', 'new');
    expect(project.nextUndoGroup(redo: false), isNotNull);

    final THTextEditorController editor = await openText('new.th');

    TH2TextModeTestAux.installPicker().result = Uri.file(inTemp('copy.th'));
    await editor.saveAs();
    expect(project.nodeByCanonicalPath(inTemp('copy.th')), isNotNull);
    expect(project.nextUndoGroup(redo: false), isNull);
  });

  group('Ctrl+Z in a file that reads it', () {
    late THTextEditorController tab;

    Future<void> settle(WidgetTester tester) async {
      for (int i = 0; i < 10; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pump(
        const Duration(milliseconds: mpTextUndoGroupMilliseconds + 100),
      );
    }

    /// `a.th2` renamed to `b.th2`, and the tab of `other.th`.
    Future<void> open(WidgetTester tester) async {
      await tester.runAsync(() async {
        await openProject();
        tab = await openText('other.th');
        await rename('a.th2', 'b');
      });
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: general.navigatorKeyForFile(inTemp('other.th')),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(body: THTextEditorWidget(controller: tab)),
        ),
      );
      await tester.pump();
      await tester.tap(find.byKey(_textFieldKey));
      await tester.pump();
    }

    Future<void> pressCtrlZ(WidgetTester tester) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump(const Duration(milliseconds: 400));
    }

    Future<void> close(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await settle(tester);
    }

    testWidgets('asks to undo or cancel, naming both names', (
      WidgetTester tester,
    ) async {
      await open(tester);
      await pressCtrlZ(tester);
      expect(find.text('Undo "Rename file"?'), findsOneWidget);
      expect(find.text('Undo the rename'), findsOneWidget);
      expect(
        find.text('b.th2 is renamed to a.th2 on disk at once.'),
        findsOneWidget,
      );
      expect(find.text('Only in this file'), findsNothing);
      await tester.tap(find.byKey(_cancel));
      await settle(tester);
      expect(tab.content, 'input b.th2\n');
      expect(exists('b.th2'), isTrue);

      await pressCtrlZ(tester);
      await tester.tap(find.byKey(_all));
      await settle(tester);
      expect(find.byType(MPProjectUndoDialog), findsNothing);
      expect(tab.content, _other);
      expect(textOf('cave.th'), _cave);
      expect(exists('a.th2'), isTrue);
      expect(exists('b.th2'), isFalse);
      await close(tester);
    }, variant: _linux);

    testWidgets('undoes only the line when the old name is taken, and says '
        'it', (WidgetTester tester) async {
      await open(tester);
      File(inTemp('a.th2')).writeAsStringSync(_th2);
      await pressCtrlZ(tester);
      await tester.pump();
      expect(find.byType(MPProjectUndoDialog), findsNothing);
      expect(
        find.text(
          'Only the text of this file was undone: b.th2 keeps its name on '
          'disk.',
        ),
        findsOneWidget,
      );
      expect(tab.content, _other);
      expect(textOf('cave.th'), contains('b.th2'));
      expect(exists('b.th2'), isTrue);
      expect(project.nextUndoGroup(redo: false), isNull);
      await close(tester);
    }, variant: _linux);
  });

  group('Ctrl+Z in the renamed file itself', () {
    late THTextEditorController tab;

    Future<void> settle(WidgetTester tester) async {
      for (int i = 0; i < 10; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pump(
        const Duration(milliseconds: mpTextUndoGroupMilliseconds + 100),
      );
    }

    /// The tab of [name], changed to [content] and renamed to [newName].
    Future<void> open(
      WidgetTester tester, {
      required String name,
      required String newName,
      String? content,
    }) async {
      await tester.runAsync(() async {
        await openProject();
        tab = await openText(name);
        if (content != null) {
          tab.setContent(content);
          await tab.flushPendingReparse();
        }
        await rename(name, newName);
      });
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: general.navigatorKeyForFile(tab.canonicalPath),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(body: THTextEditorWidget(controller: tab)),
        ),
      );
      await tester.pump();
      await tester.tap(find.byKey(_textFieldKey));
      await tester.pump();
    }

    Future<void> pressZ(WidgetTester tester, {bool redo = false}) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      if (redo) {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      if (redo) {
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      }
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump(const Duration(milliseconds: 400));
    }

    Future<void> close(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await settle(tester);
    }

    testWidgets('the root file: undoes and redoes the rename', (
      WidgetTester tester,
    ) async {
      await open(tester, name: 'thconfig', newName: 'one');
      expect(tab.hasHistory(redo: false), isTrue);
      expect(tab.hasHistory(redo: true), isFalse);

      await pressZ(tester);
      expect(
        find.text('one is renamed to thconfig on disk at once.'),
        findsOneWidget,
      );
      expect(find.textContaining('These files also change'), findsNothing);
      expect(find.byKey(_onlyHere), findsNothing);
      await tester.tap(find.byKey(_all));
      await settle(tester);
      expect(project.rootConfigPath, inTemp('thconfig'));
      expect(exists('one'), isFalse);
      expect(tab.hasHistory(redo: false), isFalse);
      expect(tab.hasHistory(redo: true), isTrue);

      await pressZ(tester, redo: true);
      expect(find.text('Redo "Rename file"?'), findsOneWidget);
      expect(find.text('Redo the rename'), findsOneWidget);
      await tester.tap(find.byKey(_all));
      await settle(tester);
      expect(project.rootConfigPath, inTemp('one'));
      await close(tester);
    }, variant: _linux);

    testWidgets('comes in the order things were done, and can keep the name', (
      WidgetTester tester,
    ) async {
      const String before = '$_cave# before\n';
      const String after = '$before# after\n';

      await open(tester, name: 'cave.th', newName: 'new', content: before);
      tab.setContent(after);
      await settle(tester);

      await pressZ(tester);
      expect(find.byType(MPProjectUndoDialog), findsNothing);
      expect(tab.content, before);

      await pressZ(tester);
      expect(find.text('Undo the previous change'), findsOneWidget);
      await tester.tap(find.byKey(_onlyHere));
      await settle(tester);
      expect(find.byType(MPProjectUndoDialog), findsNothing);
      expect(tab.content, _cave);
      expect(exists('new.th'), isTrue);

      /// The menus still undo it.
      expect(
        MPProjectUndoAux.lastCommandItem(redo: false)!.onSelected,
        isNotNull,
      );
      await close(tester);
    }, variant: _linux);

    testWidgets('asks about the command before the rename when it is passed '
        'over', (WidgetTester tester) async {
      await tester.runAsync(() async {
        await openProject();
        await rename('a.th2', 'b');
      });
      await tester.runAsync(() async {
        tab = await openText('cave.th');
        await rename('cave.th', 'new');
      });
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: general.navigatorKeyForFile(tab.canonicalPath),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(body: THTextEditorWidget(controller: tab)),
        ),
      );
      await tester.pump();
      await tester.tap(find.byKey(_textFieldKey));
      await tester.pump();
      await pressZ(tester);
      await tester.tap(find.byKey(_onlyHere));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        find.text('b.th2 is renamed to a.th2 on disk at once.'),
        findsOneWidget,
      );
      expect(tab.content, contains('b.th2'));
      await tester.tap(find.byKey(_cancel));
      await settle(tester);
      await close(tester);
    }, variant: _linux);

    testWidgets('the old name is taken: undoes the change before it, and says '
        'it', (WidgetTester tester) async {
      await open(
        tester,
        name: 'cave.th',
        newName: 'new',
        content: '$_cave# before\n',
      );
      File(inTemp('cave.th')).writeAsStringSync('# another\n');
      await pressZ(tester);
      await tester.pump();
      expect(find.byType(MPProjectUndoDialog), findsNothing);
      expect(find.textContaining('new.th keeps its name'), findsOneWidget);
      expect(tab.content, _cave);
      expect(exists('new.th'), isTrue);
      await close(tester);
    }, variant: _linux);

    testWidgets('a rename undone is not redone after another change', (
      WidgetTester tester,
    ) async {
      await open(tester, name: 'thconfig', newName: 'one');
      await tester.runAsync(undo);
      expect(tab.hasHistory(redo: true), isTrue);
      tab.setContent('$_config# x\n');
      expect(tab.hasHistory(redo: true), isFalse);
      tab.undo();
      expect(project.nextFileRenameOf(tab.canonicalPath, redo: true), isNull);
      await close(tester);
    }, variant: _linux);
  });

  test('a drawing: the rename is next until the drawing changes', () async {
    await openProject();

    final TH2FileEditController drawing = general.getTH2FileEditController(
      filename: inTemp('a.th2'),
    );

    await drawing.load();
    general.addFileTab(inTemp('a.th2'));
    expect(drawing.hasUndo, isFalse);

    await rename('a.th2', 'b');
    expect(drawing.hasUndo, isTrue);
    expect(drawing.undoDescription, contains('Rename file'));

    await TH2TextModeTestAux.enter(drawing);
    expect(drawing.textEditController!.hasHistory(redo: false), isTrue);
    TH2TextModeTestAux.edit(drawing, '$_th2# x\n');
    expect(project.nextFileRenameOf(drawing.filename, redo: false), isNull);
    drawing.textEditController!.undo();
    expect(project.nextFileRenameOf(drawing.filename, redo: false), isNotNull);

    expect(await undo(), THProjectUndoStatus.done);
    expect(drawing.hasUndo, isFalse);
    expect(drawing.hasRedo, isTrue);
  });
}
