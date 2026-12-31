// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:math' as math;

import 'package:flutter/rendering.dart' show RenderEditable;
import 'package:mapiah/src/auxiliary/th_text_editor_diagnostic.dart';
import 'package:mapiah/src/auxiliary/th_text_line_diff_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/widgets/th_text_editor_diagnostic_marker_widget.dart';
import 'package:material_ui/material_ui.dart';

/// The colors of the line marks, in the overview ruler and beside the line
/// numbers: those of VS Code's _Light Modern_ theme, for its
/// `editorGutter.addedBackground`, `editorGutter.modifiedBackground` and
/// `editorGutter.deletedBackground`.
const Color thTextEditorAddedLineColor = Color(0xFF2EA043);
const Color thTextEditorModifiedLineColor = Color(0xFF005FB8);
const Color thTextEditorRemovedLineColor = Color(0xFFF85149);

/// VS Code's `editorOverviewRuler.findMatchForeground`, opaque.
const Color thTextEditorFindMatchLineColor = Color(0xFFD18616);

/// VS Code doesn't tell the active find match apart in its ruler. This is the
/// find match color of its high contrast themes, darker than the other one.
const Color thTextEditorActiveFindMatchLineColor = Color(0xFFAB5A00);

/// VS Code's `editorOverviewRuler.selectionHighlightForeground`.
const Color thTextEditorSelectionLineColor = Color(0xCCA0A0A0);

/// The lanes of the overview ruler, from left to right, as in VS Code: some
/// kinds of marks have similar colors, and are told apart by their lane.
enum _THTextEditorOverviewRulerLane { changes, text, diagnostics }

/// What the overview ruler marks, in 0-based lines of a text of
/// [lineCount] lines.
class THTextEditorOverviewRulerMarks {
  final int lineCount;

  /// Lines added since the save.
  final List<THTextLineRange> addedLines;

  /// Lines modified since the save.
  final List<THTextLineRange> modifiedLines;

  /// Lines removed since the save were right before each of these lines.
  final List<int> removalLines;

  final List<THTextLineRange> findMatchLines;

  final THTextLineRange? activeFindMatchLines;

  final THTextLineRange? selectionLines;

  /// Line → its most severe diagnostic severity.
  final Map<int, THTextEditorDiagnosticSeverity> diagnosticLines;

  const THTextEditorOverviewRulerMarks({
    required this.lineCount,
    this.addedLines = const <THTextLineRange>[],
    this.modifiedLines = const <THTextLineRange>[],
    this.removalLines = const <int>[],
    this.findMatchLines = const <THTextLineRange>[],
    this.activeFindMatchLines,
    this.selectionLines,
    this.diagnosticLines = const <int, THTextEditorDiagnosticSeverity>{},
  });
}

/// Where lines are in the text field's content, in logical pixels from the
/// top of the text, so wrapped lines are placed right.
abstract interface class THTextEditorOverviewRulerGeometry {
  /// The top of [line].
  double lineTop(int line);

  /// The height of the whole text.
  double get textHeight;
}

/// Lines of the same height, with no wrapping.
class THTextEditorUniformLineGeometry
    implements THTextEditorOverviewRulerGeometry {
  final int lineCount;

  final double lineHeight;

  const THTextEditorUniformLineGeometry({
    required this.lineCount,
    required this.lineHeight,
  });

  @override
  double lineTop(int line) => line * lineHeight;

  @override
  double get textHeight => lineCount * lineHeight;
}

