// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/th_id_aux.dart';
import 'package:mapiah/src/auxiliary/th_name_rename_aux.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_reference.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_rename_edit.dart';
import 'package:mapiah/src/elements/th_station_index/th_object_with_id.dart';
import 'package:mapiah/src/elements/th_station_index/th_scrap_rename_plan.dart';

/// Plans renaming a scrap: the new text of each reference
/// `THScrapReferencesAux.findAll` found, the check of the new ID, and the
/// refusal of one another object has. See
/// `docs/plans/2026-12-25-rename-scrap.md`, step 5.
class THScrapRenameAux {
  const THScrapRenameAux._();

  static final RegExp _beforeEndscrapID = RegExp(r'\s+"?$');

  static const String _quote = '"';

  /// Renaming the scrap [scrapID], named at [references], to [newID].
  /// [contents] gives the current text of each `.th` and thconfig file of
  /// the references; [objectWithID], the object that has an ID in the scrap's
  /// namespace, or null. [addsEndscrapID] is whether an `endscrap` without an
  /// ID gets the new one; an ID already there always follows the scrap's,
  /// since Therion refuses another one.
  static THScrapRenamePlan plan({
    required String scrapID,
    required String newID,
    required THNameReferences references,
    required Map<String, String> contents,
    required THObjectWithID? Function(String id) objectWithID,
    bool addsEndscrapID = true,
  }) {
    final String id = newID.trim();

    if (id.isEmpty) {
      return const THScrapRenamePlan.failed(THScrapRenameProblem.empty);
    }
    if (!THIDAux.isExtKeyword(id)) {
      return const THScrapRenamePlan.failed(THScrapRenameProblem.invalidID);
    }
    if (id == scrapID) {
      return const THScrapRenamePlan.failed(THScrapRenameProblem.sameID);
    }

    final THObjectWithID? taken = objectWithID(id);

    if (taken != null) {
      return THScrapRenamePlan.failed(
        THScrapRenameProblem.idTaken,
        objectWithID: taken,
      );
    }
    if (references.isEmpty) {
      return const THScrapRenamePlan.failed(THScrapRenameProblem.noReferences);
    }

    final String endscrapID = THIDAux.endscrapID(id);
    bool removesEndscrapID = false;

    final ({List<THNameRenameTextEdit> edits, Map<String, String> newContents})
    text = THNameRenameAux.textEdits(
      references: references.th,
      contents: contents,
      changeOf: (THNameReference reference, String line) {
        if (reference.kind != THNameReferenceKind.endscrap) {
          return (start: reference.start, end: reference.end, text: id);
        }
        if (reference.word.isEmpty) {
          return (endscrapID.isEmpty || !addsEndscrapID)
              ? null
              : (
                  start: reference.end,
                  end: reference.end,
                  text: ' $endscrapID',
                );
        }
        if (endscrapID.isNotEmpty) {
          return (start: reference.start, end: reference.end, text: endscrapID);
        }

        removesEndscrapID = true;

        return _endscrapIDRemoval(reference, line);
      },
    );
    final List<TH2NameRenameEdit> th2Edits = <TH2NameRenameEdit>[];

    for (final TH2NameReference reference in references.th2) {
      final bool isEndscrap = reference.elementType == THElementType.endscrap;

      if (isEndscrap && reference.word.isEmpty && !addsEndscrapID) {
        continue;
      }

      final String newWord = isEndscrap
          ? endscrapID
          : reference.word.replaceRange(reference.start, reference.end, id);

      if (newWord == reference.word) {
        continue;
      }
      if (newWord.isEmpty) {
        removesEndscrapID = true;
      }

      th2Edits.add(TH2NameRenameEdit(reference: reference, newWord: newWord));
    }

    return THScrapRenamePlan(
      textEdits: text.edits,
      th2Edits: th2Edits,
      newContents: text.newContents,
      removesEndscrapID: removesEndscrapID,
    );
  }

  /// Removes the ID of the `endscrap` in [line], with its quotes and the
  /// space before it.
  static THNameRenameChange _endscrapIDRemoval(
    THNameReference reference,
    String line,
  ) {
    final int start = line
        .substring(0, reference.start)
        .replaceFirst(_beforeEndscrapID, '')
        .length;
    final int end = line.startsWith(_quote, reference.end)
        ? reference.end + _quote.length
        : reference.end;

    return (start: start, end: end, text: '');
  }
}
