// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:collection/collection.dart';
import 'package:mapiah/src/elements/th_project/th2_file_node.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/auxiliary/th_join_aux.dart';
import 'package:mapiah/src/auxiliary/th_project_command_place_aux.dart';
import 'package:mapiah/src/auxiliary/th_project_text_edit_aux.dart';
import 'package:mapiah/src/auxiliary/th_station_index_aux.dart';
import 'package:mapiah/src/elements/th_data/th_data_element.dart';
import 'package:mapiah/src/elements/th_data/th_join.dart';
import 'package:mapiah/src/elements/th_data/th_join_item.dart';
import 'package:mapiah/src/elements/th_data/th_survey.dart';
import 'package:mapiah/src/elements/th_project/th_data_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/elements/th_station_index/th_join_edit_plan.dart';
import 'package:mapiah/src/elements/th_station_index/th_join_entry.dart';
import 'package:mapiah/src/elements/th_station_index/th_join_index.dart';
import 'package:mapiah/src/elements/th_station_index/th_line_edit.dart';
import 'package:mapiah/src/elements/th_station_index/th_project_command_place.dart';
import 'package:mapiah/src/elements/th_station_index/th_written_join.dart';
import 'package:mapiah/src/mp_file_read_write/th_directive_line_aux.dart';
import 'package:mapiah/src/mp_file_read_write/th_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';

/// Lists, edits and removes the `join` lines of the project's `.th` files.
/// See `docs/plans/2026-12-22-join-command.md`, phase 5.
class THWrittenJoinAux {
  const THWrittenJoinAux._();

  static const String _joinKeyword = 'join';

  /// The `join` lines under [from], a survey or the project's root, in
  /// project order, each once even when its file is read twice.
  static List<THWrittenJoin> list(THProjectNode? from) {
    final List<THWrittenJoin> joins = <THWrittenJoin>[];
    final Set<(String, int)> listed = <(String, int)>{};
    final Set<THProjectNode> visited = Set<THProjectNode>.identity();

    void visit(THProjectNode node) {
      if (!visited.add(node)) {
        return;
      }

      final List<THSurveyNode> surveys = <THSurveyNode>[
        if ((node is THSurveyNode) && node.survey.createsNamespace) node,
        ...THStationIndexAux.namespaceSurveysOf(node),
      ];
      final (String, List<THDataElement>)? block = switch (node) {
        THSurveyNode() => (node.sourceFilePath, node.survey.children),
        THDataFileNode() => (node.absolutePath, node.dataFile.elements),
        _ => null,
      };

      if (block != null) {
        final String filePath = THProjectPathResolver.canonicalize(block.$1);

        for (final THJoin join in block.$2.whereType<THJoin>()) {
          if (listed.add((filePath, join.lineNumber))) {
            joins.add(
              THWrittenJoin(
                join: join,
                filePath: filePath,
                context: surveys.firstOrNull,
                namespace: surveys
                    .map((THSurveyNode node) => node.survey.surveyId)
                    .toList(),
              ),
            );
          }
        }
      }

      node.children.forEach(visit);
    }

    if (from != null) {
      visit(from);
    }

    return joins;
  }

  /// The `.th2` files under [from], each once, in project order.
  static List<TH2FileNode> th2NodesOf(THProjectNode? from) {
    final Map<String, TH2FileNode> nodes = <String, TH2FileNode>{};
    final Set<THProjectNode> visited = Set<THProjectNode>.identity();

    void visit(THProjectNode node) {
      if (!visited.add(node)) {
        return;
      }

      if (node is TH2FileNode) {
        nodes.putIfAbsent(
          THProjectPathResolver.canonicalize(node.absolutePath),
          () => node,
        );
      }

      node.children.forEach(visit);
    }

    if (from != null) {
      visit(from);
    }

    return nodes.values.toList();
  }

