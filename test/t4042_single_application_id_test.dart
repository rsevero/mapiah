// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:path/path.dart' as p;

/// Single application ID plan (§3 decision 1): every platform uses the same
/// application ID. The settings of the old one are tested in `t4220`.
void main() {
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
}
