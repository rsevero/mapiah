// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

/// Helper process for `t4044_autosave_store_test.dart`: takes an exclusive
/// lock on the file given as its only argument, as a running Mapiah does on
/// its session's `session.lock`, prints `locked` and waits until it is
/// killed, which simulates a crash. Uses only `dart:io`, so it runs with the
/// bare `dart` executable. A second process is needed because on Linux and
/// macOS a lock never conflicts with another lock from the same process.
Future<void> main(List<String> arguments) async {
  final RandomAccessFile lockHandle = await File(arguments.single)
      .open(mode: FileMode.append);

  await lockHandle.lock(FileLock.exclusive);
  stdout.writeln('locked');
  await stdout.flush();

  /// Keeps the process, and so the lock, alive until it is killed.
  await stdin.drain<void>();
  await Future<void>.delayed(const Duration(days: 1));
}
