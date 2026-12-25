// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/th_name_rename_aux.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_reference.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_rename_edit.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_rename_plan.dart';

/// Plans renaming a station: the new text of each reference
/// `THStationReferencesAux.findAll` found, the checks of the new name, and
/// whether it already belongs to another station. See
/// `docs/plans/2026-12-16-rename-station.md`, step 2.
class THStationRenameAux {
  const THStationRenameAux._();

  static const String _surveySeparator = '@';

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
    required THNameReferences references,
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

    for (final ({String filePath, THNameAffixes affixes}) place
        in <({String filePath, THNameAffixes affixes})>[
          for (final THNameReference reference in references.th)
            (filePath: reference.filePath, affixes: reference.affixes),
          for (final TH2NameReference reference in references.th2)
            (filePath: reference.filePath, affixes: reference.affixes),
        ]) {
      if (!_hasAffixes(name, place.affixes)) {
        return THStationRenamePlan.failed(
          THStationRenameProblem.prefixMismatch,
          problemFilePath: place.filePath,
        );
      }
    }

    final ({List<THNameRenameTextEdit> edits, Map<String, String> newContents})
    text = THNameRenameAux.textEdits(
      references: references.th,
      contents: contents,
      changeOf: (THNameReference reference, String line) => (
        start: reference.start,
        end: reference.end,
        text: _withoutAffixes(name, reference.affixes),
      ),
    );
    final String newFullName = renamedFullName(fullName, name);

    return THStationRenamePlan(
      textEdits: text.edits,
      th2Edits: <TH2NameRenameEdit>[
        for (final TH2NameReference reference in references.th2)
          TH2NameRenameEdit(
            reference: reference,
            newWord: reference.word.replaceRange(
              reference.start,
              reference.end,
              _withoutAffixes(name, reference.affixes),
            ),
          ),
      ],
      newContents: text.newContents,
      mergesWith: existingFullNames.contains(newFullName) ? newFullName : null,
    );
  }

  /// Whether [name] can be written where Therion adds [affixes]: it has
  /// them, and something more.
  static bool _hasAffixes(String name, THNameAffixes affixes) =>
      (name.length > (affixes.prefix.length + affixes.suffix.length)) &&
      name.startsWith(affixes.prefix) &&
      name.endsWith(affixes.suffix);

  static String _withoutAffixes(String name, THNameAffixes affixes) => name
      .substring(affixes.prefix.length, name.length - affixes.suffix.length);
}
