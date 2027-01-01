#!/usr/bin/env dart

// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:convert';
import 'dart:io';

/// Script: publish_release_notes.dart
/// Usage, from the repository root:
///   dart --packages=scripts/no_packages.json scripts/publish_release_notes.dart `[--print]` `[tag]`
///
/// Writes the title and the description of the GitHub release of a tag, by
/// default that of the version in `pubspec.yaml`, from the top of the
/// release's changelog file: its heading, the text below it, if any, and the
/// highlights, followed by a link to the whole file. With `--print`, it only
/// shows them, without changing anything on GitHub.
///
/// The release must already exist. The _Mapiah Linux_ workflow runs this
/// script once it has published the AppImage (see `packaging/README.md`).

const String repositoryUrl = 'https://github.com/rsevero/mapiah';
const String printOption = '--print';
const String highlightsLine = '* Highlights:';

Future<void> main(List<String> args) async {
  final bool printOnly = args.contains(printOption);
  final List<String> tags = args
      .where((String arg) => arg != printOption)
      .toList();

  try {
    if ((tags.length > 1) || tags.any((String tag) => tag.startsWith('-'))) {
      throw const FormatException(
        'Usage: publish_release_notes.dart [--print] [tag]',
      );
    }

    final String tag = tags.isEmpty
        ? pubspecTag(await File('pubspec.yaml').readAsString())
        : tags.single;
    final ({String title, String body}) notes = releaseNotes(
      await File(releaseChangelogPath(tag)).readAsString(),
      tag,
    );

    if (printOnly) {
      stdout.writeln('${notes.title}\n\n${notes.body}');

      return;
    }

    exitCode = await _editRelease(tag, notes.title, notes.body);
  } on FormatException catch (error) {
    stderr.writeln(error.message);
    exitCode = 2;
  } on IOException catch (error) {
    stderr.writeln(error);
    exitCode = 2;
  }
}

/// The release tag of the version in [pubspec], the contents of
/// `pubspec.yaml`.
String pubspecTag(String pubspec) {
  final String? version = RegExp(
    r'^version:\s*(\S+)\s*$',
    multiLine: true,
  ).firstMatch(pubspec)?.group(1);

  if (version == null) {
    throw const FormatException('No version in pubspec.yaml.');
  }

  return 'v$version';
}

/// The path of the changelog file of the release of [tag].
String releaseChangelogPath(String tag) =>
    'changelog/CHANGELOG-${_tagVersion(tag)}.md';

/// The title and the description of the GitHub release of [tag], from
/// [changelog], the contents of its changelog file. Throws a
/// [FormatException] when the release isn't ready in it: without its date or
/// its highlights. The release's name and URL are optional.
({String title, String body}) releaseNotes(String changelog, String tag) {
  final String version = _tagVersion(tag);
  final String fileName = releaseChangelogPath(tag);
  final List<String> lines = const LineSplitter().convert(changelog);
  final int headingIndex = lines.indexWhere(
    (String line) => line.startsWith('## '),
  );
  final RegExpMatch? heading = (headingIndex < 0)
      ? null
      : RegExp(
          '^## ${RegExp.escape(version)} - '
          r'\d{4}-\d{2}-\d{2}(?: - (?:The \[([^\]]+)\])?.*)?\s*$',
        ).firstMatch(lines[headingIndex]);

  if (heading == null) {
    throw FormatException(
      '$fileName: the heading must be '
      '"## $version - YYYY-MM-DD", alone or followed by '
      '" - The [Name](URL) release" or " - The [Name] release".',
    );
  }

  final String? name = heading.group(1);
  final int highlightsIndex = lines.indexWhere(
    (String line) => line.startsWith('* '),
    headingIndex,
  );

  if ((highlightsIndex < 0) ||
      (lines[highlightsIndex].trimRight() != highlightsLine)) {
    throw FormatException(
      '$fileName: "$highlightsLine" must be the first section.',
    );
  }

  final int nextSectionIndex = lines.indexWhere(
    (String line) => line.startsWith('* ') || line.startsWith('## '),
    highlightsIndex + 1,
  );
  final int end = (nextSectionIndex < 0) ? lines.length : nextSectionIndex;

  if (!lines
      .sublist(highlightsIndex + 1, end)
      .any((String line) => line.trimLeft().startsWith('* '))) {
    throw FormatException('$fileName: there are no highlights.');
  }

  // The changelog's links to files of the repository are relative to its
  // folder, which the release page isn't in.
  final String top = lines
      .sublist(headingIndex, end)
      .join('\n')
      .trimRight()
      .replaceAll('](../', ']($repositoryUrl/blob/$tag/');

  return (
    title: (name == null) ? 'Mapiah $tag' : 'Mapiah $tag - The $name release',
    body:
        '$top\n\n'
        'The full changelog for version '
        '[$version]($repositoryUrl/blob/$tag/$fileName).\n',
  );
}

/// The version of [tag], a release tag: `vX.Y.Z`.
String _tagVersion(String tag) {
  if (!RegExp(r'^v\d+\.\d+\.\d+$').hasMatch(tag)) {
    throw FormatException('Invalid tag: $tag (must be vX.Y.Z).');
  }

  return tag.substring(1);
}

/// Sets the [title] and the [body] of the GitHub release of [tag], with
/// `gh`, and returns its exit code.
Future<int> _editRelease(String tag, String title, String body) async {
  final Process process = await Process.start('gh', <String>[
    'release',
    'edit',
    tag,
    '--title',
    title,
    '--notes-file',
    '-',
  ]);
  final Future<void> output = stdout.addStream(process.stdout);
  final Future<void> errors = stderr.addStream(process.stderr);

  process.stdin.add(utf8.encode(body));
  await process.stdin.close();
  await Future.wait(<Future<void>>[output, errors]);

  return process.exitCode;
}
