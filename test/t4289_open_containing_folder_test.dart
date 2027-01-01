// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/mp_file_location_aux.dart';
import 'package:mapiah/src/auxiliary/mp_file_manager_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

/// _Open containing folder_
/// (`docs/plans/2027-01-01-project-file-locations.md`), step 2.
void main() {
  late Directory folder;
  late String filePath;
  late List<List<String>> commands;
  late List<Uri> opened;

  setUp(() {
    MPLocator().appLocalizations = AppLocalizationsEn();
    commands = <List<String>>[];
    opened = <Uri>[];

    final Directory temp = Directory.systemTemp.createTempSync('mapiah_t4289_');

    addTearDown(() => THTestAux.deleteTempDirectory(temp));
    folder = Directory(p.join(temp.path, "São João, d'água"))..createSync();
    filePath = p.join(folder.path, 'cave.th');
    File(filePath).writeAsStringSync('survey cave\nendsurvey\n');
  });

  /// A file manager that records what it is asked. Running or starting a
  /// command throws when [isMissing].
  MPFileManagerAux fileManager(
    String operatingSystem, {
    int exitCode = 0,
    bool isMissing = false,
    bool opensFolders = true,
  }) {
    void record(String executable, List<String> arguments) {
      commands.add(<String>[executable, ...arguments]);

      if (isMissing) {
        throw ProcessException(executable, arguments);
      }
    }

    return MPFileManagerAux(
      operatingSystem: operatingSystem,
      run: (String executable, List<String> arguments) async {
        record(executable, arguments);

        return exitCode;
      },
      start: (String executable, List<String> arguments) async =>
          record(executable, arguments),
      openUrl: (Uri uri) async {
        opened.add(uri);

        return opensFolders;
      },
    );
  }

  test(
    'Linux: asks the file manager of the desktop to select the file',
    () async {
      expect(await fileManager('linux').openContainingFolder(filePath), isTrue);

      final List<String> command = commands.single;
      final String uris = command[command.length - 2];

      expect(command.first, 'gdbus');
      expect(command, contains('org.freedesktop.FileManager1.ShowItems'));
      expect(uris, '["${Uri.file(filePath)}"]');
      expect(uris, contains('S%C3%A3o%20Jo%C3%A3o'));
      expect(opened, isEmpty);
    },
  );

  test('macOS and Windows: their own commands', () async {
    expect(await fileManager('macos').openContainingFolder(filePath), isTrue);
    expect(await fileManager('windows').openContainingFolder(filePath), isTrue);

    expect(commands, <List<String>>[
      <String>['open', '-R', filePath],
      <String>['explorer.exe', '/select,', filePath],
    ]);
    expect(opened, isEmpty);
  });

  test('opens the folder when the file can\'t be selected', () async {
    expect(
      await fileManager('linux', exitCode: 1).openContainingFolder(filePath),
      isTrue,
    );

    for (final String system in <String>['linux', 'macos', 'windows']) {
      expect(
        await fileManager(
          system,
          isMissing: true,
        ).openContainingFolder(filePath),
        isTrue,
        reason: system,
      );
    }

    expect(opened, List<Uri>.filled(4, Uri.directory(folder.path)));
  });

  test('a missing file: only opens its folder', () async {
    final String missing = p.join(folder.path, 'gone.th');

    expect(await fileManager('linux').openContainingFolder(missing), isTrue);
    expect(commands, isEmpty);
    expect(opened, <Uri>[Uri.directory(folder.path)]);
  });

  Future<void> pumpItems(WidgetTester tester, String path) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Column(
          children: MPFileLocationAux.menuItems(
            rowId: 'row',
            path: path,
            appLocalizations: AppLocalizationsEn(),
          ),
        ),
      ),
    ),
  );

  testWidgets('the entry says when nothing opens the folder', (
    WidgetTester tester,
  ) async {
    final List<String> messages = <String>[];

    MPDialogAux.showMessage = messages.add;
    MPFileManagerAux.instance = fileManager(
      'linux',
      exitCode: 1,
      opensFolders: false,
    );
    addTearDown(() {
      MPDialogAux.showMessage = MPDialogAux.showSnackBar;
      MPFileManagerAux.instance = const MPFileManagerAux();
    });

    await pumpItems(tester, filePath);
    await tester.tap(find.text('Open containing folder'));
    await tester.pump();

    expect(messages, <String>["The folder couldn't be opened: ${folder.path}"]);
  });

  testWidgets('the entry is disabled without the folder', (
    WidgetTester tester,
  ) async {
    await pumpItems(tester, p.join(folder.path, 'none', 'gone.th'));

    expect(
      tester
          .widget<MenuItemButton>(
            find.byKey(const ValueKey('MPFileLocationOpenFolder|row')),
          )
          .enabled,
      isFalse,
    );
  });
}
