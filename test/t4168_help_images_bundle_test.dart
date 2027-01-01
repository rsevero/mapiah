// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

/// `pubspec.yaml` lists the help images one by one, so an image that is only
/// in the folder isn't in the app, and the help can't show it.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the app bundles every image the help pages use', () async {
    final RegExp imageRegex = RegExp(r'!\[[^\]]*\]\((assets/[^\s)]+)');
    final Set<String> images = <String>{
      for (final FileSystemEntity entity in Directory(
        p.join('assets', 'help'),
      ).listSync(recursive: true))
        if ((entity is File) && (p.extension(entity.path) == '.md'))
          for (final RegExpMatch match in imageRegex.allMatches(
            entity.readAsStringSync(),
          ))
            match.group(1)!,
    };
    final AssetManifest manifest = await AssetManifest.loadFromAssetBundle(
      rootBundle,
    );
    final Set<String> bundledAssets = manifest.listAssets().toSet();

    expect(images, isNotEmpty);
    expect(images.difference(bundledAssets), isEmpty);
  });
}
