// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart' show RenderEditable;
import 'package:flutter/services.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/src/auxiliary/mp_edit_command_aux.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/auxiliary/mp_text_context_menu_aux.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/auxiliary/mp_project_undo_aux.dart';
import 'package:mapiah/src/auxiliary/th2_object_ids_aux.dart';
import 'package:mapiah/src/auxiliary/mp_text_undo_history.dart';
import 'package:mapiah/src/auxiliary/mp_typing_pause.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_font_aux.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut_aux.dart';
import 'package:mapiah/src/auxiliary/th_text_completion_aux.dart';
import 'package:mapiah/src/auxiliary/th_text_completion_disk_cache.dart';
import 'package:mapiah/src/auxiliary/th_text_completion_names_aux.dart';
import 'package:mapiah/src/auxiliary/th_text_editor_diagnostic.dart';
import 'package:mapiah/src/auxiliary/th_text_editor_fold_aux.dart';
import 'package:mapiah/src/auxiliary/th_text_editor_syntax_highlighter.dart';
import 'package:mapiah/src/auxiliary/th_text_line_diff_aux.dart';
import 'package:mapiah/src/auxiliary/th_text_toggle_comment_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th_text_editor_buffer.dart';
import 'package:mapiah/src/controllers/th_text_editor_find_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/mp_text_editor_autocomplete.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/th_text_editor_completion_popup_widget.dart';
import 'package:mapiah/src/widgets/th_text_editor_context_menu_button_widget.dart';
import 'package:mapiah/src/widgets/th_text_editor_diagnostic_marker_widget.dart';
import 'package:mapiah/src/widgets/th_text_editor_line_marks_widget.dart';
import 'package:mapiah/src/widgets/th_text_editor_line_number_gutter_widget.dart';
import 'package:mapiah/src/widgets/th_text_editor_line_window.dart';
import 'package:mapiah/src/widgets/th_text_editor_overview_ruler_widget.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

final RegExp _thTextEditorLeadingWhitespaceRegExp = RegExp(r'^[ \t]*');
final RegExp _thTextEditorFirstWordRegExp = RegExp(r'^([a-z]+)');
final RegExp _thTextEditorFirstWhitespaceDelimitedWordRegExp = RegExp(
  r'^([^ \t]+)',
);

const Map<THTextEditorTokenType, Color> _thTextEditorTokenColors =
    <THTextEditorTokenType, Color>{
      THTextEditorTokenType.keyword: Color(0xFF7F0055),
      THTextEditorTokenType.directive: Color(0xFF7F0055),
      THTextEditorTokenType.option: Color(0xFF0000C0),
      THTextEditorTokenType.comment: Color(0xFF808080),
      THTextEditorTokenType.string: Color(0xFF2A9D2A),
      THTextEditorTokenType.number: Color(0xFF9D4B00),
      THTextEditorTokenType.stationReference: Color(0xFF006D9D),
      THTextEditorTokenType.punctuation: Color(0xFF444444),
      THTextEditorTokenType.setting: Color(0xFF8A6D00),
      THTextEditorTokenType.plain: Color(0xFF000000),
    };

/// The text style of the main field and of the syntax overlay drawn over
/// it. The field merges it with the theme's, the overlay doesn't, so every
/// property that changes where a character goes is set here: otherwise the
/// field's caret, drawn on its transparent text, drifts away from the
/// visible overlay text (the Material 3 theme spaces letters by 0.5).
TextStyle _thTextEditorTextStyleFor(double fontSize, String fontFamily) {
  return TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: MPFontAux.fallbackFor(fontFamily),
    fontSize: fontSize,
    height: mpTextEditorLineHeight,
    fontWeight: FontWeight.normal,
    fontStyle: FontStyle.normal,
    letterSpacing: 0,
    wordSpacing: 0,
  );
}

/// Forces every row of the main field and of the syntax overlay to one
/// height, which the gutter, the markers and navigation measure.
StrutStyle _thTextEditorStrutStyleFor(double fontSize, String fontFamily) {
  return StrutStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: MPFontAux.fallbackFor(fontFamily),
    fontSize: fontSize,
    height: mpTextEditorLineHeight,
    forceStrutHeight: true,
  );
}

/// Keeps the focus in an editor field when the user clicks outside it, for
/// example on a toolbar button such as Save. Flutter's default unfocuses the
/// field on desktop, which moves the focus to the route's scope, above the
/// page shortcuts, so F2, Ctrl+S and F1 stopped working until the user
/// clicked back into the text. Clicking another focusable widget, such as a
/// tree row or another text field, still moves the focus there.
void _keepFocusOnTapOutside(PointerDownEvent event) {}

/// Those of VS Code's light theme, for its `editor.findMatchHighlightBackground`
/// and `editor.findMatchBackground`.
const Color _thTextEditorFindMatchColor = Color(0x55EA5C00);
const Color _thTextEditorActiveFindMatchColor = Color(0xFFA8AC94);

/// Editor surface for one text buffer: a line-number gutter, an editable
/// text area with a lexical syntax-highlighting overlay, and diagnostic
/// markers.
///
/// Reads and writes go through [controller]; this widget owns only local
/// text-field wiring (scroll sync, cursor tracking and keyboard shortcuts).
/// Undo and redo go to the buffer's history
/// (`docs/plans/2026-12-16-text-file-undo-history.md`), never to the field's
/// own.
class THTextEditorWidget extends StatefulWidget {
  final THTextEditorBuffer controller;

  /// Shown at the start of the toolbar, before its ordinary actions.
  final List<Widget> leadingToolbarActions;

  const THTextEditorWidget({
    super.key,
    required this.controller,
    this.leadingToolbarActions = const <Widget>[],
  });

  @override
  State<THTextEditorWidget> createState() => _THTextEditorWidgetState();
}

class _THTextEditorWidgetState extends State<THTextEditorWidget> {
  late final TextEditingController _textEditingController;
  late final ScrollController _textScrollController;
  late final ScrollController _gutterScrollController;
  late final ScrollController _overlayScrollController;
  late final TextEditingController _findEditingController;
  late final TextEditingController _replaceEditingController;
  late final FocusNode _findFieldFocusNode;
  late final FocusNode _replaceFieldFocusNode;
  bool _isSyncingFromController = false;
  bool _isSyncingFindFromController = false;
  bool _isSyncingReplaceFromController = false;
  bool _isReplaceRowExpanded = false;
  bool _isNavigationScheduled = false;
  int? _lastAppliedActiveMatchIndex;
  int? _lastAppliedFindQueryRevision;
  late int _lastBaselineRevision;

  /// The last value the buffer accepted or that was synced from it.
  late TextEditingValue _lastAcceptedValue;

  /// The open autocomplete list's suggestions, or `null` while it is closed.
  THTextCompletionResult? _completion;

  /// The highlighted suggestion of [_completion].
  int _completionIndex = 0;

  /// Whether [_completion] was asked for (with its shortcut, or inserting an item
  /// whose next word has suggestions), so it keeps an empty word and an
  /// exact match open.
  bool _isCompletionExplicit = false;

  /// Where the completed word starts, as the caret rectangle there, in the
  /// coordinates of [_editorStackKey]'s stack: the list's anchor. `null`
  /// until measured after the frame that opens the list.
  Rect? _completionAnchor;

  /// The project names of the open list, built when it opens and kept
  /// while it stays open.
  THTextCompletionNames? _completionNames;

  /// Whether the list being computed was asked for, for a read from disk
  /// it waits on.
  bool _isCompletionRequestExplicit = false;

  /// The field's value when the list waited on a read from disk, so it is
  /// shown when the read arrives, unless the text or the caret changed
  /// meanwhile.
  TextEditingValue? _diskWaitValue;

  bool _isDiskWaitExplicit = false;

  late final THTextCompletionDiskCache<List<THTextCompletionPathEntry>>
  _completionFolders = THTextCompletionDiskCache.folders(
    onLoaded: _onCompletionDiskRead,
  );

  late final THTextCompletionDiskCache<THTextCompletionTH2Ids>
  _completionTH2Ids = THTextCompletionDiskCache.th2Ids(
    onLoaded: _onCompletionDiskRead,
  );

  /// The main field's scroll offset when the list opened: scrolling the text
  /// closes it.
  double _completionScrollOffset = 0;

  /// Whether this editor already showed a change with the lines around it: see
  /// [_jumpToChange].
  bool _wasChangeShown = false;

  /// Set while an inserted item changes the field, so the change doesn't
  /// close or recompute the list.
  bool _isApplyingCompletion = false;

  final GlobalKey _editorStackKey = GlobalKey();

  /// The text [_lineStarts] were computed for.
  String? _lineStartsText;

  /// The offset where each line of [_lineStartsText] starts.
  List<int> _lineStarts = const <int>[0];

  /// The overview ruler's changed lines, with the saved text and the
  /// content they were computed from.
  THTextLineDiff _overviewRulerDiff = THTextLineDiff.empty;
  String? _overviewRulerDiffSaved;
  String? _overviewRulerDiffContent;

  /// Delays the overview ruler's diff of a large file until typing pauses.
  Timer? _overviewRulerDiffTimer;

  /// The overview ruler's line positions, with the text, field width and
  /// line height they were measured for.
  THTextEditorSampledLineGeometry? _rulerGeometry;
  String? _rulerGeometryText;
  double? _rulerGeometryWidth;
  double? _rulerGeometryLineHeight;

  /// The lines the syntax overlay lays out and the gutter numbers: the
  /// visible ones and a margin around them. Laying out every line of a large
  /// file took many seconds. It is measured after a frame or on scroll, never
  /// while building: the field may then be one that is being replaced.
  THTextEditorLineWindow _overlayWindow = THTextEditorLineWindow.uniform(
    firstLine: 0,
    endLine: 0,
    rowHeight: mpTextEditorFontSize * mpTextEditorLineHeight,
  );

  /// Whether the overlay's window was measured from the field's layout,
  /// rather than estimated from the scroll offset.
  bool _isOverlayWindowMeasured = false;

  /// The text and the width of the field [_overlayWindow] was measured for:
  /// scrolling measures nothing again.
  String? _overlayWindowText;
  double? _overlayWindowWidth;

  /// How tall the field's text is, measured with [_overlayWindow].
  double _overlayContentHeight = 0;

  /// The text scaler of the main field, which the overlay shares.
  TextScaler _textScaler = TextScaler.noScaling;

  /// The measured height of one row of the main field.
  double _lineHeight = mpTextEditorFontSize * mpTextEditorLineHeight;

  TextScaler? _measuredTextScaler;

  /// The font size from the `TextEditor_FontSize` setting.
  double _fontSize = mpTextEditorFontSize;

  double? _measuredFontSize;

  String? _measuredFontFamily;

  TextStyle _thTextEditorTextStyle = _thTextEditorTextStyleFor(
    mpTextEditorFontSize,
    mpMonospaceFontFamily,
  );

  StrutStyle _thTextEditorStrutStyle = _thTextEditorStrutStyleFor(
    mpTextEditorFontSize,
    mpMonospaceFontFamily,
  );

  THTextEditorBuffer get _buffer => widget.controller;

  THTextEditorFindController get _find => widget.controller.find;

  bool get _isTH2 => _buffer.language == THTextEditorLanguage.th2;

