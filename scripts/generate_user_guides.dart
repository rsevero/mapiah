// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

// Generates the release PDF of each language from every help asset.
// Run from the repository root: dart run scripts/generate_user_guides.dart
import 'dart:io';

import 'package:mapiah/src/auxiliary/mp_help_shortcuts.dart';
import 'package:markdown/markdown.dart' as markdown;

const List<String> preferredOrder = <String>[
  'installation.md',
  'installation_fr.md',
  'installation_pt.md',
  'mapiah_home_help.md',
  'th2_file_edit_page_help.md',
  'keyboard_shortcuts_main.md',
  'keyboard_shortcuts_edit.md',
  'mp_settings_page_help.md',
  'run_therion_help.md',
  'telemetry.md',
  'telemetry_consent.md',
  'no_therion_found.md',
  'flathub_disabled.md',
];

/// The pages of shortcuts, whose keys on macOS have a chapter of their own.
const List<String> shortcutPages = <String>[
  'keyboard_shortcuts_main.md',
  'keyboard_shortcuts_edit.md',
];

/// The HTML id of the chapter with the keys of macOS.
const String macOSShortcutsID = 'keyboard_shortcuts_macos';

const Map<String, String> englishTitles = <String, String>{
  'installation.md': 'Installation',
  'mapiah_home_help.md': 'Workspace and projects',
  'th2_file_edit_page_help.md': 'Drawing editor',
  'keyboard_shortcuts_main.md': 'Workspace keyboard shortcuts',
  'keyboard_shortcuts_edit.md': 'Drawing keyboard shortcuts',
  'mp_settings_page_help.md': 'Settings',
  'run_therion_help.md': 'Run Therion',
  'telemetry.md': 'Telemetry',
  'telemetry_consent.md': 'Telemetry consent',
  'no_therion_found.md': 'Therion installation',
  'flathub_disabled.md': 'Flatpak information',
};

const Map<String, String> portugueseTitles = <String, String>{
  'installation_pt.md': 'Instalação',
  'mapiah_home_help.md': 'Espaço de trabalho e projetos',
  'th2_file_edit_page_help.md': 'Editor de desenho',
  'keyboard_shortcuts_main.md': 'Atalhos do espaço de trabalho',
  'keyboard_shortcuts_edit.md': 'Atalhos do editor de desenho',
  'mp_settings_page_help.md': 'Configurações',
  'run_therion_help.md': 'Executar Therion',
  'telemetry.md': 'Telemetria',
  'telemetry_consent.md': 'Consentimento de telemetria',
  'no_therion_found.md': 'Instalação do Therion',
  'flathub_disabled.md': 'Informações sobre Flatpak',
};

const Map<String, String> frenchTitles = <String, String>{
  'installation_fr.md': 'Installation',
  'mapiah_home_help.md': 'Espace de travail et projets',
  'th2_file_edit_page_help.md': 'Éditeur de dessin',
  'keyboard_shortcuts_main.md': "Raccourcis de l'espace de travail",
  'keyboard_shortcuts_edit.md': "Raccourcis de l'éditeur de dessin",
  'mp_settings_page_help.md': 'Réglages',
  'run_therion_help.md': 'Lancer Therion',
  'telemetry.md': 'Télémétrie',
  'telemetry_consent.md': 'Accord pour la télémétrie',
  'no_therion_found.md': 'Installation de Therion',
  'flathub_disabled.md': 'Informations sur Flatpak',
};

/// What the guide of one language needs besides its help pages.
class MPGuideLanguage {
  /// The language code, which is also the folder of its help pages.
  final String code;

  /// The PDF, in the repository root.
  final String fileName;

  /// The installation page, in `auxiliary/install_instructions/`.
  final String installationName;

  final String guideTitle;
  final String contentsTitle;

  /// The title of the chapter with the keys of macOS.
  final String macOSShortcutsTitle;

  /// The chapter title of each page.
  final Map<String, String> titles;

  const MPGuideLanguage({
    required this.code,
    required this.fileName,
    required this.installationName,
    required this.guideTitle,
    required this.contentsTitle,
    required this.macOSShortcutsTitle,
    required this.titles,
  });
}

