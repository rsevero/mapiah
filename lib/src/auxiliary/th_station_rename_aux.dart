// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/elements/th_station_index/th_station_reference.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_rename_plan.dart';
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';

/// Plans renaming a station: the new text of each reference
/// `THStationReferencesAux.findAll` found, the checks of the new name, and
/// whether it already belongs to another station. See
/// `docs/plans/2026-12-16-rename-station.md`, step 2.
class THStationRenameAux {
  const THStationRenameAux._();

  static const String _surveySeparator = '@';

  static const String _quote = '"';

  /// Characters Therion accepts anywhere in a station name, as its
  /// `th_is_extkeyword` does: letters, digits, `_`, `-` and `/`.
  static final RegExp _firstCharacter = RegExp(r'[A-Za-z0-9_/\-]');

  /// Characters Therion accepts after the first one: also `'`, `*`, `+`,
  /// `,` and `.`.
  static final RegExp _laterCharacter = RegExp(r"[A-Za-z0-9_/\-'*+,.]");

  /// Splay ends, which aren't station names.
  static const Set<String> _anonymousStations = <String>{'.', '-', '..', '...'};

  /// Whether Therion accepts [name] as a station's name, without a survey.
  static bool isValidName(String name) {
    if (name.isEmpty || _anonymousStations.contains(name)) {
      return false;
    }

    for (int index = 0; index < name.length; index++) {
      final RegExp allowed = (index == 0) ? _firstCharacter : _laterCharacter;

      if (!allowed.hasMatch(name[index])) {
        return false;
      }
    }

    return true;
  }

  /// The name of the station whose full name is [fullName], without its
  /// surveys: `1` for `1@cave.main`.
  static String nameOf(String fullName) {
    final int separator = fullName.indexOf(_surveySeparator);

    return (separator < 0) ? fullName : fullName.substring(0, separator);
  }

  /// [fullName] with its name changed to [newName].
  static String renamedFullName(String fullName, String newName) {
    final int separator = fullName.indexOf(_surveySeparator);

    return (separator < 0)
        ? newName
        : '$newName${fullName.substring(separator)}';
  }

  /// Renaming the station [fullName], named at [references], to [newName]
  /// (as Therion reads it, with any `station-names` prefix and suffix).
  /// [contents] gives the current text of each `.th` file of the
  /// references; [existingFullNames], the full names of the project's
  /// stations.
  static THStationRenamePlan plan({
    required String fullName,
    required String newName,
    required THStationReferences references,
    required Map<String, String> contents,
    required Set<String> existingFullNames,
  }) {
    final String name = newName.trim();

    if (name.isEmpty) {
      return const THStationRenamePlan.failed(THStationRenameProblem.empty);
    }
    if (!isValidName(name)) {
      return const THStationRenamePlan.failed(
        THStationRenameProblem.invalidName,
      );
    }
    if (name == nameOf(fullName)) {
      return const THStationRenamePlan.failed(THStationRenameProblem.sameName);
    }
    if (references.isEmpty) {
      return const THStationRenamePlan.failed(
        THStationRenameProblem.noReferences,
      );
    }

    final Map<THStationReference, String> newWords =
        <THStationReference, String>{};

    for (final THStationReference reference in references.th) {
      final String? word = _newWord(
        reference.word,
        name,
        reference.prefix,
        reference.suffix,
      );

      if (word == null) {
        return THStationRenamePlan.failed(
          THStationRenameProblem.prefixMismatch,
          problemFilePath: reference.filePath,
        );
      }

      newWords[reference] = word;
    }

    final List<TH2StationRenameEdit> th2Edits = <TH2StationRenameEdit>[];

    for (final TH2StationReference reference in references.th2) {
      final String? word = _newWord(
        reference.word,
        name,
        reference.prefix,
        reference.suffix,
      );

      if (word == null) {
        return THStationRenamePlan.failed(
          THStationRenameProblem.prefixMismatch,
          problemFilePath: reference.filePath,
        );
      }

      th2Edits.add(TH2StationRenameEdit(reference: reference, newWord: word));
    }

    final ({
      List<THStationRenameTextEdit> edits,
      Map<String, String> newContents,
    })
    text = _textEdits(newWords, contents);
    final String newFullName = renamedFullName(fullName, name);

    return THStationRenamePlan(
      textEdits: text.edits,
      th2Edits: th2Edits,
      newContents: text.newContents,
      mergesWith: existingFullNames.contains(newFullName) ? newFullName : null,
    );
  }

