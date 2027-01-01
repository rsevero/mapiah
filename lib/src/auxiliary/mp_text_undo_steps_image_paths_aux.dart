// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_text_undo_history.dart';
import 'package:mapiah/src/auxiliary/mp_text_undo_steps_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';

/// Where an image line starts, and how much longer its new line is.
typedef _ImageLine = ({int start, int shift});

/// Rebuilds the small steps of a text edit for texts whose image lines have
/// new paths, for a _Save as_ to another folder. See
/// `docs/plans/2026-12-26-drawing-undo-history.md`.
class MPTextUndoStepsImagePathsAux {
  static final RegExp _imageLineMarker = RegExp(
    '$mpXTherionImageInsertConfigID|$mpMapiahImageInsertConfigID',
  );

  static final RegExp _xTherionPath = RegExp('"([^"]*)"');

  static final RegExp _mapiahPath = RegExp(r'\bfilename=([^;}]*)');

  /// The new line of each image line the drawing wrote, without line endings.
  final Map<String, String> _newLines;

  final String Function(String filename) _newPathOf;

  MPTextUndoStepsImagePathsAux({
    required Map<String, String> newLines,
    required String Function(String filename) newPathOf,
  }) : _newLines = newLines,
       _newPathOf = newPathOf;

  /// [steps], which start from [firstText], for the same texts with the new
  /// image lines, and the old text they lead to. Null when they don't fit
  /// [firstText].
  ({List<MPTextUndoStep> steps, String lastText})? rebuild(
    String firstText,
    List<MPTextUndoStep> steps,
  ) {
    final List<MPTextUndoStep> newSteps = <MPTextUndoStep>[];
    String text = firstText;

    /// Searched for once, as a drawing may have a million characters, and
    /// then moved by each step.
    List<_ImageLine> imageLines = _imageLinesOf(text);

    for (final MPTextUndoStep step in steps) {
      final String? nextText = MPTextUndoStepsAux.apply(text, <MPTextUndoStep>[
        step,
      ]);

      if (nextText == null) {
        return null;
      }

      if (_touchesImageLine(text, step.offset, step.removed.length) ||
          _touchesImageLine(nextText, step.offset, step.inserted.length)) {
        newSteps.addAll(
          MPTextUndoStepsAux.between(
            rewriteText(text),
            rewriteText(nextText),
          ).map(
            (MPTextUndoStep newStep) => _withOriginOf(
              step,
              offset: newStep.offset,
              removed: newStep.removed,
              inserted: newStep.inserted,
            ),
          ),
        );
        imageLines = _imageLinesOf(nextText);
      } else {
        int shift = 0;

        for (final _ImageLine line in imageLines) {
          if (line.start < step.offset) {
            shift += line.shift;
          }
        }

        newSteps.add(
          _withOriginOf(
            step,
            offset: step.offset + shift,
            removed: step.removed,
            inserted: step.inserted,
            selectionBefore: _shifted(step.selectionBefore, shift),
            selectionAfter: _shifted(step.selectionAfter, shift),
          ),
        );

        final int lengthChange = step.inserted.length - step.removed.length;

        imageLines = <_ImageLine>[
          for (final _ImageLine line in imageLines)
            (line.start < step.offset)
                ? line
                : (start: line.start + lengthChange, shift: line.shift),
        ];
      }

      text = nextText;
    }

    return (steps: newSteps, lastText: text);
  }

  List<_ImageLine> _imageLinesOf(String text) => <_ImageLine>[
    for (final ({int start, int end}) line in _imageLines(text))
      (
        start: line.start,
        shift:
            _newLineOf(text.substring(line.start, line.end)).length -
            (line.end - line.start),
      ),
  ];

  /// [text] with its image lines rewritten.
  String rewriteText(String text) {
    final StringBuffer buffer = StringBuffer();
    int copied = 0;

    for (final ({int start, int end}) line in _imageLines(text)) {
      buffer
        ..write(text.substring(copied, line.start))
        ..write(_newLineOf(text.substring(line.start, line.end)));
      copied = line.end;
    }

    buffer.write(text.substring(copied));

    return buffer.toString();
  }

  String _newLineOf(String line) =>
      _newLines[line] ??
      (line.contains(mpMapiahImageInsertConfigID)
          ? line.replaceFirstMapped(
              _mapiahPath,
              (Match match) =>
                  'filename=${Uri.encodeComponent(_newPathOf(_decoded(match[1]!)))}',
            )
          : line.replaceFirstMapped(
              _xTherionPath,
              (Match match) => '"${_newPathOf(match[1]!)}"',
            ));

  /// A half-typed path may not be decodable.
  static String _decoded(String value) {
    try {
      return Uri.decodeComponent(value);
    } on ArgumentError {
      return value;
    }
  }

  /// The image lines of [text], without their line endings.
  static Iterable<({int start, int end})> _imageLines(String text) sync* {
    int searchFrom = 0;

    while (true) {
      final int marker = text.indexOf(_imageLineMarker, searchFrom);

      if (marker < 0) {
        return;
      }

      final int start = _lineStart(text, marker);
      final int end = _lineEnd(text, marker);

      yield (start: start, end: end);
      searchFrom = end;
    }
  }

  static int _lineStart(String text, int offset) =>
      (offset == 0) ? 0 : text.lastIndexOf(mpUnixLineBreak, offset - 1) + 1;

  /// Where the line of [offset] ends, before its line ending.
  static int _lineEnd(String text, int offset) {
    final int lineBreak = text.indexOf(mpUnixLineBreak, offset);

    if (lineBreak < 0) {
      return text.length;
    }

    return ((lineBreak > offset) &&
            (text.codeUnitAt(lineBreak - 1) == mpCarriageReturnByte))
        ? lineBreak - 1
        : lineBreak;
  }

  static bool _touchesImageLine(String text, int offset, int length) => text
      .substring(_lineStart(text, offset), _lineEnd(text, offset + length))
      .contains(_imageLineMarker);

  static MPTextSelection? _shifted(MPTextSelection? selection, int shift) =>
      (selection == null)
      ? null
      : (start: selection.start + shift, end: selection.end + shift);

  static MPTextUndoStep _withOriginOf(
    MPTextUndoStep step, {
    required int offset,
    required String removed,
    required String inserted,
    MPTextSelection? selectionBefore,
    MPTextSelection? selectionAfter,
  }) => MPTextUndoStep(
    offset: offset,
    removed: removed,
    inserted: inserted,
    selectionBefore: selectionBefore,
    selectionAfter: selectionAfter,
    groupID: step.groupID,
    isCommand: step.isCommand,
    time: step.time,
  );
}