  @override
  void initState() {
    super.initState();

    /// A valid selection from the start: focusing a field whose selection
    /// is invalid puts the cursor at the end of the text.
    _textEditingController = TextEditingController.fromValue(
      TextEditingValue(
        text: _buffer.content,
        selection: const TextSelection.collapsed(offset: 0),
      ),
    );
    _lastAcceptedValue = _textEditingController.value;
    _textEditingController.addListener(_onTextEditingChanged);
    _buffer.textFieldFocusNode.addListener(_onTextFieldFocusChanged);
    _textScrollController = ScrollController(
      initialScrollOffset: _buffer.lastScrollOffset,
    );
    _textScrollController.addListener(_onTextScrolled);
    _gutterScrollController = ScrollController();
    _overlayScrollController = ScrollController();
    _findEditingController = TextEditingController(text: _find.findQuery);
    _findEditingController.addListener(_onFindEditingChanged);
    _replaceEditingController = TextEditingController(text: _find.replaceQuery);
    _replaceEditingController.addListener(_onReplaceEditingChanged);
    _findFieldFocusNode = FocusNode();
    _replaceFieldFocusNode = FocusNode();
    _lastBaselineRevision = _buffer.baselineRevision;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _syncScrollFollowers();
      }
    });
  }

  @override
  void dispose() {
    _overviewRulerDiffTimer?.cancel();
    _findTypingPause.dispose();
    _textEditingController.removeListener(_onTextEditingChanged);
    _buffer.textFieldFocusNode.removeListener(_onTextFieldFocusChanged);
    _textEditingController.dispose();
    _textScrollController.removeListener(_onTextScrolled);
    _textScrollController.dispose();
    _gutterScrollController.dispose();
    _overlayScrollController.dispose();
    _findEditingController.removeListener(_onFindEditingChanged);
    _findEditingController.dispose();
    _replaceEditingController.removeListener(_onReplaceEditingChanged);
    _replaceEditingController.dispose();
    _findFieldFocusNode.dispose();
    _replaceFieldFocusNode.dispose();
    _completionFolders.dispose();
    _completionTH2Ids.dispose();
    super.dispose();
  }

  /// Waits for a pause in typing in the find field before searching.
  final MPTypingPause _findTypingPause = MPTypingPause();

  void _onFindEditingChanged() {
    if (_isSyncingFindFromController ||
        (_findEditingController.text == _find.findQuery)) {
      _findTypingPause.cancel();

      return;
    }

    _findTypingPause.schedule(_applyFindQuery);

    /// An emptied field clears the search at once: there is nothing to scan.
    if (_findEditingController.text.isEmpty) {
      _findTypingPause.flush();
    }
  }

  /// Searches for the find field's text.
  void _applyFindQuery() {
    if (!mounted) {
      return;
    }

    _find.setFindQuery(_findEditingController.text);
  }

  /// Closes the find bar, dropping a search still waiting for a pause.
  void _closeFindBar() {
    _findTypingPause.cancel();
    _find.closeFindBar();
  }

  /// Runs [action] of the find bar on the find field's current text.
  void _withFindQueryApplied(VoidCallback action) {
    _findTypingPause.flush();
    action();
  }

  void _onReplaceEditingChanged() {
    if (_isSyncingReplaceFromController) {
      return;
    }

    _find.setReplaceQuery(_replaceEditingController.text);
  }

  /// How the field's next change enters the undo history: typing, unless
  /// [_applyEditAsStep] says otherwise.
  MPTextUndoMode _nextChangeUndoMode = MPTextUndoMode.typing;

  /// Puts [value] into the field as an edit that is an undo step of its own,
  /// never joined to the typing around it: every editing command of the
  /// field (toggle comment, Tab, autocomplete) goes through here.
  void _applyEditAsStep(TextEditingValue value) {
    _nextChangeUndoMode = MPTextUndoMode.command;

    try {
      _textEditingController.value = value;
    } finally {
      _nextChangeUndoMode = MPTextUndoMode.typing;
    }
  }

  /// Undo ([redo] false) or redo of a text buffer: the buffer's history,
  /// which the project keeps for its files. The selection comes back with
  /// the text, scrolled into view.
  void _handleBufferHistory({required bool redo}) {
    if (_buffer.isReadOnly) {
      return;
    }

    final MPTextUndoResult? result = redo ? _buffer.redo() : _buffer.undo();

    if (result != null) {
      _showHistoryResult(result);
    }
  }

  /// Shows in the field the buffer's text after an undo or a redo, with its
  /// selection.
  void _showHistoryResult(MPTextUndoResult result) {
    final int start = result.selection.start.clamp(0, result.text.length);
    final int end = result.selection.end.clamp(0, result.text.length);
    final TextEditingValue value = TextEditingValue(
      text: result.text,
      selection: TextSelection(baseOffset: start, extentOffset: end),
    );
    final _LineColumn position = _lineColumnAt(result.text, start);

    _closeCompletion();
    _setFieldValueSilently(value);
    _lastAcceptedValue = value;
    _buffer.setCursorPosition(line: position.line, column: position.column);
    _jumpToChange(result.text, start: start, end: end);
  }

  /// Puts [value] into the field without reporting it as an edit.
  void _setFieldValueSilently(TextEditingValue value) {
    _isSyncingFromController = true;
    _textEditingController.value = value;
    _isSyncingFromController = false;
  }

  void _onTextEditingChanged() {
    if (_isSyncingFromController) {
      return;
    }

    TextEditingValue value = _textEditingController.value;
    final String previousText = _buffer.content;
    final TextEditingValue previousValue = _lastAcceptedValue;

    /// Project editors infer Enter from a single inserted LF. TH2 editors
    /// handle Enter with an action instead, so a pasted LF keeps its own
    /// ending and gets no indentation.
    if (!_isTH2 &&
        value.selection.isCollapsed &&
        value.text.length == previousText.length + 1 &&
        value.selection.baseOffset > 0 &&
        value.text[value.selection.baseOffset - 1] == '\n') {
      final String? autoIndent = _computeAutoIndent(
        value.text,
        value.selection.baseOffset,
      );

      if (autoIndent != null && autoIndent.isNotEmpty) {
        final int insertOffset = value.selection.baseOffset;
        final String newText =
            value.text.substring(0, insertOffset) +
            autoIndent +
            value.text.substring(insertOffset);

        value = TextEditingValue(
          text: newText,
          selection: TextSelection.collapsed(
            offset: insertOffset + autoIndent.length,
          ),
        );
        _setFieldValueSilently(value);
      }
    }

    if (value.text != _buffer.content) {
      final TextSelection selectionBefore = previousValue.selection;
      final bool isComposing =
          value.composing.isValid && !value.composing.isCollapsed;
      final bool isAccepted = _buffer.setContent(
        value.text,
        cursorOffset: value.selection.isValid
            ? value.selection.extentOffset
            : null,
        undoMode: isComposing ? MPTextUndoMode.composing : _nextChangeUndoMode,
        selectionBefore: selectionBefore.isValid
            ? (start: selectionBefore.start, end: selectionBefore.end)
            : null,
      );

      /// The field already holds the refused value: put the last accepted
      /// one back, so the field and the buffer stay equal.
      if (!isAccepted) {
        _setFieldValueSilently(_lastAcceptedValue);
        _closeCompletion();

        return;
      }
    }

    _lastAcceptedValue = value;
    _updateCompletionAfterChange(previousValue, value);

    if (value.selection.isValid) {
      final _LineColumn position = _lineColumnAt(
        value.text,
        value.selection.baseOffset,
      );

      _buffer.setCursorPosition(line: position.line, column: position.column);
    }
  }

  /// The indentation for a new line inserted at [newlineOffset] - 1, from
  /// the text before it on its line.
  String? _computeAutoIndent(String text, int newlineOffset) {
    final int newlineIndex = newlineOffset - 1;
    final int previousLineStart = text.lastIndexOf('\n', newlineIndex - 1) + 1;

    if (previousLineStart > newlineIndex) {
      return null;
    }

    return _indentAfter(text.substring(previousLineStart, newlineIndex));
  }

  /// The indentation of a line following [previousLine]: its own, one level
  /// more after a block opener.
  String? _indentAfter(String previousLine) {
    String indent =
        _thTextEditorLeadingWhitespaceRegExp
            .firstMatch(previousLine)
            ?.group(0) ??
        '';
    final RegExpMatch? wordMatch =
        (_isTH2
                ? _thTextEditorFirstWhitespaceDelimitedWordRegExp
                : _thTextEditorFirstWordRegExp)
            .firstMatch(previousLine.trim().toLowerCase());

    if (wordMatch != null &&
        thTextEditorBlockOpeners(_buffer.language)
            .contains(wordMatch.group(1))) {
      indent += mpIndentation;
    }

    return indent.isEmpty ? null : indent;
  }

  bool _isComposing() {
    final TextRange composing = _textEditingController.value.composing;

    return composing.isValid && !composing.isCollapsed;
  }

  /// TH2 Enter: replaces the selection with the file's line ending and the
  /// auto-indent, in one value update.
  void _handleEnter() {
    if (_buffer.isReadOnly) {
      return;
    }

    final TextEditingValue value = _textEditingController.value;
    final TextSelection selection = value.selection;

    if (!selection.isValid) {
      return;
    }

    final String text = value.text;
    final int start = _outsideLineEnding(text, selection.start);
    final int end = _outsideLineEnding(text, selection.end);
    final int lineStart = text.lastIndexOf('\n', start - 1) + 1;
    String precedingText = text.substring(lineStart, start);

    if (precedingText.endsWith(mpCarriageReturn)) {
      precedingText = precedingText.substring(0, precedingText.length - 1);
    }

    final String insertion =
        _buffer.lineEnding + (_indentAfter(precedingText) ?? '');

    _textEditingController.value = TextEditingValue(
      text: text.replaceRange(start, end, insertion),
      selection: TextSelection.collapsed(offset: start + insertion.length),
    );
  }

  /// [offset], moved before the CR when it is between a CR and its LF.
  static int _outsideLineEnding(String text, int offset) {
    if ((offset > 0) &&
        (offset < text.length) &&
        (text.codeUnitAt(offset - 1) == mpCarriageReturnByte) &&
        (text.codeUnitAt(offset) == mpLineFeedByte)) {
      return offset - 1;
    }

    return offset;
  }

  /// Undo/redo: the text's steps, then, in `.th2` text mode, the drawing's
  /// history. Always consumes the key.
  void _handleHistory({required bool redo}) {
    if (_buffer.isReadOnly) {
      return;
    }

    final bool wantsCanvasHistory = _buffer.wantsCanvasHistory(redo: redo);

    if (_isTH2 &&
        !wantsCanvasHistory &&
        (mpLocator.thProjectController.nextFileRenameOf(
              _buffer.completionFilePath,
              redo: redo,
            ) ==
            null)) {
      _handleBufferHistory(redo: redo);

      return;
    }

    MPProjectUndoAux.undoOrRedo(
      filePath: _buffer.completionFilePath,
      redo: redo,
      onlyHere: () {
        if (!mounted) {
          return;
        }

        if (wantsCanvasHistory) {
          unawaited(_requestCanvasHistory(redo: redo));
        } else {
          _handleBufferHistory(redo: redo);
        }
      },
      onTextChanged: (MPTextUndoResult result) {
        if (mounted && (result.text == _buffer.content)) {
          _showHistoryResult(result);
        }
      },
    );
  }

  Future<void> _requestCanvasHistory({required bool redo}) async {
    try {
      await _buffer.requestCanvasHistory(redo: redo);
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        '[THTextEditorWidget] canvas history request failed',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if ((_completion != null) &&
        ((event is KeyDownEvent) || (event is KeyRepeatEvent)) &&
        !MPInteractionAux.isAnyModifierPressed() &&
        _handleCompletionKey(event.logicalKey)) {
      return KeyEventResult.handled;
    }

    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }

    if (MPShortcut.openContextMenu.matches(event)) {
      final EditableTextState? field = MPTextContextMenuAux.focusedField;

      if (field == null) {
        return KeyEventResult.ignored;
      }

      unawaited(
        MPTextContextMenuAux.open(
          field,
          extraItems: <ContextMenuButtonItem>[
            ?_toggleCommentItem(field, AppLocalizations.of(context)),
          ],
        ),
      );

      return KeyEventResult.handled;
    }

    if ((event.logicalKey == LogicalKeyboardKey.tab) &&
        !MPInteractionAux.isCtrlOrMetaPressed() &&
        !MPInteractionAux.isAltPressed()) {
      _handleTabKey(outdent: HardwareKeyboard.instance.isShiftPressed);

      return KeyEventResult.handled;
    }

    if ((event.logicalKey == LogicalKeyboardKey.escape) &&
        !MPInteractionAux.isAnyModifierPressed() &&
        _find.isFindBarVisible) {
      _closeFindBar();

      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  /// What [command] does now, or null when it doesn't apply: for the menu bar
  /// of macOS.
  VoidCallback? _commandAction(MPShortcut command) {
    switch (command) {
      case MPShortcut.undo
          when !_buffer.isReadOnly && _buffer.hasHistory(redo: false):
        return () => _handleHistory(redo: false);
      case MPShortcut.redo
          when !_buffer.isReadOnly && _buffer.hasHistory(redo: true):
        return () => _handleHistory(redo: true);
      case MPShortcut.find:
        return _handleOpenFindBar;
      case MPShortcut.findNext:
        return () => _handleFindStep(_find.findNext);
      case MPShortcut.findPrevious:
        return () => _handleFindStep(_find.findPrevious);
      case MPShortcut.replace when !_buffer.isReadOnly:
        return _handleOpenReplace;
      case MPShortcut.toggleComment
          when !_buffer.isReadOnly &&
              THTextToggleCommentAux.canToggle(_textEditingController.value):
        return _handleToggleComment;
      case MPShortcut.autocomplete
          when !_buffer.isReadOnly &&
              _buffer.textFieldFocusNode.hasFocus &&
              (mpLocator.mpSettingsController.textEditorAutocomplete !=
                  MPTextEditorAutocomplete.off):
        return () => _showCompletion(isExplicit: true);
      default:
        return null;
    }
  }

  void _handleOpenFindBar() {
    _find.openFindBar();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _findFieldFocusNode.requestFocus();
    });
  }

  /// Goes to a match with [step] or, with nothing to find yet, opens the find
  /// bar to ask for it.
  void _handleFindStep(VoidCallback step) {
    if (!_find.isFindBarVisible || _findEditingController.text.isEmpty) {
      _handleOpenFindBar();
    } else {
      _withFindQueryApplied(step);
    }
  }

  /// Opens the find bar with the replace field, which takes the focus once
  /// there is something to find.
  void _handleOpenReplace() {
    final bool hasQuery =
        _find.isFindBarVisible && _findEditingController.text.isNotEmpty;

    _find.openFindBar();
    setState(() {
      _isReplaceRowExpanded = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        (hasQuery ? _replaceFieldFocusNode : _findFieldFocusNode)
            .requestFocus();
      }
    });
  }

  void _handleTabKey({required bool outdent}) {
    if (_buffer.isReadOnly) {
      return;
    }

    final TextEditingValue value = _textEditingController.value;
    final String text = value.text;
    final TextSelection selection = value.selection;
    final int lineStart =
        text.lastIndexOf('\n', (selection.start - 1).clamp(0, text.length)) + 1;
    int lineEnd = text.indexOf('\n', selection.end);

    if (lineEnd == -1) {
      lineEnd = text.length;
    }

    final String before = text.substring(0, lineStart);
    final String segment = text.substring(lineStart, lineEnd);
    final String after = text.substring(lineEnd);
    final List<String> lines = segment.split('\n');
    final List<String> newLines = <String>[];
    int firstLineDelta = 0;
    int totalDelta = 0;

    for (int index = 0; index < lines.length; index++) {
      String line = lines[index];

      if (outdent) {
        int removeCount = 0;

        while (removeCount < 2 &&
            removeCount < line.length &&
            line[removeCount] == ' ') {
          removeCount++;
        }

        line = line.substring(removeCount);

        if (index == 0) {
          firstLineDelta = -removeCount;
        }

        totalDelta -= removeCount;
      } else {
        line = '  $line';

        if (index == 0) {
          firstLineDelta = 2;
        }

        totalDelta += 2;
      }

      newLines.add(line);
    }

    final String newText = before + newLines.join('\n') + after;
    final int newSelectionStart = (selection.start + firstLineDelta).clamp(
      0,
      newText.length,
    );
    final int newSelectionEnd = (selection.end + totalDelta).clamp(
      0,
      newText.length,
    );

    _applyEditAsStep(
      TextEditingValue(
        text: newText,
        selection: TextSelection(
          baseOffset: newSelectionStart,
          extentOffset: newSelectionEnd,
        ),
      ),
    );
  }

  /// Comments or uncomments every non-empty line the selection touches, as
  /// the context menu's _Toggle comment_ and Ctrl/Cmd+/ do. One undo step.
  void _handleToggleComment() {
    final TextEditingValue value = _textEditingController.value;

    if (_buffer.isReadOnly || !THTextToggleCommentAux.canToggle(value)) {
      return;
    }

    _applyEditAsStep(THTextToggleCommentAux.toggle(value));
    _buffer.textFieldFocusNode.requestFocus();
  }

  /// _Toggle comment_, when it can change anything.
  ContextMenuButtonItem? _toggleCommentItem(
    EditableTextState editableTextState,
    AppLocalizations appLocalizations,
  ) {
    if (_buffer.isReadOnly ||
        !THTextToggleCommentAux.canToggle(editableTextState.textEditingValue)) {
      return null;
    }

    return ContextMenuButtonItem(
      label: appLocalizations.textEditorToggleComment,
      onPressed: () {
        editableTextState.hideToolbar();
        _handleToggleComment();
      },
    );
  }

  /// The field's context menu: Flutter's own items, with their own rules
  /// for when they appear, plus _Toggle comment_ when it can change
  /// anything. On desktop, each item shows its keyboard shortcut.
  Widget _buildContextMenu(
    BuildContext context,
    EditableTextState editableTextState,
    AppLocalizations appLocalizations,
  ) {
    final List<ContextMenuButtonItem> items = editableTextState
        .contextMenuButtonItems
        .toList();
    final ContextMenuButtonItem? toggleCommentItem = _toggleCommentItem(
      editableTextState,
      appLocalizations,
    );

    if (toggleCommentItem != null) {
      items.add(toggleCommentItem);
    }

    switch (Theme.of(context).platform) {
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        return AdaptiveTextSelectionToolbar(
          anchors: editableTextState.contextMenuAnchors,
          children: <Widget>[
            for (final ContextMenuButtonItem item in items)
              THTextEditorContextMenuButtonWidget(
                label: AdaptiveTextSelectionToolbar.getButtonLabel(
                  context,
                  item,
                ),
                shortcut: identical(item, toggleCommentItem)
                    ? MPShortcut.toggleComment
                    : _contextMenuItemShortcut(item.type),
                onPressed: item.onPressed,
              ),
          ],
        );
      case TargetPlatform.android:
      case TargetPlatform.fuchsia:
      case TargetPlatform.iOS:
        return AdaptiveTextSelectionToolbar.buttonItems(
          anchors: editableTextState.contextMenuAnchors,
          buttonItems: items,
        );
    }
  }

  /// The shortcut of one of Flutter's own context menu items, when it has
  /// one.
  MPShortcut? _contextMenuItemShortcut(ContextMenuButtonType type) {
    return switch (type) {
      ContextMenuButtonType.cut => MPShortcut.cut,
      ContextMenuButtonType.copy => MPShortcut.copy,
      ContextMenuButtonType.paste => MPShortcut.paste,
      ContextMenuButtonType.selectAll => MPShortcut.selectAll,
      _ => null,
    };
  }

  void _onTextScrolled() {
    if (_textScrollController.positions.length != 1) {
      return;
    }

    _buffer.lastScrollOffset = _textScrollController.offset;
    _syncScrollFollowers();
    _updateOverlayWindow();

    if ((_completion != null) &&
        ((_textScrollController.offset - _completionScrollOffset).abs() >
            mpDoubleComparisonEpsilon)) {
      _closeCompletion();
    }
  }

  /// Moves the gutter, the syntax overlay and the diagnostic markers to the
  /// main field's scroll offset.
  void _syncScrollFollowers() {
    if (_textScrollController.positions.length != 1) {
      return;
    }

    final double offset = _textScrollController.offset;

    for (final ScrollController follower in <ScrollController>[
      _gutterScrollController,
      _overlayScrollController,
    ]) {
      if (follower.hasClients) {
        follower.jumpTo(
          offset.clamp(
            follower.position.minScrollExtent,
            follower.position.maxScrollExtent,
          ),
        );
      }
    }
  }

  Future<void> _handleSaveIntent() async {
    try {
      await _buffer.save();
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        '[THTextEditorWidget] save failed',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _handleRevert() async {
    try {
      await _buffer.revert();
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        '[THTextEditorWidget] revert failed',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Jumps to the changed or selected text from [start] to [end] in
  /// [content]. When the buffer asks for lines around it, the ones above it
  /// are shown too, and once a change was shown, the next ones only scroll the
  /// text if they aren't in view with the lines above and below them.
  void _jumpToChange(String content, {required int start, required int end}) {
    final int firstLine = _lineColumnAt(content, start).line;
    final int contextLines = _buffer.contextLinesAroundChange;

    if (contextLines == 0) {
      _jumpToLine(firstLine);

      return;
    }

    /// A change that ends with a line ending doesn't reach the next line.
    final int lastLine = _lineColumnAt(
      content,
      (end > start) ? end - 1 : end,
    ).line;

    final int firstShownLine = math.max(0, firstLine - contextLines);
    final int lastShownLine = math.min(
      lastLine + contextLines,
      mpUnixLineBreak.allMatches(content).length,
    );

    if (_wasChangeShown && _areLinesInView(firstShownLine, lastShownLine)) {
      return;
    }

    _wasChangeShown = true;
    _jumpToLine(
      _firstLineShowing(
        firstShownLine,
        firstLine: firstLine,
        lastLine: lastLine,
      ),
    );
  }

  /// [firstShownLine], or the first line after it that leaves room in view for
  /// the lines from [firstLine] to [lastLine]: lines too long for the window
  /// take several rows. At most [firstLine].
  int _firstLineShowing(
    int firstShownLine, {
    required int firstLine,
    required int lastLine,
  }) {
    if (_textScrollController.positions.length != 1) {
      return firstShownLine;
    }

    final THTextEditorOverviewRulerGeometry geometry = _fieldLineGeometry();
    final double minTop =
        geometry.lineTop(lastLine + 1) -
        _textScrollController.position.viewportDimension;
    int line = firstShownLine;

    while ((line < firstLine) &&
        (geometry.lineTop(line) < minTop - mpDoubleComparisonEpsilon)) {
      line++;
    }

    return line;
  }

  /// Whether the lines from [firstLine] to [lastLine] are wholly in view.
  bool _areLinesInView(int firstLine, int lastLine) {
    if (_textScrollController.positions.length != 1) {
      return false;
    }

    final THTextEditorOverviewRulerGeometry geometry = _fieldLineGeometry();
    final ScrollPosition position = _textScrollController.position;

    return (geometry.lineTop(firstLine) >=
            position.pixels - mpDoubleComparisonEpsilon) &&
        (geometry.lineTop(lastLine + 1) <=
            position.pixels +
                position.viewportDimension +
                mpDoubleComparisonEpsilon);
  }

  void _jumpToLine(int line) {
    if (!_textScrollController.hasClients) {
      return;
    }

    _textScrollController.jumpTo(
      _fieldLineGeometry()
          .lineTop(line)
          .clamp(
            _textScrollController.position.minScrollExtent,
            _textScrollController.position.maxScrollExtent,
          ),
    );
  }

  /// Moves the text field's selection to the start of [lineNumber] (0-based)
  /// and scrolls it into view, mirroring [_applyActiveMatch]'s line-height
  /// math.
  void _applyPendingScrollToLine(int lineNumber) {
    final String content = _buffer.content;
    final List<String> lines = content.split('\n');

    if (lineNumber < 0 || lineNumber >= lines.length) {
      return;
    }

    int offset = 0;

    for (int index = 0; index < lineNumber; index++) {
      offset += lines[index].length + 1;
    }

    _textEditingController.selection = TextSelection.collapsed(offset: offset);
    _jumpToLine(lineNumber);
  }

  /// Applies a pending exact selection: clamps the range, selects it,
  /// scrolls it into view, and requests typing focus when the buffer asks
  /// for it. Mirrors [_applyActiveMatch]'s line-height math.
  void _applyPendingSelectionRange(TextRange range, {required bool focus}) {
    final String content = _buffer.content;
    final int start = range.start.clamp(0, content.length);
    final int end = range.end.clamp(start, content.length);

    _textEditingController.selection = TextSelection(
      baseOffset: start,
      extentOffset: end,
    );
    _jumpToChange(content, start: start, end: end);

    if (focus) {
      _buffer.textFieldFocusNode.requestFocus();
    }
  }

  /// Moves the text field's selection to [activeMatchIndex]'s range in
  /// [matches] and scrolls it into view. Selection-only (no text change),
  /// so the existing text-change listener only updates the reported cursor
  /// position, which is the desired side effect here too.
  void _applyActiveMatch(List<TextRange> matches, int? activeMatchIndex) {
    if (activeMatchIndex == null ||
        activeMatchIndex < 0 ||
        activeMatchIndex >= matches.length) {
      return;
    }

    final TextRange match = matches[activeMatchIndex];

    _textEditingController.selection = TextSelection(
      baseOffset: match.start,
      extentOffset: match.end,
    );
    _jumpToLine(_lineColumnAt(_buffer.content, match.start).line);
  }

  /// Applies pending navigation. Exact selection takes precedence over
  /// line-only navigation; it has already positioned the viewport, so a
  /// coincident line-only request is discarded. With [mayFocus] false, the
  /// selection never requests focus. Returns whether anything was applied.
  bool _applyPendingNavigation({bool mayFocus = true}) {
    final TextRange? pendingSelectionRange = _buffer.pendingSelectionRange;
    final int? pendingScrollToLine = _buffer.pendingScrollToLine;

    if (pendingSelectionRange != null) {
      _applyPendingSelectionRange(
        pendingSelectionRange,
        focus: mayFocus && _buffer.pendingSelectionRequestsFocus,
      );

      return true;
    } else if (pendingScrollToLine != null) {
      _applyPendingScrollToLine(pendingScrollToLine);

      return true;
    }

    return false;
  }

  /// Applies, after the current frame, the active find match when it changed
  /// and any pending navigation. Only one callback is scheduled at a time;
  /// it reads the state current when it runs.
  void _scheduleNavigation() {
    if (_isNavigationScheduled) {
      return;
    }

    _isNavigationScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isNavigationScheduled = false;

      if (!mounted) {
        return;
      }

      final int? activeMatchIndex = _find.activeMatchIndex;
      final int findQueryRevision = _find.findQueryRevision;

      if (_find.isFindBarVisible &&
          ((activeMatchIndex != _lastAppliedActiveMatchIndex) ||
              (findQueryRevision != _lastAppliedFindQueryRevision))) {
        _lastAppliedActiveMatchIndex = activeMatchIndex;
        _lastAppliedFindQueryRevision = findQueryRevision;
        _applyActiveMatch(_find.findMatches, activeMatchIndex);
      }

      final bool hasPendingSelection = _buffer.pendingSelectionRange != null;

      if (_applyPendingNavigation()) {
        _clearPendingNavigation(hadSelection: hasPendingSelection);
      }
    });
  }

  void _clearPendingNavigation({required bool hadSelection}) {
    if (hadSelection) {
      _buffer.clearPendingSelectionRange();
    }
    _buffer.clearPendingScrollToLine();
  }

  /// Handles a new baseline: the main field remounts in this build, so
  /// nothing touches its scroll controller until the post-frame callback,
  /// when only the new field is attached.
  void _onBaselineChanged() {
    _completion = null;
    _completionAnchor = null;
    final double recordedOffset = (_textScrollController.positions.length == 1)
        ? _textScrollController.offset
        : _buffer.lastScrollOffset;
    final bool hadFocus = _buffer.textFieldFocusNode.hasFocus;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      final bool hasPendingSelection = _buffer.pendingSelectionRange != null;
      final bool shouldFocus = hasPendingSelection
          ? _buffer.pendingSelectionRequestsFocus
          : hadFocus;
      final bool isNavigationApplied = _applyPendingNavigation(mayFocus: false);

      if (isNavigationApplied) {
        _clearPendingNavigation(hadSelection: hasPendingSelection);
      } else if (_textScrollController.hasClients) {
        _textScrollController.jumpTo(
          recordedOffset.clamp(
            _textScrollController.position.minScrollExtent,
            _textScrollController.position.maxScrollExtent,
          ),
        );
      }

      _syncScrollFollowers();

      if (shouldFocus) {
        _refocusRemountedField();
      }
    });
  }

  /// The outgoing field's focus node detach unfocuses it, but that change
  /// is applied in a microtask: a focus request made now would coalesce with
  /// it, the new field would see no focus change and would never open its
  /// text input connection. So the focus is requested after the unfocus is
  /// applied.
  void _refocusRemountedField() {
    final FocusNode focusNode = _buffer.textFieldFocusNode;

    focusNode.unfocus();
    scheduleMicrotask(() {
      if (mounted) {
        focusNode.requestFocus();
      }
    });
  }

  /// Measures one row of the main field with [textScaler], [fontSize] and
  /// [fontFamily], once per scaler, font size and family.
  void _updateLineHeight(
    TextScaler textScaler,
    double fontSize,
    String fontFamily,
  ) {
    if ((textScaler == _measuredTextScaler) &&
        (fontSize == _measuredFontSize) &&
        (fontFamily == _measuredFontFamily)) {
      return;
    }

    _fontSize = fontSize;
    _thTextEditorTextStyle = _thTextEditorTextStyleFor(fontSize, fontFamily);
    _thTextEditorStrutStyle = _thTextEditorStrutStyleFor(fontSize, fontFamily);

    final TextPainter painter = TextPainter(
      text: TextSpan(text: ' ', style: _thTextEditorTextStyle),
      strutStyle: _thTextEditorStrutStyle,
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
    )..layout();

    _lineHeight = painter.preferredLineHeight;
    _textScaler = textScaler;
    _measuredTextScaler = textScaler;
    _measuredFontSize = fontSize;
    _measuredFontFamily = fontFamily;
    _overlayWindowText = null;
    painter.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = AppLocalizations.of(context);

    final TextScaler textScaler = MediaQuery.textScalerOf(context);

    return Observer(
      builder: (_) {
        mpLocator.mpSettingsController.getTrigger(
          MPSettingID.TextEditor_FontSize,
        );
        mpLocator.mpSettingsController.getTrigger(
          MPSettingID.TextEditor_FontFamily,
        );
        _updateLineHeight(
          textScaler,
          mpLocator.mpSettingsController.textEditorFontSize,
          mpLocator.mpSettingsController.textEditorFontFamily,
        );

        final String content = _buffer.content;
        final int baselineRevision = _buffer.baselineRevision;
        final bool isBaselineChanged =
            baselineRevision != _lastBaselineRevision;

        if (isBaselineChanged) {
          _lastBaselineRevision = baselineRevision;
          _onBaselineChanged();
        }

        if (_textEditingController.text != content) {
          final TextSelection previousSelection =
              _textEditingController.selection;

          /// The text changed from outside, as on revert: the list's word
          /// is gone.
          _completion = null;
          _completionAnchor = null;

          _setFieldValueSilently(
            TextEditingValue(
              text: content,
              selection: !previousSelection.isValid
                  ? const TextSelection.collapsed(offset: 0)
                  : previousSelection.end <= content.length
                  ? previousSelection
                  : TextSelection.collapsed(offset: content.length),
            ),
          );
          _lastAcceptedValue = _textEditingController.value;
        }

        if (!_findTypingPause.isPending &&
            (_findEditingController.text != _find.findQuery)) {
          _isSyncingFindFromController = true;
          _findEditingController.text = _find.findQuery;
          _findEditingController.selection = TextSelection.collapsed(
            offset: _findEditingController.text.length,
          );
          _isSyncingFindFromController = false;
        }

        if (_replaceEditingController.text != _find.replaceQuery) {
          _isSyncingReplaceFromController = true;
          _replaceEditingController.text = _find.replaceQuery;
          _replaceEditingController.selection = TextSelection.collapsed(
            offset: _replaceEditingController.text.length,
          );
          _isSyncingReplaceFromController = false;
        }

        final List<THTextEditorToken> tokens = _buffer.tokens;
        final List<THTextEditorDiagnostic> diagnostics = _buffer.diagnostics;
        final List<THTextEditorDiagnostic> linelessDiagnostics =
            thTextEditorLinelessDiagnostics(diagnostics);
        final int lineCount = '\n'.allMatches(content).length + 1;
        final bool isFindBarVisible = _find.isFindBarVisible;
        final List<TextRange> findMatches = isFindBarVisible
            ? _find.findMatches
            : const <TextRange>[];
        final int? activeMatchIndex = _find.activeMatchIndex;
        final int findQueryRevision = _find.findQueryRevision;
        final bool isReadOnly = _buffer.isReadOnly;

        /// While Mapiah applies or saves the text, nothing can be inserted.
        if (isReadOnly && (_completion != null)) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _buffer.isReadOnly) {
              _closeCompletion();
            }
          });
        }

        /// Scrolling sends scroll notifications up the tree, where an
        /// ancestor AppBar calls setState on them: so pending navigation and
        /// active-match scrolling never run during the build, only in a
        /// post-frame callback. When the main field remounts in this build,
        /// [_onBaselineChanged]'s own post-frame callback handles them.
        final bool hasActiveMatchChanged =
            isFindBarVisible &&
            ((activeMatchIndex != _lastAppliedActiveMatchIndex) ||
                (findQueryRevision != _lastAppliedFindQueryRevision));
        final bool hasPendingNavigation =
            (_buffer.pendingSelectionRange != null) ||
            (_buffer.pendingScrollToLine != null);

        if (!isBaselineChanged &&
            (hasActiveMatchChanged || hasPendingNavigation)) {
          _scheduleNavigation();
        }

        final THTextEditorOverviewRulerMarks Function(TextEditingValue value)
        lineMarksOf = _lineMarks(
          content: content,
          lineCount: lineCount,
          diagnostics: diagnostics,
          findMatches: findMatches,
          activeMatchIndex: activeMatchIndex,
        );

        Widget mainEditor = Focus(
          focusNode: _buffer.textEditorFocusNode,
          onKeyEvent: _handleKeyEvent,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  _estimateOverlayWindow(lineCount, constraints.maxHeight);

                  return THTextEditorLineNumberGutterWidget(
                    lineCount: lineCount,
                    currentLine: _buffer.cursorLine,
                    diagnosticLines: thTextEditorDiagnosticLines(diagnostics),
                    diagnosticsByLine: <int, List<THTextEditorDiagnostic>>{
                      for (final THTextEditorDiagnosticGroup group
                          in thTextEditorDiagnosticGroupsByLine(diagnostics))
                        group.line!: group.diagnostics,
                    },
                    scrollController: _gutterScrollController,
                    lineHeight: _lineHeight,
                    fontSize: _fontSize,
                    lineWindow: _overlayWindow,
                    contentHeight: _overlayContentHeight,
                    lineMarks: _buildLineMarks(lineMarksOf, _overlayWindow),
                  );
                },
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) =>
                      Stack(
                        key: _editorStackKey,
                        children: <Widget>[
                          Positioned.fill(
                            child: IgnorePointer(
                              child: SingleChildScrollView(
                                key: const ValueKey(
                                  'THTextEditorWidget|SyntaxOverlay',
                                ),
                                controller: _overlayScrollController,
                                physics: const NeverScrollableScrollPhysics(),
                                child: _buildWindowedOverlay(
                                  content: content,
                                  tokens: tokens,
                                  diagnostics: diagnostics,
                                  findMatches: findMatches,
                                  activeMatchIndex: activeMatchIndex,
                                  viewportHeight: constraints.maxHeight,
                                ),
                              ),
                            ),
                          ),
                          KeyedSubtree(
                            key: ValueKey<int>(baselineRevision),
                            child: _buildMainTextField(
                              context,
                              appLocalizations,
                              isReadOnly,
                            ),
                          ),
                          ?_buildCompletionPopup(constraints.biggest),
                        ],
                      ),
                ),
              ),
              _buildOverviewRuler(lineMarksOf),
            ],
          ),
        );

        if (_isTH2) {
          mainEditor = _wrapWithTH2Shortcuts(mainEditor);
        }

        mainEditor = _wrapWithToggleCommentShortcut(mainEditor);
        mainEditor = _wrapWithCompletionShortcut(mainEditor);

        return Shortcuts(
          shortcuts: <ShortcutActivator, Intent>{
            ...MPShortcut.save.intentsTo(const _THTextEditorSaveIntent()),
            ...MPShortcut.find.intentsTo(const _THTextEditorFindIntent()),
            ...MPShortcut.findNext.intentsTo(
              const _THTextEditorFindNextIntent(),
            ),
            ...MPShortcut.findPrevious.intentsTo(
              const _THTextEditorFindPreviousIntent(),
            ),
            ...MPShortcut.replace.intentsTo(const _THTextEditorReplaceIntent()),
            // Flutter's own keys for undo/redo, on every platform.
            ...MPShortcut.undo.intentsTo(
              const UndoTextIntent(SelectionChangedCause.keyboard),
            ),
            ...MPShortcut.redo.intentsTo(
              const RedoTextIntent(SelectionChangedCause.keyboard),
            ),
          },
          child: Actions(
            actions: <Type, Action<Intent>>{
              MPTextEditorCommandIntent: MPTextEditorCommandAction(
                _commandAction,
              ),
              _THTextEditorSaveIntent: CallbackAction<_THTextEditorSaveIntent>(
                onInvoke: (_) {
                  _handleSaveIntent();

                  return null;
                },
              ),
              _THTextEditorFindNextIntent:
                  CallbackAction<_THTextEditorFindNextIntent>(
                    onInvoke: (_) {
                      _handleFindStep(_find.findNext);

                      return null;
                    },
                  ),
              _THTextEditorFindPreviousIntent:
                  CallbackAction<_THTextEditorFindPreviousIntent>(
                    onInvoke: (_) {
                      _handleFindStep(_find.findPrevious);

                      return null;
                    },
                  ),
              _THTextEditorReplaceIntent:
                  CallbackAction<_THTextEditorReplaceIntent>(
                    onInvoke: (_) {
                      _handleOpenReplace();

                      return null;
                    },
                  ),
              _THTextEditorFindIntent: CallbackAction<_THTextEditorFindIntent>(
                onInvoke: (_) {
                  _handleOpenFindBar();

                  return null;
                },
              ),
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _buildToolbar(context, appLocalizations),
                if (linelessDiagnostics.isNotEmpty)
                  THTextEditorLinelessDiagnosticsWidget(
                    diagnostics: linelessDiagnostics,
                  ),
                if (isFindBarVisible)
                  _buildFindBar(
                    context,
                    appLocalizations,
                    findMatches,
                    isReadOnly,
                  ),
                Expanded(child: mainEditor),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMainTextField(
    BuildContext context,
    AppLocalizations appLocalizations,
    bool isReadOnly,
  ) {
    final Widget textField = TextField(
      key: const ValueKey('THTextEditorWidget|TextField'),
      controller: _textEditingController,
      focusNode: _buffer.textFieldFocusNode,
      scrollController: _textScrollController,
      readOnly: isReadOnly,
      onTapOutside: _keepFocusOnTapOutside,
      contextMenuBuilder: (
        BuildContext context,
        EditableTextState editableTextState,
      ) => _buildContextMenu(context, editableTextState, appLocalizations),
      strutStyle: _thTextEditorStrutStyle,
      maxLines: null,
      expands: true,
      textAlignVertical: TextAlignVertical.top,
      decoration: InputDecoration.collapsed(
        hintText: appLocalizations.textEditorEmptyHint,
      ),
      style: _thTextEditorTextStyle.copyWith(color: Colors.transparent),
      cursorColor: Theme.of(context).colorScheme.primary,
    );

    /// Undo/redo intents dispatched in the main field, from the keyboard or
    /// the context menu, override the field's own history: they go to the
    /// buffer's, or to the TH2 history handler.
    return Actions(
      actions: <Type, Action<Intent>>{
        UndoTextIntent: CallbackAction<UndoTextIntent>(
          onInvoke: (_) {
            _handleHistory(redo: false);

            return null;
          },
        ),
        RedoTextIntent: CallbackAction<RedoTextIntent>(
          onInvoke: (_) {
            _handleHistory(redo: true);

            return null;
          },
        ),
      },
      child: textField,
    );
  }

  /// The TH2 shortcuts of the main editor (gutter and field): Enter and
  /// undo/redo. Find and replace fields are outside them.
  Widget _wrapWithTH2Shortcuts(Widget child) {
    const List<LogicalKeyboardKey> enterKeys = <LogicalKeyboardKey>[
      LogicalKeyboardKey.enter,
      LogicalKeyboardKey.numpadEnter,
    ];

    return Shortcuts(
      shortcuts: <ShortcutActivator, Intent>{
        for (final LogicalKeyboardKey key
            in enterKeys) ...<ShortcutActivator, Intent>{
          SingleActivator(key): const _THTextEditorEnterIntent(),
          SingleActivator(key, shift: true): const _THTextEditorEnterIntent(),
        },
        ...MPShortcut.undo.intentsTo(const _THTextEditorUndoIntent()),
        ...MPShortcut.redo.intentsTo(const _THTextEditorRedoIntent()),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          _THTextEditorEnterIntent: _THTextEditorEnterAction(
            isEnabledCallback: () => !_isComposing(),
            onInvoke: _handleEnter,
          ),
          _THTextEditorUndoIntent: CallbackAction<_THTextEditorUndoIntent>(
            onInvoke: (_) {
              _handleHistory(redo: false);

              return null;
            },
          ),
          _THTextEditorRedoIntent: CallbackAction<_THTextEditorRedoIntent>(
            onInvoke: (_) {
              _handleHistory(redo: true);

              return null;
            },
          ),
        },
        child: child,
      ),
    );
  }

  /// [MPShortcut.autocomplete] opens the autocomplete list in the main editor (gutter and
  /// field), not in the find and replace fields.
  Widget _wrapWithCompletionShortcut(Widget child) {
    return Shortcuts(
      shortcuts: MPShortcut.autocomplete.intentsTo(
        const _THTextEditorShowCompletionIntent(),
      ),
      child: Actions(
        actions: <Type, Action<Intent>>{
          _THTextEditorShowCompletionIntent:
              CallbackAction<_THTextEditorShowCompletionIntent>(
                onInvoke: (_) {
                  _showCompletion(isExplicit: true);

                  return null;
                },
              ),
        },
        child: child,
      ),
    );
  }

  /// Opens, updates or closes the autocomplete list after the field changed
  /// from [previous] to [value].
  void _updateCompletionAfterChange(
    TextEditingValue previous,
    TextEditingValue value,
  ) {
    if (_isApplyingCompletion) {
      return;
    }

    if (_isComposing()) {
      _closeCompletion();

      return;
    }

    final TextSelection selection = value.selection;

    if (previous.text == value.text) {
      /// The caret moved: the list stays only while it is at the word's end.
      final THTextCompletionResult? completion = _completion;

      if ((completion != null) &&
          (!selection.isValid ||
              !selection.isCollapsed ||
              (selection.baseOffset != completion.replaceRange.end))) {
        _closeCompletion();
      }

      return;
    }

    final int caret = selection.isValid ? selection.baseOffset : -1;
    final bool isOneCharacterTyped =
        selection.isCollapsed &&
        (caret > 0) &&
        (value.text.length == previous.text.length + 1) &&
        (value.text.replaceRange(caret - 1, caret, '') == previous.text);

    if (isOneCharacterTyped) {
      final bool isWordCharacter = THTextCompletionAux.isWordCharacter(
        value.text.codeUnitAt(caret - 1),
      );

      if (!isWordCharacter) {
        _closeCompletion();
      } else if (_completion != null) {
        _showCompletion(isExplicit: _isCompletionExplicit);
      } else if (mpLocator.mpSettingsController.textEditorAutocomplete ==
          MPTextEditorAutocomplete.automatic) {
        _showCompletion(isExplicit: false);
      }

      return;
    }

    final THTextCompletionResult? completion = _completion;
    final bool isOneCharacterDeleted =
        (completion != null) &&
        selection.isCollapsed &&
        (caret >= completion.replaceRange.start) &&
        (value.text.length == previous.text.length - 1) &&
        (previous.text.replaceRange(caret, caret + 1, '') == value.text);

    if (isOneCharacterDeleted) {
      _showCompletion(isExplicit: _isCompletionExplicit);

      return;
    }

    _closeCompletion();
  }

  /// Opens or updates the autocomplete list for the caret, or closes it when
  /// there is nothing to suggest.
  void _showCompletion({required bool isExplicit}) {
    if (_buffer.isReadOnly ||
        _isComposing() ||
        (mpLocator.mpSettingsController.textEditorAutocomplete ==
            MPTextEditorAutocomplete.off)) {
      _closeCompletion();

      return;
    }

    final THTextCompletionNames names =
        ((_completion != null) ? _completionNames : null) ??
        _buildCompletionNames();

    _isCompletionRequestExplicit = isExplicit;

    final THTextCompletionResult? result = THTextCompletionAux.complete(
      value: _textEditingController.value,
      dialect: _buffer.completionDialect,
      names: names,
      isExplicit: isExplicit,
    );

    if (result == null) {
      _closeCompletion();

      return;
    }

    _completionNames = names;

    final bool isSameWordStart =
        (_completion != null) &&
        (_completion!.replaceRange.start == result.replaceRange.start);

    setState(() {
      _completion = result;
      _completionIndex = 0;
      _isCompletionExplicit = isExplicit;

      if (!isSameWordStart) {
        _completionAnchor = null;
      }

      if (_textScrollController.positions.length == 1) {
        _completionScrollOffset = _textScrollController.offset;
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _updateCompletionAnchor();
      }
    });
  }

  /// The names of the project for the list, read only where the list
  /// suggests them.
  THTextCompletionNames _buildCompletionNames() {
    final THProjectController project = mpLocator.thProjectController;
    final String filePath = _buffer.completionFilePath;

    return THTextCompletionNamesAux.build(
      root: project.projectRootNode,
      fileNode: filePath.isEmpty ? null : project.nodeByCanonicalPath(filePath),
      stationIndex: () => project.stationIndex,
      th2Ids: _th2IdsForCompletion,
      listFolder: _listCompletionFolder,
    );
  }

  /// The IDs of the `.th2` file at [path]: those of its drawing when it is
  /// loaded, so the ones not saved yet count, else those on disk. None for
  /// the edited file, whose own text gives its IDs.
  THTextCompletionTH2Ids? _th2IdsForCompletion(String path) {
    if (THProjectPathResolver.canonicalize(path) ==
        _buffer.completionFilePath) {
      return const THTextCompletionTH2Ids();
    }

    final TH2FileEditController? drawing = mpLocator.mpGeneralController
        .getTH2FileEditControllerIfExists(path);

    return ((drawing != null) &&
            drawing.isFileLoaded &&
            !drawing.isBroken &&
            (drawing.loadError == null))
        ? TH2ObjectIdsAux.inFile(drawing.th2File)
        : _readForCompletion(_completionTH2Ids, path);
  }

  /// The entries of [folder], as typed after `input` or `source`, relative
  /// to the edited file's folder; without the edited file itself.
  List<THTextCompletionPathEntry>? _listCompletionFolder(String folder) {
    final String filePath = _buffer.completionFilePath;

    if (filePath.isEmpty) {
      return const <THTextCompletionPathEntry>[];
    }

    final String fileFolder = p.dirname(filePath);
    final String absolute = p.normalize(p.join(fileFolder, folder));
    final List<THTextCompletionPathEntry>? entries = _readForCompletion(
      _completionFolders,
      absolute,
    );

    if ((entries == null) || !p.equals(absolute, fileFolder)) {
      return entries;
    }

    final String fileName = p.basename(filePath);

    return <THTextCompletionPathEntry>[
      for (final THTextCompletionPathEntry entry in entries)
        if (entry.name != fileName) entry,
    ];
  }

  /// [cache]'s value of [key]; when it is not read yet, the list waits for
  /// it.
  T? _readForCompletion<T>(THTextCompletionDiskCache<T> cache, String key) {
    final T? value = cache.value(key);

    if (value == null) {
      _diskWaitValue = _textEditingController.value;
      _isDiskWaitExplicit = _isCompletionRequestExplicit;
    }

    return value;
  }

  /// Shows the list again with what was just read from disk, if it waited
  /// for it and the text and the caret are the same.
  void _onCompletionDiskRead(String key) {
    final TextEditingValue? waitValue = _diskWaitValue;

    if (!mounted ||
        (waitValue == null) ||
        (waitValue != _textEditingController.value) ||
        !_buffer.textFieldFocusNode.hasFocus) {
      return;
    }

    _diskWaitValue = null;

    /// Built again, with what was read.
    _completionNames = null;
    _showCompletion(isExplicit: _isDiskWaitExplicit);
  }

  void _closeCompletion() {
    if ((_completion == null) && (_completionAnchor == null)) {
      return;
    }

    setState(() {
      _completion = null;
      _completionAnchor = null;
    });
  }

  void _onTextFieldFocusChanged() {
    if (!_buffer.textFieldFocusNode.hasFocus) {
      _closeCompletion();
    }
  }

  /// Measures where the completed word starts, from the field's own layout,
  /// so wrapped lines and any font place the list right.
  void _updateCompletionAnchor() {
    final THTextCompletionResult? completion = _completion;
    final BuildContext? fieldContext = _buffer.textFieldFocusNode.context;
    final RenderObject? stackObject = _editorStackKey.currentContext
        ?.findRenderObject();

    if ((completion == null) ||
        (fieldContext == null) ||
        (stackObject is! RenderBox) ||
        !stackObject.attached) {
      return;
    }

    final EditableTextState? editableTextState = fieldContext
        .findAncestorStateOfType<EditableTextState>();

    if (editableTextState == null) {
      return;
    }

    final RenderEditable renderEditable = editableTextState.renderEditable;
    final Rect caretRect = renderEditable.getLocalRectForCaret(
      TextPosition(offset: completion.replaceRange.start),
    );
    final Offset topLeft = stackObject.globalToLocal(
      renderEditable.localToGlobal(caretRect.topLeft),
    );
    final Rect anchor = topLeft & caretRect.size;

    if (anchor != _completionAnchor) {
      setState(() {
        _completionAnchor = anchor;
      });
    }
  }

  /// The autocomplete list's keys. Returns whether [key] was handled.
  bool _handleCompletionKey(LogicalKeyboardKey key) {
    final THTextCompletionResult? completion = _completion;

    if (completion == null) {
      return false;
    }

    final int lastIndex = completion.items.length - 1;

    if (key == LogicalKeyboardKey.arrowDown) {
      _highlightCompletion(
        (_completionIndex >= lastIndex) ? 0 : _completionIndex + 1,
      );
    } else if (key == LogicalKeyboardKey.arrowUp) {
      _highlightCompletion(
        (_completionIndex <= 0) ? lastIndex : _completionIndex - 1,
      );
    } else if (key == LogicalKeyboardKey.pageDown) {
      _highlightCompletion(
        (_completionIndex + mpTextEditorCompletionMaxVisibleItems).clamp(
          0,
          lastIndex,
        ),
      );
    } else if (key == LogicalKeyboardKey.pageUp) {
      _highlightCompletion(
        (_completionIndex - mpTextEditorCompletionMaxVisibleItems).clamp(
          0,
          lastIndex,
        ),
      );
    } else if (((key == LogicalKeyboardKey.tab) ||
            (((key == LogicalKeyboardKey.enter) ||
                    (key == LogicalKeyboardKey.numpadEnter)) &&
                !_isComposing())) &&
        !HardwareKeyboard.instance.isShiftPressed) {
      _acceptCompletion(_completionIndex);
    } else if (key == LogicalKeyboardKey.escape) {
      _closeCompletion();
    } else {
      return false;
    }

    return true;
  }

  void _highlightCompletion(int index) {
    setState(() {
      _completionIndex = index;
    });
  }

  /// Inserts the suggestion at [index], as one undo step, and opens the list
  /// again when the next word has suggestions too.
  void _acceptCompletion(int index) {
    final THTextCompletionResult? completion = _completion;

    if ((completion == null) || _buffer.isReadOnly) {
      return;
    }

    final THTextCompletionItem item = completion.items[index];

    _isApplyingCompletion = true;

    try {
      _applyEditAsStep(
        THTextCompletionAux.apply(
          _textEditingController.value,
          completion,
          item,
          addsBlockEnd:
              mpLocator.mpSettingsController.textEditorAutocompleteBlockEnds,
          lineEnding: _buffer.lineEnding,
        ),
      );
    } finally {
      _isApplyingCompletion = false;
    }

    _closeCompletion();
    _buffer.textFieldFocusNode.requestFocus();

    if (item.reopensCompletion) {
      _showCompletion(isExplicit: true);
    }
  }

  /// The autocomplete list, below the completed word, or above it when
  /// there is no room below, kept inside the editor's [size].
  Widget? _buildCompletionPopup(Size size) {
    final THTextCompletionResult? completion = _completion;
    final Rect? anchor = _completionAnchor;

    if ((completion == null) || (anchor == null) || _buffer.isReadOnly) {
      return null;
    }

    final double rowHeight =
        _lineHeight + (mpTextEditorCompletionRowPadding * 2);
    final double height = THTextEditorCompletionPopupWidget.heightFor(
      completion.items.length,
      rowHeight,
    );
    final bool fitsBelow = anchor.bottom + height <= size.height;
    final bool fitsAbove = anchor.top - height >= 0;
    final double top = (fitsBelow || !fitsAbove)
        ? anchor.bottom
        : anchor.top - height;
    final double maxLeft = size.width - mpTextEditorCompletionPopupWidth;
    final double left = (anchor.left > maxLeft) ? maxLeft : anchor.left;

    return Positioned(
      key: const ValueKey<String>('THTextEditorWidget|CompletionPopup'),
      left: (left < 0) ? 0 : left,
      top: top,
      child: THTextEditorCompletionPopupWidget(
        items: completion.items,
        highlightedIndex: _completionIndex,
        textStyle: _thTextEditorTextStyle,
        rowHeight: rowHeight,
        onSelected: _acceptCompletion,
      ),
    );
  }

  /// Ctrl+/ (Cmd+/ on macOS) toggles the comment of the selected lines in the main
  /// editor (gutter and field), not in the find and replace fields. It is
  /// matched by the typed character, so layouts where `/` needs Shift work,
  /// and by the `/` and keypad `/` keys, in case no character is reported
  /// while Ctrl is held. `Shortcuts` invokes one intent per key event, so a
  /// press matching several activators toggles once.
  Widget _wrapWithToggleCommentShortcut(Widget child) {
    const String slash = '/';

    return Shortcuts(
      shortcuts: <ShortcutActivator, Intent>{
        MPShortcutAux.primaryCharacter(slash):
            const _THTextEditorToggleCommentIntent(),
        ...MPShortcut.toggleComment.intentsTo(
          const _THTextEditorToggleCommentIntent(),
        ),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          _THTextEditorToggleCommentIntent:
              CallbackAction<_THTextEditorToggleCommentIntent>(
                onInvoke: (_) {
                  _handleToggleComment();

                  return null;
                },
              ),
        },
        child: child,
      ),
    );
  }

  Widget _buildToolbar(
    BuildContext context,
    AppLocalizations appLocalizations,
  ) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool isRevertEnabled = _buffer.isDirty && !_buffer.isReadOnly;

    /// The history changes only with the text, which the build's [Observer]
    /// reads, or with the drawing's history or a rename of the file, which are
    /// observable, so these stay current.
    final bool isUndoEnabled =
        !_buffer.isReadOnly && _buffer.hasHistory(redo: false);
    final bool isRedoEnabled =
        !_buffer.isReadOnly && _buffer.hasHistory(redo: true);

    return Row(
      children: <Widget>[
        ...widget.leadingToolbarActions,
        IconButton(
          key: const ValueKey('THTextEditorWidget|SaveButton'),
          icon: const Icon(Icons.save),
          tooltip: appLocalizations.textEditorSaveTooltip,
          onPressed: _buffer.canSave ? _handleSaveIntent : null,
        ),
        IconButton(
          key: const ValueKey('THTextEditorWidget|RevertButton'),
          icon: const Icon(Icons.restore),
          tooltip:
              _buffer.revertTooltip ?? appLocalizations.textEditorRevertTooltip,
          onPressed: isRevertEnabled ? _handleRevert : null,
        ),
        IconButton(
          key: const ValueKey('THTextEditorWidget|UndoButton'),
          icon: const Icon(Icons.undo),
          tooltip: MPShortcut.undo.tooltip(
            appLocalizations.textEditorUndoTooltip,
          ),
          onPressed: isUndoEnabled ? () => _handleHistory(redo: false) : null,
        ),
        IconButton(
          key: const ValueKey('THTextEditorWidget|RedoButton'),
          icon: const Icon(Icons.redo),
          tooltip: MPShortcut.redo.tooltip(
            appLocalizations.textEditorRedoTooltip,
          ),
          onPressed: isRedoEnabled ? () => _handleHistory(redo: true) : null,
        ),
        IconButton(
          key: const ValueKey('THTextEditorWidget|FindButton'),
          icon: const Icon(Icons.search),
          tooltip: MPShortcut.find.tooltip(
            appLocalizations.textEditorFindTooltip,
          ),
          onPressed: _handleOpenFindBar,
        ),
        if (_buffer.isDirty)
          Container(
            width: mpTextEditorDiagnosticMarkerSize,
            height: mpTextEditorDiagnosticMarkerSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colorScheme.tertiary,
            ),
          ),
      ],
    );
  }

  Widget _buildFindBar(
    BuildContext context,
    AppLocalizations appLocalizations,
    List<TextRange> findMatches,
    bool isReadOnly,
  ) {
    final int? activeMatchIndex = _find.activeMatchIndex;
    final int matchCount = findMatches.length;
    final int matchPosition = (activeMatchIndex ?? -1) + 1;

    return Material(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              IconButton(
                key: const ValueKey(
                  'THTextEditorWidget|FindToggleReplaceButton',
                ),
                icon: Icon(
                  _isReplaceRowExpanded ? Icons.expand_less : Icons.expand_more,
                ),
                tooltip: MPShortcut.replace.tooltip(
                  appLocalizations.textEditorFindToggleReplaceTooltip,
                ),
                onPressed: () {
                  setState(() {
                    _isReplaceRowExpanded = !_isReplaceRowExpanded;
                  });
                },
              ),
              Expanded(
                child: TextField(
                  key: const ValueKey('THTextEditorWidget|FindField'),
                  controller: _findEditingController,
                  focusNode: _findFieldFocusNode,
                  onTapOutside: _keepFocusOnTapOutside,
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: appLocalizations.textEditorFindHint,
                  ),
                  onSubmitted: (_) => _withFindQueryApplied(_find.findNext),
                ),
              ),
              Text(
                key: const ValueKey('THTextEditorWidget|FindMatchCountLabel'),
                appLocalizations.textEditorFindMatchCount(
                  matchPosition,
                  matchCount,
                ),
              ),
              IconButton(
                key: const ValueKey(
                  'THTextEditorWidget|FindCaseSensitiveToggle',
                ),
                icon: Icon(
                  Icons.text_fields,
                  color: _find.findCaseSensitive
                      ? Theme.of(context).colorScheme.primary
                      : null,
                ),
                tooltip: appLocalizations.textEditorFindCaseSensitiveTooltip,
                onPressed: () {
                  _find.setFindCaseSensitive(!_find.findCaseSensitive);
                },
              ),
              IconButton(
                key: const ValueKey('THTextEditorWidget|FindPreviousButton'),
                icon: const Icon(Icons.keyboard_arrow_up),
                tooltip: MPShortcut.findPrevious.tooltip(
                  appLocalizations.textEditorFindPreviousTooltip,
                ),
                onPressed: () => _withFindQueryApplied(_find.findPrevious),
              ),
              IconButton(
                key: const ValueKey('THTextEditorWidget|FindNextButton'),
                icon: const Icon(Icons.keyboard_arrow_down),
                tooltip: MPShortcut.findNext.tooltip(
                  appLocalizations.textEditorFindNextTooltip,
                ),
                onPressed: () => _withFindQueryApplied(_find.findNext),
              ),
              IconButton(
                key: const ValueKey('THTextEditorWidget|FindCloseButton'),
                icon: const Icon(Icons.close),
                tooltip: appLocalizations.textEditorFindCloseTooltip,
                onPressed: _closeFindBar,
              ),
            ],
          ),
          if (_isReplaceRowExpanded)
            Row(
              children: <Widget>[
                const SizedBox(width: mpTextEditorFoldToggleSize * 2),
                Expanded(
                  child: TextField(
                    key: const ValueKey('THTextEditorWidget|ReplaceField'),
                    controller: _replaceEditingController,
                    focusNode: _replaceFieldFocusNode,
                    onTapOutside: _keepFocusOnTapOutside,
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: appLocalizations.textEditorReplaceHint,
                    ),
                  ),
                ),
                TextButton(
                  key: const ValueKey('THTextEditorWidget|ReplaceButton'),
                  onPressed: isReadOnly
                      ? null
                      : () => _withFindQueryApplied(_find.replaceActiveMatch),
                  child: Text(appLocalizations.textEditorReplaceButton),
                ),
                TextButton(
                  key: const ValueKey('THTextEditorWidget|ReplaceAllButton'),
                  onPressed: isReadOnly
                      ? null
                      : () => _withFindQueryApplied(_find.replaceAllMatches),
                  child: Text(appLocalizations.textEditorReplaceAllButton),
                ),
              ],
            ),
        ],
      ),
    );
  }

  /// One marker per diagnostic line, with all of that line's diagnostics.
  List<Widget> _buildDiagnosticMarkers(
    List<THTextEditorDiagnostic> diagnostics,
  ) {
    return <Widget>[
      for (final THTextEditorDiagnosticGroup group
          in thTextEditorDiagnosticGroupsByLine(diagnostics))
        Positioned(
          top: _overlayWindow.lineTop(group.line!),
          left: 0,
          right: 0,
          child: THTextEditorDiagnosticMarkerWidget(
            diagnostics: group.diagnostics,
            height: _lineHeight,
          ),
        ),
    ];
  }

  /// The offset where each line of [text] starts, cached for the last text.
  List<int> _lineStartsOf(String text) {
    if (text != _lineStartsText) {
      final List<int> starts = <int>[0];

      for (int index = 0; index < text.length; index++) {
        if (text.codeUnitAt(index) == 0x0A) {
          starts.add(index + 1);
        }
      }

      _lineStarts = starts;
      _lineStartsText = text;
    }

    return _lineStarts;
  }

  /// The 0-based line of [offset], from [lineStarts].
  static int _lineOfOffset(List<int> lineStarts, int offset) {
    int low = 0;
    int high = lineStarts.length - 1;

    while (low < high) {
      final int middle = (low + high + 1) ~/ 2;

      if (lineStarts[middle] <= offset) {
        low = middle;
      } else {
        high = middle - 1;
      }
    }

    return low;
  }

  /// The lines [range] of the text touches: a range that ends at the start
  /// of a line leaves that line out, unless it is also its first line.
  static THTextLineRange _linesOfRange(List<int> lineStarts, TextRange range) {
    final int startLine = _lineOfOffset(lineStarts, range.start);
    int endLine = _lineOfOffset(lineStarts, range.end);

    if ((endLine > startLine) && (lineStarts[endLine] == range.end)) {
      endLine--;
    }

    return THTextLineRange(startLine, endLine + 1);
  }

  /// The overview ruler's changed lines: the diff of [content] with the
  /// buffer's saved text, kept from the last time when neither changed. In
  /// a large file, a new diff waits until typing pauses.
  THTextLineDiff _overviewRulerChangedLines(String content, int lineCount) {
    final String saved = _buffer.savedContent;

    if (content == saved) {
      _overviewRulerDiffTimer?.cancel();
      _overviewRulerDiff = THTextLineDiff.empty;
      _overviewRulerDiffSaved = null;
      _overviewRulerDiffContent = null;

      return _overviewRulerDiff;
    }

    if ((saved == _overviewRulerDiffSaved) &&
        (content == _overviewRulerDiffContent)) {
      return _overviewRulerDiff;
    }

    if (lineCount <= mpTextEditorOverviewRulerDiffDebounceLineCount) {
      _overviewRulerDiffTimer?.cancel();
      _setOverviewRulerDiff(saved, content);

      return _overviewRulerDiff;
    }

    _overviewRulerDiffTimer?.cancel();
    _overviewRulerDiffTimer = Timer(
      const Duration(milliseconds: mpTextEditorReparseDebounceMilliseconds),
      () {
        if (!mounted) {
          return;
        }

        setState(() {
          _setOverviewRulerDiff(_buffer.savedContent, _buffer.content);
        });
      },
    );

    return _overviewRulerDiff;
  }

  void _setOverviewRulerDiff(String saved, String content) {
    _overviewRulerDiff = thTextLineDiff(saved: saved, current: content);
    _overviewRulerDiffSaved = saved;
    _overviewRulerDiffContent = content;
  }

  /// The lines of [findMatches], merged.
  static List<THTextLineRange> _findMatchLines(
    List<int> lineStarts,
    List<TextRange> findMatches,
  ) {
    final List<THTextLineRange> ranges = <THTextLineRange>[];

    for (final TextRange match in findMatches) {
      final THTextLineRange lines = _linesOfRange(lineStarts, match);

      if (ranges.isNotEmpty && (ranges.last.end >= lines.start)) {
        if (lines.end > ranges.last.end) {
          ranges[ranges.length - 1] = THTextLineRange(
            ranges.last.start,
            lines.end,
          );
        }
      } else {
        ranges.add(lines);
      }
    }

    return ranges;
  }

  /// The main field's line positions, from its layout when it has one.
  /// The main field's laid-out text, when it shows [text].
  RenderEditable? _mainRenderEditable(String text) {
    final BuildContext? fieldContext = _buffer.textFieldFocusNode.context;
    final RenderEditable? renderEditable = fieldContext
        ?.findAncestorStateOfType<EditableTextState>()
        ?.renderEditable;

    if ((renderEditable == null) ||
        !renderEditable.attached ||
        !renderEditable.hasSize ||
        (renderEditable.plainText != text)) {
      return null;
    }

    return renderEditable;
  }

  /// The first and last lines of [text] the main field shows, from its
  /// layout, or null before it is laid out.
  (int, int)? _visibleLines(String text) {
    final RenderEditable? renderEditable = _mainRenderEditable(text);

    if (renderEditable == null) {
      return null;
    }

    final List<int> lineStarts = _lineStartsOf(text);
    final int topOffset = renderEditable
        .getPositionForPoint(renderEditable.localToGlobal(Offset.zero))
        .offset;
    final int bottomOffset = renderEditable
        .getPositionForPoint(
          renderEditable.localToGlobal(Offset(0, renderEditable.size.height)),
        )
        .offset;

    return (
      _lineOfOffset(lineStarts, topOffset),
      _lineOfOffset(lineStarts, bottomOffset),
    );
  }

  /// Moves the overlay's window of lines when the visible lines leave it,
  /// or when it was only estimated.
  void _updateOverlayWindow() {
    if (!mounted) {
      return;
    }

    final String text = _textEditingController.text;
    final (int, int)? visible = _visibleLines(text);

    if ((visible == null) || (_textScrollController.positions.length != 1)) {
      return;
    }

    final (int firstVisible, int lastVisible) = visible;
    final int lineCount = _lineStartsOf(text).length;
    final bool isInside =
        (firstVisible >= _overlayWindow.firstLine) &&
        (lastVisible < _overlayWindow.endLine) &&
        (_overlayWindow.endLine <= lineCount);
    int first = _overlayWindow.firstLine;
    int end = _overlayWindow.endLine;

    if (!_isOverlayWindowMeasured || !isInside) {
      final int margin = math.max(
        lastVisible - firstVisible + 1,
        mpTextEditorOverlayWindowMinMarginLines,
      );

      first = math.max(0, firstVisible - margin);
      end = math.min(lineCount, lastVisible + 1 + margin);
    }

    final THTextEditorOverviewRulerGeometry geometry = _fieldLineGeometry();
    final double? width = _mainRenderEditable(text)?.size.width;
    final bool isKnown =
        _isOverlayWindowMeasured &&
        (first == _overlayWindow.firstLine) &&
        (end == _overlayWindow.endLine) &&
        identical(text, _overlayWindowText) &&
        (width == _overlayWindowWidth);
    final THTextEditorLineWindow window = isKnown
        ? _overlayWindow
        : THTextEditorLineWindow.measure(
            geometry,
            firstLine: first,
            endLine: end,
            rowHeight: _lineHeight,
          );

    _overlayWindowText = text;
    _overlayWindowWidth = width;

    final double contentHeight =
        _textScrollController.position.hasContentDimensions &&
            _textScrollController.position.hasViewportDimension
        ? math.max(
            geometry.textHeight,
            _textScrollController.position.maxScrollExtent +
                _textScrollController.position.viewportDimension,
          )
        : geometry.textHeight;

    if (_isOverlayWindowMeasured &&
        window.isAt(_overlayWindow) &&
        ((contentHeight - _overlayContentHeight).abs() <
            mpDoubleComparisonEpsilon)) {
      return;
    }

    setState(() {
      _overlayWindow = window;
      _overlayContentHeight = contentHeight;
      _isOverlayWindowMeasured = true;
    });

    /// The gutter and the overlay could not scroll past the height they had
    /// until now: they reach the field's offset once laid out again.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _syncScrollFollowers();
      }
    });
  }

  /// Estimates the window from the scroll offset before the field's layout,
  /// or when the text changed size or lost all the window's lines; a frame
  /// later it is measured.
  void _estimateOverlayWindow(int lineCount, double viewportHeight) {
    if (_isOverlayWindowMeasured &&
        (_overlayWindow.firstLine < lineCount) &&
        (_overlayWindow.rowHeight == _lineHeight)) {
      /// The text lost lines: the ones left keep their places until they are
      /// measured again, so they don't vanish for a frame.
      if (_overlayWindow.endLine > lineCount) {
        _overlayWindow = _overlayWindow.truncated(lineCount);
      }

      return;
    }

    _isOverlayWindowMeasured = false;

    final int visibleCount = math.max(1, (viewportHeight / _lineHeight).ceil());
    final int margin = math.max(
      visibleCount,
      mpTextEditorOverlayWindowMinMarginLines,
    );
    final int firstEstimate = (_buffer.lastScrollOffset / _lineHeight).floor();
    final int first = (firstEstimate - margin).clamp(0, lineCount);

    _overlayWindow = THTextEditorLineWindow.uniform(
      firstLine: first,
      endLine: (firstEstimate + visibleCount + margin).clamp(first, lineCount),
      rowHeight: _lineHeight,
    );
    _overlayContentHeight = math.max(
      lineCount * _lineHeight,
      _overlayContentHeight,
    );
  }

  /// The syntax overlay and the diagnostic markers, as tall as the field's
  /// text, with only the window's lines laid out, at the top of its first
  /// line.
  Widget _buildWindowedOverlay({
    required String content,
    required List<THTextEditorToken> tokens,
    required List<THTextEditorDiagnostic> diagnostics,
    required List<TextRange> findMatches,
    required int? activeMatchIndex,
    required double viewportHeight,
  }) {
    final List<int> lineStarts = _lineStartsOf(content);
    final int lineCount = lineStarts.length;

    _estimateOverlayWindow(lineCount, viewportHeight);

    /// After the frame, the field's layout says which lines are visible: an
    /// edit can move them without scrolling, as when _Replace all_ removes
    /// lines above them.
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateOverlayWindow());

    final int startOffset =
        lineStarts[_overlayWindow.firstLine.clamp(0, lineCount - 1)];
    final int endOffset = (_overlayWindow.endLine < lineCount)
        ? lineStarts[_overlayWindow.endLine]
        : content.length;
    final (
      List<THTextEditorToken> windowTokens,
      List<TextRange> windowMatches,
      int? windowActiveMatchIndex,
    ) = thTextEditorOverlayWindow(
      startOffset: startOffset,
      endOffset: endOffset,
      tokens: tokens,
      findMatches: findMatches,
      activeMatchIndex: activeMatchIndex,
    );

    return SizedBox(
      key: const ValueKey('THTextEditorWidget|SyntaxOverlayContent'),
      height: _overlayContentHeight,
      child: Stack(
        children: <Widget>[
          ..._buildDiagnosticMarkers(diagnostics),
          Positioned(
            top: _overlayWindow.top,
            left: 0,
            right: 0,
            child: _buildSyntaxOverlay(
              content.substring(startOffset, endOffset),
              windowTokens,
              windowMatches,
              windowActiveMatchIndex,
            ),
          ),
        ],
      ),
    );
  }

  /// The overview ruler's line positions: a few lines of the field's
  /// layout, measured again only when the text, the field's width or the
  /// line height change, so scrolling and repainting cost nothing.
  THTextEditorOverviewRulerGeometry _overviewRulerGeometry() {
    final THTextEditorOverviewRulerGeometry exact = _fieldLineGeometry();

    if (exact is! THTextEditorFieldLineGeometry) {
      return exact;
    }

    final String text = _textEditingController.text;
    final double width = exact.renderEditable.size.width;
    final THTextEditorSampledLineGeometry? cached = _rulerGeometry;

    if ((cached != null) &&
        identical(text, _rulerGeometryText) &&
        (width == _rulerGeometryWidth) &&
        (_lineHeight == _rulerGeometryLineHeight)) {
      return cached;
    }

    final THTextEditorSampledLineGeometry measured =
        THTextEditorSampledLineGeometry.measure(
          exact,
          lineCount: _lineStartsOf(text).length,
        );

    _rulerGeometry = measured;
    _rulerGeometryText = text;
    _rulerGeometryWidth = width;
    _rulerGeometryLineHeight = _lineHeight;

    return measured;
  }

  /// The main field's line positions, measured line by line in its layout
  /// when it has one.
  THTextEditorOverviewRulerGeometry _fieldLineGeometry() {
    final String text = _textEditingController.text;
    final List<int> lineStarts = _lineStartsOf(text);
    final RenderEditable? renderEditable = _mainRenderEditable(text);

    if (renderEditable == null) {
      return THTextEditorUniformLineGeometry(
        lineCount: lineStarts.length,
        lineHeight: _lineHeight,
      );
    }

    return THTextEditorFieldLineGeometry(
      renderEditable: renderEditable,
      lineStarts: lineStarts,
      lineHeight: _lineHeight,
      textLength: text.length,
    );
  }

  /// What the overview ruler and the line number gutter mark, given the
  /// field's value: the selection changes without the buffer changing.
  THTextEditorOverviewRulerMarks Function(TextEditingValue value) _lineMarks({
    required String content,
    required int lineCount,
    required List<THTextEditorDiagnostic> diagnostics,
    required List<TextRange> findMatches,
    required int? activeMatchIndex,
  }) {
    final List<int> lineStarts = _lineStartsOf(content);
    final THTextLineDiff changedLines = _overviewRulerChangedLines(
      content,
      lineCount,
    );
    final List<THTextLineRange> findMatchLines = _findMatchLines(
      lineStarts,
      findMatches,
    );
    final THTextLineRange? activeFindMatchLines =
        ((activeMatchIndex != null) &&
            (activeMatchIndex >= 0) &&
            (activeMatchIndex < findMatches.length))
        ? _linesOfRange(lineStarts, findMatches[activeMatchIndex])
        : null;
    final Map<int, THTextEditorDiagnosticSeverity> diagnosticLines =
        thTextEditorDiagnosticLines(diagnostics);

    return (TextEditingValue value) {
      final TextSelection selection = value.selection;
      final THTextLineRange? selectionLines =
          (selection.isValid &&
              !selection.isCollapsed &&
              (selection.end <= value.text.length))
          ? _linesOfRange(_lineStartsOf(value.text), selection)
          : null;

      return THTextEditorOverviewRulerMarks(
        lineCount: lineCount,
        addedLines: changedLines.addedLines,
        modifiedLines: changedLines.modifiedLines,
        removalLines: changedLines.removalLines,
        findMatchLines: findMatchLines,
        activeFindMatchLines: activeFindMatchLines,
        selectionLines: selectionLines,
        diagnosticLines: diagnosticLines,
      );
    };
  }

  Widget _buildOverviewRuler(
    THTextEditorOverviewRulerMarks Function(TextEditingValue value) marksOf,
  ) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _textEditingController,
      builder: (BuildContext context, TextEditingValue value, Widget? _) =>
          THTextEditorOverviewRulerWidget(
            marks: marksOf(value),
            geometry: _overviewRulerGeometry,
            scrollController: _textScrollController,
          ),
    );
  }

  Widget _buildLineMarks(
    THTextEditorOverviewRulerMarks Function(TextEditingValue value) marksOf,
    THTextEditorLineWindow lineWindow,
  ) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _textEditingController,
      builder: (BuildContext context, TextEditingValue value, Widget? _) =>
          THTextEditorLineMarksWidget(
            marks: marksOf(value),
            lineWindow: lineWindow,
          ),
    );
  }

  Widget _buildSyntaxOverlay(
    String content,
    List<THTextEditorToken> tokens,
    List<TextRange> findMatches,
    int? activeMatchIndex,
  ) {
    return RichText(
      strutStyle: _thTextEditorStrutStyle,
      textScaler: _textScaler,
      text: TextSpan(
        style: _thTextEditorTextStyle.copyWith(color: Colors.black),
        children: buildTHTextEditorOverlaySpans(
          content: content,
          tokens: tokens,
          tokenColors: _thTextEditorTokenColors,
          findMatches: findMatches,
          activeMatchIndex: activeMatchIndex,
          findMatchColor: _thTextEditorFindMatchColor,
          activeFindMatchColor: _thTextEditorActiveFindMatchColor,
        ),
      ),
    );
  }

  _LineColumn _lineColumnAt(String text, int offset) {
    int line = 0;
    int lineStart = 0;

    for (int index = 0; index < offset && index < text.length; index++) {
      if (text[index] == '\n') {
        line++;
        lineStart = index + 1;
      }
    }

    return _LineColumn(line: line, column: offset - lineStart);
  }
}

