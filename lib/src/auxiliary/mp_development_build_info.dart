// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:mapiah/src/auxiliary/mp_platform.dart';

/// What a Mapiah build that isn't exactly a release is made of: the latest
/// release it is based on, its commit and branch, and whether the checkout had
/// uncommitted changes. Shown in the _About Mapiah_ dialog, since the
/// `pubspec.yaml` version alone doesn't tell such builds apart.
///
/// The information is written at build time, by
/// `scripts/write_build_info.dart`, to `build_info.json`: in `data/` next to
/// the executable on Linux and Windows, in `Contents/Resources/` of the app
/// on macOS. A build exactly on a release tag, without uncommitted changes,
/// has none to show.
class MPDevelopmentBuildInfo {
  /// The latest release tag the commit is based on, such as `v1.5.0`, or
  /// null when git found none.
  final String? latestRelease;

  /// The abbreviated commit ID.
  final String commitId;

  /// The branch built, or null when the build couldn't tell (a detached
  /// HEAD outside CI).
  final String? branch;

  /// The commit's date and time.
  final DateTime commitDateTime;

  /// Whether the checkout had uncommitted changes when it was built.
  final bool hasUncommittedChanges;

  const MPDevelopmentBuildInfo({
    required this.latestRelease,
    required this.commitId,
    this.branch,
    required this.commitDateTime,
    required this.hasUncommittedChanges,
  });

  static const String buildInfoFileName = 'build_info.json';

  static Future<MPDevelopmentBuildInfo?>? _cached;

  /// The build information, read once from `build_info.json`, or null for a
  /// build exactly on a release tag, or without the file (a web build, a
  /// build made without git).
  static Future<MPDevelopmentBuildInfo?> get() {
    return _cached ??= _readBuildInfoFile();
  }

  /// Replaces the information [get] returns, for tests. Null [info] with
  /// [isKnown] false makes [get] read the file again.
  @visibleForTesting
  static void setForTesting({
    required MPDevelopmentBuildInfo? info,
    required bool isKnown,
  }) {
    _cached = isKnown ? Future<MPDevelopmentBuildInfo?>.value(info) : null;
  }

  /// Where the build put `build_info.json` for [executablePath] on
  /// [operatingSystem] (as in [Platform.operatingSystem]).
  @visibleForTesting
  static String buildInfoFilePath({
    required String executablePath,
    required String operatingSystem,
  }) {
    final String executableDirectory = p.dirname(executablePath);

    if (operatingSystem == 'macos') {
      // Contents/MacOS/Mapiah → Contents/Resources/build_info.json.
      return p.join(
        p.dirname(executableDirectory),
        'Resources',
        buildInfoFileName,
      );
    }

    return p.join(executableDirectory, 'data', buildInfoFileName);
  }

  static Future<MPDevelopmentBuildInfo?> _readBuildInfoFile() async {
    if (kIsWeb) {
      return null;
    }

    try {
      final File file = File(
        buildInfoFilePath(
          executablePath: MPPlatform.resolvedExecutable,
          operatingSystem: MPPlatform.operatingSystem,
        ),
      );

      if (!await file.exists()) {
        return null;
      }

      return fromJson(jsonDecode(await file.readAsString()));
    } catch (_) {
      return null;
    }
  }

  /// Builds the information from the decoded `build_info.json`. Returns null
  /// when it has none, or when the build was exactly on a release tag without
  /// uncommitted changes.
  @visibleForTesting
  static MPDevelopmentBuildInfo? fromJson(Object? json) {
    if (json is! Map<String, Object?>) {
      return null;
    }

    final Object? commitId = json['commit'];
    final Object? branch = json['branch'];
    final Object? rawCommitDateTime = json['commitDateTime'];
    final Object? latestRelease = json['latestRelease'];
    final Object? exactReleaseTag = json['exactReleaseTag'];
    final bool hasUncommittedChanges = json['uncommittedChanges'] == true;

    if ((commitId is! String) ||
        commitId.isEmpty ||
        (rawCommitDateTime is! String)) {
      return null;
    }

    final DateTime? commitDateTime = DateTime.tryParse(rawCommitDateTime);

    if (commitDateTime == null) {
      return null;
    }

    if ((exactReleaseTag is String) &&
        exactReleaseTag.isNotEmpty &&
        !hasUncommittedChanges) {
      return null;
    }

    return MPDevelopmentBuildInfo(
      latestRelease: ((latestRelease is String) && latestRelease.isNotEmpty)
          ? latestRelease
          : null,
      commitId: commitId,
      branch: ((branch is String) && branch.isNotEmpty) ? branch : null,
      commitDateTime: commitDateTime,
      hasUncommittedChanges: hasUncommittedChanges,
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
