// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/widgets/th_text_editor_line_window.dart';
import 'package:mapiah/src/widgets/th_text_editor_overview_ruler_widget.dart';

/// Which lines an edit changed: those of the old text from [firstLine] to
/// [oldEndLine] became those of the new one from [firstLine] to [newEndLine],
/// both ends excluded. The lines before and after them are the same, so the
/// text field lays them out as before.
class THTextEditorLineEdit {
  final int firstLine;

  final int oldEndLine;

  final int newEndLine;

  const THTextEditorLineEdit({
    required this.firstLine,
    required this.oldEndLine,
    required this.newEndLine,
  });

  /// The lines that differ between [oldText] and [newText], whose lines start
  /// at [oldLineStarts] and [newLineStarts]: those that the common start and
  /// the common end of the texts don't cover.
  factory THTextEditorLineEdit.between({
    required String oldText,
    required List<int> oldLineStarts,
    required String newText,
    required List<int> newLineStarts,
  }) {
    final int shortest = (oldText.length < newText.length)
        ? oldText.length
        : newText.length;
    int prefix = 0;

    while ((prefix < shortest) &&
        (oldText.codeUnitAt(prefix) == newText.codeUnitAt(prefix))) {
      prefix++;
    }

    int suffix = 0;

    while ((suffix < (shortest - prefix)) &&
        (oldText.codeUnitAt(oldText.length - 1 - suffix) ==
            newText.codeUnitAt(newText.length - 1 - suffix))) {
      suffix++;
    }

    /// A line that starts right where the common end does may have lost the
    /// line break before it: it counts as changed.
    final int oldEndLine = _firstLineAfter(
      oldLineStarts,
      oldText.length - suffix,
    );

    return THTextEditorLineEdit(
      firstLine: _firstLineAfter(oldLineStarts, prefix) - 1,
      oldEndLine: oldEndLine,
      newEndLine: oldEndLine + newLineStarts.length - oldLineStarts.length,
    );
  }

  /// The first line that starts after [offset], or the line count.
  static int _firstLineAfter(List<int> lineStarts, int offset) {
    int low = 0;
    int high = lineStarts.length;

    while (low < high) {
      final int middle = (low + high) ~/ 2;

      if (lineStarts[middle] <= offset) {
        low = middle + 1;
      } else {
        high = middle;
      }
    }

    return low;
  }
}

/// The places of the lines of a text, asked to [exact], the layout of the text
/// field, only once for each line. [afterEdit] keeps them for the lines that an
/// edit left as they were: measuring a line takes a while in a large file, and
/// the overview ruler and the line numbers need hundreds of them.
class THTextEditorLineMeasures implements THTextEditorOverviewRulerGeometry {
  final THTextEditorOverviewRulerGeometry exact;

  final int lineCount;

  /// The height of one row: a line has a whole number of them.
  final double rowHeight;

  final int maxSamples;

  final Map<int, double> _tops;

  double? _textHeight;

  /// The lines measured for the overview ruler, ascending, from 0 to
  /// [lineCount], or null when none were chosen yet.
  List<int>? _sampleLines;

  THTextEditorSampledLineGeometry? _samples;

  /// The lines of the last [window].
  int _windowFirstLine = 0;
  int _windowEndLine = 0;

  THTextEditorLineMeasures({
    required this.exact,
    required this.lineCount,
    required this.rowHeight,
    this.maxSamples = mpTextEditorOverviewRulerMaxLineSamples,
  }) : assert(maxSamples > 1),
       _tops = <int, double>{};

  /// The measures of the text after [edit], which [newExact] lays out with the
  /// same width and the same style. All the lines after the edit moved by as
  /// much as the end of the text, so one measure places them all. Only those
  /// of the ruler and of the last window are kept.
  THTextEditorLineMeasures afterEdit(
    THTextEditorLineEdit edit, {
    required THTextEditorOverviewRulerGeometry newExact,
  }) {
    final int addedLines = edit.newEndLine - edit.oldEndLine;
    final THTextEditorLineMeasures measures = THTextEditorLineMeasures(
      exact: newExact,
      lineCount: lineCount + addedLines,
      rowHeight: rowHeight,
      maxSamples: maxSamples,
    );
    final double? oldTextHeight = _textHeight;

    if (oldTextHeight == null) {
      return measures;
    }

    /// Whole rows: the field may round the places it gives to pixels.
    final int addedRows = ((measures.textHeight - oldTextHeight) / rowHeight)
        .round();
    final double shift = addedRows * rowHeight;

    void keep(int line) {
      final double? top = _tops[line];

      if (top == null) {
        return;
      }

      if (line <= edit.firstLine) {
        measures._tops[line] = top;
      } else if (line >= edit.oldEndLine) {
        measures._tops[line + addedLines] = top + shift;
      }
    }

    for (int line = _windowFirstLine; line <= _windowEndLine; line++) {
      keep(line);
    }

    final List<int>? sampleLines = _sampleLines;

    if ((sampleLines != null) && (sampleLines.length <= (2 * maxSamples))) {
      sampleLines.forEach(keep);
      measures._sampleLines = measures._closeGaps(<int>[
        for (final int line in sampleLines)
          if (line <= edit.firstLine)
            line
          else if ((line >= edit.oldEndLine) && (line < lineCount))
            line + addedLines,
        measures.lineCount,
      ]);
    }

    return measures;
  }

  /// [lines] with others between those too far from each other, so that they
  /// are never farther than when they are evenly spread.
  List<int> _closeGaps(List<int> lines) {
    final int longestGap = (lineCount / (maxSamples - 1)).ceil();
    final List<int> closed = <int>[lines.first];

    for (int index = 1; index < lines.length; index++) {
      final int start = lines[index - 1];
      final int gap = lines[index] - start;
      final int parts = (gap / longestGap).ceil();

      for (int part = 1; part <= parts; part++) {
        closed.add(start + ((gap * part) ~/ parts));
      }
    }

    return closed;
  }

  @override
  double lineTop(int line) {
    if (line <= 0) {
      return 0;
    }

    if (line >= lineCount) {
      return textHeight;
    }

    return _tops[line] ??= exact.lineTop(line);
  }

  @override
  double get textHeight => _textHeight ??= exact.textHeight;

  /// The lines the overview ruler places, with the others between them.
  THTextEditorSampledLineGeometry samples() {
    final THTextEditorSampledLineGeometry samples = _samples ??=
        THTextEditorSampledLineGeometry.measure(
          this,
          lineCount: lineCount,
          maxSamples: maxSamples,
          lines: _sampleLines,
        );

    _sampleLines = samples.measuredLines;

    return samples;
  }

  /// The rows of the lines from [firstLine] to [endLine].
  THTextEditorLineWindow window({
    required int firstLine,
    required int endLine,
  }) {
    final THTextEditorLineWindow window = THTextEditorLineWindow.measure(
      this,
      firstLine: firstLine,
      endLine: endLine,
      rowHeight: rowHeight,
    );

    /// The window measured only some of its lines, and knows them all.
    for (int line = firstLine; line < endLine; line++) {
      _tops.putIfAbsent(line, () => window.lineTop(line));
    }

    _windowFirstLine = firstLine;
    _windowEndLine = endLine;

    return window;
  }
}
