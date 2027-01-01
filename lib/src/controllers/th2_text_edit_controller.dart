// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:ui' show TextRange;

import 'package:flutter/widgets.dart'
    show FocusNode, WidgetsBinding, visibleForTesting;
import 'package:mapiah/src/auxiliary/mp_text_undo_history.dart';
import 'package:mapiah/src/auxiliary/mp_text_undo_steps_aux.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/th2_file_problem_text_aux.dart';
import 'package:mapiah/src/auxiliary/th2_file_warning_text_aux.dart';
import 'package:mapiah/src/auxiliary/th2_text_apply_session.dart';
import 'package:mapiah/src/auxiliary/th2_text_editor_line_states.dart';
import 'package:mapiah/src/auxiliary/th2_text_line_map.dart';
import 'package:mapiah/src/auxiliary/th2_text_line_tracker.dart';
import 'package:mapiah/src/auxiliary/th2_text_validator.dart';
import 'package:mapiah/src/auxiliary/th_text_completion_types.dart';
import 'package:mapiah/src/auxiliary/th_text_editor_diagnostic.dart';
import 'package:mapiah/src/auxiliary/th_text_editor_fold_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_text_edit_owner.dart';
import 'package:mapiah/src/controllers/th_text_editor_buffer.dart';
import 'package:mapiah/src/controllers/th_text_editor_find_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mobx/mobx.dart';
import 'package:path/path.dart' as p;

part 'th2_text_edit_controller.g.dart';

/// A complete text session baseline, prepared before it is installed so that
/// preparing never touches the live session.
///
/// A raw session's baseline (a broken file's) doesn't describe the model, so
/// no code may compare it with `serializeForTextMode()` while the file is
/// broken.
class TH2TextEditBaseline {
  /// The session's initial text: the live model's text, as Save writes it,
  /// or in a raw session the decoded disk text of the broken file.
  final String content;

  /// The writer map of [content], or in a raw session an unowned map
  /// ([TH2TextLineMap.unowned]).
  final TH2TextLineMap lineMap;

  final int cursorLine;

  final int cursorColumn;

  /// A selection to apply after installation, or `null`.
  final TextRange? selection;

  final bool selectionRequestsFocus;

  final TH2TextLineTracker _lineTracker;

  final TH2TextValidationCache _validationCache;

  TH2TextEditBaseline({
    required this.content,
    required this.lineMap,
    this.cursorLine = 0,
    this.cursorColumn = 0,
    this.selection,
    this.selectionRequestsFocus = true,

    /// A cache that already holds a validation of [content]; a new cache
    /// when `null`.
    TH2TextValidationCache? validationCache,
  }) : _lineTracker = TH2TextLineTracker(content),
       _validationCache = validationCache ?? TH2TextValidationCache();
}

class TH2TextEditController = TH2TextEditControllerBase
    with _$TH2TextEditController;