  /// The `join` lines of [th2File], the file of [node], in file order.
  /// [lineOf] gives an element's line number, 0 when it isn't known.
  static List<THWrittenJoin> listTH2({
    required TH2FileNode node,
    required TH2File th2File,
    required int Function(int mpID) lineOf,
  }) {
    final List<THSurveyNode> surveys = THStationIndexAux.namespaceSurveysOf(
      node,
    ).toList();
    final List<THWrittenJoin> joins = <THWrittenJoin>[];

    void visit(List<int> mpIDs) {
      for (final int mpID in mpIDs) {
        final THElement element = th2File.elementByMPID(mpID);

        if (element is THScrap) {
          visit(element.childrenMPIDs);
        } else if (element is TH2Join) {
          final ({List<THJoinItem> items, List<String> rawOptions}) words =
              THJoin.splitWords(element.words);

          joins.add(
            THWrittenJoin(
              join: THJoin(
                items: words.items,
                rawOptions: words.rawOptions,
                lineNumber: lineOf(mpID),
              ),
              filePath: node.absolutePath,
              context: surveys.firstOrNull,
              namespace: surveys
                  .map((THSurveyNode survey) => survey.survey.surveyId)
                  .toList(),
              th2MPID: mpID,
            ),
          );
        }
      }
    }

    visit(th2File.childrenMPIDs);

    return joins;
  }

  /// The items of [written] as the project's objects of [index]; those that
  /// name none are kept as they are written.
  static List<THJoinEntry> entriesOf(
    THWrittenJoin written,
    THJoinIndex index,
  ) => written.join.items.map((THJoinItem item) {
    final THJoinObject? object = index.objectByFullName(
      THStationIndexAux.fullName(item.object, written.namespace),
    );

    return (object == null)
        ? THJoinEntry.typed(item.text)
        : THJoinEntry.known(object, mark: item.mark);
  }).toList();

  /// [written]'s line with [entries] and the given options, keeping its
  /// comment and other options; a line continued with backslashes becomes
  /// one. It stays in its place while it can name every item from there;
  /// otherwise it moves to where a new `join` of them would go by default,
  /// in the project whose tree starts at [root]. [contentOf] gives the
  /// current text of a file, null when it isn't one of the project's.
  ///
  /// Null when the items can't be joined, no place can hold the line, or its
  /// file no longer has it.
  static THJoinEditPlan? planEdit({
    required THWrittenJoin written,
    required List<THJoinEntry> entries,
    required THProjectNode? root,
    required String? Function(String filePath) contentOf,
    required bool isSmooth,
    required int? count,
  }) {
    final String? content = contentOf(written.filePath);

    if ((content == null) ||
        (THJoinAux.problemOf(entries, count: count) != null) ||
        !_isStillIn(content, written.join)) {
      return null;
    }

    final List<String> options = written.join.optionsWith(
      isSmooth: isSmooth,
      count: count,
    );
    final List<String>? references = _references(
      entries,
      (THJoinEntry entry) =>
          THJoinAux.reference(entry: entry, context: written.context),
    );

    return (references == null)
        ? _planMove(
            written: written,
            entries: entries,
            options: options,
            root: root,
            content: content,
            contentOf: contentOf,
          )
        : _planInPlace(written, _command(references, options), content);
  }

  /// The references [referenceOf] gives [entries]; null when one has none.
  static List<String>? _references(
    List<THJoinEntry> entries,
    String? Function(THJoinEntry entry) referenceOf,
  ) {
    final List<String> references = entries.map(referenceOf).nonNulls.toList();

    return (references.length < entries.length) ? null : references;
  }

  static String _command(List<String> references, List<String> options) =>
      <String>[
        _joinKeyword,
        ...references.map(THDirectiveLineAux.argument),
        ...options,
      ].join(' ');

  static THJoinEditPlan _planInPlace(
    THWrittenJoin written,
    String command,
    String content,
  ) {
    final THJoin join = written.join;
    final String line =
        '${join.indentation ?? ''}$command${join.trailingComment}';

    return THJoinEditPlan(
      filePath: written.filePath,
      line: line,
      lineNumber: join.lineNumber,
      newContent: THProjectTextEditAux.applyLineEdits(content, <THLineEdit>[
        THLineEdit.replace(join.lineNumber, line),
        ..._removals(join.lineNumber + 1, join.endLineNumber),
      ]),
    );
  }