  /// [word] (a reference as written, maybe quoted and with `@survey`) with
  /// its station renamed to [newName] as Therion reads it: without the
  /// [prefix] and [suffix] Therion adds, keeping its survey part and its
  /// quotes. Null when [newName] lacks the prefix or the suffix.
  static String? _newWord(
    String word,
    String newName,
    String prefix,
    String suffix,
  ) {
    if ((newName.length <= (prefix.length + suffix.length)) ||
        !newName.startsWith(prefix) ||
        !newName.endsWith(suffix)) {
      return null;
    }

    final String written = newName.substring(
      prefix.length,
      newName.length - suffix.length,
    );
    final String value = GrammarUtils.argumentValue(word);
    final int separator = value.indexOf(_surveySeparator);
    final String surveyPart = (separator < 0) ? '' : value.substring(separator);
    final String renamed = '$written$surveyPart';

    return word.startsWith(_quote) ? '$_quote$renamed$_quote' : renamed;
  }

  /// The edits of the `.th` files, each with its line before and after every
  /// edit on it, and the files' new contents, line endings kept.
  static ({
    List<THStationRenameTextEdit> edits,
    Map<String, String> newContents,
  })
  _textEdits(
    Map<THStationReference, String> newWords,
    Map<String, String> contents,
  ) {
    final Map<String, List<THStationReference>> byFile =
        <String, List<THStationReference>>{};

    for (final THStationReference reference in newWords.keys) {
      byFile.putIfAbsent(reference.filePath, () => <THStationReference>[]);
      byFile[reference.filePath]!.add(reference);
    }

    final List<THStationRenameTextEdit> edits = <THStationRenameTextEdit>[];
    final Map<String, String> newContents = <String, String>{};

    for (final MapEntry<String, List<THStationReference>> file
        in byFile.entries) {
      final String content = contents[file.key] ?? '';
      final List<String> lines = content.split('\n');
      final Map<int, String> newLines = <int, String>{};
      final List<THStationReference> ordered =
          List<THStationReference>.of(file.value)..sort(
            (THStationReference a, THStationReference b) =>
                (a.lineNumber != b.lineNumber)
                ? a.lineNumber.compareTo(b.lineNumber)
                : b.start.compareTo(a.start),
          );

      for (final THStationReference reference in ordered) {
        final int index = reference.lineNumber - 1;

        if ((index < 0) || (index >= lines.length)) {
          continue;
        }

        final String line = newLines[index] ?? lines[index];

        newLines[index] = line.replaceRange(
          reference.start,
          reference.end,
          newWords[reference]!,
        );
      }

      for (final THStationReference reference in file.value) {
        final int index = reference.lineNumber - 1;

        if (!newLines.containsKey(index)) {
          continue;
        }

        edits.add(
          THStationRenameTextEdit(
            reference: reference,
            newWord: newWords[reference]!,
            oldLine: _withoutCarriageReturn(lines[index]),
            newLine: _withoutCarriageReturn(newLines[index]!),
          ),
        );
      }

      for (final MapEntry<int, String> line in newLines.entries) {
        lines[line.key] = line.value;
      }

      newContents[file.key] = lines.join('\n');
    }

    return (edits: edits, newContents: newContents);
  }

  static String _withoutCarriageReturn(String line) =>
      line.endsWith('\r') ? line.substring(0, line.length - 1) : line;
}
