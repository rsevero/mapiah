// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_therion_cache.dart';
import 'package:mapiah/src/auxiliary/mp_therion_runner.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

/// A check of the Therion executable that ends after the executable path
/// changed must not put the old path back in the cache, where it would win
/// over the new one on every later run (and made t3600 run the installed
/// Therion instead of its fake one).
void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator locator = MPLocator();

  late Directory tempDirectory;

  /// Writes an executable shell script that answers `--version` with
  /// success after [sleepSeconds].
  String writeExecutable(String name, String sleepSeconds) {
    final File file = File(p.join(tempDirectory.path, name))
      ..writeAsStringSync('#!/bin/sh\nsleep $sleepSeconds\nexit 0\n');

    Process.runSync('chmod', <String>['+x', file.path]);

    return file.path;
  }

  setUpAll(() async {
    await locator.mpSettingsController.initialized;
  });

  setUp(() {
    tempDirectory = Directory.systemTemp.createTempSync('mapiah_t4080_');
    MPTherionRunner.clearSearchedTherionExecutablePathCache();
  });

  tearDown(() {
    locator.mpSettingsController.resetString(
      MPSettingID.Therion_ExecutablePath,
    );
    MPTherionRunner.clearSearchedTherionExecutablePathCache();
    tempDirectory.deleteSync(recursive: true);
  });

  test(
    'a check that ends after the path changed does not cache the old path',
    () async {
      final String slowPath = writeExecutable('slow_therion', '1');
      final String fastPath = writeExecutable('fast_therion', '0');

      locator.mpSettingsController.setString(
        MPSettingID.Therion_ExecutablePath,
        slowPath,
      );

      final Future<bool> staleCheck = MPTherionRunner.isTherionAvailable();

      locator.mpSettingsController.setString(
        MPSettingID.Therion_ExecutablePath,
        fastPath,
      );

      expect(await MPTherionRunner.isTherionAvailable(), isTrue);
      expect(MPTherionCache.cachedSearchedTherionExecutablePath, fastPath);

      await staleCheck;
      // The settings controller's own check of the slow path, started by the
      // first setString, ends at about the same time.
      await Future<void>.delayed(const Duration(milliseconds: 500));

      expect(MPTherionCache.cachedSearchedTherionExecutablePath, fastPath);
    },
    skip: Platform.isWindows ? 'Uses shell scripts as executables' : false,
  );
}