/// The lines as the main text field laid them out, wrapped lines included:
/// a line's top is measured at the caret of its first character.
class THTextEditorFieldLineGeometry
    implements THTextEditorOverviewRulerGeometry {
  final RenderEditable renderEditable;

  /// The offset where each line starts.
  final List<int> lineStarts;

  final double lineHeight;

  final int textLength;

  /// How many places were measured in the text field's layout, so tests can
  /// tell how many a key takes.
  @visibleForTesting
  static int measureCount = 0;

  const THTextEditorFieldLineGeometry({
    required this.renderEditable,
    required this.lineStarts,
    required this.lineHeight,
    required this.textLength,
  });

  /// The caret is centered on its row, so the row's top is half a line above
  /// the caret's center. The caret's rectangle is measured from the visible
  /// part of the field, so the field's scroll offset is added back.
  double _rowTop(int offset) {
    measureCount++;

    return renderEditable
            .getLocalRectForCaret(
              TextPosition(offset: offset.clamp(0, textLength)),
            )
            .center
            .dy +
        renderEditable.offset.pixels -
        (lineHeight / 2);
  }

  @override
  double lineTop(int line) {
    if (line <= 0) {
      return 0;
    }

    if (line >= lineStarts.length) {
      return textHeight;
    }

    return _rowTop(lineStarts[line]);
  }

  @override
  double get textHeight => _rowTop(textLength) + lineHeight;
}

/// A few lines of another geometry, measured once, with the lines between
/// them interpolated. Measuring a line in the text field's layout takes
/// about a third of a millisecond in a large file, and a search can mark
/// thousands of lines, while the ruler is only a few hundred pixels tall.
class THTextEditorSampledLineGeometry
    implements THTextEditorOverviewRulerGeometry {
  /// The measured lines, ascending, from 0 to the line count, whose top is
  /// the text's height.
  final List<int> _lines;

  final List<double> _tops;

  THTextEditorSampledLineGeometry._(this._lines, this._tops);

  /// Measures every line of [exact] when there are at most [maxSamples] of
  /// them with the end of the text, otherwise [maxSamples] lines evenly
  /// spread from the first line to the end of the text. [lines] gives the lines
  /// to measure instead, ascending, from 0 to [lineCount].
  factory THTextEditorSampledLineGeometry.measure(
    THTextEditorOverviewRulerGeometry exact, {
    required int lineCount,
    int maxSamples = mpTextEditorOverviewRulerMaxLineSamples,
    List<int>? lines,
  }) {
    final List<int> measuredLines =
        lines ?? _spreadLines(lineCount: lineCount, maxSamples: maxSamples);

    assert((measuredLines.first == 0) && (measuredLines.last == lineCount));

    return THTextEditorSampledLineGeometry._(measuredLines, <double>[
      for (final int line in measuredLines) exact.lineTop(line),
    ]);
  }

  static List<int> _spreadLines({
    required int lineCount,
    required int maxSamples,
  }) {
    final List<int> lines = <int>[];

    if ((lineCount + 1) <= maxSamples) {
      for (int line = 0; line <= lineCount; line++) {
        lines.add(line);
      }
    } else {
      for (int sample = 0; sample < maxSamples; sample++) {
        final int line = ((sample * lineCount) / (maxSamples - 1)).round();

        if (lines.isEmpty || (lines.last != line)) {
          lines.add(line);
        }
      }
    }

    return lines;
  }

  /// The lines whose places are not interpolated, the end of the text
  /// included.
  List<int> get measuredLines => List<int>.unmodifiable(_lines);

  /// How many lines were measured, the end of the text included.
  int get measuredLineCount => _lines.length;

  @override
  double lineTop(int line) {
    if (line <= _lines.first) {
      return _tops.first;
    }

    if (line >= _lines.last) {
      return _tops.last;
    }

    int low = 0;
    int high = _lines.length - 1;

    /// The last measured line at or before [line].
    while (low < high) {
      final int middle = (low + high + 1) ~/ 2;

      if (_lines[middle] <= line) {
        low = middle;
      } else {
        high = middle - 1;
      }
    }

    final int before = _lines[low];

    if (before == line) {
      return _tops[low];
    }

    final int after = _lines[low + 1];
    final double fraction = (line - before) / (after - before);

    return _tops[low] + ((_tops[low + 1] - _tops[low]) * fraction);
  }

  @override
  double get textHeight => _tops.last;
}

