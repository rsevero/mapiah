// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/th_centreline_aux.dart';
import 'package:mapiah/src/auxiliary/th_command_block_lines_aux.dart';
import 'package:mapiah/src/auxiliary/th_name_reference_walker.dart';
import 'package:mapiah/src/auxiliary/th_station_index_aux.dart';
import 'package:mapiah/src/auxiliary/th_text_references_search.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_data/th_centreline.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_station_index/th_centreline_content.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_reference.dart';
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';

/// Finds where `.th` and `.th2` files name a given station: in `.th` files,
/// the centrelines, the `equate` lines, the `-entrance` of surveys, the
/// scraps written there and the `revise` blocks; in `.th2` files, the `-name`
/// of `station` points, the `-from` of points and the `-stations` of scraps.
/// Not tied to any command, so _Rename station…_ and others can use it. See
/// `docs/plans/2026-12-16-rename-station.md`, section 2.
///
/// A station is given by its full name (`1@cave.main`), with only the surveys
/// that make a namespace, as the station index has it.
class THStationReferencesAux {
  static const String _objectSurveySeparator = '@';

  /// The options of `.th2` files that name stations.
  static const Set<THCommandOptionType> _stationOptions = <THCommandOptionType>{
    THCommandOptionType.from,
    THCommandOptionType.station,
    THCommandOptionType.stations,
  };

  final String fullName;

  /// The full names (`off.cave`) of the surveys with `-namespace off`.
  final Set<String> surveysWithoutNamespace;

  const THStationReferencesAux({
    required this.fullName,
    this.surveysWithoutNamespace = const <String>{},
  });

  /// Every place of the project's files that names the station: the single
  /// source of a station's references.
  THNameReferences findAll({
    required List<THNameReferenceFile> thFiles,
    required List<TH2NameReferenceFile> th2Files,
  }) => THNameReferences(th: find(thFiles), th2: findInAllTH2(th2Files));

  /// The options of the `.th2` [files] that name the station.
  List<TH2NameReference> findInAllTH2(List<TH2NameReferenceFile> files) =>
      <TH2NameReference>[
        for (final TH2NameReferenceFile file in files) ...findInTH2(file),
      ];

  /// [find] as a function that can run in another isolate. Static, so that
  /// it holds only [aux].
  static THTextReferencesFinder finderOf(THStationReferencesAux aux) =>
      ({
        required List<THNameReferenceFile> thFiles,
        required List<THNameReferenceFile> configFiles,
      }) => THTextReferencesFound(references: aux.find(thFiles));

  /// The words of the `.th` [files] that name the station, in the order of
  /// the files and, in each, of their lines and columns.
  List<THNameReference> find(List<THNameReferenceFile> files) =>
      THNameReferenceWalker.findInData(
        files,
        (THNameReferenceFile file) => _THStationWalker(file, this),
      );

  /// The options of [file] that name the station, with the `-station-names`
  /// prefix and suffix of their scrap, as Therion adds them.
  List<TH2NameReference> findInTH2(TH2NameReferenceFile file) {
    final TH2File th2File = file.th2File;
    final List<TH2NameReference> references = <TH2NameReference>[];

    THNameReferenceWalker.visitTH2(th2File, (
      THElement element,
      THCommandOptionType? type,
      String word, [
      int index = 0,
    ]) {
      if (!_stationOptions.contains(type)) {
        return;
      }

      final THNameAffixes affixes = _affixesOf(element, th2File);
      final ({int start, int end})? match = matchOf(
        word,
        file.surveyPath,
        affixes,
      );

      if (match == null) {
        return;
      }

      references.add(
        TH2NameReference(
          filePath: file.filePath,
          elementMPID: element.mpID,
          optionType: type,
          elementType: element.elementType,
          word: word,
          start: match.start,
          end: match.end,
          index: index,
          affixes: affixes,
        ),
      );
    });

    return references;
  }

  /// The characters of [word], written inside the surveys [surveyPath], that
  /// are the station's own name; null when it names something else. Therion
  /// adds [affixes] to the whole word, its survey included.
  ({int start, int end})? matchOf(
    String word,
    List<String> surveyPath,
    THNameAffixes affixes,
  ) {
    final String value = GrammarUtils.argumentValue(word);
    final int start = word.indexOf(value);

    if (value.isEmpty || (start < 0)) {
      return null;
    }

    final String named = THStationIndexAux.fullName(
      '${affixes.prefix}$value${affixes.suffix}',
      THStationIndexAux.namespaceIn(surveyPath, surveysWithoutNamespace),
    );

    return (named == fullName)
        ? (
            start: start,
            end: start + value.split(_objectSurveySeparator).first.length,
          )
        : null;
  }

