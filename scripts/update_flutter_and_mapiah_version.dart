#!/usr/bin/env dart

// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:convert';
import 'dart:io';

/// Script: update_flutter_and_mapiah_version.dart
/// Usage, from the repository root:
///   dart --packages=scripts/no_packages.json scripts/update_flutter_and_mapiah_version.dart
///
/// `--packages=scripts/no_packages.json` runs it without the app's packages,
/// which it doesn't use: `dart run` would first build the native build hooks
/// of the app's dependencies, as cnativeapi's C++ library, which takes about
/// a minute whenever their cache is invalid, as after a change of `PATH`.
/// For the same reason, it runs the scripts it calls without them too: the
/// user guide generator, which uses `package:markdown`, with a copy of the
/// app's package config without the packages that have build hooks.
///
/// Detects the installed Flutter SDK framework version and replaces
/// Flutter SDK version pins in the workflow, CI, and Flatpak files listed
/// below. It also writes the release and its highlights in the Linux metainfo
/// file.

final List<String> targetFiles = [
  '.github/workflows/build-linux.yml',
  '.github/workflows/build-macos.yml',
  '.github/workflows/build-windows.yml',
  '.github/workflows/linux.yml',
  '.github/workflows/macos-tests.yml',
  '.github/workflows/macos.yml',
  '.github/workflows/windows-tests.yml',
  '.github/workflows/windows.yml',
  'codemagic.yaml',
];

/// A package config with no packages: `dart` given it runs a script that
/// imports only `dart:` libraries without building any native build hook.
const String noPackagesConfigPath = 'scripts/no_packages.json';

/// The `dart` arguments that run the release brief generator without the
/// app's packages.
const List<String> releaseBriefGeneratorArguments = <String>[
  '--packages=$noPackagesConfigPath',
  'scripts/generate_releases_brief.dart',
];

/// The app's package config, written by `flutter pub get`.
const String appPackageConfigPath = '.dart_tool/package_config.json';

/// The app's package config without the packages that have build hooks,
/// written next to it so that its relative `rootUri`s stay valid.
const String packageConfigWithoutHooksPath =
    '.dart_tool/package_config_without_hooks.json';

/// The `dart` arguments that run the user guide generator without the
/// packages that have build hooks.
const List<String> userGuideGeneratorArguments = <String>[
  '--packages=$packageConfigWithoutHooksPath',
  'scripts/generate_user_guides.dart',
];

const String flatpakManifestPath =
    'packaging/linux/flatpak/built-locally/org.mapiah.mapiah.yml';
const String metainfoPath = 'packaging/linux/org.mapiah.mapiah.metainfo.xml';
const String releaseConstantsPath = 'lib/src/constants/mp_constants.dart';
const String releaseSummaryPath = 'releases/releases_summary.json';
const String englishGuidePath = 'Mapiah-User-Guide-en.pdf';
const String frenchGuidePath = 'Mapiah-Guide_utilisateur-fr.pdf';
const String portugueseGuidePath = 'Mapiah-Guia_do_usuario-pt.pdf';

