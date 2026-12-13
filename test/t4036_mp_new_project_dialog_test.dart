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

  Future<String> fakeCreate(String where, String name) async {
    created.add(p.join(where, name));

    if (createFailure != null) {
      throw createFailure!;
    }

    return p.join(where, name, '$name.thconfig');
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

  Future<void> typeName(WidgetTester tester, String name) async {
    await tester.enterText(byKey('MPNewProjectDialogName'), name);
    await tester.pump();
  }

  testWidgets('Create is disabled until a valid name is typed', (
    WidgetTester tester,
  ) async {
    await openDialog(tester);

    expect(find.text('New project'), findsOneWidget);
    expect(find.text(location.path), findsOneWidget);
    expect(createEnabled(tester), isFalse);
    expect(byKey('MPNewProjectDialogPreview'), findsNothing);

    await typeName(tester, 'my cave');
    expect(createEnabled(tester), isFalse);
    expect(
      find.text('Use only unaccented letters, digits, "_" and "-".'),
      findsOneWidget,
    );

    await typeName(tester, '-cave');
    expect(find.text('The name can\'t start with "-".'), findsOneWidget);

    await typeName(tester, 'a' * 65);
    expect(find.text('At most 64 characters.'), findsOneWidget);

    await typeName(tester, '   ');
    expect(find.text('Enter a name.'), findsOneWidget);

    await typeName(tester, 'cave');
    expect(createEnabled(tester), isTrue);
    expect(byKey('MPNewProjectDialogPreview'), findsOneWidget);

    for (final String path in MPNewProjectAux.plannedPaths(
      location.path,
      'cave',
    ).skip(1)) {
      expect(find.text(path), findsOneWidget);
    }
  });

  testWidgets('a folder with clashing files or a file can\'t be used', (
    WidgetTester tester,
  ) async {
    Directory(p.join(location.path, 'full')).createSync();
    File(p.join(location.path, 'full', 'full.th')).writeAsStringSync('x');
    File(p.join(location.path, 'full', 'full.th2')).writeAsStringSync('x');
    File(p.join(location.path, 'file')).writeAsStringSync('x');

    await openDialog(tester);

    await typeName(tester, 'full');
    expect(createEnabled(tester), isFalse);
    expect(
      find.text(
        'The folder "full" already exists here and has full.th, full.th2.',
      ),
      findsOneWidget,
    );

    await typeName(tester, 'file');
    expect(createEnabled(tester), isFalse);
    expect(
      find.text('A file with this name already exists here.'),
      findsOneWidget,
    );
  });

  testWidgets('an existing folder with other entries can be used, with a '
      'note', (WidgetTester tester) async {
    Directory(p.join(location.path, 'cave', 'photos'))
        .createSync(recursive: true);
    File(p.join(location.path, 'cave', 'notes.txt')).writeAsStringSync('x');

    await openDialog(tester);
    await typeName(tester, 'cave');

    expect(createEnabled(tester), isTrue);
    expect(
      find.text('The existing folder "cave" will be used.'),
      findsOneWidget,
    );
  });

  testWidgets('Browse uses the picker and updates the location', (
    WidgetTester tester,
  ) async {
    final Directory other = Directory(p.join(location.path, 'other'))
      ..createSync();

    pickerResult = other.path;

    await openDialog(tester);
    await typeName(tester, 'cave');
    await tester.tap(byKey('MPNewProjectDialogBrowse'));
    await tester.pumpAndSettle();

    expect(pickerStarts, <String>[location.path]);
    expect(find.text(other.path), findsOneWidget);
    expect(
      find.text(p.join(other.path, 'cave', 'cave.thconfig')),
      findsOneWidget,
    );
  });

  testWidgets('cancelling Browse keeps the location', (
    WidgetTester tester,
  ) async {
    await openDialog(tester);
    await tester.tap(byKey('MPNewProjectDialogBrowse'));
    await tester.pumpAndSettle();

    expect(find.text(location.path), findsOneWidget);
  });

  testWidgets('Create creates the project and returns its path', (
    WidgetTester tester,
  ) async {
    await openDialog(tester);
    await typeName(tester, ' cave ');
    await tester.tap(byKey('MPNewProjectDialogCreate'));
    await tester.pumpAndSettle();

    expect(created, <String>[p.join(location.path, 'cave')]);
    expect(dialogResult, p.join(location.path, 'cave', 'cave.thconfig'));
    expect(find.byType(MPNewProjectDialogWidget), findsNothing);
  });

  testWidgets('Enter in the name field creates the project', (
    WidgetTester tester,
  ) async {
    await openDialog(tester);
    await typeName(tester, 'cave');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(dialogResult, p.join(location.path, 'cave', 'cave.thconfig'));
  });

  testWidgets('a failure is shown and the dialog stays open', (
    WidgetTester tester,
  ) async {
    createFailure = const MPNewProjectException('/x/cave', 'disk full');

    await openDialog(tester);
    await typeName(tester, 'cave');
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
