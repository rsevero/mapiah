// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';

/// The prefix and suffix `station-names` adds to the names of stations.
typedef THNameAffixes = ({String prefix, String suffix});

const THNameAffixes thNoNameAffixes = (prefix: '', suffix: '');

/// What a word that names a survey, a scrap or a station is, in a `.th` or
/// thconfig file.
enum THNameReferenceKind {
  /// The id of a `survey` line.
  survey,

  /// The id an `endsurvey` line repeats.
  endsurvey,

  /// The id of a `scrap` line of a `.th` file.
  scrap,

  /// The id its `endscrap` line repeats, or an empty word right after an
  /// `endscrap` without an id.
  endscrap,

  /// A station in a centreline, an `equate` line or a scrap.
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

  /// The `-scrap` of a section point of a scrap written in a `.th` file.
  section,

  /// An object of a `join` line, `l1@cave:0`.
  join,

  /// The object of a thconfig `select` or `unselect` line.
  select,

  /// The object of a `revise` line, or one named inside its block.
  revise,

  /// The object of a row of a `lookup` table.
  lookup,
}

/// A `.th` or thconfig file to look for references in: its current
/// [content] and [surveyPath], the ids of every survey around the place it
/// is input from, nearest first, as Therion's full survey names have them
/// (surveys with `-namespace off` included). Empty for thconfig files.
class THNameReferenceFile {
  final String filePath;

  final String content;

  final List<String> surveyPath;

  const THNameReferenceFile({
    required this.filePath,
    required this.content,
    this.surveyPath = const <String>[],
  });
}

/// A word of a `.th` or thconfig file that names a survey, a scrap or a station:
/// [word] as written, on the 1-based line [lineNumber]; [start] and [end]
/// (end excluded) are the columns of its id alone in that line, the
/// only part a rename changes.
class THNameReference {
  final String filePath;

  final int lineNumber;

  final int start;

  final int end;

  final String word;

  final THNameReferenceKind kind;

  /// What Therion adds to [word]; empty but for stations.
  final THNameAffixes affixes;

  const THNameReference({
    required this.filePath,
    required this.lineNumber,
    required this.start,
    required this.end,
    required this.word,
    required this.kind,
    this.affixes = thNoNameAffixes,
  });

  @override
  String toString() =>
      'THNameReference($filePath:$lineNumber:$start-$end, "$word", '
      '${kind.name})';
}

/// Where a `.th2` file names a survey, a scrap or a station: a section point's `-scrap`
/// ([THCommandOptionType.scrap]), a `station` point's `-name`
/// ([THCommandOptionType.station]), an `extra` point's `-from`
/// ([THCommandOptionType.from]), the [index]-th station of a scrap's
/// `-stations` ([THCommandOptionType.stations]) or the suffix ([index] 1)
/// or prefix ([index] 0) of a scrap's `-station-names`
/// ([THCommandOptionType.stationNames]), or the [index]-th word of a `join`
/// line, or the id of a `scrap` or `endscrap` line (no option).
class TH2NameReference {
  final String filePath;

  /// The point or scrap with the option, or the `join`, `scrap` or
  /// `endscrap` line.
  final int elementMPID;

  /// Null for a `join`, `scrap` or `endscrap` line.
  final THCommandOptionType? optionType;

  /// What the element is.
  final THElementType elementType;

  final int index;

  /// The value as written in the option.
  final String word;

  /// The characters of [word] that are the id: from [start] to
  /// [end], end excluded.
  final int start;

  final int end;

  /// What Therion adds to [word]; empty but for stations.
  final THNameAffixes affixes;

  const TH2NameReference({
    required this.filePath,
    required this.elementMPID,
    required this.optionType,
    required this.elementType,
    required this.word,
    required this.start,
    required this.end,
    this.index = 0,
    this.affixes = thNoNameAffixes,
  });

  @override
  String toString() =>
      'TH2NameReference($filePath, $elementMPID, '
      '${optionType?.name ?? elementType.name}'
      '[$index], "$word", $start-$end)';
}

/// A `.th2` file to look for references in: its elements and the
/// ids of every survey around its `input`, nearest first, as in
/// [THNameReferenceFile.surveyPath].
class TH2NameReferenceFile {
  final String filePath;

  final TH2File th2File;

  final List<String> surveyPath;

  const TH2NameReferenceFile({
    required this.filePath,
    required this.th2File,
    required this.surveyPath,
  });
}

/// Every place of the project that names a survey, a scrap or a station: the
/// words of `.th` and thconfig files and the options of `.th2` files.
class THNameReferences {
  final List<THNameReference> th;

  final List<TH2NameReference> th2;

  const THNameReferences({required this.th, required this.th2});

  bool get isEmpty => th.isEmpty && th2.isEmpty;

  int get count => th.length + th2.length;
}