Future<int> main(List<String> args) async {
  final String? version = await getFlutterVersion();
  final String? mapiahVersion = await getMapiahVersion();
  final ({String name, String url})? releaseInfo =
      await getChangelogReleaseInfo();

  if (version == null) {
    stderr.writeln('Could not determine Flutter version.');

    return 2;
  }
  if (mapiahVersion == null) {
    stderr.writeln('Could not determine Mapiah version from pubspec.yaml.');

    return 2;
  }
  if (releaseInfo == null) {
    stderr.writeln('Could not read CHANGELOG.md.');

    return 2;
  }

  stdout.writeln('Detected Flutter framework version: $version');
  stdout.writeln('Detected Mapiah version: $mapiahVersion');
  stdout.writeln('Detected release name: "${releaseInfo.name}"');
  stdout.writeln('Detected release URL: "${releaseInfo.url}"');

  final List<String> changedFiles = <String>[];

  for (final path in targetFiles) {
    final File file = File(path);

    if (!await file.exists()) {
      continue;
    }

    final String content = await file.readAsString();
    final String newContent = updateFlutterCiContent(content, version);

    if (newContent != content) {
      await file.writeAsString(newContent);
      changedFiles.add(path);
      stdout.writeln('Updated: $path');
    } else {
      stdout.writeln('No change: $path');
    }
  }

  final bool flatpakManifestUpdated = await updateFlatpakManifest(version);

  if (flatpakManifestUpdated) {
    changedFiles.add(flatpakManifestPath);
    stdout.writeln('Updated: $flatpakManifestPath');
  } else {
    stdout.writeln('No change: $flatpakManifestPath');
  }

  final bool metainfoUpdated = await updateMetainfo(mapiahVersion);

  if (metainfoUpdated) {
    changedFiles.add(metainfoPath);
    stdout.writeln('Updated: $metainfoPath');
  } else {
    stdout.writeln('No change: $metainfoPath');
  }

  final bool constantsUpdated = await updateReleaseConstants(
    releaseName: releaseInfo.name,
    releaseURL: releaseInfo.url,
  );

  if (constantsUpdated) {
    changedFiles.add(releaseConstantsPath);
    stdout.writeln(
      'Updated: $releaseConstantsPath (mpReleaseName, mpReleaseURL)',
    );
  } else {
    stdout.writeln(
      'No change: $releaseConstantsPath (mpReleaseName, mpReleaseURL)',
    );
  }

  final String? releaseSummaryBefore = await readFileIfExists(
    releaseSummaryPath,
  );
  final int releaseBriefExitCode = await runReleaseBriefGenerator();

  if (releaseBriefExitCode != 0) {
    return releaseBriefExitCode;
  }

  final String? releaseSummaryAfter = await readFileIfExists(
    releaseSummaryPath,
  );

  if (releaseSummaryAfter != releaseSummaryBefore) {
    changedFiles.add(releaseSummaryPath);
    stdout.writeln('Updated: $releaseSummaryPath');
  } else {
    stdout.writeln('No change: $releaseSummaryPath');
  }

  final int guideExitCode = await runUserGuideGenerator();

  if (guideExitCode != 0) {
    return guideExitCode;
  }

  changedFiles.addAll(<String>[
    englishGuidePath,
    frenchGuidePath,
    portugueseGuidePath,
  ]);

  stdout.writeln('\nSummary:');
  stdout.writeln('Flutter version: $version');
  stdout.writeln('Mapiah version: $mapiahVersion');
  stdout.writeln('Release name: "${releaseInfo.name}"');
  stdout.writeln('Release URL: "${releaseInfo.url}"');
  stdout.writeln(
    'Files updated: ${changedFiles.isEmpty ? 'none' : changedFiles.join(', ')}',
  );

  return 0;
}

/// Replaces Flutter SDK version pins used by workflow and CI configuration.
String updateFlutterCiContent(String content, String version) {
  final RegExp flutterVersionRegex = RegExp(
    r"""(^\s*flutter-version:\s*)(["\']?)[0-9]+(?:\.[0-9]+)*(["\']?)""",
    multiLine: true,
  );
  final RegExp flutterSimpleRegex = RegExp(
    r"""(^\s*flutter:\s*)(["\']?)[0-9]+(?:\.[0-9]+)*(["\']?)""",
    multiLine: true,
  );
  String newContent = content;

  newContent = newContent.replaceAllMapped(
    flutterVersionRegex,
    (Match match) => '${match[1]}${match[2]}$version${match[3]}',
  );
  newContent = newContent.replaceAllMapped(
    flutterSimpleRegex,
    (Match match) => '${match[1]}${match[2]}$version${match[3]}',
  );

  return newContent;
}