/// The guides generated, in order. A new language needs only its entry here.
const List<MPGuideLanguage> guideLanguages = <MPGuideLanguage>[
  MPGuideLanguage(
    code: 'en',
    fileName: 'Mapiah-User-Guide-en.pdf',
    installationName: 'installation.md',
    guideTitle: 'User guide',
    contentsTitle: 'Contents',
    macOSShortcutsTitle: 'Keyboard shortcuts on macOS',
    titles: englishTitles,
  ),
  MPGuideLanguage(
    code: 'fr',
    fileName: 'Mapiah-Guide_utilisateur-fr.pdf',
    installationName: 'installation_fr.md',
    guideTitle: "Guide de l'utilisateur",
    contentsTitle: 'Sommaire',
    macOSShortcutsTitle: 'Raccourcis clavier sous macOS',
    titles: frenchTitles,
  ),
  MPGuideLanguage(
    code: 'pt',
    fileName: 'Mapiah-Guia_do_usuario-pt.pdf',
    installationName: 'installation_pt.md',
    guideTitle: 'Guia do usuário',
    contentsTitle: 'Sumário',
    macOSShortcutsTitle: 'Atalhos de teclado no macOS',
    titles: portugueseTitles,
  ),
];

Future<void> main() async {
  final Directory root = Directory.current;

  final File manifest = File('${root.path}/pubspec.yaml');

  final RegExpMatch? versionMatch = RegExp(
    r'^version:\s*(\S+)',
    multiLine: true,
  ).firstMatch(await manifest.readAsString());

  if (versionMatch == null) {
    throw StateError('Could not read the Mapiah version from pubspec.yaml.');
  }

  final String version = versionMatch.group(1)!;

  final String? browser = resolveGuideBrowser(
    Platform.environment,
    isExecutableOnPath,
  );

  if (browser == null) {
    throw StateError(
      'No Chrome or Chromium executable found (tried '
      '${guideBrowserCandidates.join(', ')}). '
      'Set CHROME_BIN to the browser executable.',
    );
  }

  final Directory temporary = await Directory.systemTemp.createTemp(
    'mapiah-guide-',
  );

  try {
    for (final MPGuideLanguage language in guideLanguages) {
      final String html = await buildGuideHtml(root, language, version);

      final File htmlFile = File(
        '${temporary.path}/guide-${language.code}.html',
      );

      await htmlFile.writeAsString(html);

      final File generated = File('${temporary.path}/${language.fileName}');

      final ProcessResult result = await Process.run(browser, <String>[
        '--headless',
        '--no-sandbox',
        '--disable-gpu',
        '--disable-dev-shm-usage',
        '--no-pdf-header-footer',
        '--allow-file-access-from-files',
        '--print-to-pdf=${generated.path}',
        htmlFile.uri.toString(),
      ]);

      if ((result.exitCode != 0) || !await generated.exists()) {
        throw StateError(
          'PDF generation failed for ${language.code}: ${result.stderr}',
        );
      }

      final List<int> signature = await generated.openRead(0, 5).first;

      if (String.fromCharCodes(signature) != '%PDF-') {
        throw StateError(
          'Chrome produced an invalid PDF for ${language.code}.',
        );
      }

      final File destination = File('${root.path}/${language.fileName}');

      await generated.copy(destination.path);
      stdout.writeln('Updated ${destination.path}');
    }
  } finally {
    await temporary.delete(recursive: true);
  }
}

/// Browser executables tried, in order, when CHROME_BIN isn't set.
const List<String> guideBrowserCandidates = <String>[
  'google-chrome',
  'google-chrome-stable',
  'chromium',
  'chromium-browser',
];

/// Returns the browser that prints the guides: CHROME_BIN when set,
/// otherwise the first of [guideBrowserCandidates] that [isOnPath] finds,
/// or null when none is found.
String? resolveGuideBrowser(
  Map<String, String> environment,
  bool Function(String name) isOnPath,
) {
  final String? configured = environment['CHROME_BIN'];

  if ((configured != null) && configured.isNotEmpty) {
    return configured;
  }

  for (final String candidate in guideBrowserCandidates) {
    if (isOnPath(candidate)) {
      return candidate;
    }
  }

  return null;
}

/// Whether an executable named [name] is in one of the PATH directories.
bool isExecutableOnPath(String name) {
  final String path = Platform.environment['PATH'] ?? '';
  final String separator = Platform.isWindows ? ';' : ':';
  final List<String> extensions = Platform.isWindows
      ? <String>['.exe', '.bat', '.cmd']
      : <String>[''];

  for (final String directory in path.split(separator)) {
    if (directory.isEmpty) {
      continue;
    }

    for (final String extension in extensions) {
      if (File('$directory${Platform.pathSeparator}$name$extension')
          .existsSync()) {
        return true;
      }
    }
  }

  return false;
}

