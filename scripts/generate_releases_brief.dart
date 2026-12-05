#!/usr/bin/env dart
// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:convert';
import 'dart:io';

/// Mapiah needs the releases back to the installed version to show how far
/// behind it is; an older installation still learns of the new version.
const int maxReleasesInSummary = 50;

/// Generates `releases/releases_summary.json` and its asset copy from local
/// git tags.
///
/// - Considers tags that match `vX.Y.Z` (only three numeric components).
/// - Uses the tagger date for annotated tags, otherwise the commit date.
/// - Counts commits between consecutive releases. For the oldest release
///   the count is the number of commits up to that tag.
/// - Keeps only the [maxReleasesInSummary] newest releases, so the file Mapiah
///   downloads at every start doesn't grow forever. Their commit counts are
///   computed before the older releases are left out, so they stay right.

Future<int> main(List<String> args) async {
  try {
    final List<Release> releases = keepLatestReleases(
      await _collectReleases(),
    );
    final List<Map<String, dynamic>> out = <Map<String, dynamic>>[];

    for (final Release r in releases) {
      final Map<String, dynamic> entry = <String, dynamic>{
        'name': r.name,
        'datetime': r.date.toUtc().toIso8601String(),
        'commits': r.commits,
      };

      out.add(entry);
    }

    final String jsonText = const JsonEncoder.withIndent('  ').convert(out);
    final File releaseFile = File('releases/releases_summary.json');
    if (await releaseFile.exists()) {
      await releaseFile.delete();
    }
    await releaseFile.create(recursive: true);
    await releaseFile.writeAsString(jsonText);

    final File assetFile = File('assets/releases/releases_summary.json');
    if (await FileSystemEntity.type(
          assetFile.path,
          followLinks: false,
        ) !=
        FileSystemEntityType.notFound) {
      await assetFile.delete();
    }
    await assetFile.create(recursive: true);
    await assetFile.writeAsString(jsonText);

    stdout.writeln('Wrote ${out.length} releases to ${releaseFile.path}');
    stdout.writeln('Copied release summary to ${assetFile.path}');
    return 0;
  } catch (e, st) {
    stderr.writeln('Error: $e');
    stderr.writeln(st);
    return 2;
  }
}

/// Returns the [maxReleases] newest of [releases], which must be sorted newest
/// first.
List<Release> keepLatestReleases(
  List<Release> releases, {
  int maxReleases = maxReleasesInSummary,
}) {
  if (releases.length <= maxReleases) {
    return releases;
  }

  return releases.sublist(0, maxReleases);
}

class Release {
  Release({
    required this.name,
    required this.date,
    required this.sha,
    required this.commits,
  });

  final String name;
  final DateTime date;
  final String sha;
  int commits;
}

Future<List<Release>> _collectReleases() async {
  final List<String> tagNames = await _gitTagList();
  final RegExp tagPattern = RegExp(r'^v\d+\.\d+\.\d+$');

  final List<Release> releasesRaw = <Release>[];

  for (final String t in tagNames) {
    if (!tagPattern.hasMatch(t)) {
      continue;
    }

    final String? sha = await _gitRevParse(t);
    if ((sha == null) || sha.isEmpty) {
      continue;
    }

    final bool annotated = await _isAnnotatedTag(t);
    DateTime? date;

    if (annotated) {
      final String? tagDate = await _gitForEachRefTaggerDate(t);

      if ((tagDate != null) && tagDate.isNotEmpty) {
        date = DateTime.parse(tagDate);
      }
    }

    if (date == null) {
      final String? commitDate = await _gitCommitDate(sha);

      if ((commitDate != null) && commitDate.isNotEmpty) {
        date = DateTime.parse(commitDate);
      }
    }

    if (date == null) {
      // Skip tags we couldn't determine a date for.
      continue;
    }

    final Release r = Release(name: t, date: date, sha: sha, commits: 0);

    releasesRaw.add(r);
  }

  // Sort by date descending (newest first)
  releasesRaw.sort((Release a, Release b) => b.date.compareTo(a.date));

  // Compute commits between releases
  for (int i = 0; i < releasesRaw.length; i++) {
    final Release current = releasesRaw[i];

    if (i + 1 < releasesRaw.length) {
      final Release previous = releasesRaw[i + 1];
      final int? count = await _gitCountCommitsBetween(
        previous.name,
        current.name,
      );

      current.commits = count ?? 0;
    } else {
      final int? count = await _gitCountCommitsUpTo(current.name);

      current.commits = count ?? 0;
    }
  }

  // Check pubspec.yaml for current version and include it as the
  // most up-to-date release if it's not already represented by a tag.
  final String? pubVersion = await _readPubspecVersion();
  if ((pubVersion != null) && pubVersion.isNotEmpty) {
    final String pubTagName = 'v$pubVersion';
    final bool alreadyPresent = releasesRaw.any(
      (Release r) => r.name == pubTagName,
    );

    if (!alreadyPresent) {
      final String? headSha = await _gitRevParse('HEAD');
      final DateTime nowUtc = DateTime.now().toUtc();

      int commitsSince = 0;
      if (releasesRaw.isNotEmpty) {
        final Release newestTag = releasesRaw[0];
        final int? count = await _gitCountCommitsBetween(
          newestTag.name,
          'HEAD',
        );
        commitsSince = count ?? 0;
      } else {
        final int? count = await _gitCountCommitsUpTo('HEAD');
        commitsSince = count ?? 0;
      }

      final Release pubRelease = Release(
        name: pubTagName,
        date: nowUtc,
        sha: headSha ?? 'HEAD',
        commits: commitsSince,
      );

      // Insert as newest release.
      releasesRaw.insert(0, pubRelease);
    }
  }

  return releasesRaw;
}

