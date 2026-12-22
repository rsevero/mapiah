// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:collection/collection.dart';
import 'package:mapiah/src/auxiliary/th_join_aux.dart';
import 'package:mapiah/src/auxiliary/th_project_text_edit_aux.dart';
import 'package:mapiah/src/auxiliary/th_station_index_aux.dart';
import 'package:mapiah/src/elements/th_data/th_data_element.dart';
import 'package:mapiah/src/elements/th_data/th_join.dart';
import 'package:mapiah/src/elements/th_data/th_join_item.dart';
import 'package:mapiah/src/elements/th_data/th_survey.dart';
import 'package:mapiah/src/elements/th_project/th_data_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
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

  /// [written]'s line with [entries] and the given options, in its place in
  /// [content], its file's current text: its indentation, comment and other
  /// options are kept, and a line continued with backslashes becomes one.
  /// Null when the items can't be joined, one isn't in the line's survey, or
  /// [content] no longer has the line.
  static THProjectCommandPlan? planEdit({
    required THWrittenJoin written,
    required List<THJoinEntry> entries,
    required String content,
    required bool isSmooth,
    required int? count,
  }) {
    final THJoin join = written.join;
    final List<String> references = entries
        .map(
          (THJoinEntry entry) =>
              THJoinAux.reference(entry: entry, context: written.context),
        )
        .nonNulls
        .toList();

    if ((references.length < entries.length) ||
        (THJoinAux.problemOf(entries, count: count) != null) ||
        !_isStillIn(content, join)) {
      return null;
    }

    final String words = <String>[
      _joinKeyword,
      ...references.map(THDirectiveLineAux.argument),
      ...join.optionsWith(isSmooth: isSmooth, count: count),
    ].join(' ');
    final String line =
        '${join.indentation ?? ''}$words${join.trailingComment}';

    return THProjectCommandPlan(
      filePath: written.filePath,
      line: line,
      lineNumber: join.lineNumber,
      newContent: THProjectTextEditAux.applyLineEdits(content, <THLineEdit>[
        THLineEdit.replace(join.lineNumber, line),
        ..._removals(join.lineNumber + 1, join.endLineNumber),
      ]),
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
