// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/th_name_reference_walker.dart';
import 'package:mapiah/src/auxiliary/th_object_ids_aux.dart';
import 'package:mapiah/src/auxiliary/th_text_references_search.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_reference.dart';
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';

/// Finds where `.th`, thconfig and `.th2` files name a given scrap. See
/// `docs/plans/2026-12-25-rename-scrap.md`.
///
/// A scrap is given by its [scrapID] and the ids of every survey around it,
/// nearest first. Therion puts an object in the nearest survey that makes a
/// namespace, so `xs` and `xs@off` are the same scrap when the survey `off`
/// has `-namespace off`: names are compared by that survey.
class THScrapReferencesAux {
  static const String _objectSurveySeparator = '@';

  static const String _joinPointSeparator = ':';

  static const String _surveyPathSeparator = '.';

  final String scrapID;

  /// The full path of the survey whose namespace the scrap is in.
  final List<String> _namespace;

  /// The full names (`off.cave`) of the surveys with `-namespace off`.
  final Set<String> surveysWithoutNamespace;

  /// The surveys around the scrap, nearest first.
  final List<String> surveyPath;

  THScrapReferencesAux({
    required this.scrapID,
    required this.surveyPath,
    this.surveysWithoutNamespace = const <String>{},
  }) : _namespace = namespaceOf(surveyPath, surveysWithoutNamespace);

  /// The full path of the survey whose namespace has the objects written
  /// inside [surveyPath].
  static List<String> namespaceOf(
    List<String> surveyPath,
    Set<String> surveysWithoutNamespace,
  ) {
    int start = 0;

    while ((start < surveyPath.length) &&
        surveysWithoutNamespace.contains(
          surveyPath.sublist(start).join(_surveyPathSeparator),
        )) {
      start++;
    }

    return surveyPath.sublist(start);
  }

  /// Every place of the project's files that names the scrap.
  THNameReferences findAll({
    required List<THNameReferenceFile> thFiles,
    required List<THNameReferenceFile> configFiles,
    required List<TH2NameReferenceFile> th2Files,
  }) => THNameReferences(
    th: <THNameReference>[...find(thFiles), ...findInConfig(configFiles)],
    th2: findInAllTH2(th2Files),
  );

  /// Every place of the `.th2` [files] that names the scrap.
  List<TH2NameReference> findInAllTH2(List<TH2NameReferenceFile> files) =>
      <TH2NameReference>[
        for (final TH2NameReferenceFile file in files) ...findInTH2(file),
      ];

  /// Finds what names the scrap of [aux], and the objects of its namespace,
  /// with a function that can run in another isolate. Static, so that it
  /// holds only [aux].
  static THTextReferencesFinder finderOf(THScrapReferencesAux aux) =>
      ({
        required List<THNameReferenceFile> thFiles,
        required List<THNameReferenceFile> configFiles,
      }) => THTextReferencesFound(
        references: <THNameReference>[
          ...aux.find(thFiles),
          ...aux.findInConfig(configFiles),
        ],
        objectsByID: THObjectIDsAux.objectsInData(
          thFiles: thFiles,
          surveyPath: aux.surveyPath,
          surveysWithoutNamespace: aux.surveysWithoutNamespace,
        ),
      );

  /// The words of the `.th` [files] that name the scrap.
  List<THNameReference> find(List<THNameReferenceFile> files) =>
      THNameReferenceWalker.findInData(files, _walkerOf);

  /// The `select` and `unselect` lines, and the rows of the `lookup` tables,
  /// of the thconfig [files] that name the scrap.
  List<THNameReference> findInConfig(List<THNameReferenceFile> files) =>
      THNameReferenceWalker.findInConfig(files, _walkerOf);