/// Replaces the Flutter Git tag in the local Flatpak build manifest.
String updateFlutterFlatpakManifestContent(String content, String version) {
  final RegExp flutterTagRegex = RegExp(
    r"""(^\s*url:\s*https://github\.com/flutter/flutter\.git\s*\n\s*tag:\s*)(["\']?)[0-9]+(?:\.[0-9]+)*(["\']?)""",
    multiLine: true,
  );

  return content.replaceAllMapped(
    flutterTagRegex,
    (Match match) => '${match[1]}${match[2]}$version${match[3]}',
  );
}

/// Updates the Flutter SDK pin in the local Flatpak build manifest.
Future<bool> updateFlatpakManifest(String version) async {
  final File manifestFile = File(flatpakManifestPath);

  if (!await manifestFile.exists()) {
    stderr.writeln('Could not find $flatpakManifestPath.');

    return false;
  }

  final String content = await manifestFile.readAsString();
  final String newContent = updateFlutterFlatpakManifestContent(
    content,
    version,
  );

  if (newContent == content) {
    return false;
  }

  await manifestFile.writeAsString(newContent);

  return true;
}

/// The date of [version] in [changelog], the contents of `CHANGELOG.md`, as
/// `YYYY-MM-DD`, or null when it has none, as a version not yet released.
String? changelogReleaseDate(String changelog, String version) {
  return RegExp(
    '^## ${RegExp.escape(version)} - ([0-9]{4}-[0-9]{2}-[0-9]{2})(?=\\s|\$)',
    multiLine: true,
  ).firstMatch(changelog)?.group(1);
}

/// The highlights of [changelog], the contents of a release's changelog file,
/// as plain text, without Markdown. Empty without a _Highlights_ section.
List<String> changelogHighlights(String changelog) {
  final List<String> highlights = <String>[];
  bool isInHighlights = false;

  for (final String line in const LineSplitter().convert(changelog)) {
    if (line.startsWith('* ')) {
      isInHighlights = line.startsWith('* Highlights');
    } else if (isInHighlights && line.trimLeft().startsWith('* ')) {
      highlights.add(_withoutMarkdown(line.trimLeft().substring(2).trim()));
    }
  }

  return highlights;
}

/// [text] without Markdown's links, bold, italics and code marks. An
/// underscore inside a word, as in a file name, stays.
String _withoutMarkdown(String text) => text
    .replaceAllMapped(
      RegExp(r'\[([^\]]*)\]\([^)]*\)'),
      (Match match) => match.group(1)!,
    )
    .replaceAll('**', '')
    .replaceAll('`', '')
    .replaceAll(RegExp(r'(?<!\w)_|_(?!\w)'), '');

/// Replaces the releases of [content], a metainfo file, with [version] of
/// [date] and its [highlights]. Software centers show it as the version of
/// the package, with what is new in it.
String updateMetainfoContent(
  String content,
  String version,
  String date, {
  List<String> highlights = const <String>[],
}) {
  const HtmlEscape escape = HtmlEscape(HtmlEscapeMode.element);
  final StringBuffer release = StringBuffer()
    ..writeln('  <releases>')
    ..writeln('    <release version="$version" date="$date">')
    ..writeln(
      '      <url type="details">'
      'https://github.com/rsevero/mapiah/releases/tag/v$version</url>',
    );

  if (highlights.isNotEmpty) {
    release
      ..writeln('      <description>')
      ..writeln('        <ul>');

    for (final String highlight in highlights) {
      release.writeln('          <li>${escape.convert(highlight)}</li>');
    }

    release
      ..writeln('        </ul>')
      ..writeln('      </description>');
  }

  release
    ..writeln('    </release>')
    ..write('  </releases>');

  return content.replaceFirstMapped(
    RegExp(r'^[ \t]*<releases>.*?</releases>', multiLine: true, dotAll: true),
    (Match _) => release.toString(),
  );
}

