// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th2_file.dart';

/// What a word that names a survey is, in a `.th` or thconfig file.
enum THSurveyReferenceKind {
  /// The id of a `survey` line.
  survey,

  /// The id an `endsurvey` line repeats.
  endsurvey,

  /// A station named with `@` in a centreline or an `equate` line.
  station,

  /// The station of a survey's `-entrance` option.
  entrance,

  /// The suffix (or prefix) of a centreline's `station-names` line, such as
  /// `@cave`.
  stationNames,

  /// An item of a `map` block: a scrap or a map, `xs@cave`.
  mapItem,

  /// The value of a `map` line's `-survey` option.
  mapSurvey,

  /// The map of a `map` line's `-preview` option.
  mapPreview,

  /// An object of a `join` line, `l1@cave:0`.
  join,

  /// The object of a thconfig `select` or `unselect` line.
  select,

  /// The object of a `revise` line, or one named inside its block.
  revise,

  /// The object of a row of a `lookup` table.
  lookup,
}

/// A `.th` or thconfig file to look for survey references in: its current
/// [content] and [surveyPath], the ids of every survey around the place it
/// is input from, nearest first, as Therion's full survey names have them
/// (surveys with `-namespace off` included). Empty for thconfig files.
class THSurveyReferenceFile {
  final String filePath;

  final String content;

  final List<String> surveyPath;

  const THSurveyReferenceFile({
    required this.filePath,
    required this.content,
    this.surveyPath = const <String>[],
  });
}

/// A word of a `.th` or thconfig file that names a survey: [word] as
/// written, on the 1-based line [lineNumber]; [start] and [end] (end
/// excluded) are the columns of the survey's id alone in that line, the
/// only part a rename changes.
class THSurveyReference {
  final String filePath;

  final int lineNumber;

  final int start;

  final int end;

  final String word;

  final THSurveyReferenceKind kind;

  const THSurveyReference({
    required this.filePath,
    required this.lineNumber,
    required this.start,
    required this.end,
    required this.word,
    required this.kind,
  });

  @override
  String toString() =>
      'THSurveyReference($filePath:$lineNumber:$start-$end, "$word", '
      '${kind.name})';
}

/// Where a `.th2` file names a survey: a section point's `-scrap`
/// ([THCommandOptionType.scrap]), a `station` point's `-name`
/// ([THCommandOptionType.station]), an `extra` point's `-from`
/// ([THCommandOptionType.from]), the [index]-th station of a scrap's
/// `-stations` ([THCommandOptionType.stations]) or the suffix ([index] 1)
/// or prefix ([index] 0) of a scrap's `-station-names`
/// ([THCommandOptionType.stationNames]), or the [index]-th word of a `join`
/// line (no option).
class TH2SurveyReference {
  final String filePath;

  /// The point or scrap with the option, or the `join` line.
  final int elementMPID;

  /// Null for a `join` line.
  final THCommandOptionType? optionType;

  final int index;

  /// The value as written in the option.
  final String word;

  /// The characters of [word] that are the survey's id: from [start] to
  /// [end], end excluded.
  final int start;

  final int end;

  const TH2SurveyReference({
    required this.filePath,
    required this.elementMPID,
    required this.optionType,
    required this.word,
    required this.start,
    required this.end,
    this.index = 0,
  });

  @override
  String toString() =>
      'TH2SurveyReference($filePath, $elementMPID, '
      '${optionType?.name ?? 'join'}'
      '[$index], "$word", $start-$end)';
}

/// A `.th2` file to look for survey references in: its elements and the
/// ids of every survey around its `input`, nearest first, as in
/// [THSurveyReferenceFile.surveyPath].
class TH2SurveyReferenceFile {
  final String filePath;

  final TH2File th2File;

  final List<String> surveyPath;

  const TH2SurveyReferenceFile({
    required this.filePath,
    required this.th2File,
    required this.surveyPath,
  });
}

/// Every place of the project that names a survey: the words of `.th` and
/// thconfig files and the options of `.th2` files.
class THSurveyReferences {
  final List<THSurveyReference> th;

  final List<TH2SurveyReference> th2;

  const THSurveyReferences({required this.th, required this.th2});

  bool get isEmpty => th.isEmpty && th2.isEmpty;

  int get count => th.length + th2.length;
}

/// A survey of the project, as a survey field offers it: its full path,
/// nearest first, and where its `survey` line is.
class THSurveyEntry {
  final List<String> fullPath;

  final String filePath;

  final int lineNumber;

  const THSurveyEntry({
    required this.fullPath,
    required this.filePath,
    required this.lineNumber,
  });

  /// The survey's own id.
  String get id => fullPath.first;

  /// Therion's full name of the survey: `main.cave`.
  String get fullName => fullPath.join('.');
}
