// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/th_project_unincluded_files_aux.dart';
import 'package:mapiah/src/controllers/th_project_unincluded_files_controller.dart';

/// The platform the tests run as, on every computer, unless they choose
/// another one: Flutter's own default is Android, which Mapiah doesn't support
/// and whose widgets have other sizes, keys and menus.
///
/// It is Linux, or the platform in the environment variable
/// [mpTestPlatformVariable].
final TargetPlatform mpTestDefaultPlatform = mpTestPlatformNamed(
  Platform.environment[mpTestPlatformVariable],
);

/// `linux`, `macos` or `windows`.
const String mpTestPlatformVariable = 'MAPIAH_TEST_PLATFORM';

/// The platform called [name] in [mpTestPlatformVariable]: Linux when it is
/// unset or empty. Any other name is an error, so a misspelled one doesn't
/// run the tests as Linux unnoticed.
TargetPlatform mpTestPlatformNamed(String? name) => switch (name) {
  null || '' || 'linux' => TargetPlatform.linux,
  'macos' => TargetPlatform.macOS,
  'windows' => TargetPlatform.windows,
  _ => throw ArgumentError.value(
    name,
    mpTestPlatformVariable,
    'Expected linux, macos or windows',
  ),
};

/// Flutter fails a widget test that ends with the platform changed, and checks
/// it before any `tearDown`. So [mpTestDefaultPlatform] is unset right before
/// that check, which still finds any other platform a test forgot to reset.
class _MPTestBinding extends AutomatedTestWidgetsFlutterBinding {
  @override
  void postTest() {
    if (debugDefaultTargetPlatformOverride == mpTestDefaultPlatform) {
      debugDefaultTargetPlatformOverride = null;
    }

    super.postTest();
  }
}

/// Runs before every test file, and before every shard of
/// `scripts/test_fast.sh`, which are test files too.
///
/// Opening a project scans its folder for the files the project doesn't
/// include. The app scans in another isolate, which can still be listing a
/// test's temporary folder when the test ends and deletes it: Linux allows
/// it, but Windows refuses to delete a folder that is still open, and the
/// test fails there. In the tests the scan runs in one synchronous call in
/// the test's own isolate, so no test code, tear-downs included, runs
/// while it lists a folder.
///
/// The tests run as [mpTestDefaultPlatform].
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  THProjectUnincludedFilesControllerBase.defaultScanner = (
    String rootFolder,
  ) async => THProjectUnincludedFilesAux.scanSync(rootFolder);

  _MPTestBinding();
  setUp(() => debugDefaultTargetPlatformOverride = mpTestDefaultPlatform);
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  await testMain();
}
