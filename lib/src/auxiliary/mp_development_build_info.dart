// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/foundation.dart';

/// What a development (debug or profile) build of Mapiah is made of: the
/// latest release it is based on, its commit and whether the checkout had
/// uncommitted changes. Shown in the _About Mapiah_ dialog, since the
/// `pubspec.yaml` version alone doesn't tell development builds apart.
///
/// A development build runs from its source checkout (`flutter run`), so
/// the information is read from git there, at runtime. Release builds never
/// read it.
class MPDevelopmentBuildInfo {
  /// The latest release tag the commit is based on, such as `v1.5.0`, or
  /// null when git finds none.
  final String? latestRelease;

  /// The abbreviated commit ID.
  final String commitId;

  /// The commit's date and time.
  final DateTime commitDateTime;

  /// Whether the checkout had uncommitted changes.
  final bool hasUncommittedChanges;

  const MPDevelopmentBuildInfo({
    required this.latestRelease,
    required this.commitId,
    required this.commitDateTime,
    required this.hasUncommittedChanges,
  });

  static Future<MPDevelopmentBuildInfo?>? _cached;

  /// The development build information, read from git once, or null in a
  /// release build or when git can't tell (no git, not run from a checkout).
  static Future<MPDevelopmentBuildInfo?> get() {
    if (kReleaseMode) {
      return Future<MPDevelopmentBuildInfo?>.value(null);
    }

    return _cached ??= _readFromGit();
  }

  /// Replaces the information [get] returns, for tests. Null [info] with
  /// [isKnown] false makes [get] read it from git again.
  @visibleForTesting
  static void setForTesting({
    required MPDevelopmentBuildInfo? info,
    required bool isKnown,
  }) {
    _cached = isKnown ? Future<MPDevelopmentBuildInfo?>.value(info) : null;
  }

  static Future<MPDevelopmentBuildInfo?> _readFromGit() async {
    try {
      final ProcessResult logResult = await Process.run('git', <String>[
        'log',
        '-1',
        '--format=%h%n%cI',
      ]);

      if (logResult.exitCode != 0) {
        return null;
      }

      final ProcessResult describeResult = await Process.run('git', <String>[
        'describe',
        '--tags',
        '--abbrev=0',
        '--match',
        'v[0-9]*',
      ]);
      final ProcessResult statusResult = await Process.run('git', <String>[
        'status',
        '--porcelain',
        '--untracked-files=no',
      ]);

      return fromGitOutputs(
        logOutput: logResult.stdout.toString(),
        describeOutput: (describeResult.exitCode == 0)
            ? describeResult.stdout.toString()
            : '',
        statusOutput: (statusResult.exitCode == 0)
            ? statusResult.stdout.toString()
            : '',
      );
    } catch (_) {
      return null;
    }
  }

  /// Builds the information from the outputs of `git log -1
  /// --format=%h%n%cI`, `git describe --tags --abbrev=0` and `git status
  /// --porcelain`. Returns null when [logOutput] can't be parsed.
  @visibleForTesting
  static MPDevelopmentBuildInfo? fromGitOutputs({
    required String logOutput,
    required String describeOutput,
    required String statusOutput,
  }) {
    final List<String> logLines = logOutput.trim().split('\n');

    if (logLines.length < 2) {
      return null;
    }

    final String commitId = logLines[0].trim();
    final DateTime? commitDateTime = DateTime.tryParse(logLines[1].trim());

    if (commitId.isEmpty || (commitDateTime == null)) {
      return null;
    }

    final String latestRelease = describeOutput.trim();

    return MPDevelopmentBuildInfo(
      latestRelease: latestRelease.isEmpty ? null : latestRelease,
      commitId: commitId,
      commitDateTime: commitDateTime,
      hasUncommittedChanges: statusOutput.trim().isNotEmpty,
    );
  }

  /// [commitDateTime] in local time, as `YYYY-MM-DD HH:MM`.
  String get formattedCommitDateTime {
    final DateTime local = commitDateTime.toLocal();
    String twoDigits(int value) => value.toString().padLeft(2, '0');

    return '${local.year}-${twoDigits(local.month)}-${twoDigits(local.day)} '
        '${twoDigits(local.hour)}:${twoDigits(local.minute)}';
  }
}
