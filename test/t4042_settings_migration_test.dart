// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_settings_migration_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:path/path.dart' as p;

/// Single application ID plan (§3 decisions 1 and 2, §5): the Linux
/// settings file moves once from the old application ID's folder to the
/// new one's.
void main() {
  late Directory dataHome;

  setUp(() {
    dataHome = Directory.systemTemp.createTempSync('mapiah_t4042_');
  });

  tearDown(() {
    if (dataHome.existsSync()) {
      dataHome.deleteSync(recursive: true);
    }
  });

  File oldFile() => File(
    p.join(
      dataHome.path,
      mpLegacyApplicationID,
      MPSettingsMigrationAux.linuxSettingsFileName,
    ),
  );

  File newFile() => File(
    p.join(
      dataHome.path,
      mpApplicationID,
      MPSettingsMigrationAux.linuxSettingsFileName,
    ),
  );

  const String oldContent = '{"flutter.Main_LocaleID":"pt"}';
  const String newContent = '{"flutter.Main_LocaleID":"en"}';

  test('mpApplicationID matches APPLICATION_ID in linux/CMakeLists.txt', () {
    final String cmake = File(p.join('linux', 'CMakeLists.txt'))
        .readAsStringSync();
    final RegExpMatch? match = RegExp(r'set\(APPLICATION_ID "([^"]+)"\)')
        .firstMatch(cmake);

    expect(match, isNotNull);
    expect(match!.group(1), mpApplicationID);
    expect(mpApplicationID, 'org.mapiah.mapiah');
    expect(mpLegacyApplicationID, 'io.github.rsevero.mapiah');
  });

  test('the macOS bundle IDs are built on mpApplicationID', () {
    final String appInfo = File(
      p.join('macos', 'Runner', 'Configs', 'AppInfo.xcconfig'),
    ).readAsStringSync();
    final RegExpMatch? match = RegExp(
      r'^PRODUCT_BUNDLE_IDENTIFIER = (\S+)$',
      multiLine: true,
    ).firstMatch(appInfo);

    expect(match, isNotNull);
    expect(match!.group(1), mpApplicationID);

    final String project = File(
      p.join('macos', 'Runner.xcodeproj', 'project.pbxproj'),
    ).readAsStringSync();
    final List<String> projectIDs = RegExp(
      r'PRODUCT_BUNDLE_IDENTIFIER = ([^;]+);',
    ).allMatches(project).map((RegExpMatch m) => m.group(1)!).toList();

    expect(projectIDs, isNotEmpty);

    /// The Mapiah Multiwindow build's configurations have their own bundle
    /// ID, so it installs next to the regular app with its own settings
    /// (`docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md`,
    /// decision 2).
    expect(
      projectIDs,
      everyElement(
        isIn(<String>[
          '$mpApplicationID.RunnerTests',
          '$mpApplicationID.$mpMultiWindowFlavor',
        ]),
      ),
    );
    expect(projectIDs, contains('$mpApplicationID.$mpMultiWindowFlavor'));
  });

  /// GTK sets the X11 window class to the program name with its first
  /// letter in uppercase: `WM_CLASS = "org.mapiah.mapiah",
  /// "Org.mapiah.mapiah"`, checked with `xprop` on 2026-12-08.
  test('the Linux desktop entries match the window mpApplicationID gives', () {
    final String windowClass =
        '${mpApplicationID[0].toUpperCase()}${mpApplicationID.substring(1)}';

    for (final String folder in <String>['flatpak', 'appimage']) {
      final File desktopFile = File(
        p.join('packaging', 'linux', folder, '$mpApplicationID.desktop'),
      );
      final List<String> lines = desktopFile.readAsLinesSync();

      expect(lines, contains('StartupWMClass=$windowClass'), reason: folder);
      expect(lines, contains('Icon=$mpApplicationID'), reason: folder);
    }
  });

  /// Old Flathub installs download these pages from GitHub's `main` branch
  /// to tell their users to move to flatpak.mapiah.org (single application
  /// ID plan, decision 7), so they must stay at this path.
  test('the pages old Flathub installs download are still there', () {
    for (final String localeID in <String>['en', 'fr', 'pt']) {
      final File page = File(
        p.join('assets', 'help', localeID, 'flathub_disabled.md'),
      );

      expect(page.existsSync(), isTrue, reason: localeID);
      expect(
        page.readAsStringSync(),
        contains('flatpak remove $mpLegacyApplicationID'),
        reason: localeID,
      );
    }
  });

  test('copies the old file when only the old file exists, keeping it', () {
    oldFile()
      ..createSync(recursive: true)
      ..writeAsStringSync(oldContent);

    final MPLinuxSettingsMigrationResult result =
        MPSettingsMigrationAux.migrateLinuxSettings(dataHome: dataHome);

    expect(result, MPLinuxSettingsMigrationResult.migrated);
    expect(newFile().readAsStringSync(), oldContent);
    expect(oldFile().readAsStringSync(), oldContent);
    expect(
      Directory(p.join(dataHome.path, mpApplicationID))
          .listSync()
          .map((FileSystemEntity e) => p.basename(e.path)),
      <String>[MPSettingsMigrationAux.linuxSettingsFileName],
    );
  });

  test('leaves both files alone when the new file already exists', () {
    oldFile()
      ..createSync(recursive: true)
      ..writeAsStringSync(oldContent);
    newFile()
      ..createSync(recursive: true)
      ..writeAsStringSync(newContent);

    final MPLinuxSettingsMigrationResult result =
        MPSettingsMigrationAux.migrateLinuxSettings(dataHome: dataHome);

    expect(result, MPLinuxSettingsMigrationResult.alreadyMigrated);
    expect(newFile().readAsStringSync(), newContent);
    expect(oldFile().readAsStringSync(), oldContent);
  });

  test('creates nothing when there is no old file', () {
    final MPLinuxSettingsMigrationResult result =
        MPSettingsMigrationAux.migrateLinuxSettings(dataHome: dataHome);

    expect(result, MPLinuxSettingsMigrationResult.nothingToMigrate);
    expect(dataHome.listSync(), isEmpty);
  });

  test('copies into a new folder that exists but is empty', () {
    oldFile()
      ..createSync(recursive: true)
      ..writeAsStringSync(oldContent);
    Directory(p.join(dataHome.path, mpApplicationID)).createSync();

    final MPLinuxSettingsMigrationResult result =
        MPSettingsMigrationAux.migrateLinuxSettings(dataHome: dataHome);

    expect(result, MPLinuxSettingsMigrationResult.migrated);
    expect(newFile().readAsStringSync(), oldContent);
  });

  test('an unreadable old file fails without an exception or a new file', () {
    /// A folder where the old file should be can't be read as a file, on
    /// every platform.
    Directory(oldFile().path).createSync(recursive: true);

    final MPLinuxSettingsMigrationResult result =
        MPSettingsMigrationAux.migrateLinuxSettings(dataHome: dataHome);

    expect(result, MPLinuxSettingsMigrationResult.failed);
    expect(newFile().existsSync(), isFalse);
  });

  test('a failed write leaves no partial new file', () {
    oldFile()
      ..createSync(recursive: true)
      ..writeAsStringSync(oldContent);

    /// A file where the new folder should be makes the write fail, on every
    /// platform.
    File(p.join(dataHome.path, mpApplicationID)).writeAsStringSync('x');

    final MPLinuxSettingsMigrationResult result =
        MPSettingsMigrationAux.migrateLinuxSettings(dataHome: dataHome);

    expect(result, MPLinuxSettingsMigrationResult.failed);
    expect(newFile().existsSync(), isFalse);
    expect(oldFile().readAsStringSync(), oldContent);
  });

  test('a failed rename removes the temporary file', () {
    oldFile()
      ..createSync(recursive: true)
      ..writeAsStringSync(oldContent);

    /// A non-empty folder where the new file should be makes the rename
    /// fail, on every platform.
    Directory(p.join(newFile().path, 'blocker')).createSync(recursive: true);

    final MPLinuxSettingsMigrationResult result =
        MPSettingsMigrationAux.migrateLinuxSettings(dataHome: dataHome);

    expect(result, MPLinuxSettingsMigrationResult.failed);
    expect(
      File('${newFile().path}${MPSettingsMigrationAux.temporaryFileSuffix}')
          .existsSync(),
      isFalse,
    );
    expect(oldFile().readAsStringSync(), oldContent);
  });
}
