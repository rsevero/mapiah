// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

/// The macOS plugins are Swift packages. Without Flutter's Swift Package
/// Manager integration in the Xcode project, Flutter adds it again on each
/// build, and with a `Podfile` it also runs CocoaPods for nothing.
void main() {
  final Directory schemesDirectory = Directory(
    p.join('macos', 'Runner.xcodeproj', 'xcshareddata', 'xcschemes'),
  );

  String read(List<String> parts) =>
      File(p.joinAll(<String>['macos', ...parts])).readAsStringSync();

  test('the Xcode project uses the Swift package of the plugins', () {
    expect(
      read(<String>['Runner.xcodeproj', 'project.pbxproj']),
      allOf(
        contains('isa = XCLocalSwiftPackageReference;'),
        contains(
          '/* FlutterGeneratedPluginSwiftPackage */ = '
          '{isa = PBXFileReference',
        ),
      ),
    );
  });

  test('every scheme prepares the Flutter framework before building', () {
    final List<File> schemes = schemesDirectory
        .listSync()
        .whereType<File>()
        .where((File file) => file.path.endsWith('.xcscheme'))
        .toList();

    expect(schemes, isNotEmpty);

    for (final File scheme in schemes) {
      expect(
        scheme.readAsStringSync(),
        contains('macos_assemble.sh prepare'),
        reason: scheme.path,
      );
    }
  });

  test('nothing uses CocoaPods', () {
    final List<File> flutterSettings = Directory(p.join('macos', 'Flutter'))
        .listSync()
        .whereType<File>()
        .where((File file) => file.path.endsWith('.xcconfig'))
        .toList();

    expect(File(p.join('macos', 'Podfile')).existsSync(), isFalse);
    expect(flutterSettings, isNotEmpty);

    for (final String content in <String>[
      read(<String>['Runner.xcodeproj', 'project.pbxproj']),
      read(<String>['Runner.xcworkspace', 'contents.xcworkspacedata']),
      for (final File file in flutterSettings) file.readAsStringSync(),
    ]) {
      expect(content, isNot(contains('Pods')));
    }
  });
}