/// Writes the release [version] and its highlights in the metainfo file, once `CHANGELOG.md` has
/// its date. Returns true if the file was changed.
Future<bool> updateMetainfo(String version) async {
  final String? changelog = await readFileIfExists('CHANGELOG.md');
  final String? content = await readFileIfExists(metainfoPath);

  if ((changelog == null) || (content == null)) {
    stderr.writeln('Could not read CHANGELOG.md or $metainfoPath.');

    return false;
  }

  final String? date = changelogReleaseDate(changelog, version);

  if (date == null) {
    return false;
  }

  final String? releaseChangelog = await readFileIfExists(
    'changelog/CHANGELOG-$version.md',
  );
  final String newContent = updateMetainfoContent(
    content,
    version,
    date,
    highlights: changelogHighlights(releaseChangelog ?? ''),
  );

  if (newContent == content) {
    return false;
  }

  await File(metainfoPath).writeAsString(newContent);

  return true;
}

Future<String?> readFileIfExists(String path) async {
  final File file = File(path);

  if (!await file.exists()) {
    return null;
  }

  return file.readAsString();
}

/// Runs the release brief generator and returns its exit code.
Future<int> runReleaseBriefGenerator() async {
  try {
    final ProcessResult genResult = await Process.run(
      'dart',
      releaseBriefGeneratorArguments,
    );

    final String output = genResult.stdout.toString().trim();

    if (output.isNotEmpty) {
      stdout.writeln(output);
    }

    if (genResult.exitCode != 0) {
      stderr.writeln(
        'scripts/generate_releases_brief.dart failed:\n${genResult.stderr}',
      );

      return genResult.exitCode;
    }

    stdout.writeln('Ran scripts/generate_releases_brief.dart successfully.');

    return 0;
  } catch (e) {
    stderr.writeln('Failed to run scripts/generate_releases_brief.dart: $e');

    return 2;
  }
}

/// Returns [content], a package config, without the packages for which
/// [hasHooks] is true. [hasHooks] is given each package's root, resolved
/// against [configUri], the package config's location.
String packageConfigWithoutHookPackages(
  String content,
  Uri configUri,
  bool Function(Uri packageRoot) hasHooks,
) {
  final Map<String, dynamic> config =
      jsonDecode(content) as Map<String, dynamic>;
  final List<dynamic> packages = config['packages'] as List<dynamic>;

  config['packages'] = packages.where((dynamic package) {
    final String rootUri =
        (package as Map<String, dynamic>)['rootUri'] as String;
    final Uri root = configUri.resolve(
      rootUri.endsWith('/') ? rootUri : '$rootUri/',
    );

    return !hasHooks(root);
  }).toList();

  return '${const JsonEncoder.withIndent('  ').convert(config)}\n';
}

/// Whether the package at [packageRoot] has a build or link hook, which
/// `dart run` builds before running a script whose package config lists it.
bool packageHasHooks(Uri packageRoot) {
  final Uri hookDirectory = packageRoot.resolve('hook/');

  return File.fromUri(hookDirectory.resolve('build.dart')).existsSync() ||
      File.fromUri(hookDirectory.resolve('link.dart')).existsSync();
}

/// Writes [packageConfigWithoutHooksPath] from [appPackageConfigPath].
Future<void> writePackageConfigWithoutHooks() async {
  final File appConfig = File(appPackageConfigPath);
  final String content = await appConfig.readAsString();

  await File(packageConfigWithoutHooksPath).writeAsString(
    packageConfigWithoutHookPackages(
      content,
      appConfig.absolute.uri,
      packageHasHooks,
    ),
  );
}

/// Runs the PDF generator as part of release preparation.
Future<int> runUserGuideGenerator() async {
  try {
    await writePackageConfigWithoutHooks();

    final ProcessResult result = await Process.run(
      'dart',
      userGuideGeneratorArguments,
    );

    if (result.exitCode != 0) {
      stderr.writeln('User guide generation failed:\n${result.stderr}');

      return result.exitCode;
    }

    stdout.write(result.stdout);

    return 0;
  } catch (error) {
    stderr.writeln('Could not generate user guides: $error');

    return 2;
  }
}