/// The text editor's overview ruler: a narrow strip at its right edge whose
/// height stands for the whole file, with dashes at the changed, matched,
/// selected and diagnosed lines and a box for the visible part. The changes
/// are in its left lane, the matches and the selection in the middle one and
/// the diagnostics in the right one. A click or
/// drag scrolls there. See
/// `docs/plans/2026-12-21-text-editor-overview-ruler.md`.
class THTextEditorOverviewRulerWidget extends StatelessWidget {
  final THTextEditorOverviewRulerMarks marks;

  /// Gives the current line positions; asked for at paint time, after the
  /// text field's layout.
  final THTextEditorOverviewRulerGeometry Function() geometry;

  final ScrollController scrollController;

  const THTextEditorOverviewRulerWidget({
    super.key,
    required this.marks,
    required this.geometry,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      key: const ValueKey('THTextEditorOverviewRulerWidget'),
      width: mpTextEditorOverviewRulerWidth,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double height = constraints.maxHeight;

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (TapDownDetails details) =>
                _scrollTo(details.localPosition.dy, height),
            onVerticalDragStart: (DragStartDetails details) =>
                _scrollTo(details.localPosition.dy, height),
            onVerticalDragUpdate: (DragUpdateDetails details) =>
                _scrollTo(details.localPosition.dy, height),
            child: CustomPaint(
              size: Size(mpTextEditorOverviewRulerWidth, height),
              painter: THTextEditorOverviewRulerPainter(
                marks: marks,
                geometry: geometry,
                scrollController: scrollController,
                viewportColor: colorScheme.onSurface.withValues(
                  alpha: mpTextEditorOverviewRulerViewportOpacity,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Scrolls the text so the part of the file at [y] of the ruler is in
  /// the middle of the view.
  void _scrollTo(double y, double rulerHeight) {
    if ((rulerHeight <= 0) || (scrollController.positions.length != 1)) {
      return;
    }

    final ScrollPosition position = scrollController.position;
    final double textHeight = geometry().textHeight;
    final double fraction = (y / rulerHeight).clamp(0.0, 1.0);
    final double target =
        (fraction * textHeight) - (position.viewportDimension / 2);

    scrollController.jumpTo(
      target.clamp(position.minScrollExtent, position.maxScrollExtent),
    );
  }
}

/// Paints [THTextEditorOverviewRulerWidget]; repaints when the text scrolls.
class THTextEditorOverviewRulerPainter extends CustomPainter {
  final THTextEditorOverviewRulerMarks marks;

  final THTextEditorOverviewRulerGeometry Function() geometry;

  final ScrollController scrollController;

  final Color viewportColor;

  THTextEditorOverviewRulerPainter({
    required this.marks,
    required this.geometry,
    required this.scrollController,
    required this.viewportColor,
  }) : super(repaint: scrollController);

  @override
  void paint(Canvas canvas, Size size) {
    if ((size.height <= 0) || (marks.lineCount <= 0)) {
      return;
    }

    final THTextEditorOverviewRulerGeometry lines = geometry();
    final double textHeight = lines.textHeight;

    if (textHeight <= 0) {
      return;
    }

    final double scale = size.height / textHeight;

    _paintViewport(canvas, size, scale);

    void paintRanges(
      Iterable<THTextLineRange> ranges,
      _THTextEditorOverviewRulerLane lane,
      Color color,
    ) {
      for (final THTextLineRange range in ranges) {
        _paintRange(canvas, size, lines, scale, range, lane, color);
      }
    }

    paintRanges(
      marks.modifiedLines,
      _THTextEditorOverviewRulerLane.changes,
      thTextEditorModifiedLineColor,
    );
    paintRanges(
      marks.addedLines,
      _THTextEditorOverviewRulerLane.changes,
      thTextEditorAddedLineColor,
    );

    for (final int line in marks.removalLines) {
      _paintRemoval(canvas, size, lines, scale, line);
    }

    paintRanges(
      marks.findMatchLines,
      _THTextEditorOverviewRulerLane.text,
      thTextEditorFindMatchLineColor,
    );
    paintRanges(
      <THTextLineRange>[?marks.activeFindMatchLines],
      _THTextEditorOverviewRulerLane.text,
      thTextEditorActiveFindMatchLineColor,
    );
    paintRanges(
      <THTextLineRange>[?marks.selectionLines],
      _THTextEditorOverviewRulerLane.text,
      thTextEditorSelectionLineColor,
    );

    /// Least severe first, so the most severe is drawn on top.
    for (final THTextEditorDiagnosticSeverity severity
        in THTextEditorDiagnosticSeverity.values.reversed) {
      paintRanges(
        thTextEditorOverviewRulerLineRuns(
          marks.diagnosticLines.entries
              .where(
                (MapEntry<int, THTextEditorDiagnosticSeverity> entry) =>
                    entry.value == severity,
              )
              .map(
                (MapEntry<int, THTextEditorDiagnosticSeverity> entry) =>
                    entry.key,
              ),
        ),
        _THTextEditorOverviewRulerLane.diagnostics,
        thTextEditorDiagnosticColor(severity),
      );
    }
  }

  double _laneWidth(Size size) =>
      size.width / _THTextEditorOverviewRulerLane.values.length;

  void _paintViewport(Canvas canvas, Size size, double scale) {
    if (scrollController.positions.length != 1) {
      return;
    }

    final ScrollPosition position = scrollController.position;

    if (!position.hasPixels || !position.hasViewportDimension) {
      return;
    }

    final double top = (position.pixels * scale).clamp(0.0, size.height);
    final double bottom =
        ((position.pixels + position.viewportDimension) * scale).clamp(
          0.0,
          size.height,
        );

    if (bottom <= top) {
      return;
    }

    canvas.drawRect(
      Rect.fromLTRB(0, top, size.width, bottom),
      Paint()..color = viewportColor,
    );
  }

  double _lineBottom(THTextEditorOverviewRulerGeometry lines, int end) =>
      (end >= marks.lineCount) ? lines.textHeight : lines.lineTop(end);

  void _paintRange(
    Canvas canvas,
    Size size,
    THTextEditorOverviewRulerGeometry lines,
    double scale,
    THTextLineRange range,
    _THTextEditorOverviewRulerLane lane,
    Color color,
  ) {
    final int start = range.start.clamp(0, marks.lineCount - 1);
    final int end = range.end.clamp(start + 1, marks.lineCount);
    final double top = lines.lineTop(start) * scale;
    final double bottom = _lineBottom(lines, end) * scale;
    final double height = math.max(
      bottom - top,
      mpTextEditorOverviewRulerMinDashHeight,
    );
    final double clampedTop = math.min(top, size.height - height);

    canvas.drawRect(
      Rect.fromLTWH(
        lane.index * _laneWidth(size),
        math.max(clampedTop, 0),
        _laneWidth(size),
        height,
      ),
      Paint()..color = color,
    );
  }

  void _paintRemoval(
    Canvas canvas,
    Size size,
    THTextEditorOverviewRulerGeometry lines,
    double scale,
    int line,
  ) {
    final double y = _lineBottom(lines, line) * scale;
    final double height = mpTextEditorOverviewRulerRemovalDashHeight;
    final double top = (y - (height / 2)).clamp(0.0, size.height - height);

    canvas.drawRect(
      Rect.fromLTWH(
        _THTextEditorOverviewRulerLane.changes.index * _laneWidth(size),
        top,
        _laneWidth(size),
        height,
      ),
      Paint()..color = thTextEditorRemovedLineColor,
    );
  }

  @override
  bool shouldRepaint(THTextEditorOverviewRulerPainter oldDelegate) => true;
}

/// [lines] as ranges of consecutive lines, sorted.
List<THTextLineRange> thTextEditorOverviewRulerLineRuns(Iterable<int> lines) {
  final List<int> sorted = lines.toSet().toList()..sort();
  final List<THTextLineRange> runs = <THTextLineRange>[];

  for (final int line in sorted) {
    if (runs.isNotEmpty && (runs.last.end == line)) {
      runs[runs.length - 1] = THTextLineRange(runs.last.start, line + 1);
    } else {
      runs.add(THTextLineRange(line, line + 1));
    }
  }

  return runs;
}
