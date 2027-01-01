// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

const String _appImageDesktop =
    'packaging/linux/appimage/org.mapiah.mapiah.desktop';
const String _packagesDesktop =
    'packaging/linux/flatpak/org.mapiah.mapiah.desktop';
const String _metainfo = 'packaging/linux/org.mapiah.mapiah.metainfo.xml';
const String _recipe = 'AppImageBuilder.yml';
const String _recipeScript =
    'packaging/linux/appimage/make_multiwindow_recipe.sh';

/// The longest summary Flathub advises.
const int _maxSummaryLength = 35;

/// The menu entries, icons and metainfo file of the Linux packages: step 12
/// of `docs/plans/2026-12-26-platform-changes-work-plan.md`.
void main() {
  List<String> linesOf(String path) => File(path).readAsLinesSync();

  test('the menu entries differ only in their command', () {
    List<String> withoutCommand(String path) =>
        linesOf(path)
            .where((String line) => !line.startsWith('Exec='))
            .toList();

    expect(withoutCommand(_appImageDesktop), withoutCommand(_packagesDesktop));
    expect(
      linesOf(_packagesDesktop),
      contains('Categories=Science;Geoscience;Maps;'),
    );
  });

  test('every package has every size of the icon', () {
    final List<String> sizes = <String>['16', '32', '48', '64', '128', '256'];

    for (final String size in <String>[...sizes, '512']) {
      final String icon = 'm-${size}x$size.png';

      expect(File('assets/icons/$icon').existsSync(), isTrue, reason: icon);

      for (final String path in <String>[
        _recipe,
        'packaging/linux/flatpak/built-locally/org.mapiah.mapiah.yml',
      ]) {
        expect(
          File(path).readAsStringSync(),
          contains('assets/icons/$icon '),
          reason: '$path: $icon',
        );
      }

      expect(
        File('packaging/linux/native/nfpm.yaml').readAsStringSync(),
        contains('src: ./share/icons/hicolor/${size}x$size/apps/'),
      );
    }

    expect(
      File('packaging/linux/native/build_packages.sh').readAsStringSync(),
      contains('for size in ${sizes.join(' ')} 512; do'),
    );
    expect(
      File('linux/my_application.cc').readAsStringSync(),
      contains('{${sizes.join(', ')}}'),
    );
  });

  test('the AppImage has the icon its menu entry names', () {
    final String recipe = File(_recipe).readAsStringSync();

    expect(linesOf(_appImageDesktop), contains('Icon=org.mapiah.mapiah'));
    expect(recipe, contains('\n    icon: org.mapiah.mapiah\n'));
    expect(recipe, isNot(contains('application-vnd.appimage.png')));
  });

  test('the summary is short enough for the software centers', () {
    final Iterable<RegExpMatch> summaries = RegExp(
      '<summary[^>]*>(.*?)</summary>',
    ).allMatches(File(_metainfo).readAsStringSync());

    expect(summaries, hasLength(2));

    for (final RegExpMatch summary in summaries) {
      expect(summary.group(1)!.length, lessThanOrEqualTo(_maxSummaryLength));
    }
  });

  test('the recipe of Mapiah Multiwindow has its own names', () {
    final Directory tempDir = Directory.systemTemp.createTempSync(
      'mapiah_recipe_',
    );

    addTearDown(() => tempDir.deleteSync(recursive: true));
    File(_recipe).copySync(p.join(tempDir.path, _recipe));

    final ProcessResult result = Process.runSync('bash', <String>[
      File(_recipeScript).absolute.path,
    ], workingDirectory: tempDir.path);

    expect(result.exitCode, 0, reason: '${result.stderr}');

    final String recipe = File(
      p.join(tempDir.path, 'AppImageBuilder-multiwindow.yml'),
    ).readAsStringSync();

    expect(recipe, contains('Name=Mapiah Multiwindow'));
    expect(recipe, contains('<name>Mapiah Multiwindow</name>'));
  }, skip: !Platform.isLinux);
}
