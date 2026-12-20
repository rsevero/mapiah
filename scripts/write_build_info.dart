#!/usr/bin/env dart

// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:convert';
import 'dart:io';

/// Writes `build_info.json`, the git information of a Mapiah build, read by
/// `MPDevelopmentBuildInfo` for the _About Mapiah_ dialog:
///
/// ```json
/// {
///   "commit": "f6277e7e",
///   "branch": "feat_about_dialog_branch",
///   "commitDateTime": "2026-12-18T14:05:09-03:00",
///   "latestRelease": "v1.5.0",
///   "exactReleaseTag": null,
///   "uncommittedChanges": true
/// }
/// ```
///
/// Usage: `dart scripts/write_build_info.dart <output file>`.
///
/// Every native build runs it, at each `flutter run` and `flutter build`:
/// the install step of `linux/CMakeLists.txt` and `windows/CMakeLists.txt`
/// writes `data/build_info.json` next to the executable, and the _Write build
/// information_ build phase of `macos/Runner.xcodeproj` writes
/// `Contents/Resources/build_info.json` in the app.
///
/// The Flatpak's Flutter build runs in the flatpak-builder sandbox, where git
/// can't read the checkout, so the Linux workflow passes the AppImage job's
/// file, written on its runner from the same commit, to the Flatpak job,
/// which puts it at the checkout's root (`/build_info.json`, ignored by git);
/// the manifest installs it over the sandbox's. To build a Flatpak by hand,
/// run `dart scripts/write_build_info.dart build_info.json` first.
///
/// CI builds run it twice. The workflow runs it first, right after checkout,
/// while the checkout is still clean, and sets `MAPIAH_BUILD_INFO_FILE` to
/// the file it wrote. The build's own run then copies that file instead of
/// asking git again: by then the workflow's earlier steps (`flutter test`,
/// `pod install`, Flutter's Xcode project migrations) may have changed
/// tracked files, which made the macOS v1.6.0 release show "With uncommitted
/// changes". See [preWrittenBuildInfo].
///
/// git runs in the checkout that holds this script. Without git, or outside
/// a checkout (as in a Flatpak build), the file is `{}`. It never fails the
/// build: it always exits with 0.
Future<int> main(List<String> args) async {
  if (args.length != 1) {
    stderr.writeln('Usage: dart scripts/write_build_info.dart <output file>');

    return 0;
  }

  final File output = File(args[0]);
  final String? preWritten = preWrittenBuildInfo(
    outputPath: output.path,
    environment: Platform.environment,
  );

  if (preWritten != null) {
    try {
      output.parent.createSync(recursive: true);
      output.writeAsStringSync(preWritten);
    } catch (e) {
      stderr.writeln('write_build_info: could not write ${output.path}: $e');
    }

    return 0;
  }

  Map<String, Object?> info = <String, Object?>{};

  try {
    final Directory checkout = File.fromUri(Platform.script).parent.parent;

    info = await readBuildInfo(checkout.path) ?? <String, Object?>{};
  } catch (e) {
    stderr.writeln('write_build_info: no build information: $e');
  }

  try {
    output.parent.createSync(recursive: true);
    output.writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(info)}\n',
    );
  } catch (e) {
    stderr.writeln('write_build_info: could not write ${output.path}: $e');
  }

  return 0;
}

/// The contents of the build information file the CI workflow wrote before
/// the build, named by `MAPIAH_BUILD_INFO_FILE` in [environment], to be
/// copied to [outputPath]. Null when the variable is not set, when it names
/// [outputPath] itself (the workflow's own first run), or when the file
/// can't be read: the build information then comes from git.
String? preWrittenBuildInfo({
  required String outputPath,
  required Map<String, String> environment,
}) {
  final String preWrittenPath = (environment['MAPIAH_BUILD_INFO_FILE'] ?? '')
      .trim();

  if (preWrittenPath.isEmpty ||
      (File(preWrittenPath).absolute.path == File(outputPath).absolute.path)) {
    return null;
  }

  try {
    return File(preWrittenPath).readAsStringSync();
  } catch (e) {
    stderr.writeln(
      'write_build_info: could not read MAPIAH_BUILD_INFO_FILE '
      '($preWrittenPath), asking git instead: $e',
    );

    return null;
  }
}