class _LineColumn {
  final int line;

  final int column;

  const _LineColumn({required this.line, required this.column});
}

class _THTextEditorSaveIntent extends Intent {
  const _THTextEditorSaveIntent();
}

class _THTextEditorFindNextIntent extends Intent {
  const _THTextEditorFindNextIntent();
}

class _THTextEditorFindPreviousIntent extends Intent {
  const _THTextEditorFindPreviousIntent();
}

class _THTextEditorReplaceIntent extends Intent {
  const _THTextEditorReplaceIntent();
}

class _THTextEditorFindIntent extends Intent {
  const _THTextEditorFindIntent();
}

class _THTextEditorEnterIntent extends Intent {
  const _THTextEditorEnterIntent();
}

class _THTextEditorShowCompletionIntent extends Intent {
  const _THTextEditorShowCompletionIntent();
}

class _THTextEditorToggleCommentIntent extends Intent {
  const _THTextEditorToggleCommentIntent();
}

class _THTextEditorUndoIntent extends Intent {
  const _THTextEditorUndoIntent();
}

class _THTextEditorRedoIntent extends Intent {
  const _THTextEditorRedoIntent();
}

/// Disabled while an IME composition is active, so `Shortcuts` leaves the
/// key to the input method instead of inserting a line.
class _THTextEditorEnterAction extends Action<_THTextEditorEnterIntent> {
  final bool Function() isEnabledCallback;

  final void Function() onInvoke;

  _THTextEditorEnterAction({
    required this.isEnabledCallback,
    required this.onInvoke,
  });

  @override
  bool isEnabled(_THTextEditorEnterIntent intent) => isEnabledCallback();

  @override
  Object? invoke(_THTextEditorEnterIntent intent) {
    onInvoke();

    return null;
  }
}
