// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/th_text_completion_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The text editor's autocomplete list: one row per suggested word, with its
/// kind, the highlighted one marked. It never takes the keyboard focus, so
/// the text field keeps it and typing goes on; the editor handles the keys.
class THTextEditorCompletionPopupWidget extends StatefulWidget {
  final List<THTextCompletionItem> items;

  final int highlightedIndex;

  /// The style of the suggested words: the editor's text style.
  final TextStyle textStyle;

  final double rowHeight;

  final ValueChanged<int> onSelected;

  const THTextEditorCompletionPopupWidget({
    super.key,
    required this.items,
    required this.highlightedIndex,
    required this.textStyle,
    required this.rowHeight,
    required this.onSelected,
  });

  /// The height of a list of [itemCount] rows of [rowHeight].
  static double heightFor(int itemCount, double rowHeight) {
    final int rows = (itemCount < mpTextEditorCompletionMaxVisibleItems)
        ? itemCount
        : mpTextEditorCompletionMaxVisibleItems;

    return rows * rowHeight;
  }

  @override
  State<THTextEditorCompletionPopupWidget> createState() =>
      _THTextEditorCompletionPopupWidgetState();
}

class _THTextEditorCompletionPopupWidgetState
    extends State<THTextEditorCompletionPopupWidget> {
  final ScrollController _scrollController = ScrollController();

  @override
  void didUpdateWidget(THTextEditorCompletionPopupWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if ((oldWidget.highlightedIndex != widget.highlightedIndex) ||
        (oldWidget.items != widget.items)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _revealHighlighted();
        }
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Scrolls the list so the highlighted row shows.
  void _revealHighlighted() {
    if (!_scrollController.hasClients) {
      return;
    }

    final double rowTop = widget.highlightedIndex * widget.rowHeight;
    final double rowBottom = rowTop + widget.rowHeight;
    final double viewTop = _scrollController.offset;
    final double viewBottom =
        viewTop + _scrollController.position.viewportDimension;

    if (rowTop < viewTop) {
      _scrollController.jumpTo(rowTop);
    } else if (rowBottom > viewBottom) {
      _scrollController.jumpTo(
        rowBottom - _scrollController.position.viewportDimension,
      );
    }
  }

  String _kindLabel(
    AppLocalizations appLocalizations,
    THTextCompletionKind kind,
  ) {
    switch (kind) {
      case THTextCompletionKind.keyword:
        return appLocalizations.textEditorCompletionKindKeyword;
      case THTextCompletionKind.option:
        return appLocalizations.textEditorCompletionKindOption;
      case THTextCompletionKind.value:
        return appLocalizations.textEditorCompletionKindValue;
      case THTextCompletionKind.pointType:
        return appLocalizations.textEditorCompletionKindPointType;
      case THTextCompletionKind.lineType:
        return appLocalizations.textEditorCompletionKindLineType;
      case THTextCompletionKind.areaType:
        return appLocalizations.textEditorCompletionKindAreaType;
      case THTextCompletionKind.id:
        return appLocalizations.textEditorCompletionKindLineId;
      case THTextCompletionKind.pointId:
        return appLocalizations.textEditorCompletionKindPointId;
      case THTextCompletionKind.firstLinePoint:
        return appLocalizations.textEditorCompletionKindFirstLinePoint;
      case THTextCompletionKind.lastLinePoint:
        return appLocalizations.textEditorCompletionKindLastLinePoint;
      case THTextCompletionKind.lineMark:
        return appLocalizations.textEditorCompletionKindLineMark;
      case THTextCompletionKind.station:
        return appLocalizations.textEditorCompletionKindStation;
      case THTextCompletionKind.survey:
        return appLocalizations.textEditorCompletionKindSurvey;
      case THTextCompletionKind.map:
        return appLocalizations.textEditorCompletionKindMap;
      case THTextCompletionKind.scrap:
        return appLocalizations.textEditorCompletionKindScrap;
      case THTextCompletionKind.layout:
        return appLocalizations.textEditorCompletionKindLayout;
      case THTextCompletionKind.file:
        return appLocalizations.textEditorCompletionKindFile;
      case THTextCompletionKind.folder:
        return appLocalizations.textEditorCompletionKindFolder;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = AppLocalizations.of(context);
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextStyle kindStyle = widget.textStyle.copyWith(
      color: colorScheme.onSurfaceVariant,
      fontSize:
          (widget.textStyle.fontSize ?? mpTextEditorFontSize) *
          mpTextEditorCompletionKindFontScale,
    );

    return ExcludeFocus(
      child: Material(
        elevation: 4,
        color: colorScheme.surfaceContainer,
        child: SizedBox(
          width: mpTextEditorCompletionPopupWidth,
          height: THTextEditorCompletionPopupWidget.heightFor(
            widget.items.length,
            widget.rowHeight,
          ),
          child: ListView.builder(
            controller: _scrollController,
            padding: EdgeInsets.zero,
            itemExtent: widget.rowHeight,
            itemCount: widget.items.length,
            itemBuilder: (BuildContext context, int index) {
              final THTextCompletionItem item = widget.items[index];
              final bool isHighlighted = index == widget.highlightedIndex;
              final String kind = _kindLabel(appLocalizations, item.kind);

              return Semantics(
                key: ValueKey<String>(
                  'THTextEditorWidget|CompletionItem|${item.label}',
                ),
                button: true,
                selected: isHighlighted,
                liveRegion: isHighlighted,
                label: '${item.label}, $kind',
                excludeSemantics: true,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => widget.onSelected(index),
                    child: ColoredBox(
                      color: isHighlighted
                          ? colorScheme.primaryContainer
                          : Colors.transparent,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: mpTextEditorCompletionRowPadding * 2,
                        ),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                item.label,
                                style: widget.textStyle.copyWith(
                                  color: isHighlighted
                                      ? colorScheme.onPrimaryContainer
                                      : colorScheme.onSurface,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(kind, style: kindStyle, maxLines: 1),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
