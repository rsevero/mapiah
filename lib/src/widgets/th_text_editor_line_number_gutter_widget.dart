// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:math' as math;

import 'package:mapiah/src/auxiliary/th_text_editor_diagnostic.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/th_text_editor_diagnostic_marker_widget.dart';
import 'package:mapiah/src/widgets/th_text_editor_line_window.dart';
import 'package:material_ui/material_ui.dart';

/// Line-number gutter for [THTextEditorWidget], synchronized with the
/// editor's vertical scroll offset via [scrollController].
///
/// One number per logical line, at its first row when the field wraps it,
/// right-aligned and padded to the width of the longest line number. The
/// current line is highlighted, and lines with diagnostics get a dot in
/// their most severe diagnostic's color. Hovering such a line's dot or
/// number shows its diagnostics' messages, from [diagnosticsByLine].
class THTextEditorLineNumberGutterWidget extends StatelessWidget {
  final int lineCount;

  final int currentLine;

  /// Line → its most severe diagnostic severity.
  final Map<int, THTextEditorDiagnosticSeverity> diagnosticLines;

  /// Line → its diagnostics, most severe first, whose messages its row
  /// shows on hover.
  final Map<int, List<THTextEditorDiagnostic>> diagnosticsByLine;

  final ScrollController scrollController;

  /// The height of one editor row.
  final double lineHeight;

  /// The lines whose numbers are built, with their places. By default, all of
  /// them, one row each.
  final THTextEditorLineWindow? lineWindow;

  /// The height of the field's text. By default, one row for each line.
  final double? contentHeight;

  /// The font size of the editor text, which the line numbers share.
  final double fontSize;

  /// The marks of the lines, laid over the gutter's right padding, as tall as
  /// the text.
  final Widget? lineMarks;

  const THTextEditorLineNumberGutterWidget({
    super.key,
    required this.lineCount,
    required this.currentLine,
    required this.diagnosticLines,
    this.diagnosticsByLine = const <int, List<THTextEditorDiagnostic>>{},
    required this.scrollController,
    this.lineHeight = mpTextEditorFontSize * mpTextEditorLineHeight,
    this.fontSize = mpTextEditorFontSize,
    this.lineWindow,
    this.contentHeight,
    this.lineMarks,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextStyle numberStyle = TextStyle(
      fontFamily: mpMonospaceFontFamily,
      fontFamilyFallback: mpMonospaceFontFamilyFallback,
      fontSize: fontSize,
    );

    /// Measured as the numbers are drawn: on the inherited style, whose
    /// letter spacing counts too.
    final double numberWidth = _maxNumberWidth(
      context,
      DefaultTextStyle.of(context).style
          .merge(numberStyle.copyWith(fontWeight: FontWeight.bold)),
    );
    final double contentWidth = (mpTextEditorDiagnosticMarkerSize + numberWidth)
        .clamp(mpTextEditorLineNumberGutterMinWidth, double.infinity);

    final THTextEditorLineWindow window =
        lineWindow ??
        THTextEditorLineWindow.uniform(
          firstLine: 0,
          endLine: lineCount,
          rowHeight: lineHeight,
        );

    return SizedBox(
      width: contentWidth + mpTextEditorLineNumberGutterPadding * 2,
      child: SingleChildScrollView(
        controller: scrollController,
        physics: const NeverScrollableScrollPhysics(),
        child: SizedBox(
          height: contentHeight ?? (lineCount * lineHeight),
          child: Stack(
            children: <Widget>[
              /// The window may still be the one of a longer text.
              for (
                int line = window.firstLine;
                line < math.min(window.endLine, lineCount);
                line++
              )
                Positioned(
                  top: window.lineTop(line),
                  left: 0,
                  right: 0,
                  height: lineHeight,
                  child: _buildRow(context, line, numberStyle, colorScheme),
                ),
              if (lineMarks != null)
                Positioned(
                  top: 0,
                  right: 0,
                  bottom: 0,
                  width: mpTextEditorLineNumberGutterPadding,
                  child: IgnorePointer(child: lineMarks),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// The number of the line [index], with the dot of its diagnostics.
  Widget _buildRow(
    BuildContext context,
    int index,
    TextStyle numberStyle,
    ColorScheme colorScheme,
  ) {
    final bool isCurrentLine = index == currentLine;
    final THTextEditorDiagnosticSeverity? diagnosticSeverity =
        diagnosticLines[index];

    final List<THTextEditorDiagnostic>? lineDiagnostics =
        diagnosticsByLine[index];
    final Widget row = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: mpTextEditorLineNumberGutterPadding,
      ),
      child: Row(
        children: <Widget>[
          if (diagnosticSeverity != null)
            Container(
              width: mpTextEditorDiagnosticMarkerSize,
              height: mpTextEditorDiagnosticMarkerSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: thTextEditorDiagnosticColor(diagnosticSeverity),
              ),
            )
          else
            SizedBox(width: mpTextEditorDiagnosticMarkerSize),
          Expanded(
            child: Text(
              '${index + 1}',
              textAlign: TextAlign.right,
              maxLines: 1,
              softWrap: false,
              style: numberStyle.copyWith(
                color: isCurrentLine
                    ? colorScheme.onSurface
                    : colorScheme.onSurfaceVariant,
                fontWeight: isCurrentLine ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );

    if ((lineDiagnostics == null) || lineDiagnostics.isEmpty) {
      return row;
    }

    return Tooltip(
      key: ValueKey('THTextEditorLineNumberGutterTooltip|$index'),
      message: thTextEditorDiagnosticMessages(
        lineDiagnostics,
        () => AppLocalizations.of(context),
      ),
      child: row,
    );
  }

  /// The width of the widest line number in [style], the current line's
  /// bold one: every digit is measured, so it also holds in a font whose
  /// digits differ in width.
  double _maxNumberWidth(BuildContext context, TextStyle style) {
    final int digitCount = lineCount.toString().length;
    final TextScaler textScaler = MediaQuery.textScalerOf(context);
    double widest = 0;

    for (int digit = 0; digit <= 9; digit++) {
      final TextPainter painter = TextPainter(
        text: TextSpan(text: '$digit' * digitCount, style: style),
        textDirection: TextDirection.ltr,
        textScaler: textScaler,
        maxLines: 1,
      )..layout();

      if (painter.width > widest) {
        widest = painter.width;
      }
      painter.dispose();
    }

    return widest.ceilToDouble();
  }
}

/// Convenience for building the map consumed by
/// [THTextEditorLineNumberGutterWidget.diagnosticLines]: each diagnostic line
/// with its most severe severity. Line-less diagnostics are left out.
Map<int, THTextEditorDiagnosticSeverity> thTextEditorDiagnosticLines(
  List<THTextEditorDiagnostic> diagnostics,
) {
  final Map<int, THTextEditorDiagnosticSeverity> lines =
      <int, THTextEditorDiagnosticSeverity>{};

  for (final THTextEditorDiagnostic diagnostic in diagnostics) {
    final int? line = diagnostic.line;

    if (line == null) {
      continue;
    }

    final THTextEditorDiagnosticSeverity? current = lines[line];

    if ((current == null) || (diagnostic.severity.index < current.index)) {
      lines[line] = diagnostic.severity;
    }
  }

  return lines;
}
