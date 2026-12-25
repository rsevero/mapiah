// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_new_project_file_aux.dart';
import 'package:mapiah/src/controllers/th_project_new_file_aux.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/widgets/mp_new_project_file_dialog_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

/// New files inside a project (`docs/plans/2026-12-11-new-files-in-project.md`),
/// §4.4: the New file dialog.
void main() {
  final MPLocator locator = MPLocator();

  late Directory folder;
  late List<({String path, String content})> created;
  late List<String> pickerStarts;
  late String? pickerResult;
  late THProjectAddFileResult createResult;
  late Set<String> included;
  late Set<String> takenScrapIDs;
  late bool hasPlace;
  late Object? dialogResult;

  setUp(() {
    locator.appLocalizations = AppLocalizationsEn();
    folder = Directory.systemTemp.createTempSync('mapiah_new_file_');
    addTearDown(() {
      if (folder.existsSync()) {
        folder.deleteSync(recursive: true);
      }
    });
    created = <({String path, String content})>[];
    pickerStarts = <String>[];
    pickerResult = null;
    createResult = const THProjectAddFileResult(THProjectAddFileStatus.added);
    included = <String>{};
    takenScrapIDs = <String>{};
    hasPlace = true;
    dialogResult = 'not closed';
  });

  THProjectIncludePlan? fakePlan(String newFilePath) {
    if (!hasPlace) {
      return null;
    }

    final String line = '  input ${p.relative(newFilePath, from: folder.path)}';

    return THProjectIncludePlan(
      includingFilePath: p.join(folder.path, 'cave.th'),
      line: line,
      lineNumber: 5,
      newContent: '$line\n',
      includedCanonicalPaths: included,
      takenScrapIDs: takenScrapIDs,
    );
  }

  Future<THProjectAddFileResult> fakeCreate(String path, String content) async {
    created.add((path: path, content: content));

    return createResult;
  }

  Future<String?> fakePicker(String initialDirectory) async {
    pickerStarts.add(initialDirectory);

    return pickerResult;
  }

  Future<void> openDialog(
    WidgetTester tester, {
    MPNewProjectFileType type = MPNewProjectFileType.th2,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: Builder(
            builder: (BuildContext context) => TextButton(
              onPressed: () async {
                dialogResult = await MPNewProjectFileDialogWidget.show(
                  context,
                  type: type,
                  initialFolder: folder.path,
                  pickDirectory: fakePicker,
                  planFor: fakePlan,
                  createFile: fakeCreate,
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

  Finder byKey(String key) => find.byKey(ValueKey<String>(key));

  bool createEnabled(WidgetTester tester) =>
      tester
          .widget<ElevatedButton>(byKey('MPNewProjectFileDialogCreate'))
          .onPressed !=
      null;

  Future<void> typeName(WidgetTester tester, String name) async {
    await tester.enterText(byKey('MPNewProjectFileDialogName'), name);
    await tester.pumpAndSettle();
  }

  testWidgets('title, preview and Create for a valid name', (
    WidgetTester tester,
  ) async {
    await openDialog(tester);

    expect(find.text('New .th2 file'), findsOneWidget);
    expect(createEnabled(tester), isFalse);

    await typeName(tester, 'north');

    expect(createEnabled(tester), isTrue);
    expect(find.text(p.join(folder.path, 'north.th2')), findsOneWidget);
    expect(find.text('Its scrap: north-s1'), findsOneWidget);
    expect(
      find.text('Adds "  input north.th2" to cave.th, on line 5.'),
      findsOneWidget,
    );

    await tester.tap(byKey('MPNewProjectFileDialogCreate'));
    await tester.pumpAndSettle();

    expect(created.single.path, p.join(folder.path, 'north.th2'));
    expect(
      created.single.content,
      'encoding UTF-8\nscrap north-s1\nendscrap north-s1\n',
    );
    expect(dialogResult, p.join(folder.path, 'north.th2'));
  });

  testWidgets('a taken scrap id gives the next free one; Create stays on', (
    WidgetTester tester,
  ) async {
    takenScrapIDs = <String>{'north-s1'};
    await openDialog(tester);
    await typeName(tester, 'north');

    expect(find.text('Its scrap: north-s2'), findsOneWidget);
    expect(createEnabled(tester), isTrue);
  });

  testWidgets('a .th file shows no scrap', (WidgetTester tester) async {
    await openDialog(tester, type: MPNewProjectFileType.th);
    await typeName(tester, 'north');

    expect(find.text('New .th file'), findsOneWidget);
    expect(find.textContaining('Its scrap'), findsNothing);
    expect(find.text(p.join(folder.path, 'north.th')), findsOneWidget);
  });

  testWidgets('problems disable Create, with their message', (
    WidgetTester tester,
  ) async {
    File(p.join(folder.path, 'old.th2')).writeAsStringSync('');
    included = <String>{p.join(folder.path, 'gone.th2')};
    await openDialog(tester);

    await typeName(tester, 'my cave');
    expect(createEnabled(tester), isFalse);
    expect(
      find.text('Use only unaccented letters, digits, "_" and "-".'),
      findsOneWidget,
    );

    await typeName(tester, 'old');
    expect(createEnabled(tester), isFalse);
    expect(
      find.text('A file or folder with this name already exists here.'),
      findsOneWidget,
    );

    await typeName(tester, 'gone');
    expect(createEnabled(tester), isFalse);
    expect(find.text('This file is already included here.'), findsOneWidget);

    hasPlace = false;
    await typeName(tester, 'other');
    expect(createEnabled(tester), isFalse);
    expect(
      find.text("There's no place for the include line here."),
      findsOneWidget,
    );
  });

  testWidgets('Browse changes the folder and the preview', (
    WidgetTester tester,
  ) async {
    final Directory sub = Directory(p.join(folder.path, 'sub'))..createSync();
    pickerResult = sub.path;
    await openDialog(tester);
    await typeName(tester, 'north');
    await tester.tap(byKey('MPNewProjectFileDialogBrowse'));
    await tester.pumpAndSettle();

    expect(pickerStarts, <String>[folder.path]);
    expect(find.text(p.join(sub.path, 'north.th2')), findsOneWidget);
  });

  testWidgets('a failure is shown and the dialog stays open', (
    WidgetTester tester,
  ) async {
    createResult = const THProjectAddFileResult(
      THProjectAddFileStatus.failed,
      message: 'disk full',
    );
    await openDialog(tester);
    await typeName(tester, 'north');
    await tester.tap(byKey('MPNewProjectFileDialogCreate'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't create the file: disk full"), findsOneWidget);
    expect(dialogResult, 'not closed');
  });

  testWidgets('Cancel closes with null and creates nothing', (
    WidgetTester tester,
  ) async {
    await openDialog(tester);
    await typeName(tester, 'north');
    await tester.tap(byKey('MPNewProjectFileDialogCancel'));
    await tester.pumpAndSettle();

    expect(dialogResult, isNull);
    expect(created, isEmpty);
  });
}
