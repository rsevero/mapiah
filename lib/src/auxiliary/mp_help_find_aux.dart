// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:markdown_widget/markdown_widget.dart';

/// The text a help page displays, in one string. Each paragraph, heading, list
/// item, table cell and line of code ends with a line break, so a search of
/// one line never finds text that goes from one to the next.
class MPHelpPageText {
  final String text;

  /// Where each block of the page starts in [text]: the blocks are the
  /// children of the page's list, such as a paragraph or a whole table.
  final List<int> _blockStarts;

  const MPHelpPageText._(this.text, this._blockStarts);

  factory MPHelpPageText.fromMarkdown(String markdown) {
    final _MPHelpTextCollector collector = _MPHelpTextCollector();

    _generator(collector, null).buildWidgets(markdown);

    return MPHelpPageText._(
      collector.text.toString(),
      List<int>.unmodifiable(collector.blockStarts),
    );
  }

  /// The index of the block that has the character at [offset].
  int blockAt(int offset) {
    final int next = _firstWhere(
      _blockStarts.length,
      (int index) => _blockStarts[index] > offset,
    );

    return next - 1;
  }
}

class MPHelpFindAux {
  /// Displays a page with [matches], which are ranges of its [MPHelpPageText],
  /// highlighted. It is for a single use: a page displayed again needs another.
  static MarkdownGenerator generator({
    required List<TextRange> matches,
    required int? activeMatchIndex,
  }) => _generator(
    _MPHelpTextCollector(),
    matches.isEmpty ? null : _MPHelpHighlighter(matches, activeMatchIndex),
  );

  /// Scrolls the least needed to show the active match, if it is in [block].
  static void showActiveMatch(RenderObject block) {
    if (block is RenderParagraph) {
      final TextSelection? selection = _activeMatchIn(block.text);

      if (selection != null) {
        final List<TextBox> boxes = block.getBoxesForSelection(selection);

        if (boxes.isNotEmpty) {
          final Rect rect = boxes.first.toRect();

          block.showOnScreen(
            rect: Rect.fromLTRB(
              rect.left,
              rect.top - mpHelpFindMatchMargin,
              rect.right,
              rect.bottom + mpHelpFindMatchMargin,
            ),
            duration: mpHelpFindScrollDuration,
          );
        }

        return;
      }
    }

    block.visitChildren(showActiveMatch);
  }

  /// The active match is known by its color: the links make new spans out of
  /// theirs, but keep the styles.
  static TextSelection? _activeMatchIn(InlineSpan text) {
    TextSelection? selection;
    int offset = 0;

    text.visitChildren((InlineSpan span) {
      final int length = (span is TextSpan)
          ? (span.text?.length ?? 0)
          : mpPlaceholderSpanLength;

      if ((length > 0) &&
          (span.style?.backgroundColor == mpActiveFindMatchColor)) {
        selection = TextSelection(
          baseOffset: offset,
          extentOffset: offset + length,
        );

        return false;
      }
      offset += length;

      return true;
    });

    return selection;
  }
}

/// The first index below [length] that passes [test], or [length]. Every index
/// after one that passes must pass too.
int _firstWhere(int length, bool Function(int index) test) {
  int low = 0;
  int high = length;

  while (low < high) {
    final int middle = (low + high) ~/ 2;

    if (test(middle)) {
      high = middle;
    } else {
      low = middle + 1;
    }
  }

  return low;
}

MarkdownGenerator _generator(
  _MPHelpTextCollector collector,
  _MPHelpHighlighter? highlighter,
) => MarkdownGenerator(
  generators: <SpanNodeGeneratorWithTag>[
    SpanNodeGeneratorWithTag(
      tag: MarkdownTag.code.name,
      generator: (md.Element element, MarkdownConfig config, _) =>
          _MPHelpCodeNode(config.code),
    ),
    SpanNodeGeneratorWithTag(
      tag: MarkdownTag.pre.name,
      generator: (
        md.Element element,
        MarkdownConfig config,
        WidgetVisitor visitor,
      ) => _MPHelpCodeBlockNode(element, config.pre, visitor, highlighter),
    ),
  ],
  textGenerator: (md.Node node, MarkdownConfig config, _) => (node is md.Text)
      ? _MPHelpTextNode(node.text, config.p.textStyle, highlighter)
      : null,
  spanNodeBuilder: (SpanNode block) {
    collector.addBlock(block);

    return TextSpan(children: <InlineSpan>[block.build()]);
  },
);

/// Gathers the text of the blocks of a page, in their order, and tells its
/// nodes where theirs is.
class _MPHelpTextCollector {
  final StringBuffer text = StringBuffer();
  final List<int> blockStarts = <int>[];
  bool _isLineEmpty = true;

  void addBlock(SpanNode block) {
    blockStarts.add(text.length);
    _add(block);
    _endLine();
  }

  void _add(SpanNode node) {
    switch (node) {
      case _MPHelpTextNode():
        node.start = text.length;
        _write(node.text.replaceAll('\n', ' '));
      case BrNode():
        _write(' ');
      case _MPHelpCodeBlockNode():
        _endLine();
        node.start = text.length;
        _write(node.lines.join('\n'));
        _endLine();
      case _MPHelpCodeNode() ||
          LinkNode() ||
          StrongNode() ||
          EmNode() ||
          DelNode():
        (node as ElementNode).children.forEach(_add);
      case ElementNode():
        _endLine();
        node.children.forEach(_add);
        _endLine();
      default:
        _endLine();
    }
  }