/// Converts all Markdown help assets in one language into a printable guide.
Future<String> buildGuideHtml(
  Directory root,
  MPGuideLanguage language,
  String version,
) async {
  final Directory helpDirectory = Directory(
    '${root.path}/assets/help/${language.code}',
  );

  final List<File> files = helpDirectory
      .listSync()
      .whereType<File>()
      .where((File file) => file.path.endsWith('.md'))
      .toList();

  files.add(
    File(
      '${root.path}/auxiliary/install_instructions/${language.installationName}',
    ),
  );

  files.sort((File first, File second) {
    final String firstName = first.uri.pathSegments.last;

    final String secondName = second.uri.pathSegments.last;

    final int firstOrder = preferredOrder.indexOf(firstName);

    final int secondOrder = preferredOrder.indexOf(secondName);

    if ((firstOrder >= 0) && (secondOrder >= 0)) {
      return firstOrder.compareTo(secondOrder);
    }

    if (firstOrder >= 0) {
      return -1;
    }

    if (secondOrder >= 0) {
      return 1;
    }

    return firstName.compareTo(secondName);
  });

  if (files.isEmpty) {
    throw StateError('No Markdown help assets found for ${language.code}.');
  }

  final StringBuffer contents = StringBuffer();

  final StringBuffer chapters = StringBuffer();

  final StringBuffer macOSShortcuts = StringBuffer();

  for (final File file in files) {
    final String name = file.uri.pathSegments.last;

    final String id = name.substring(0, name.length - 3);

    final String title = language.titles[name] ?? id.replaceAll('_', ' ');

    final String source = (await file.readAsString()).replaceAll(
      RegExp(
        r'<!-- SPDX-License-Identifier:.*?-->|<!-- Copyright.*?-->',
        dotAll: true,
      ),
      '',
    );

    if (shortcutPages.contains(name) && mpHasHelpKeysNote(source)) {
      macOSShortcuts
        ..writeln('\n## $title\n')
        ..writeln(mpMacOSShortcutTables(source));
    }

    String body = markdown.markdownToHtml(
      source,
      extensionSet: markdown.ExtensionSet.gitHubWeb,
    );

    // Keep local section links within their source chapter.
    body = body.replaceAllMapped(
      RegExp(r'(id="|href="#)([^"]+)"'),
      (Match match) =>
          '${match.group(1)}$id-${guideHeadingID(match.group(2)!)}"',
    );

    contents.writeln('<li><a href="#$id">${escapeHtml(title)}</a></li>');
    chapters.writeln(
      '<section class="chapter" id="$id"><h1>${escapeHtml(title)}</h1>$body</section>',
    );
  }

  if (macOSShortcuts.isNotEmpty) {
    final String title = escapeHtml(language.macOSShortcutsTitle);
    final String body = markdown.markdownToHtml(
      macOSShortcuts.toString(),
      extensionSet: markdown.ExtensionSet.gitHubFlavored,
    );

    contents.writeln('<li><a href="#$macOSShortcutsID">$title</a></li>');
    chapters.writeln(
      '<section class="chapter" id="$macOSShortcutsID"><h1>$title</h1>$body</section>',
    );
  }

  final String base = root.uri.toString();

  return '''<!doctype html>
<html lang="${language.code}"><head><meta charset="utf-8"><base href="$base">
<title>Mapiah ${language.guideTitle} $version</title>
<style>
@page { size: A4; margin: 18mm 16mm; }
body { font-family: Arial, sans-serif; color: #202936; font-size: 10pt; line-height: 1.45; }
header { margin: 28mm 0 30mm; text-align: center; }
header h1 { font-size: 30pt; color: #174e63; }
header p { font-size: 14pt; }
nav { break-after: page; }
nav li { margin: 5pt 0; }
.chapter { break-before: page; }
h1, h2, h3, h4 { color: #174e63; break-after: avoid; }
h1 { font-size: 20pt; }
h2 { font-size: 15pt; margin-top: 20pt; }
h3 { font-size: 12pt; }
a { color: #126686; }
table { border-collapse: collapse; width: 100%; font-size: 8pt; }
th, td { border: 1px solid #a9bac2; padding: 4pt; text-align: left; overflow-wrap: anywhere; }
th { background: #e8f1f4; }
tr { break-inside: avoid; }
pre { white-space: pre-wrap; overflow-wrap: anywhere; background: #edf3f5; padding: 7pt; }
code { overflow-wrap: anywhere; }
img { max-width: 100%; max-height: 22pt; vertical-align: middle; }
</style></head><body>
<header><h1>Mapiah</h1><p>${language.guideTitle}</p><p>$version</p></header>
<nav><h1>${language.contentsTitle}</h1><ol>$contents</ol></nav>
$chapters
</body></html>''';
}

/// The id `package:markdown` gives to the heading a local link points to: it
/// drops the letters with accents, which the links keep.
String guideHeadingID(String fragment) =>
    Uri.decodeComponent(fragment).replaceAll(RegExp('[^a-z0-9_-]'), '');

/// Escapes chapter titles inserted into HTML text nodes.
String escapeHtml(String text) => text
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');
