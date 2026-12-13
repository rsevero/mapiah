// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_new_project_aux.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/widgets/mp_new_project_dialog_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

/// New project plan (`docs/plans/2026-12-07-new-project.md`), §4.2: the
/// New project dialog.
void main() {
  final MPLocator locator = MPLocator();

  late Directory location;
  late List<String> created;
  late List<String> pickerStarts;
  late String? pickerResult;
  late Object? createFailure;
  late Object? dialogResult;

  setUp(() {
    locator.appLocalizations = AppLocalizationsEn();
    location = Directory.systemTemp.createTempSync('mapiah_new_project_');
    addTearDown(() {
      if (location.existsSync()) {
        location.deleteSync(recursive: true);
      }
    });
    created = <String>[];
    pickerStarts = <String>[];
    pickerResult = null;
    createFailure = null;
    dialogResult = 'not closed';
  });

  Future<String> fakeCreate(String folder) async {
    created.add(folder);

    if (createFailure != null) {
      throw createFailure!;
    }

    return p.join(folder, '${p.basename(folder)}.thconfig');
  }

  Future<String?> fakePicker(String initialDirectory) async {
    pickerStarts.add(initialDirectory);

    return pickerResult;
  }

  Future<void> openDialog(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: Builder(
            builder: (BuildContext context) => TextButton(
              onPressed: () async {
                dialogResult = await MPNewProjectDialogWidget.show(
                  context,
                  initialLocation: location.path,
                  pickDirectory: fakePicker,
                  createProject: fakeCreate,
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
      tester.widget<ElevatedButton>(byKey('MPNewProjectDialogCreate')).enabled;

  /// Chooses [folder] through Browse, with the fake picker.
  Future<void> browseTo(WidgetTester tester, String folder) async {
    pickerResult = folder;
    await tester.tap(byKey('MPNewProjectDialogBrowse'));
    await tester.pumpAndSettle();
  }

  Future<void> openCreateFolder(WidgetTester tester) async {
    await tester.tap(byKey('MPNewProjectDialogCreateFolder'));
    await tester.pumpAndSettle();
  }

  Future<void> typeFolderName(WidgetTester tester, String name) async {
    await tester.enterText(byKey('MPNewProjectCreateFolderName'), name);
    await tester.pump();
  }

  bool createFolderEnabled(WidgetTester tester) => tester
      .widget<ElevatedButton>(byKey('MPNewProjectCreateFolderCreate'))
      .enabled;

  testWidgets('starts with no folder chosen and Create disabled', (
    WidgetTester tester,
  ) async {
    await openDialog(tester);

    expect(find.text('New project'), findsOneWidget);
    expect(
      find.text(
        'No folder chosen. Choose one with Browse... or Create folder.',
      ),
      findsOneWidget,
    );
    expect(byKey('MPNewProjectDialogCreateFolder'), findsOneWidget);
    expect(createEnabled(tester), isFalse);
    expect(byKey('MPNewProjectDialogName'), findsNothing);
    expect(byKey('MPNewProjectDialogPreview'), findsNothing);
  });

  testWidgets('Browse chooses the project folder, which names the project', (
    WidgetTester tester,
  ) async {
    final String folder = p.join(location.path, 'cave');

    Directory(folder).createSync();

    await openDialog(tester);
    await browseTo(tester, folder);

    expect(pickerStarts, <String>[location.path]);
    expect(find.text(folder), findsOneWidget);
    expect(tester.widget<Text>(byKey('MPNewProjectDialogName')).data, 'cave');
    expect(createEnabled(tester), isTrue);

    for (final String path in MPNewProjectAux.plannedPaths(folder)) {
      expect(find.text(path), findsOneWidget);
    }

    await browseTo(tester, location.path);
    expect(pickerStarts.last, folder);
  });

  testWidgets('a folder whose name isn\'t a valid project name can\'t be '
      'used', (WidgetTester tester) async {
    final String folder = p.join(location.path, 'my cave');

    Directory(folder).createSync();

    await openDialog(tester);
    await browseTo(tester, folder);

    expect(createEnabled(tester), isFalse);
    expect(
      find.text('Use only unaccented letters, digits, "_" and "-".'),
      findsOneWidget,
    );
    expect(byKey('MPNewProjectDialogPreview'), findsNothing);
  });

  testWidgets('a folder with clashing entries can\'t be used, one with other '
      'entries can', (WidgetTester tester) async {
    final String full = p.join(location.path, 'full');
    final String others = p.join(location.path, 'others');

    Directory(full).createSync();
    File(p.join(full, 'full.th')).writeAsStringSync('x');
    File(p.join(full, 'full.th2')).writeAsStringSync('x');
    Directory(p.join(others, 'photos')).createSync(recursive: true);
    File(p.join(others, 'notes.txt')).writeAsStringSync('x');

    await openDialog(tester);

    await browseTo(tester, full);
    expect(createEnabled(tester), isFalse);
    expect(
      find.text('The folder already has full.th, full.th2.'),
      findsOneWidget,
    );

    await browseTo(tester, others);
    expect(createEnabled(tester), isTrue);
    expect(byKey('MPNewProjectDialogProblem'), findsNothing);
  });

  testWidgets('a folder that no longer exists can\'t be used', (
    WidgetTester tester,
  ) async {
    await openDialog(tester);
    await browseTo(tester, p.join(location.path, 'gone'));

    expect(createEnabled(tester), isFalse);
    expect(find.text('The folder doesn\'t exist.'), findsOneWidget);
  });

  testWidgets('cancelling Browse keeps the chosen folder', (
    WidgetTester tester,
  ) async {
    final String folder = p.join(location.path, 'cave');

    Directory(folder).createSync();

    await openDialog(tester);
    await browseTo(tester, folder);
    await browseTo(tester, '');

    expect(find.text(folder), findsOneWidget);
  });

  testWidgets('Create folder creates the folder in the start folder and '
      'chooses it', (WidgetTester tester) async {
    await openDialog(tester);
    await openCreateFolder(tester);

    expect(find.text('Inside ${location.path}'), findsOneWidget);
    expect(
      find.text('The folder\'s name is also the project\'s name.'),
      findsOneWidget,
    );
    expect(createFolderEnabled(tester), isFalse);

    await typeFolderName(tester, 'my cave');
    expect(createFolderEnabled(tester), isFalse);
    expect(
      find.text('Use only unaccented letters, digits, "_" and "-".'),
      findsOneWidget,
    );

    await typeFolderName(tester, ' cave ');
    expect(createFolderEnabled(tester), isTrue);
    await tester.tap(byKey('MPNewProjectCreateFolderCreate'));
    await tester.pumpAndSettle();

    final String folder = p.join(location.path, 'cave');

    expect(Directory(folder).existsSync(), isTrue);
    expect(byKey('MPNewProjectCreateFolderName'), findsNothing);
    expect(find.text(folder), findsOneWidget);
    expect(createEnabled(tester), isTrue);
  });

  testWidgets('Create folder makes the folder inside the chosen one', (
    WidgetTester tester,
  ) async {
    final String parent = p.join(location.path, 'caves');

    Directory(parent).createSync();

    await openDialog(tester);
    await browseTo(tester, parent);
    await openCreateFolder(tester);

    expect(find.text('Inside $parent'), findsOneWidget);

    await typeFolderName(tester, 'cave');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(Directory(p.join(parent, 'cave')).existsSync(), isTrue);
    expect(find.text(p.join(parent, 'cave')), findsOneWidget);
  });

  testWidgets('Create folder refuses a name already taken', (
    WidgetTester tester,
  ) async {
    File(p.join(location.path, 'cave')).writeAsStringSync('mine');

    await openDialog(tester);
    await openCreateFolder(tester);
    await typeFolderName(tester, 'cave');

    expect(createFolderEnabled(tester), isFalse);
    expect(
      find.text('A file or folder with this name already exists here.'),
      findsOneWidget,
    );
  });

  testWidgets('cancelling Create folder creates and chooses nothing', (
    WidgetTester tester,
  ) async {
    await openDialog(tester);
    await openCreateFolder(tester);
    await typeFolderName(tester, 'cave');
    await tester.tap(byKey('MPNewProjectCreateFolderCancel'));
    await tester.pumpAndSettle();

    expect(Directory(p.join(location.path, 'cave')).existsSync(), isFalse);
    expect(byKey('MPNewProjectDialogName'), findsNothing);
    expect(createEnabled(tester), isFalse);
  });

  testWidgets('Create creates the project in the chosen folder and returns '
      'its path', (WidgetTester tester) async {
    final String folder = p.join(location.path, 'cave');

    Directory(folder).createSync();

    await openDialog(tester);
    await browseTo(tester, folder);
    await tester.tap(byKey('MPNewProjectDialogCreate'));
    await tester.pumpAndSettle();

    expect(created, <String>[folder]);
    expect(dialogResult, p.join(folder, 'cave.thconfig'));
    expect(find.byType(MPNewProjectDialogWidget), findsNothing);
  });

  testWidgets('a failure is shown and the dialog stays open', (
    WidgetTester tester,
  ) async {
    final String folder = p.join(location.path, 'cave');

    Directory(folder).createSync();
    createFailure = const MPNewProjectException('/x/cave', 'disk full');

    await openDialog(tester);
    await browseTo(tester, folder);
    await tester.tap(byKey('MPNewProjectDialogCreate'));
    await tester.pumpAndSettle();

    expect(find.byType(MPNewProjectDialogWidget), findsOneWidget);
    expect(
      find.text('Couldn\'t create the project: /x/cave: disk full'),
      findsOneWidget,
    );
    expect(dialogResult, 'not closed');
  });

  testWidgets('Cancel and Escape return null', (WidgetTester tester) async {
    await openDialog(tester);
    await tester.tap(byKey('MPNewProjectDialogCancel'));
    await tester.pumpAndSettle();

    expect(dialogResult, isNull);
    expect(created, isEmpty);

    dialogResult = 'not closed';
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(dialogResult, isNull);
  });
}
