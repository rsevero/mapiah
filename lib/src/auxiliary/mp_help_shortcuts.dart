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
/// * `Ctrl+Space<!-- macos: ⌥Esc -->` gives the keys of a system, `linux`,
///   `macos` or `windows`, when they aren't the ones written, or on macOS the
///   same ones with Command. Several can follow each other.
enum MPHelpSystem { linux, macos, windows }

final RegExp _keysNote = RegExp(
  r'<!--\s*keys-note\s*-->.*?<!--\s*/keys-note\s*-->\s*',
  dotAll: true,
);

final RegExp _systemKeys = RegExp(
  r'([^\s_*(|]+)((?:<!--\s*(?:linux|macos|windows):.*?-->)+)',
);

final RegExp _systemKeysMark = RegExp(
  r'<!--\s*(linux|macos|windows):\s*(.*?)\s*-->',
);

/// A combination with Ctrl, Alt or Shift (Maj in French): its modifiers and, for a key instead
/// of a mouse gesture, the key. A gesture (`Ctrl+click`) starts with a lower
/// case word, and keeps its `+`.
final RegExp _keys = RegExp(
  r'(?<![A-Za-z0-9+])((?:Ctrl|Alt|Shift|Maj)(?:\+(?:Ctrl|Alt|Shift|Maj))*)'
  r'(?![A-Za-z0-9])'
  r'(?:\+([A-Z][a-zà-ÿ]*(?![A-Za-z0-9])|F\d+|\d(?![A-Za-z0-9])|[^\w\s]))?',
);

/// The modifiers in the order macOS shows them.
const Map<String, String> _macOSModifiers = <String, String>{
  'Alt': '⌥',
  'Shift': '⇧',
  'Maj': '⇧',
  'Ctrl': '⌘',
};

/// Protects the keys given by a mark from the conversion.
const String _protected = '\u0000';

/// Whether [markdown] has the note that makes its keys be converted.
bool mpHasHelpKeysNote(String markdown) => _keysNote.hasMatch(markdown);

/// [markdown] with the keys of [system].
String mpHelpForSystem(String markdown, MPHelpSystem system) {
  if (!mpHasHelpKeysNote(markdown)) {
    return markdown;
  }

  final List<String> given = <String>[];
  final String marked = markdown.replaceAll(_keysNote, '').replaceAllMapped(
    _systemKeys,
    (Match match) {
      for (final Match mark in _systemKeysMark.allMatches(match.group(2)!)) {
        if (mark.group(1) == system.name) {
          given.add(mark.group(2)!);

          return _protected;
        }
      }

      return match.group(1)!;
    },
  );
  final String converted = system != MPHelpSystem.macos
      ? marked
      : marked.replaceAllMapped(_keys, (Match match) {
          final List<String> modifiers = match.group(1)!.split('+');

          return <String>[
            for (final MapEntry<String, String> modifier
                in _macOSModifiers.entries)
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
    MPHelpSystem.linux,
  ).split('\n');
  final List<String> converted = mpHelpForSystem(
    markdown,
    MPHelpSystem.macos,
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
