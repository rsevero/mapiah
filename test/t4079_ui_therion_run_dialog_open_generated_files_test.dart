// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
// ignore_for_file: file_names

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_therion_runner.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/widgets/mp_therion_run_dialog_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

/// A runner that writes [outputs] (relative paths) as Therion would, once
/// [release] completes when given, and finishes.
class _WritingTherionRunner extends MPTherionRunner {
  final Directory directory;
  final List<String> outputs;
  Completer<void>? release;

  _WritingTherionRunner({
    required this.directory,
    required this.outputs,
    this.release,
  }) : super(thConfigFilePath: p.join(directory.path, 'thconfig'));

  @override
  Future<void> start() async {
    isRunningNotifier.value = true;

    final Completer<void>? pendingRelease = release;

    if (pendingRelease != null) {
      await pendingRelease.future;
    }

    for (final String output in outputs) {
      final File file = File(p.join(directory.path, output));

      file.parent.createSync(recursive: true);
      file.writeAsStringSync('generated');
    }

    statusNotifier.value = MPTherionRunStatus.ok;
    isRunningNotifier.value = false;
  }

  @override
  void stop() {}
}

/// See `docs/plans/2026-12-13-open-generated-files.md`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  setUpAll(() async {
    await mpLocator.mpSettingsController.initialized;
  });

  group('UI: therion run dialog, Open generated files', () {
    final Finder buttonFinder = find.byKey(
      const ValueKey<String>('MPRunTherionOpenGeneratedFilesButton'),
    );
    late Directory tempDir;
    late List<String> openedFiles;

    setUp(() {
      mpLocator.appLocalizations = AppLocalizationsEn();
      tempDir = Directory.systemTemp.createTempSync('mapiah_t4079_');
      openedFiles = <String>[];
    });

    tearDown(() {
      tempDir.deleteSync(recursive: true);
    });

    String writeConfig(String contents) {
      final File file = File(p.join(tempDir.path, 'thconfig'));

      file.writeAsStringSync(contents);

      return file.path;
    }

    String inTemp(String name) => p.join(tempDir.path, name);

    bool isEnabled(WidgetTester tester) =>
        tester.widget<ElevatedButton>(buttonFinder).onPressed != null;

    String tooltipOf(WidgetTester tester) => tester
        .widget<Tooltip>(
          find.ancestor(of: buttonFinder, matching: find.byType(Tooltip)),
        )
        .message!;

    /// Lets the dialog's file reads finish: the log and the detection.
    Future<void> settleFileWork(WidgetTester tester) async {
      for (int i = 0; i < 20; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
    }

    Future<void> pumpDialog(
      WidgetTester tester, {
      required String configPath,
      required MPTherionRunner runner,
      Future<bool> Function(String path)? opener,
    }) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1280, 900);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MPRunTherionDialogWidget(
              therionExecutablePath: 'therion',
              thConfigFilePath: configPath,
              therionRunner: runner,
              fileOpener:
                  opener ??
                  (String path) async {
                    openedFiles.add(path);

                    return true;
                  },
            ),
          ),
        ),
      );
      await settleFileWork(tester);
    }

    testWidgets('opens the files the run wrote, never the log', (
      WidgetTester tester,
    ) async {
      final String configPath = writeConfig(
        'export map -o plan.pdf\n'
        'export model\n'
        'export map -o not-written.svg\n'
        'export map -o therion.log\n',
      );

      await pumpDialog(
        tester,
        configPath: configPath,
        runner: _WritingTherionRunner(
          directory: tempDir,
          outputs: <String>['plan.pdf', 'cave.lox', 'therion.log'],
        ),
      );

      expect(isEnabled(tester), isTrue);
      expect(
        tooltipOf(tester),
        'Open plan.pdf, cave.lox with their default applications (O)',
      );

      await tester.tap(buttonFinder);
      await settleFileWork(tester);

      expect(openedFiles, <String>[inTemp('plan.pdf'), inTemp('cave.lox')]);
    });

    testWidgets('O opens the generated files', (WidgetTester tester) async {
      final String configPath = writeConfig('export map\n');

      await pumpDialog(
        tester,
        configPath: configPath,
        runner: _WritingTherionRunner(
          directory: tempDir,
          outputs: <String>['cave.pdf'],
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.keyO);
      await settleFileWork(tester);

      expect(openedFiles, <String>[inTemp('cave.pdf')]);
    });

    testWidgets('is disabled when the run wrote nothing', (
      WidgetTester tester,
    ) async {
      final String configPath = writeConfig('export map\n');

      await pumpDialog(
        tester,
        configPath: configPath,
        runner: _WritingTherionRunner(directory: tempDir, outputs: <String>[]),
      );

      expect(isEnabled(tester), isFalse);
      expect(tooltipOf(tester), 'Therion generated no files in this run');

      await tester.sendKeyEvent(LogicalKeyboardKey.keyO);
      await settleFileWork(tester);

      expect(openedFiles, isEmpty);
    });

    testWidgets('is disabled while running, and a rerun clears the list', (
      WidgetTester tester,
    ) async {
      final String configPath = writeConfig('export map\n');
      final _WritingTherionRunner runner = _WritingTherionRunner(
        directory: tempDir,
        outputs: <String>['cave.pdf'],
        release: Completer<void>(),
      );

      await pumpDialog(tester, configPath: configPath, runner: runner);

      expect(isEnabled(tester), isFalse);

      runner.release!.complete();
      await settleFileWork(tester);

      expect(isEnabled(tester), isTrue);

      runner.release = Completer<void>();
      await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
      await settleFileWork(tester);

      expect(isEnabled(tester), isFalse);

      runner.release!.complete();
      await settleFileWork(tester);

      expect(isEnabled(tester), isTrue);
    });

    testWidgets('a file that can\'t be opened is reported', (
      WidgetTester tester,
    ) async {
      final String configPath = writeConfig(
        'export map\nexport map -o b.svg\n',
      );

      await pumpDialog(
        tester,
        configPath: configPath,
        runner: _WritingTherionRunner(
          directory: tempDir,
          outputs: <String>['cave.pdf', 'b.svg'],
        ),
        opener: (String path) async {
          openedFiles.add(path);

          return p.basename(path) != 'cave.pdf';
        },
      );

      await tester.tap(buttonFinder);
      await settleFileWork(tester);

      expect(openedFiles, <String>[inTemp('cave.pdf'), inTemp('b.svg')]);
      expect(find.text('Couldn\'t open cave.pdf.'), findsOneWidget);
      expect(find.byType(MPRunTherionDialogWidget), findsOneWidget);
    });

    List<String> names(int count) => <String>[
      for (int i = 1; i <= count; i++) 'f$i.pdf',
    ];

    String exportsOf(List<String> files) =>
        files.map((String file) => 'export map -o $file\n').join();

    testWidgets('opens up to 5 files without asking', (
      WidgetTester tester,
    ) async {
      final List<String> files = names(5);

      await pumpDialog(
        tester,
        configPath: writeConfig(exportsOf(files)),
        runner: _WritingTherionRunner(directory: tempDir, outputs: files),
      );

      await tester.tap(buttonFinder);
      await settleFileWork(tester);

      expect(find.text('Open 5 generated files?'), findsNothing);
      expect(openedFiles, files.map(inTemp).toList());
    });

    testWidgets('asks before opening more than 5 files', (
      WidgetTester tester,
    ) async {
      final List<String> files = names(6);

      await pumpDialog(
        tester,
        configPath: writeConfig(exportsOf(files)),
        runner: _WritingTherionRunner(directory: tempDir, outputs: files),
      );

      await tester.tap(buttonFinder);
      await tester.pumpAndSettle();

      expect(find.text('Open 6 generated files?'), findsOneWidget);

      await tester.tap(
        find.byKey(
          const ValueKey<String>('MPRunTherionOpenGeneratedFilesCancel'),
        ),
      );
      await settleFileWork(tester);

      expect(openedFiles, isEmpty);

      await tester.tap(buttonFinder);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(
          const ValueKey<String>('MPRunTherionOpenGeneratedFilesConfirm'),
        ),
      );
      await settleFileWork(tester);

      expect(openedFiles, files.map(inTemp).toList());
    });
  });
}
