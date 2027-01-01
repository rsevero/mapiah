// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:math' as math;

import 'package:mapiah/src/auxiliary/th_text_line_diff_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/widgets/th_text_editor_line_window.dart';
import 'package:mapiah/src/widgets/th_text_editor_overview_ruler_widget.dart';
import 'package:material_ui/material_ui.dart';

/// The stripe between the text editor's line numbers and its text: the marks
/// of the overview ruler, in the same colors, beside the lines themselves. The
/// diagnostics are left out, since the gutter shows them as dots.
class THTextEditorLineMarksWidget extends StatelessWidget {
  final THTextEditorOverviewRulerMarks marks;

  /// The lines whose marks are drawn, with their places.
  final THTextEditorLineWindow lineWindow;

  const THTextEditorLineMarksWidget({
    super.key,
    required this.marks,
    required this.lineWindow,
  });

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.infinite,
    painter: THTextEditorLineMarksPainter(marks: marks, lineWindow: lineWindow),
  );
}

/// Paints [THTextEditorLineMarksWidget].
class THTextEditorLineMarksPainter extends CustomPainter {
  final THTextEditorOverviewRulerMarks marks;

  final THTextEditorLineWindow lineWindow;

  const THTextEditorLineMarksPainter({
    required this.marks,
    required this.lineWindow,
  });

  /// The most important kind last, on top.
  @override
  void paint(Canvas canvas, Size size) {
    _paintRanges(
      canvas,
      size,
      marks.modifiedLines,
      thTextEditorModifiedLineColor,
    );
    _paintRanges(canvas, size, marks.addedLines, thTextEditorAddedLineColor);
    _paintRanges(
      canvas,
      size,
      marks.findMatchLines,
      thTextEditorFindMatchLineColor,
    );
    _paintRanges(canvas, size, <THTextLineRange>[
      ?marks.activeFindMatchLines,
    ], thTextEditorActiveFindMatchLineColor);
    _paintRanges(canvas, size, <THTextLineRange>[
      ?marks.selectionLines,
    ], thTextEditorSelectionLineColor);

    /// Between two lines, so it hides no other mark.
    for (final int line in marks.removalLines) {
      if ((line >= lineWindow.firstLine) && (line <= lineWindow.endLine)) {
        _paintRemoval(canvas, size, line);
      }
    }
  }

  void _paintRanges(
    Canvas canvas,
    Size size,
    List<THTextLineRange> ranges,
    Color color,
  ) {
    final Paint paint = Paint()..color = color;

    for (final THTextLineRange range in ranges) {
      final int start = math.max(range.start, lineWindow.firstLine);
      final int end = math.min(range.end, lineWindow.endLine);

      if (start >= end) {
        continue;
      }

      canvas.drawRect(
        Rect.fromLTRB(
          (size.width - mpTextEditorLineMarkWidth) / 2,
          lineWindow.lineTop(start),
          (size.width + mpTextEditorLineMarkWidth) / 2,
          lineWindow.lineTop(end),
        ),
        paint,
      );
    }
  }

  void _paintRemoval(Canvas canvas, Size size, int line) {
    final double top =
        (lineWindow.lineTop(line) - (mpTextEditorLineMarkRemovalHeight / 2))
            .clamp(
              0.0,
              math.max(0.0, size.height - mpTextEditorLineMarkRemovalHeight),
            );

    canvas.drawRect(
      Rect.fromLTWH(0, top, size.width, mpTextEditorLineMarkRemovalHeight),
      Paint()..color = thTextEditorRemovedLineColor,
    );
  }

  @override
  bool shouldRepaint(THTextEditorLineMarksPainter oldDelegate) => true;
}
