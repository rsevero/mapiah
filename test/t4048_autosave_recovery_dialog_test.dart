// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_autosave_recovery.dart';
import 'package:mapiah/src/auxiliary/mp_autosave_recovery_aux.dart';
import 'package:mapiah/src/auxiliary/mp_autosave_store.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/widgets/mp_autosave_recovery_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

/// Auto save backups plan, phase 3 (decisions 7 and 11): the recovery
/// dialog.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();

  late Directory tempDirectory;

  setUp(() {
    locator.appLocalizations = AppLocalizationsEn();
    tempDirectory = Directory.systemTemp.createTempSync('mapiah_t4048_');
  });

  tearDown(() {
    tempDirectory.deleteSync(recursive: true);
  });

  int entryNumber = 0;

  MPAutosaveRecoverableEntry item(
    String originalPath, {
    MPAutosaveEntryKind kind = MPAutosaveEntryKind.th2,
    bool inProject = false,
    int? size,
  }) {
    entryNumber++;

    final File backupFile = File(
      p.join(tempDirectory.path, '$entryNumber.backup'),
    )..writeAsStringSync('backup $entryNumber');

    return MPAutosaveRecoverableEntry(
      entry: MPAutosaveEntry(
        number: entryNumber,
        kind: kind,
        originalPath: originalPath,
        belongsToSessionProject: inProject,
        displayName: originalPath.isEmpty
            ? 'unnamed.th2'
            : p.basename(originalPath),
        encoding: 'UTF-8',
        lineEnding: '\n',
        originalModifiedMS: null,
        originalSize: size,
        backupTimeMS: DateTime(2026, 12, 8, 10, 30).millisecondsSinceEpoch,
      ),
      backupFile: backupFile,
    );
  }

  String writeFile(String name, String content) {
    final File file = File(p.join(tempDirectory.path, name))
      ..createSync(recursive: true)
      ..writeAsStringSync(content);

    return file.path;
  }

  /// Two projects (a and b) and a standalone file; a's .th2 changed on disk.
  Future<MPAutosaveRecoveryModel> twoProjects(WidgetTester tester) async {
    final String rootA = writeFile('a/thconfig', 'encoding UTF-8\n');
    final String rootB = writeFile('b/thconfig', 'encoding UTF-8\n');
    final String th2A = writeFile('a/cave.th2', 'encoding utf-8\n');

    final MPAutosaveRecoveryModel? model = await tester.runAsync(
      () => MPAutosaveRecoveryModel.build(<MPAutosaveRecoverable>[
        MPAutosaveRecoverable(
          sessionDirectory: tempDirectory,
          projectRootPath: rootA,
          entries: <MPAutosaveRecoverableEntry>[
            item(th2A, inProject: true, size: 1),
            item(p.join(tempDirectory.path, 'gone.th2')),
          ],
        ),
        MPAutosaveRecoverable(
          sessionDirectory: tempDirectory,
          projectRootPath: rootB,
          entries: <MPAutosaveRecoverableEntry>[
            item(rootB, kind: MPAutosaveEntryKind.text, inProject: true),
          ],
        ),
      ]),
    );

    return model!;
  }

  /// Pumps an app whose button opens the dialog; the answers land in
  /// [answers].
  Future<void> pumpDialog(
    WidgetTester tester,
    MPAutosaveRecoveryModel model, {
    required List<MPAutosaveRecoveryDecision?> answers,
  }) async {
    tester.view.physicalSize = const Size(1200, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                answers.add(
                  await MPAutosaveRecoveryDialog.show(context, model),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('lists the most recent project\'s files and the files outside '
      'any project, warns about changed and missing files, notes the other '
      'projects, and offers only Recover and Discard', (
    WidgetTester tester,
  ) async {
    final MPAutosaveRecoveryModel model = await twoProjects(tester);
    final List<MPAutosaveRecoveryDecision?> answers =
        <MPAutosaveRecoveryDecision?>[];

    await pumpDialog(tester, model, answers: answers);

    expect(find.text('Recover unsaved work'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('MPAutosaveRecoveryOtherProjects')),
      findsOneWidget,
    );
    expect(find.text('Project ${model.projectRootPath}'), findsOneWidget);
    expect(find.text('Files outside a project'), findsOneWidget);
    expect(find.text('cave.th2'), findsOneWidget);
    expect(find.text('gone.th2'), findsOneWidget);
    expect(find.text('thconfig'), findsNothing, reason: 'the other project');
    expect(
      find.text('The file changed on disk after this backup'),
      findsOneWidget,
    );
    expect(find.text('The file no longer exists'), findsOneWidget);
    expect(find.textContaining('Backup from '), findsNWidgets(2));
    expect(find.byType(DropdownButton<Object>), findsNothing);
    expect(find.byType(TextButton), findsNWidgets(2), reason: 'open, Discard');
    expect(find.byType(ElevatedButton), findsOneWidget);

    /// Escape doesn't close it: there are only two answers.
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Recover unsaved work'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey<String>('MPAutosaveRecoveryRecover')),
    );
    await tester.pumpAndSettle();

    expect(answers, <MPAutosaveRecoveryDecision?>[
      MPAutosaveRecoveryDecision.recover,
    ]);
  });

  testWidgets('Discard asks first', (WidgetTester tester) async {
    final MPAutosaveRecoveryModel model = await twoProjects(tester);
    final List<MPAutosaveRecoveryDecision?> answers =
        <MPAutosaveRecoveryDecision?>[];

    await pumpDialog(tester, model, answers: answers);
    await tester.tap(
      find.byKey(const ValueKey<String>('MPAutosaveRecoveryDiscard')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Discard the unsaved work?'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey<String>('MPAutosaveRecoveryDiscardCancel')),
    );
    await tester.pumpAndSettle();
    expect(answers, isEmpty, reason: 'still asking');
    expect(find.text('Recover unsaved work'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey<String>('MPAutosaveRecoveryDiscard')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('MPAutosaveRecoveryDiscardConfirm')),
    );
    await tester.pumpAndSettle();
    expect(answers, <MPAutosaveRecoveryDecision?>[
      MPAutosaveRecoveryDecision.discard,
    ]);
  });

  testWidgets('says when the project\'s main file is gone', (
    WidgetTester tester,
  ) async {
    final String root = p.join(tempDirectory.path, 'gone', 'thconfig');
    final MPAutosaveRecoveryModel model = (await tester.runAsync(
      () => MPAutosaveRecoveryModel.build(<MPAutosaveRecoverable>[
        MPAutosaveRecoverable(
          sessionDirectory: tempDirectory,
          projectRootPath: root,
          entries: <MPAutosaveRecoverableEntry>[
            item(root, kind: MPAutosaveEntryKind.text, inProject: true),
          ],
        ),
      ]),
    ))!;

    await pumpDialog(tester, model, answers: <MPAutosaveRecoveryDecision?>[]);

    expect(
      find.text(
        'The project\'s main file no longer exists. Its text files will be '
        'saved next to their originals, with a .recovered name.',
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('MPAutosaveRecoveryOtherProjects')),
      findsNothing,
    );
  });

  test('a command-line project other than the recovered one is skipped and '
      'named; the same project is just left open', () {
    final String recovered = THProjectPathResolver.canonicalize(
      p.absolute(p.join(tempDirectory.path, 'a', 'thconfig')),
    );
    final String other = p.join(tempDirectory.path, 'b', 'thconfig');

    expect(
      MPAutosaveRecoveryAux.skippedCommandLineProject(other, recovered),
      THProjectPathResolver.canonicalize(p.absolute(other)),
    );
    expect(
      MPAutosaveRecoveryAux.skippedCommandLineProject(
        p.join(tempDirectory.path, 'a', 'thconfig'),
        recovered,
      ),
      isNull,
    );
  });
}