Future<String?> _readPubspecVersion() async {
  final File file = File('pubspec.yaml');
  if (!await file.exists()) {
    return null;
  }

  final String content = await file.readAsString();

  // Match a line like: version: 1.2.3+4 or version: "1.2.3"
  final RegExp versionLine = RegExp(r'^\s*version:\s*(.+)', multiLine: true);
  final Iterable<RegExpMatch> matches = versionLine.allMatches(content);
  if (matches.isEmpty) {
    return null;
  }

  final RegExpMatch match = matches.first;
  String raw = match.group(1)!.trim();

  // Remove surrounding quotes if present.
  if ((raw.startsWith('"') && raw.endsWith('"')) ||
      (raw.startsWith("'") && raw.endsWith("'"))) {
    raw = raw.substring(1, raw.length - 1);
  }

  // Drop build metadata (+...) if present.
  final List<String> parts = raw.split('+');
  final String semver = parts.first;

  // Basic sanity check: ensure it looks like X.Y.Z
  final RegExp semverPattern = RegExp(r'^\d+\.\d+\.\d+$');
  if (!semverPattern.hasMatch(semver)) {
    return null;
  }

  return semver;
}

Future<List<String>> _gitTagList() async {
  final ProcessResult result = await Process.run('git', <String>[
    'tag',
    '--list',
  ]);
  if (result.exitCode != 0) {
    throw Exception('git tag failed: ${result.stderr}');
  }

  final String out = (result.stdout as String).toString();
  final List<String> lines = out
      .split('\n')
      .map((String s) => s.trim())
      .where((String s) => s.isNotEmpty)
      .toList();

  return lines;
}

Future<String?> _gitRevParse(String ref) async {
  final ProcessResult result = await Process.run('git', <String>[
    'rev-parse',
    '--verify',
    ref,
  ]);

  if (result.exitCode != 0) {
    return null;
  }

  return (result.stdout as String).toString().trim();
}

Future<bool> _isAnnotatedTag(String tag) async {
  final ProcessResult result = await Process.run('git', <String>[
    'cat-file',
    '-t',
    tag,
  ]);

  if (result.exitCode != 0) {
    return false;
  }

  final String type = (result.stdout as String).toString().trim();

  return type == 'tag';
}

Future<String?> _gitForEachRefTaggerDate(String tag) async {
  final String ref = 'refs/tags/$tag';
  final ProcessResult result = await Process.run('git', <String>[
    'for-each-ref',
    '--format=%(taggerdate:iso8601)',
    ref,
  ]);

  if (result.exitCode != 0) {
    return null;
  }

  final String out = (result.stdout as String).toString().trim();

  if (out.isEmpty) {
    return null;
  }

  return out;
}

Future<String?> _gitCommitDate(String sha) async {
  final ProcessResult result = await Process.run('git', <String>[
    'show',
    '-s',
    '--format=%cI',
    sha,
  ]);
  if (result.exitCode != 0) {
    return null;
  }

  final String out = (result.stdout as String).toString().trim();

  if (out.isEmpty) {
    return null;
  }

  return out;
}

Future<int?> _gitCountCommitsBetween(String olderRef, String newerRef) async {
  final ProcessResult result = await Process.run('git', <String>[
    'rev-list',
    '--count',
    '$olderRef..$newerRef',
  ]);

  if (result.exitCode != 0) {
    return null;
  }

  final String out = (result.stdout as String).toString().trim();

  return int.tryParse(out);
}

Future<int?> _gitCountCommitsUpTo(String ref) async {
  final ProcessResult result = await Process.run('git', <String>[
    'rev-list',
    '--count',
    ref,
  ]);

  if (result.exitCode != 0) {
    return null;
  }

  final String out = (result.stdout as String).toString().trim();

  return int.tryParse(out);
}
