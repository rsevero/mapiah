// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

// Without Flutter imports: scripts/generate_user_guides.dart uses it too.

/// Shows the keyboard shortcuts of a help page as the system in use has them.
///
/// The pages are written with the keys of Linux and Windows (`Ctrl+Shift+Z`).
/// On macOS they are converted (`⇧⌘Z`) when displayed. The Markdown files stay
/// readable as they are, on GitHub and in the PDF guides, as all the marks are
/// HTML comments:
///
/// * `<!-- keys-note -->` and `<!-- /keys-note -->` enclose the note for those
///   who read the file itself, about the keys of macOS. It is taken out when
///   displayed. Only pages with this note are converted: the others explain
///   the keys of macOS by themselves.
/// * `Ctrl+Space<!-- macos: ⌃Space -->` gives the keys of macOS when they
///   aren't the same ones with Command.
final RegExp _keysNote = RegExp(
  r'<!--\s*keys-note\s*-->.*?<!--\s*/keys-note\s*-->\s*',
  dotAll: true,
);

final RegExp _macOSKeys = RegExp(r'([^\s_*(|]+)<!--\s*macos:\s*(.*?)\s*-->');

/// A combination with Ctrl, Alt or Shift: its modifiers and, for a key instead
/// of a mouse gesture, the key. A gesture (`Ctrl+click`) starts with a lower
/// case word, and keeps its `+`.
final RegExp _keys = RegExp(
  r'(?<![A-Za-z0-9+])((?:Ctrl|Alt|Shift)(?:\+(?:Ctrl|Alt|Shift))*)'
  r'(?![A-Za-z0-9])'
  r'(?:\+([A-Z][a-zà-ÿ]*(?![A-Za-z0-9])|F\d+|[^\w\s]))?',
);

/// The modifiers in the order macOS shows them.
const Map<String, String> _macOSModifiers = <String, String>{
  'Alt': '⌥',
  'Shift': '⇧',
  'Ctrl': '⌘',
};

/// Protects the keys given by a `macos:` mark from the conversion.
const String _protected = '\u0000';

/// Whether [markdown] has the note that makes its keys be converted.
bool mpHasHelpKeysNote(String markdown) => _keysNote.hasMatch(markdown);

/// [markdown] with the keys of macOS, when [isMacOS], or the ones written.
String mpHelpForSystem(String markdown, {required bool isMacOS}) {
  if (!mpHasHelpKeysNote(markdown)) {
    return markdown;
  }

  final String withoutNote = markdown.replaceAll(_keysNote, '');

  if (!isMacOS) {
    return withoutNote.replaceAllMapped(
      _macOSKeys,
      (Match match) => match.group(1)!,
    );
  }

  final List<String> given = <String>[];
  final String marked = withoutNote.replaceAllMapped(_macOSKeys, (Match match) {
    given.add(match.group(2)!);

    return _protected;
  });
  final String converted = marked.replaceAllMapped(_keys, (Match match) {
    final List<String> modifiers = match.group(1)!.split('+');

    return <String>[
      for (final MapEntry<String, String> modifier in _macOSModifiers.entries)
        if (modifiers.contains(modifier.key)) modifier.value,
      match.group(2) ?? '',
    ].join();
  });
  int index = 0;

  return converted.replaceAllMapped(_protected, (_) => given[index++]);
}

/// The tables of a page of shortcuts with only the rows whose keys are others
/// on macOS, each under its heading.
String mpMacOSShortcutTables(String markdown) {
  final List<String> original = mpHelpForSystem(
    markdown,
    isMacOS: false,
  ).split('\n');
  final List<String> converted = mpHelpForSystem(
    markdown,
    isMacOS: true,
  ).split('\n');
  final StringBuffer tables = StringBuffer();
  String heading = '';

  for (int line = 0; line < original.length; line++) {
    if (original[line].startsWith('#')) {
      heading = original[line];
    } else if (original[line].startsWith('|') &&
        (original[line] != converted[line])) {
      if (heading.isNotEmpty) {
        final int header = original.indexWhere(
          (String text) => text.startsWith('|'),
          original.lastIndexOf(heading, line),
        );

        tables.writeln('\n#$heading\n');
        tables.writeln(original[header]);
        tables.writeln(original[header + 1]);
        heading = '';
      }
      tables.writeln(converted[line]);
    }
  }

  return tables.toString();
}