/// MobX store of the text session of one `.th2` file in text mode: the
/// buffer, its baseline, diagnostics and native-history routing state.
///
/// The text controller outlives its sessions. A session starts when a
/// baseline is installed and ends with [endSession]. Buffer edits never
/// change the live model or canvas history: the owner applies the text.
abstract class TH2TextEditControllerBase
    with Store
    implements THTextEditorBuffer, TH2TextApplySession {
  final TH2TextEditOwner _owner;

  TH2TextEditControllerBase({required TH2TextEditOwner owner}) : _owner = owner;

  @observable
  String _content = '';

  @observable
  String _initialContent = '';

  /// The file's text as last saved. Unlike [_initialContent], it lacks the
  /// changes made on the canvas, or by a project command, before the session.
  @observable
  String _savedContent = '';

  TH2TextLineMap? _initialLineMap;

  @observable
  bool _isOpen = false;

  @observable
  int _sessionRevision = 0;

  @observable
  int _baselineRevision = 0;

  @observable
  bool _hasTextEdits = false;

  @observable
  int _cursorLine = 0;

  @observable
  int _cursorColumn = 0;

  @observable
  int? _pendingScrollToLine;

  @observable
  TextRange? _pendingSelectionRange;

  @observable
  bool _pendingSelectionRequestsFocus = true;

  @observable
  List<THTextEditorDiagnostic> _diagnostics = const <THTextEditorDiagnostic>[];

  /// The main field's last scroll offset. Kept across sessions, for
  /// re-entry.
  @override
  double lastScrollOffset = 0;

  @override
  final FocusNode textEditorFocusNode = FocusNode();

  @override
  final FocusNode textFieldFocusNode = FocusNode();

  @override
  late final THTextEditorFindController find = THTextEditorFindController(this);

  TH2TextValidationCache _validationCache = TH2TextValidationCache();

  TH2TextLineTracker? _lineTracker;

  /// Those of the text [tokensIn] was last read for; `null` before that.
  TH2TextEditorLineStates? _lineStates;

  Timer? _idleTimer;

  /// Advances with every buffer edit; reset by a baseline installation.
  int _editGeneration = 0;

  bool _isDisposed = false;

  @override
  String get content => _content;

  @override
  String get initialContent => _initialContent;

  @override
  String get savedContent => _savedContent;

  @override
  bool get isOpen => _isOpen;

  @override
  int get sessionRevision => _sessionRevision;

  @override
  int get baselineRevision => _baselineRevision;

  @override
  bool get hasTextEdits => _hasTextEdits;

  @override
  int get cursorLine => _cursorLine;

  int get cursorColumn => _cursorColumn;

  @override
  int? get pendingScrollToLine => _pendingScrollToLine;

  @override
  TextRange? get pendingSelectionRange => _pendingSelectionRange;

  @override
  bool get pendingSelectionRequestsFocus => _pendingSelectionRequestsFocus;

  @override
  List<THTextEditorDiagnostic> get diagnostics => _diagnostics;

  @override
  THTextEditorLanguage get language => THTextEditorLanguage.th2;

  @override
  THTextCompletionDialect get completionDialect => THTextCompletionDialect.th2;

  @override
  String get completionFilePath => _owner.filename.isEmpty
      ? ''
      : THProjectPathResolver.canonicalize(p.absolute(_owner.filename));

  @override
  String get lineEnding => _owner.defaultLineEnding;

  @override
  String? get revertTooltip =>
      mpLocator.appLocalizations.th2TextEditorDiscardTooltip;

  /// The writer map of the session's initial text, or in a raw session (a
  /// broken file's) an unowned map ([TH2TextLineMap.unowned]).
  @override
  TH2TextLineMap get initialLineMap {
    final TH2TextLineMap? lineMap = _initialLineMap;

    if (lineMap == null) {
      throw StateError('No TH2 text session is open.');
    }

    return lineMap;
  }

  @override
  TH2TextValidationCache get validationCache => _validationCache;

  /// Follows the baseline's lines through the buffer's changes; `null` while
  /// no session is open.
  TH2TextLineTracker? get lineTracker => _lineTracker;

  bool get isDisposed => _isDisposed;

  @override
  @computed
  bool get isDirty => _isOpen && (_content != _initialContent);

  @override
  @computed
  bool get isReadOnly => _owner.isBufferLocked;

  @override
  @computed
  bool get canSave => _owner.canSave;

  /// How a line is read depends on those before it: [_lineStates] says how,
  /// so only the lines asked for are tokenized.
  @override
  List<THTextEditorToken> Function(int start, int end) get tokensIn {
    final String text = _content;
    final TH2TextEditorLineStates? previous = _lineStates;

    if (previous == null) {
      return (_lineStates = TH2TextEditorLineStates.of(text)).tokensIn;
    }

    return identical(previous.text, text)
        ? previous.tokensIn
        : (_lineStates = previous.afterEdit(text)).tokensIn;
  }

  @computed
  List<THTextEditorFoldRegion> get foldRegions =>
      buildFoldRegions(_content, language: THTextEditorLanguage.th2);

  /// Installs [baseline] as a new session, replacing any open one. Every
  /// field is set before the new session and baseline revisions are
  /// published, in one action. Never counts as an edit, never releases the
  /// operation-owned lock, and keeps the find bar's UI and query.
  @action
  void installBaseline(TH2TextEditBaseline baseline) {
    if (_isDisposed) {
      return;
    }

    _idleTimer?.cancel();
    _idleTimer = null;
    _content = baseline.content;
    _initialContent = baseline.content;
    _savedContent = _owner.savedTextFor(baseline.content);
    _initialLineMap = baseline.lineMap;
    _lineTracker = baseline._lineTracker;
    _validationCache = baseline._validationCache;
    _diagnostics = const <THTextEditorDiagnostic>[];
    _hasTextEdits = false;
    _undoHistory.clear();
    _loadedSteps = const <MPTextUndoStep>[];
    isShownByHistory = false;
    isPendingEntryReveal = false;
    _cursorLine = baseline.cursorLine;
    _cursorColumn = baseline.cursorColumn;
    _pendingScrollToLine = null;
    _pendingSelectionRange = baseline.selection;
    _pendingSelectionRequestsFocus = baseline.selectionRequestsFocus;
    _editGeneration = 0;
    find.clampActiveMatchIndex();
    _isOpen = true;
    _sessionRevision++;
    _baselineRevision++;
  }

  /// Ends the session without an apply. Keeps only the last scroll offset.
  /// Never releases the operation-owned lock.
  @action
  void endSession() {
    _idleTimer?.cancel();
    _idleTimer = null;
    _sessionRevision++;
    _isOpen = false;
    _content = '';
    _initialContent = '';
    _savedContent = '';
    _initialLineMap = null;
    _lineTracker = null;
    _lineStates = null;
    _validationCache.clear();
    _validationCache = TH2TextValidationCache();
    _diagnostics = const <THTextEditorDiagnostic>[];
    _hasTextEdits = false;
    _undoHistory.clear();
    _loadedSteps = const <MPTextUndoStep>[];
    _editGeneration = 0;
    _cursorLine = 0;
    _cursorColumn = 0;
    _pendingScrollToLine = null;
    _pendingSelectionRange = null;
    _pendingSelectionRequestsFocus = true;
    find.reset();
  }

  /// Publishes [diagnostics], as idle validation does, while the session is
  /// open and its buffer still equals [content], the text they describe.
  void showDiagnostics(
    List<TH2TextDiagnostic> diagnostics, {
    required String content,
  }) {
    if (_isDisposed || !_isOpen || (_content != content)) {
      return;
    }

    _idleTimer?.cancel();
    _idleTimer = null;
    _publishDiagnostics(diagnostics);
  }

  /// The text history of the session (decision 6 of
  /// `docs/plans/2026-12-16-text-file-undo-history.md`): it starts empty with
  /// each baseline. When undo or redo reaches a text edit of the drawing's
  /// history, its steps are loaded here
  /// (`docs/plans/2026-12-26-drawing-undo-history.md`).
  final MPTextUndoHistory _undoHistory = MPTextUndoHistory();

  /// The steps of the text edit loaded from the drawing's history, oldest
  /// first; empty when none is.
  List<MPTextUndoStep> _loadedSteps = const <MPTextUndoStep>[];

  /// Whether [_loadedSteps] came from the drawing's redo steps: the
  /// session's initial text is then the one before them, not after.
  bool _isLoadedForRedo = false;

  @override
  bool get canUndo => _undoHistory.canUndo;

  @override
  bool get canRedo => _undoHistory.canRedo;

  /// The step [undo] would undo; null when there is none.
  MPTextUndoStep? get lastUndoStep => _undoHistory.undoSteps.lastOrNull;

  /// The step [redo] would redo; null when there is none.
  MPTextUndoStep? get nextRedoStep => _undoHistory.redoSteps.firstOrNull;

  @override
  List<MPTextUndoStep> get undoneTextSteps => _isLoadedHistoryIntact
      ? const <MPTextUndoStep>[]
      : _undoHistory.redoSteps;

  /// Whether the history still is the loaded text edit, which the drawing's
  /// history keeps: nothing was typed since.
  bool get _isLoadedHistoryIntact {
    if (_loadedSteps.isEmpty) {
      return false;
    }

    final List<MPTextUndoStep> steps = <MPTextUndoStep>[
      ..._undoHistory.undoSteps,
      ..._undoHistory.redoSteps,
    ];

    return (steps.length == _loadedSteps.length) &&
        (_countKept(steps) == steps.length);
  }

  /// How many of the first [steps] are the loaded ones.
  int _countKept(List<MPTextUndoStep> steps) {
    int kept = 0;

    while ((kept < _loadedSteps.length) &&
        (kept < steps.length) &&
        identical(_loadedSteps[kept], steps[kept])) {
      kept++;
    }

    return kept;
  }

  @override
  TH2LoadedTextEdit? get loadedTextEdit {
    if (_loadedSteps.isEmpty) {
      return null;
    }

    final List<MPTextUndoStep> undoSteps = _undoHistory.undoSteps;
    final int kept = _countKept(undoSteps);

    /// All of it is in the text: what was typed is an edit after it.
    if (kept == _loadedSteps.length) {
      return null;
    }

    final String? otherEndText = MPTextUndoStepsAux.apply(
      _initialContent,
      _isLoadedForRedo
          ? _loadedSteps
          : MPTextUndoStepsAux.inverseOfAll(_loadedSteps),
    );
    final String? firstText = _isLoadedForRedo ? _initialContent : otherEndText;

    if ((otherEndText == null) ||
        (firstText == null) ||
        (MPTextUndoStepsAux.apply(firstText, undoSteps) != _content)) {
      return null;
    }

    return TH2LoadedTextEdit(
      isRedo: _isLoadedForRedo,
      keptSteps: _loadedSteps.sublist(0, kept),
      undoneSteps: _loadedSteps.sublist(kept),
      typedSteps: undoSteps.sublist(kept),
      otherEndText: otherEndText,
    );
  }

  /// Whether an undo or redo on the canvas opened this text because it has
  /// errors: undo and redo then go back to the canvas once it has none.
  /// Typing makes it ordinary text mode.
  bool isShownByHistory = false;

  /// Whether [pendingSelectionRange] is the one text mode was entered with, so
  /// it is shown with the lines around it.
  bool isPendingEntryReveal = false;

  @override
  int get contextLinesAroundChange =>
      (isShownByHistory || isPendingEntryReveal) ? mpTextEditorContextLines : 0;

  @override
  bool hasHistory({required bool redo}) => wantsCanvasHistory(redo: redo)
      ? _owner.hasCanvasHistory(redo: redo)
      : (redo ? canRedo : canUndo);

  @override
  bool wantsCanvasHistory({required bool redo}) =>
      (_content == _initialContent) && !(redo ? canRedo : canUndo);

  @override
  List<MPTextUndoStep> get textSteps {
    final List<MPTextUndoStep> undoSteps = _undoHistory.undoSteps;
    List<MPTextUndoStep> steps = undoSteps;

    if (_loadedSteps.isNotEmpty && !_isLoadedForRedo) {
      /// The initial text is the one after the loaded steps: back through the
      /// undone ones, then what was typed since.
      final int kept = _countKept(undoSteps);

      steps = <MPTextUndoStep>[
        ...MPTextUndoStepsAux.inverseOfAll(_loadedSteps.sublist(kept)),
        ...undoSteps.sublist(kept),
      ];
    }

    /// A composition not finished, for instance, isn't in the steps.
    return (MPTextUndoStepsAux.apply(_initialContent, steps) == _content)
        ? steps
        : const <MPTextUndoStep>[];
  }

  /// Loads the steps of a text edit of the drawing's history, [textSteps] as
  /// `MPUndoStep.textSteps` has them, and undoes, or redoes, the first
  /// [count]. Returns whether it could: the steps may not fit the text.
  @action
  bool stepIntoTextEdit(
    List<MPTextUndoStep> textSteps, {
    required bool redo,
    int count = 1,
  }) {
    if (_isDisposed || !_isOpen || isReadOnly) {
      return false;
    }

    _isLoadedForRedo = redo;

    if (redo) {
      _loadedSteps = MPTextUndoStepsAux.inverseOfAll(textSteps);
      _undoHistory.load(redoSteps: _loadedSteps);
    } else {
      _loadedSteps = textSteps;
      _undoHistory.load(undoSteps: _loadedSteps);
    }

    if (!_applyHistoryAndReveal(redo: redo, count: count)) {
      _undoHistory.clear();
      _loadedSteps = const <MPTextUndoStep>[];

      return false;
    }

    return true;
  }

  /// Brings back [steps], once [undoneTextSteps] of a session with this
  /// text, and redoes the first [count].
  @action
  void redoUndoneText(List<MPTextUndoStep> steps, {int count = 1}) {
    if (_isDisposed || !_isOpen || isReadOnly) {
      return;
    }

    _loadedSteps = const <MPTextUndoStep>[];
    _undoHistory.load(redoSteps: steps);
    _applyHistoryAndReveal(redo: true, count: count);
  }

  /// An undo or redo the text field didn't ask for: shows its selection.
  bool _applyHistoryAndReveal({required bool redo, required int count}) {
    MPTextUndoResult? result = _applyHistory(redo: redo);

    for (int i = 1; (i < count) && (result != null); i++) {
      result = _applyHistory(redo: redo);
    }

    if (result == null) {
      return false;
    }

    final int start = result.selection.start.clamp(0, _content.length);
    final int end = result.selection.end.clamp(0, _content.length);

    revealRange(
      TextRange(
        start: (start < end) ? start : end,
        end: (start < end) ? end : start,
      ),
      requestFocus: textFieldFocusNode.hasFocus,
    );
    _setCursorAt(end);

    return true;
  }

  /// Whether the text went through all the loaded steps, in the direction
  /// they were loaded for: the drawing must follow it.
  bool isLoadedTextEditFinished({required bool redo}) {
    if (_loadedSteps.isEmpty || (redo != _isLoadedForRedo)) {
      return false;
    }

    if (!redo) {
      return !canUndo && (_content != _initialContent);
    }

    final List<MPTextUndoStep> undoSteps = _undoHistory.undoSteps;

    return !canRedo &&
        undoSteps.isNotEmpty &&
        identical(undoSteps.last, _loadedSteps.last);
  }

  void _setCursorAt(int offset) {
    final String before = _content.substring(
      0,
      offset.clamp(0, _content.length),
    );

    setCursorPosition(
      line: mpUnixLineBreak.allMatches(before).length,
      column: before.length - before.lastIndexOf(mpUnixLineBreak) - 1,
    );
  }

  @override
  MPTextUndoResult? undo() => _applyHistoryAndFollow(redo: false);

  @override
  MPTextUndoResult? redo() => _applyHistoryAndFollow(redo: true);

  MPTextUndoResult? _applyHistoryAndFollow({required bool redo}) {
    final MPTextUndoResult? result = _applyHistory(redo: redo);

    if (isShownByHistory) {
      if (result != null) {
        _setCursorAt(result.selection.end);
        unawaited(_owner.followTextHistory(redo: redo));
      }

      return result;
    }

    if (isLoadedTextEditFinished(redo: redo)) {
      if (result != null) {
        _setCursorAt(result.selection.end);
      }

      unawaited(_owner.finishLoadedTextEdit(redo: redo));
    }

    return result;
  }

  MPTextUndoResult? _applyHistory({required bool redo}) {
    if (_isDisposed || !_isOpen || isReadOnly) {
      return null;
    }

    final MPTextUndoResult? result = redo
        ? _undoHistory.redo(_content)
        : _undoHistory.undo(_content);

    if ((result == null) ||
        !setContent(result.text, undoMode: MPTextUndoMode.none)) {
      return null;
    }

    return result;
  }

  /// The change enters the session's history as [undoMode] says.
  @override
  @action
  bool setContent(
    String newContent, {
    int? cursorOffset,
    MPTextUndoMode undoMode = MPTextUndoMode.typing,
    int? undoGroupID,
    MPTextSelection? selectionBefore,
  }) {
    if (_isDisposed || !_isOpen || isReadOnly) {
      return false;
    }

    if (newContent == _content) {
      return true;
    }

    if (undoMode != MPTextUndoMode.none) {
      isShownByHistory = false;
    }

    if (undoMode != MPTextUndoMode.none) {
      _undoHistory.record(
        oldText: _content,
        newText: newContent,
        selectionBefore: selectionBefore,
        selectionAfter: (cursorOffset == null)
            ? null
            : (start: cursorOffset, end: cursorOffset),
        isCommand: undoMode == MPTextUndoMode.command,
        groupID: undoGroupID,
        isComposing: undoMode == MPTextUndoMode.composing,
      );
    }

    _lineTracker?.recordChange(
      oldText: _content,
      newText: newContent,
      cursorOffset: cursorOffset,
    );
    _content = newContent;
    _hasTextEdits = true;
    _diagnostics = const <THTextEditorDiagnostic>[];
    _editGeneration++;
    find.clampActiveMatchIndex();
    _scheduleValidation();

    return true;
  }

  @override
  @action
  void setCursorPosition({required int line, required int column}) {
    _cursorLine = line;
    _cursorColumn = column;
  }

  /// Scrolls to the 0-based [line].
  @action
  void scrollToLine(int line) {
    _pendingScrollToLine = line;
  }

  @override
  @action
  void clearPendingScrollToLine() {
    _pendingScrollToLine = null;
  }

  @action
  void revealRange(TextRange range, {bool requestFocus = true}) {
    isPendingEntryReveal = false;
    _pendingSelectionRange = range;
    _pendingSelectionRequestsFocus = requestFocus;
  }

  @override
  @action
  void clearPendingSelectionRange() {
    isPendingEntryReveal = false;
    _pendingSelectionRange = null;
    _pendingSelectionRequestsFocus = true;
  }

  /// Takes the owner's operation-owned buffer lock.
  @override
  void lockBuffer() {
    _owner.acquireBufferLock();
  }

  @override
  Future<void> save() async {
    if (!canSave) {
      return;
    }

    try {
      await _owner.save();
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        '[TH2TextEditController] save failed',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Discards the text edits through the owner's gated operation.
  @override
  Future<void> revert() async {
    await _owner.discardTextEdits();
  }

  /// The drawing's history is reachable only while the text is the
  /// drawing's.
  @override
  Future<void> requestCanvasHistory({required bool redo}) async {
    if (isReadOnly || !_isOpen || !wantsCanvasHistory(redo: redo)) {
      return;
    }

    await _owner.requestCanvasHistory(redo: redo);
  }

  void _scheduleValidation() {
    _idleTimer?.cancel();

    final int revision = _sessionRevision;
    final int generation = _editGeneration;

    _idleTimer = Timer(
      const Duration(milliseconds: mpTH2TextValidationIdleMilliseconds),
      () {
        _idleTimer = null;
        unawaited(_validateIdle(revision, generation));
      },
    );
  }

  bool _isCurrent(int revision, int generation) =>
      !_isDisposed &&
      !_owner.isDisposed &&
      _isOpen &&
      (_sessionRevision == revision) &&
      (_editGeneration == generation);

  Future<void> _validateIdle(int revision, int generation) async {
    if (!_isCurrent(revision, generation)) {
      return;
    }

    final String content = _content;

    try {
      final TH2TextValidationResult? result = await _validationCache
          .validateInSlices(
            content,
            filename: _owner.filename,
            th2FileMPID: _owner.th2FileMPID,
            lineEnding: _owner.defaultLineEnding,
            isWanted: () => _isCurrent(revision, generation),
          );

      if ((result == null) ||
          !_isCurrent(revision, generation) ||
          (result.content != _content)) {
        return;
      }

      _publishDiagnostics(result.diagnostics);
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        '[TH2TextEditController] idle validation failed',
        error: error,
        stackTrace: stackTrace,
      );

      if (_isCurrent(revision, generation)) {
        _publishValidationFailure();
      }
    }
  }

  @action
  void _publishDiagnostics(List<TH2TextDiagnostic> diagnostics) {
    final AppLocalizations appLocalizations = mpLocator.appLocalizations;

    _diagnostics = List<THTextEditorDiagnostic>.unmodifiable(
      diagnostics.map(
        (TH2TextDiagnostic diagnostic) =>
            thTextEditorDiagnosticFromTH2(diagnostic, appLocalizations),
      ),
    );
  }

  @action
  void _publishValidationFailure() {
    _diagnostics = List<THTextEditorDiagnostic>.unmodifiable(
      <THTextEditorDiagnostic>[
        THTextEditorDiagnostic(
          line: null,
          message: mpLocator.appLocalizations.th2TextDiagnosticValidationFailed,
          severity: THTextEditorDiagnosticSeverity.error,
        ),
      ],
    );
  }

  /// Late completions can neither install diagnostics nor revive a session.
  void dispose() {
    _isDisposed = true;
    _idleTimer?.cancel();
    _idleTimer = null;
    _validationCache.clear();
    _disposeFocusNode(textEditorFocusNode);
    _disposeFocusNode(textFieldFocusNode);
  }

  /// Disposes [node] now, or after the frame while it is still attached.
  static void _disposeFocusNode(FocusNode node) {
    if (node.context == null) {
      node.dispose();

      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((Duration _) {
      node.dispose();
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  @visibleForTesting
  bool get hasPendingIdleValidation => _idleTimer?.isActive ?? false;
}

/// The editor diagnostic of a TH2 text [diagnostic]. Its line stays 0-based.
THTextEditorDiagnostic thTextEditorDiagnosticFromTH2(
  TH2TextDiagnostic diagnostic,
  AppLocalizations appLocalizations,
) {
  final String message = switch (diagnostic.kind) {
    TH2TextDiagnosticKind.unsupportedLineEnding =>
      appLocalizations.th2TextDiagnosticUnsupportedLineEnding,
    TH2TextDiagnosticKind.unencodableCharacter =>
      appLocalizations.th2TextDiagnosticUnencodableCharacter(
        diagnostic.detail ?? '',
      ),
    TH2TextDiagnosticKind.unreadableText =>
      appLocalizations.th2TextDiagnosticUnreadableText,
    TH2TextDiagnosticKind.parseProblem =>
      (diagnostic.problem == null)
          ? appLocalizations.th2FileProblemParseError
          : TH2FileProblemTextAux.userMessage(
              diagnostic.problem!.kind,
              appLocalizations,
            ),
    TH2TextDiagnosticKind.removedDuplicateLinePoint =>
      appLocalizations.th2TextDiagnosticRemovedDuplicateLinePoint,
    TH2TextDiagnosticKind.removedShortLine =>
      appLocalizations.th2TextDiagnosticRemovedShortLine,
    TH2TextDiagnosticKind.removedBorderOfShortLine =>
      appLocalizations.th2TextDiagnosticRemovedBorderOfShortLine,
    TH2TextDiagnosticKind.removedEmptyArea =>
      appLocalizations.th2TextDiagnosticRemovedEmptyArea,
    TH2TextDiagnosticKind.rewrittenLine =>
      appLocalizations.th2TextDiagnosticRewrittenLine,
    TH2TextDiagnosticKind.genericRewrite =>
      appLocalizations.th2TextDiagnosticGenericRewrite,
    TH2TextDiagnosticKind.movedSetting =>
      appLocalizations.th2TextDiagnosticMovedSetting(
        (diagnostic.destinationLine ?? 0) + 1,
      ),
    TH2TextDiagnosticKind.addedLine =>
      appLocalizations.th2TextDiagnosticAddedLine(diagnostic.detail ?? ''),
    TH2TextDiagnosticKind.addedEnding =>
      appLocalizations.th2TextDiagnosticAddedEnding,
    TH2TextDiagnosticKind.therionWarning =>
      (diagnostic.warningKind == null)
          ? ''
          : TH2FileWarningTextAux.userMessage(
              diagnostic.warningKind!,
              appLocalizations,
            ),
  };

  return THTextEditorDiagnostic(
    line: diagnostic.line,
    message: message,
    severity: switch (diagnostic.severity) {
      TH2TextDiagnosticSeverity.error => THTextEditorDiagnosticSeverity.error,
      TH2TextDiagnosticSeverity.warning =>
        THTextEditorDiagnosticSeverity.warning,
      TH2TextDiagnosticSeverity.information =>
        THTextEditorDiagnosticSeverity.information,
    },
  );
}
