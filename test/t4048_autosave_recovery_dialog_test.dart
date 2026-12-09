// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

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

  /// Pumps an app whose button opens the dialog; the answer lands in
  /// [answers] and the saved copies in [savedCopies].
  Future<void> pumpDialog(
    WidgetTester tester,
    MPAutosaveRecoveryModel model, {
    required List<MPAutosaveRecoveryDecision> answers,
    List<MPAutosaveRecoveryRow>? savedCopies,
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
                  await MPAutosaveRecoveryDialog.show(
                    context,
                    model,
                    onSaveCopy: (MPAutosaveRecoveryRow row) async {
                      savedCopies?.add(row);

                      return true;
                    },
                  ),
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

  Future<void> chooseAction(
    WidgetTester tester,
    int rowIndex,
    String label,
  ) async {
    await tester.tap(
      find.byKey(ValueKey<String>('MPAutosaveRecoveryAction|$rowIndex')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  testWidgets('groups the files by project, warns about changed and missing '
      'files, and notes that one project is recovered per start', (
    WidgetTester tester,
  ) async {
    final MPAutosaveRecoveryModel model = await twoProjects(tester);
    final List<MPAutosaveRecoveryDecision> answers =
        <MPAutosaveRecoveryDecision>[];

    await pumpDialog(tester, model, answers: answers);

    expect(find.text('Recover unsaved work'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('MPAutosaveRecoveryOneProjectNote')),
      findsOneWidget,
    );
    expect(find.text('Files outside a project'), findsOneWidget);
    expect(find.textContaining('Project '), findsNWidgets(2));
    expect(
      find.text('The file changed on disk after this backup'),
      findsOneWidget,
    );
    expect(find.text('The file no longer exists'), findsOneWidget);
    expect(find.textContaining('Backup from '), findsNWidgets(3));

    /// Rows: 0 = a's .th2, 1 = b's thconfig, 2 = the outside file.
    expect(model.rows[0].action, MPAutosaveRowAction.recover);
    expect(model.rows[1].action, MPAutosaveRowAction.keep);

    await chooseAction(tester, 1, 'Recover');

    expect(model.rows[0].action, MPAutosaveRowAction.keep);
    expect(model.rows[1].action, MPAutosaveRowAction.recover);

    await tester.tap(
      find.byKey(const ValueKey<String>('MPAutosaveRecoveryApply')),
    );
    await tester.pumpAndSettle();

    expect(answers, <MPAutosaveRecoveryDecision>[
      MPAutosaveRecoveryDecision.apply,
    ]);
  });

  testWidgets('Decide later keeps everything; Discard all asks first', (
    WidgetTester tester,
  ) async {
    final MPAutosaveRecoveryModel model = await twoProjects(tester);
    final List<MPAutosaveRecoveryDecision> answers =
        <MPAutosaveRecoveryDecision>[];

    await pumpDialog(tester, model, answers: answers);
    await tester.tap(
      find.byKey(const ValueKey<String>('MPAutosaveRecoveryLater')),
    );
    await tester.pumpAndSettle();
    expect(answers.last, MPAutosaveRecoveryDecision.later);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('MPAutosaveRecoveryDiscardAll')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Discard all unsaved work?'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey<String>('MPAutosaveRecoveryDiscardAllCancel')),
    );
    await tester.pumpAndSettle();
    expect(answers, hasLength(1), reason: 'still asking');
    expect(find.text('Recover unsaved work'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey<String>('MPAutosaveRecoveryDiscardAll')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('MPAutosaveRecoveryDiscardAllConfirm')),
    );
    await tester.pumpAndSettle();
    expect(answers.last, MPAutosaveRecoveryDecision.discardAll);
  });

  testWidgets('a text file of a project whose main file is gone can only be '
      'kept, discarded or saved as a copy; a saved copy leaves the list', (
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
    final List<MPAutosaveRecoveryDecision> answers =
        <MPAutosaveRecoveryDecision>[];
    final List<MPAutosaveRecoveryRow> savedCopies = <MPAutosaveRecoveryRow>[];

    await pumpDialog(tester, model, answers: answers, savedCopies: savedCopies);

    expect(
      find.text(
        'The project\'s main file no longer exists: its text files can only '
        'be saved as a copy',
      ),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey<String>('MPAutosaveRecoveryAction|0')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Recover'), findsNothing);
    expect(find.text('Keep for later'), findsWidgets);
    await tester.tap(find.text('Keep for later').last);
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey<String>('MPAutosaveRecoverySaveCopy|0')),
    );
    await tester.pumpAndSettle();

    expect(savedCopies, hasLength(1));
    expect(model.isEmpty, isTrue);

    /// Nothing left to decide: the dialog closes.
    expect(answers, <MPAutosaveRecoveryDecision>[
      MPAutosaveRecoveryDecision.later,
    ]);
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