  /// The full name of the station [point] names with its `-name` option,
  /// with its scrap's `-station-names` prefix and suffix, read in
  /// [namespace]; null when it names none.
  static String? fullNameOfPoint({
    required THPoint point,
    required TH2File th2File,
    required List<String> namespace,
  }) {
    final THCommandOption? name = point.getOption(THCommandOptionType.station);

    if (name is! THStationNameCommandOption) {
      return null;
    }

    final String value = GrammarUtils.argumentValue(name.name);

    if (value.isEmpty) {
      return null;
    }

    final THNameAffixes affixes = _affixesOf(point, th2File);

    return THStationIndexAux.fullName(
      '${affixes.prefix}$value${affixes.suffix}',
      namespace,
    );
  }

  /// The `-station-names` prefix and suffix of the scrap [element] is in,
  /// as Therion reads them; empty when it has none.
  static THNameAffixes _affixesOf(THElement element, TH2File th2File) {
    final THCommandOption? stationNames = _scrapOf(
      element,
      th2File,
    )?.getOption(THCommandOptionType.stationNames);

    return (stationNames is THStationNamesCommandOption)
        ? (
            prefix: GrammarUtils.argumentValue(stationNames.prefix),
            suffix: GrammarUtils.argumentValue(stationNames.suffix),
          )
        : thNoNameAffixes;
  }

  /// The scrap [element] is in, or [element] itself when it is one.
  static THScrap? _scrapOf(THElement element, TH2File th2File) {
    THElement? current = element;
    final Set<int> visited = <int>{};

    while ((current != null) && visited.add(current.mpID)) {
      if (current is THScrap) {
        return current;
      }
      current = th2File.elements[current.parentMPID];
    }

    return null;
  }
}

/// Collects the references to one station.
class _THStationWalker extends THNameReferenceWalker {
  static const String _dataCommand = 'data';

  static const String _objectSurveySeparator = '@';

  /// The places where Therion reads a station. The others name scraps,
  /// surveys or maps, so an equal word there isn't the station.
  static const Set<THNameReferenceKind> _stationKinds = <THNameReferenceKind>{
    THNameReferenceKind.entrance,
    THNameReferenceKind.station,
  };

  final THStationReferencesAux station;

  _THStationWalker(THNameReferenceFile file, this.station)
    : super(filePath: file.filePath, content: file.content);

  /// Reads the lines of the block as a centreline's, as only its commands and
  /// its data tell which words are stations. A data line before any `data` of
  /// the block has the order of the centreline revised, which isn't known
  /// here: only its words with a survey are read, as a reading, such as `10`,
  /// could be taken for a station.
  @override
  void checkReviseBody(List<int> body, List<String> surveyPath) {
    if (body.isEmpty) {
      return;
    }

    final int first = body.first;
    final int end = THCommandBlockLinesAux.afterContinuations(lines, body.last);
    final int firstOrdered =
        body
            .where(
              (int lineNumber) =>
                  wordsAt(lineNumber).firstOrNull?.toLowerCase() ==
                  _dataCommand,
            )
            .firstOrNull ??
        end;

    checkOccurrences(
      THCentrelineAux.read(
        THCentreline(
          firstDataLineNumber: first,
          rawDataLines: lines.sublist(first - 1, end - 1),
        ),
      ).nameOccurrences.where(
        (THCentrelineNameOccurrence occurrence) =>
            (occurrence.kind != THStationNameKind.data) ||
            (occurrence.lineNumber > firstOrdered) ||
            occurrence.word.contains(_objectSurveySeparator),
      ),
      surveyPath,
    );
  }

  @override
  ({int start, int end})? matchOf({
    required String word,
    required List<String> surveyPath,
    required THNameWordForm form,
    required THNameReferenceKind kind,
    required THNameAffixes affixes,
  }) => _stationKinds.contains(kind)
      ? station.matchOf(word, surveyPath, affixes)
      : null;
}