/// Runs git in [checkout] and returns the build information, or null when
/// git can't tell.
Future<Map<String, Object?>?> readBuildInfo(String checkout) async {
  Future<String?> git(List<String> arguments) async {
    final ProcessResult result = await Process.run(
      'git',
      arguments,
      workingDirectory: checkout,
    );

    return (result.exitCode == 0) ? result.stdout.toString() : null;
  }

  final String? logOutput = await git(<String>[
    'log',
    '-1',
    '--format=%h%n%cI',
  ]);

  if (logOutput == null) {
    return null;
  }

  return buildInfoFromGitOutputs(
    logOutput: logOutput,
    describeOutput:
        await git(<String>[
          'describe',
          '--tags',
          '--abbrev=0',
          '--match',
          'v[0-9]*',
        ]) ??
        '',
    pointsAtOutput:
        await git(<String>[
          'tag',
          '--points-at',
          'HEAD',
          '--list',
          'v[0-9]*',
        ]) ??
        '',
    statusOutput:
        await git(<String>['status', '--porcelain', '--untracked-files=no']) ??
        '',
    branchOutput:
        await git(<String>['rev-parse', '--abbrev-ref', 'HEAD']) ?? '',
    environment: Platform.environment,
  );
}

/// Builds the information from the outputs of `git log -1 --format=%h%n%cI`,
/// `git describe --tags --abbrev=0`, `git tag --points-at HEAD` and `git
/// status --porcelain`. Returns null when [logOutput] can't be parsed.
///
/// The branch is [branchOutput], from `git rev-parse --abbrev-ref HEAD`. On
/// a detached HEAD, as in CI checkouts, git says `HEAD`, so the branch comes
/// from the CI's [environment] instead: GitHub Actions' `GITHUB_HEAD_REF`
/// (pull requests) or `GITHUB_REF_NAME` (when `GITHUB_REF_TYPE` is
/// `branch`), or Codemagic's `CM_BRANCH`. Null when none of them says.
Map<String, Object?>? buildInfoFromGitOutputs({
  required String logOutput,
  required String describeOutput,
  required String pointsAtOutput,
  required String statusOutput,
  String branchOutput = '',
  Map<String, String> environment = const <String, String>{},
}) {
  final List<String> logLines = logOutput.trim().split('\n');

  if (logLines.length < 2) {
    return null;
  }

  final String commit = logLines[0].trim();
  final String commitDateTime = logLines[1].trim();

  if (commit.isEmpty || (DateTime.tryParse(commitDateTime) == null)) {
    return null;
  }

  final String latestRelease = describeOutput.trim();
  final List<String> exactReleaseTags = pointsAtOutput
      .split('\n')
      .map((String tag) => tag.trim())
      .where((String tag) => tag.isNotEmpty)
      .toList();

  return <String, Object?>{
    'commit': commit,
    'branch': branchName(branchOutput: branchOutput, environment: environment),
    'commitDateTime': commitDateTime,
    'latestRelease': latestRelease.isEmpty ? null : latestRelease,
    'exactReleaseTag': exactReleaseTags.isEmpty ? null : exactReleaseTags.last,
    'uncommittedChanges': statusOutput.trim().isNotEmpty,
  };
}

/// The branch built: see [buildInfoFromGitOutputs].
String? branchName({
  required String branchOutput,
  required Map<String, String> environment,
}) {
  final String gitBranch = branchOutput.trim();

  if (gitBranch.isNotEmpty && (gitBranch != 'HEAD')) {
    return gitBranch;
  }

  final List<String?> candidates = <String?>[
    environment['GITHUB_HEAD_REF'],
    (environment['GITHUB_REF_TYPE'] == 'branch')
        ? environment['GITHUB_REF_NAME']
        : null,
    environment['CM_BRANCH'],
  ];

  for (final String? candidate in candidates) {
    if ((candidate != null) && candidate.trim().isNotEmpty) {
      return candidate.trim();
    }
  }

  return null;
}
