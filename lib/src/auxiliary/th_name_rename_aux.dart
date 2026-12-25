// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/elements/th_station_index/th_name_reference.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_rename_edit.dart';

/// The characters of a line to change, from [start] to [end], end excluded,
/// and their new [text].
typedef THNameRenameChange = ({int start, int end, String text});

/// The new text of the `.th` and thconfig files of a rename, shared by the
/// rename commands.
class THNameRenameAux {
  const THNameRenameAux._();

  /// The edits of the `.th` and thconfig files, each with its line before
  /// and after every edit on it, and the files' new contents, line endings
  /// kept. [contents] gives the current text of each file; [changeOf], what
  /// to change in the line of a reference, or null to leave it.
  static ({List<THNameRenameTextEdit> edits, Map<String, String> newContents})
  textEdits({
    required List<THNameReference> references,
    required Map<String, String> contents,
    required THNameRenameChange? Function(
      THNameReference reference,
      String line,
    )
    changeOf,
  }) {
    final Map<String, List<THNameReference>> byFile =
        <String, List<THNameReference>>{};

    for (final THNameReference reference in references) {
      byFile.putIfAbsent(reference.filePath, () => <THNameReference>[]);
      byFile[reference.filePath]!.add(reference);
    }

    final Map<THNameReference, THNameRenameTextEdit> edits =
        <THNameReference, THNameRenameTextEdit>{};
    final Map<String, String> newContents = <String, String>{};

    for (final MapEntry<String, List<THNameReference>> file in byFile.entries) {
      final List<String> lines = (contents[file.key] ?? '').split('\n');
      final Map<int, String> newLines = <int, String>{};

      // From the end of each line, so the columns of the edits still to
      // make stay right.
      final List<THNameReference> fromTheEnd =
          List<THNameReference>.of(file.value)..sort(
            (THNameReference a, THNameReference b) =>
                (a.lineNumber != b.lineNumber)
                ? a.lineNumber.compareTo(b.lineNumber)
                : b.start.compareTo(a.start),
          );

      for (final THNameReference reference in fromTheEnd) {
        final int index = reference.lineNumber - 1;

        if ((index < 0) || (index >= lines.length)) {
          continue;
        }

        final String line = newLines[index] ?? lines[index];

        if (reference.end > line.length) {
          continue;
        }

        final THNameRenameChange? change = changeOf(reference, line);

        if (change != null) {
          newLines[index] = line.replaceRange(
            change.start,
            change.end,
            change.text,
          );
        }
      }

      for (final THNameReference reference in file.value) {
        final int index = reference.lineNumber - 1;
        final String? newLine = newLines[index];

        if (newLine == null) {
          continue;
        }

        edits[reference] = THNameRenameTextEdit(
          reference: reference,
          oldLine: _withoutCarriageReturn(lines[index]),
          newLine: _withoutCarriageReturn(newLine),
        );
      }

      if (newLines.isEmpty) {
        continue;
      }

      for (final MapEntry<int, String> line in newLines.entries) {
        lines[line.key] = line.value;
      }

      newContents[file.key] = lines.join('\n');
    }

    return (
      edits: <THNameRenameTextEdit>[
        for (final THNameReference reference in references)
          if (edits.containsKey(reference)) edits[reference]!,
      ],
      newContents: newContents,
    );
  }

  static String _withoutCarriageReturn(String line) =>
      line.endsWith('\r') ? line.substring(0, line.length - 1) : line;
}
