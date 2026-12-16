// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:mapiah/src/auxiliary/th_project_unincluded_files_aux.dart';
import 'package:mapiah/src/controllers/th_project_unincluded_files_controller.dart';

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
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  THProjectUnincludedFilesControllerBase.defaultScanner = (
    String rootFolder,
  ) async => THProjectUnincludedFilesAux.scanSync(rootFolder);

  await testMain();
}