  void _write(String part) {
    if (part.isNotEmpty) {
      text.write(part);
      _isLineEmpty = false;
    }
  }

  void _endLine() {
    if (!_isLineEmpty) {
      text.write('\n');
      _isLineEmpty = true;
    }
  }
}

/// Gives the matches of a find bar their colors.
class _MPHelpHighlighter {
  final List<TextRange> matches;
  final int? activeMatchIndex;

  const _MPHelpHighlighter(this.matches, this.activeMatchIndex);

  /// [span], whose text starts at [start] of the page's, with its matches
  /// highlighted.
  TextSpan apply(TextSpan span, int start) {
    final String text = span.text ?? '';
    final List<InlineSpan> children = <InlineSpan>[
      if (text.isNotEmpty) ..._pieces(text, span.style, start),
    ];
    int childStart = start + text.length;

    for (final InlineSpan child in span.children ?? const <InlineSpan>[]) {
      if (child is TextSpan) {
        children.add(apply(child, childStart));
        childStart += child.toPlainText().length;
      } else {
        children.add(child);
      }
    }

    return TextSpan(style: span.style, children: children);
  }

  List<TextSpan> _pieces(String text, TextStyle? style, int start) {
    final int end = start + text.length;
    final List<TextSpan> pieces = <TextSpan>[];
    int cursor = start;

    for (
      int index = _firstWhere(
        matches.length,
        (int index) => matches[index].end > start,
      );
      (index < matches.length) && (matches[index].start < end);
      index++
    ) {
      final int matchStart = matches[index].start.clamp(start, end);
      final int matchEnd = matches[index].end.clamp(start, end);

      if (matchStart > cursor) {
        pieces.add(
          TextSpan(
            text: text.substring(cursor - start, matchStart - start),
            style: style,
          ),
        );
      }
      pieces.add(
        TextSpan(
          text: text.substring(matchStart - start, matchEnd - start),
          style: (style ?? const TextStyle()).copyWith(
            backgroundColor: (index == activeMatchIndex)
                ? mpActiveFindMatchColor
                : mpFindMatchColor,
          ),
        ),
      );
      cursor = matchEnd;
    }

    if (cursor < end) {
      pieces.add(TextSpan(text: text.substring(cursor - start), style: style));
    }

    return pieces;
  }
}

/// A [TextNode] that highlights its matches.
class _MPHelpTextNode extends TextNode {
  final _MPHelpHighlighter? highlighter;

  /// Where its text starts in the page's.
  int start = 0;

  _MPHelpTextNode(String text, TextStyle style, this.highlighter)
    : super(text: text, style: style);

  @override
  InlineSpan build() {
    final TextSpan span = TextSpan(
      text: text,
      style: style?.merge(parentStyle),
    );

    return highlighter?.apply(span, start) ?? span;
  }
}

/// A [CodeNode] made of its text nodes, so they highlight their matches.
class _MPHelpCodeNode extends ElementNode {
  final CodeConfig config;

  _MPHelpCodeNode(this.config);

  @override
  TextStyle get style => config.style.merge(parentStyle);
}

/// A [CodeBlockNode] that highlights its matches. It looks the same.
class _MPHelpCodeBlockNode extends ElementNode {
  final md.Element element;
  final PreConfig config;
  final WidgetVisitor visitor;
  final _MPHelpHighlighter? highlighter;

  /// Where its text starts in the page's.
  int start = 0;

  late final List<String> lines = element.textContent
      .trim()
      .split(WidgetVisitor.defaultSplitRegExp)
      .map((String line) => line.trimRight())
      .toList();

  _MPHelpCodeBlockNode(
    this.element,
    this.config,
    this.visitor,
    this.highlighter,
  );

  @override
  TextStyle get style => config.textStyle.merge(parentStyle);

  /// The language after the fence, as in `language-dart`.
  String get _language {
    final md.Node? code = element.children?.firstOrNull;
    final String? languageClass = (code is md.Element)
        ? code.attributes['class']
        : null;

    return languageClass?.split('-').last ?? config.language;
  }

  @override
  InlineSpan build() {
    final List<Widget> lineWidgets = <Widget>[];
    int lineStart = start;

    for (final String line in lines) {
      final TextSpan span = TextSpan(
        children: highLightSpans(
          line,
          language: _language,
          theme: config.theme,
          textStyle: style,
          styleNotMatched: config.styleNotMatched,
        ),
      );

      lineWidgets.add(
        ProxyRichText(
          highlighter?.apply(span, lineStart) ?? span,
          richTextBuilder: visitor.richTextBuilder,
        ),
      );
      lineStart += line.length + 1;
    }

    return WidgetSpan(
      child: Container(
        decoration: config.decoration,
        margin: config.margin,
        padding: config.padding,
        width: double.infinity,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: lineWidgets,
          ),
        ),
      ),
    );
  }
}