  static THJoinEditPlan? _planMove({
    required THWrittenJoin written,
    required List<THJoinEntry> entries,
    required List<String> options,
    required THProjectNode? root,
    required String content,
    required String? Function(String filePath) contentOf,
  }) {
    final THSurveyNode? context = written.context;
    final bool hasTypedItems = entries.any(
      (THJoinEntry entry) => entry.object == null,
    );

    /// Items Mapiah can't find are named from the line's survey, so the new
    /// place must hold that survey too.
    final THProjectCommandPlace? place =
        THProjectCommandPlaceAux.candidatePlaces(
          nodes: <THProjectNode>[
            ...entries.map((THJoinEntry entry) => entry.object?.node).nonNulls,
            if (hasTypedItems) ?context,
          ],
          root: root,
        ).firstOrNull;
    final String? placeContent = (place == null)
        ? null
        : contentOf(place.filePath);

    if ((place == null) || (placeContent == null)) {
      return null;
    }

    final List<String>? references = _references(
      entries,
      (THJoinEntry entry) => (entry.object == null)
          ? _typedReference(entry.typedText, written.namespace, place)
          : THJoinAux.reference(entry: entry, context: place.context),
    );

    if (references == null) {
      return null;
    }

    final THJoin join = written.join;
    final THProjectCommandPlan? added = THProjectCommandPlaceAux.plan(
      command: '${_command(references, options)}${join.trailingComment}',
      place: place,
      content: placeContent,
    );

    if (added == null) {
      return null;
    }

    if (place.filePath != written.filePath) {
      return THJoinEditPlan(
        filePath: added.filePath,
        line: added.line,
        lineNumber: added.lineNumber,
        newContent: added.newContent,
        movedTo: place,
        leftFile: (
          filePath: written.filePath,
          newContent: THProjectTextEditAux.applyLineEdits(
            content,
            _removals(join.lineNumber, join.endLineNumber),
          ),
        ),
      );
    }

    /// In the same file, the line added moves the old one down when it goes
    /// above it, and the old one's removal moves the new one up otherwise.
    final bool isAddedAbove = (added.lineNumber <= join.lineNumber);
    final int shift = isAddedAbove ? 1 : 0;
    final int removedLines = join.endLineNumber - join.lineNumber + 1;

    return THJoinEditPlan(
      filePath: added.filePath,
      line: added.line,
      lineNumber: added.lineNumber - (isAddedAbove ? 0 : removedLines),
      newContent: THProjectTextEditAux.applyLineEdits(
        added.newContent,
        _removals(join.lineNumber + shift, join.endLineNumber + shift),
      ),
      movedTo: place,
    );
  }

  /// How the item [text], named from the survey [namespace], is named at
  /// [place], a survey around it or the top level: `gone@inner` of `side`
  /// is `gone@inner.side` in the survey around `side`. Null when [place]
  /// isn't around it.
  static String? _typedReference(
    String text,
    List<String> namespace,
    THProjectCommandPlace place,
  ) {
    final THJoinItem item = THJoinItem.parse(text);
    final THSurveyNode? survey = place.context;
    final List<String> placeNamespace = <String>[
      if (survey != null) survey.survey.surveyId,
      if (survey != null) ...THStationIndexAux.namespaceOf(survey),
    ];
    final int keptSurveys = namespace.length - placeNamespace.length;

    if ((keptSurveys < 0) ||
        !const ListEquality<String>().equals(
          namespace.sublist(keptSurveys),
          placeNamespace,
        )) {
      return null;
    }

    return THJoinItem.textOf(
      THStationIndexAux.fullName(
        item.object,
        namespace.sublist(0, keptSurveys),
      ),
      item.mark,
    );
  }

  /// [content], [written]'s file's current text, without its line, the lines
  /// it continues on included. Null when [content] no longer has it.
  static String? contentWithout(THWrittenJoin written, String content) =>
      _isStillIn(content, written.join)
      ? THProjectTextEditAux.applyLineEdits(
          content,
          _removals(written.join.lineNumber, written.join.endLineNumber),
        )
      : null;

  static List<THLineEdit> _removals(int first, int last) => <THLineEdit>[
    for (int lineNumber = first; lineNumber <= last; lineNumber++)
      THLineEdit.remove(lineNumber),
  ];

  /// Whether [content] still has [join] on the lines it was read from.
  static bool _isStillIn(String content, THJoin join) {
    bool isIn(List<THDataElement> elements) => elements.any(
      (THDataElement element) =>
          ((element is THJoin) &&
              (element.lineNumber == join.lineNumber) &&
              (element.endLineNumber == join.endLineNumber) &&
              (element.originalLine == join.originalLine)) ||
          ((element is THSurvey) && isIn(element.children)),
    );

    return isIn(THFileParser().parseString(content).elements);
  }
}
