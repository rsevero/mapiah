// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart' show listEquals;
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/widgets/th_text_editor_overview_ruler_widget.dart';

/// The rows of some lines of the text field, `[firstLine, endLine)`: the
/// visible ones and a margin around them. A line wrapped by the field has
/// several rows.
class THTextEditorLineWindow {
  final int firstLine;

  /// The top of [firstLine], from the top of the text.
  final double top;

  /// The height of one row.
  final double rowHeight;

  /// How many rows are between the top of [firstLine] and that of each line
  /// of the window, then the end of the window.
  final List<int> _rowsBefore;

  /// Lines that all have one row.
  THTextEditorLineWindow.uniform({
    required this.firstLine,
    required int endLine,
    required this.rowHeight,
  }) : assert(firstLine <= endLine),
       top = firstLine * rowHeight,
       _rowsBefore = List<int>.generate(
         endLine - firstLine + 1,
         (int index) => index,
         growable: false,
       );

  THTextEditorLineWindow._(
    this._rowsBefore, {
    required this.firstLine,
    required this.top,
    required this.rowHeight,
  });

  /// Lines measured in [geometry]. Only the parts with wrapped lines are
  /// measured line by line, since measuring a line takes a while in a large
  /// file.
  factory THTextEditorLineWindow.measure(
    THTextEditorOverviewRulerGeometry geometry, {
    required int firstLine,
    required int endLine,
    required double rowHeight,
  }) {
    assert(firstLine <= endLine);

    final double top = geometry.lineTop(firstLine);
    final List<int> rowsBefore = List<int>.filled(endLine - firstLine + 1, 0);

    /// Whole rows: the field may round the places it gives to pixels.
    int measure(int index) =>
        ((geometry.lineTop(firstLine + index) - top) / rowHeight).round();

    /// Fills the rows between two measured lines. Each call halves the lines,
    /// so it is at most as deep as their count has binary digits.
    void fill(int start, int end) {
      if ((rowsBefore[end] - rowsBefore[start]) == (end - start)) {
        for (int index = start + 1; index < end; index++) {
          rowsBefore[index] = rowsBefore[start] + index - start;
        }
      } else if ((end - start) > 1) {
        final int middle = (start + end) ~/ 2;

        rowsBefore[middle] = measure(middle);
        fill(start, middle);
        fill(middle, end);
      }
    }

    final int last = endLine - firstLine;

    if (last > 0) {
      rowsBefore[last] = measure(last);
      fill(0, last);
    }

    return THTextEditorLineWindow._(
      rowsBefore,
      firstLine: firstLine,
      top: top,
      rowHeight: rowHeight,
    );
  }

  /// The same lines at the same places, up to [endLine].
  THTextEditorLineWindow truncated(int endLine) {
    assert((endLine >= firstLine) && (endLine <= this.endLine));

    return THTextEditorLineWindow._(
      _rowsBefore.sublist(0, endLine - firstLine + 1),
      firstLine: firstLine,
      top: top,
      rowHeight: rowHeight,
    );
  }

  /// Whether [other] has the same lines at the same places.
  bool isAt(THTextEditorLineWindow other) =>
      (firstLine == other.firstLine) &&
      ((top - other.top).abs() < mpDoubleComparisonEpsilon) &&
      ((rowHeight - other.rowHeight).abs() < mpDoubleComparisonEpsilon) &&
      listEquals(_rowsBefore, other._rowsBefore);

  int get endLine => firstLine + _rowsBefore.length - 1;

  /// The top of [line], from the top of the text. A line outside the window
  /// is placed as if no line were wrapped between them.
  double lineTop(int line) {
    final int inside = line.clamp(firstLine, endLine);

    return top +
        ((_rowsBefore[inside - firstLine] + line - inside) * rowHeight);
  }
}