  /// The `scrap` line of the scrap, its `endscrap` (an empty word when it has
  /// no ID; left out when it has another scrap's), the `-scrap`
  /// of section points and the items of `join` lines of [file] that name it.
  List<TH2NameReference> findInTH2(TH2NameReferenceFile file) {
    final TH2File th2File = file.th2File;
    final List<TH2NameReference> references = <TH2NameReference>[];

    void add(
      THElement element,
      THCommandOptionType? type,
      String word,
      ({int start, int end}) match,
      int index,
    ) => references.add(
      TH2NameReference(
        filePath: file.filePath,
        elementMPID: element.mpID,
        optionType: type,
        elementType: element.elementType,
        word: word,
        start: match.start,
        end: match.end,
        index: index,
      ),
    );

    for (final THElement element in th2File.elements.values) {
      if ((element is THScrap) && isTheScrap(element.thID, file.surveyPath)) {
        final String id = element.thID;

        add(element, null, id, (start: 0, end: id.length), 0);
      } else if (element is THEndscrap) {
        final THElement? scrap = th2File.elements[element.parentMPID];
        final String id = element.scrapTHID;

        if ((scrap is THScrap) &&
            (id.isEmpty || (id == scrap.thID)) &&
            isTheScrap(scrap.thID, file.surveyPath)) {
          add(element, null, id, (start: 0, end: id.length), 0);
        }
      }
    }

    THNameReferenceWalker.visitTH2(th2File, (
      THElement element,
      THCommandOptionType? type,
      String word, [
      int index = 0,
    ]) {
      // The other options name stations.
      if ((type != null) && (type != THCommandOptionType.scrap)) {
        return;
      }

      final ({int start, int end})? match = matchOf(word, file.surveyPath);

      if (match != null) {
        add(element, type, word, match, index);
      }
    });

    return references;
  }

  /// Whether the scrap [id], written inside the surveys [surveyPath], is the
  /// one looked for.
  bool isTheScrap(String id, List<String> surveyPath) =>
      (id == scrapID) &&
      THNameReferenceWalker.samePath(
        namespaceOf(surveyPath, surveysWithoutNamespace),
        _namespace,
      );

  /// The characters of [word], written inside the surveys [surveyPath], that
  /// are the scrap's ID; null when it names something else.
  ({int start, int end})? matchOf(String word, List<String> surveyPath) {
    final String value = GrammarUtils.argumentValue(word);
    final int valueStart = word.indexOf(value);

    if (value.isEmpty || (valueStart < 0)) {
      return null;
    }

    final String id = value
        .split(_objectSurveySeparator)
        .first
        .split(_joinPointSeparator)
        .first;
    final List<String> path = <String>[
      for (final THNameComponent component
          in THNameReferenceWalker.componentsOf(word, THNameWordForm.object))
        component.id,
      ...surveyPath,
    ];

    return isTheScrap(id, path)
        ? (start: valueStart, end: valueStart + id.length)
        : null;
  }

  THNameReferenceWalker _walkerOf(THNameReferenceFile file) =>
      _THScrapWalker(file, this);
}

/// Collects the references to one scrap.
class _THScrapWalker extends THNameReferenceWalker {
  static const String _offsetStart = '[';

  static const Set<String> _mapItemPositions = <String>{
    'above',
    'below',
    'none',
  };

  /// The places where Therion accepts a scrap. The others name stations,
  /// surveys or maps, so an equal word there isn't the scrap.
  static const Set<THNameReferenceKind> _scrapKinds = <THNameReferenceKind>{
    THNameReferenceKind.join,
    THNameReferenceKind.lookup,
    THNameReferenceKind.mapItem,
    THNameReferenceKind.revise,
    THNameReferenceKind.section,
    THNameReferenceKind.select,
  };

  final THScrapReferencesAux scrap;

  _THScrapWalker(THNameReferenceFile file, this.scrap)
    : super(filePath: file.filePath, content: file.content);

  @override
  bool isTheScrap(String scrapID, List<String> surveyPath) =>
      scrap.isTheScrap(scrapID, surveyPath);

  /// Only the item of a map's line: `xs` or `xs [0 5 m] below`. The lines of
  /// a centreline have other words after the first.
  @override
  bool readsReviseWord(List<String> words, int index) =>
      (index == 0) &&
      ((words.length == 1) ||
          words[1].startsWith(_offsetStart) ||
          _mapItemPositions.contains(words[1].toLowerCase()));

  @override
  ({int start, int end})? matchOf({
    required String word,
    required List<String> surveyPath,
    required THNameWordForm form,
    required THNameReferenceKind kind,
    required THNameAffixes affixes,
  }) => _scrapKinds.contains(kind) ? scrap.matchOf(word, surveyPath) : null;
}