Future<String?> getMapiahVersion() async {
  final File pubspec = File('pubspec.yaml');

  if (!await pubspec.exists()) {
    return null;
  }

  final String content = await pubspec.readAsString();
  final RegExpMatch? match = RegExp(
    r'^version:\s*([^\s]+)\s*$',
    multiLine: true,
  ).firstMatch(content);

  return match?.group(1);
}

/// Attempts to get the Flutter framework version. Prefer machine-readable
/// output, fallback to parsing human output.
Future<String?> getFlutterVersion() async {
  try {
    final ProcessResult result = await Process.run('flutter', [
      '--version',
      '--machine',
    ]);

    if (result.exitCode == 0) {
      final String out = result.stdout.toString();
      final dynamic map = json.decode(out);

      if (map is Map && map['frameworkVersion'] is String) {
        return (map['frameworkVersion'] as String).trim();
      }
    }
  } catch (_) {
    // ignore and try fallback
  }

  // Fallback: parse `flutter --version` first line like "Flutter 3.38.7 • channel stable"
  try {
    final ProcessResult result = await Process.run('flutter', ['--version']);

    if (result.exitCode == 0) {
      final String firstLine = result.stdout
          .toString()
          .split('\n')
          .firstWhere((_) => true, orElse: () => '');
      final RegExpMatch? match = RegExp(r"""Flutter\s+([0-9]+(?:\.[0-9]+)+)""")
          .firstMatch(firstLine);

      if (match != null) {
        return match.group(1);
      }
    }
  } catch (_) {
    // give up
  }

  return null;
}

/// Reads the top entry of CHANGELOG.md and extracts the release name
/// (between square brackets) and optional URL (between parentheses) from a
/// line like:
/// `## 0.3.1 - 2026-03-13 - The [Release Name](https://example.com) release`
/// or:
/// `## 0.3.1 - 2026-03-13 - The [Release Name] release`
/// Returns a record with empty strings if no such pattern is found.
Future<({String name, String url})?> getChangelogReleaseInfo() async {
  final File changelog = File('CHANGELOG.md');

  if (!await changelog.exists()) {
    return null;
  }

  final String content = await changelog.readAsString();
  final RegExp sectionRegex = RegExp(r'^## .+$', multiLine: true);
  final RegExpMatch? firstSection = sectionRegex.firstMatch(content);

  if (firstSection == null) {
    return (name: '', url: '');
  }

  final String firstLine = firstSection.group(0)!;
  final RegExpMatch? nameUrlMatch = RegExp(
    r'\[([^\]]+)\]\(((?:[^()]+|\([^()]*\))*)\)',
  ).firstMatch(firstLine);

  if (nameUrlMatch != null) {
    return (name: nameUrlMatch.group(1)!, url: nameUrlMatch.group(2)!);
  }

  final RegExpMatch? nameOnlyMatch = RegExp(r'\[([^\]]+)\]')
      .firstMatch(firstLine);

  if (nameOnlyMatch != null) {
    return (name: nameOnlyMatch.group(1)!, url: '');
  }

  return (name: '', url: '');
}

/// Updates mpReleaseName and mpReleaseURL constants in mp_constants.dart.
/// Returns true if the file was changed.
Future<bool> updateReleaseConstants({
  required String releaseName,
  required String releaseURL,
}) async {
  final File constantsFile = File(releaseConstantsPath);

  if (!await constantsFile.exists()) {
    stderr.writeln('Could not find $releaseConstantsPath.');

    return false;
  }

  final String content = await constantsFile.readAsString();
  String newContent = content;

  newContent = newContent.replaceFirstMapped(
    RegExp(r"(const String mpReleaseName = ')(.*)(';)"),
    (m) => "${m[1]}$releaseName${m[3]}",
  );
  newContent = newContent.replaceFirstMapped(
    RegExp(r"(const String mpReleaseURL =\s*')([^']*)(';)", dotAll: true),
    (m) => "${m[1]}$releaseURL${m[3]}",
  );

  if (newContent == content) {
    return false;
  }

  await constantsFile.writeAsString(newContent);

  return true;
}
