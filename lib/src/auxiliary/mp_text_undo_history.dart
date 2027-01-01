// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:clock/clock.dart' as package_clock;
import 'package:mapiah/src/constants/mp_constants.dart';

/// How a change of a text file enters its undo history.
enum MPTextUndoMode {
  /// Typing, Backspace, Delete: joins the step it continues.
  typing,

  /// A command's change: a step of its own.
  command,

  /// Text still being composed by an input method: not recorded; the step
  /// goes from the text before the composition to the committed one.
  composing,

  /// Not recorded: an undo or redo itself.
  none,
}

/// A selection in a text, by code unit offsets: [start] is the anchor and
/// [end] the caret.
typedef MPTextSelection = ({int start, int end});

/// One undo step: at [offset], [removed] became [inserted]. Only the changed
/// piece is kept, never the whole text (decision 5 of
/// `docs/plans/2026-12-16-text-file-undo-history.md`).
class MPTextUndoStep {
  int offset;

  String removed;

  String inserted;

  final MPTextSelection? selectionBefore;

  MPTextSelection? selectionAfter;

  /// The project command run the step belongs to, for undoing it in all its
  /// files (`docs/plans/2026-12-26-project-undo.md`); null for other changes.
  final int? groupID;

  /// Whether the step takes no later change: a command's change.
  final bool isCommand;

  DateTime time;

  MPTextUndoStep({
    required this.offset,
    required this.removed,
    required this.inserted,
    required this.selectionBefore,
    required this.selectionAfter,
    required this.groupID,
    required this.isCommand,
    required this.time,
  });
}

/// The text after an undo or redo, and the selection to show.
class MPTextUndoResult {
  final String text;

  final MPTextSelection selection;

  const MPTextUndoResult(this.text, this.selection);
}

/// The undo history of one text file. See
/// `docs/plans/2026-12-16-text-file-undo-history.md`.
class MPTextUndoHistory {
  final List<MPTextUndoStep> _undoSteps = <MPTextUndoStep>[];

  final List<MPTextUndoStep> _redoSteps = <MPTextUndoStep>[];

  final DateTime Function() _clock;

  /// Whether the next change starts a step of its own, after an undo or
  /// redo.
  bool _isSealed = false;

  /// The text and selection before an input method's composition, while it
  /// lasts.
  String? _textBeforeComposing;

  MPTextSelection? _selectionBeforeComposing;

  /// [clock] defaults to the `clock` package's, read at each change: the
  /// real time in the app, the fake time in widget tests, so their pauses
  /// separate steps.
  MPTextUndoHistory({DateTime Function()? clock})
    : _clock = clock ?? (() => package_clock.clock.now());

  bool get canUndo => _undoSteps.isNotEmpty;

  bool get canRedo => _redoSteps.isNotEmpty;

  int get undoCount => _undoSteps.length;

  int get redoCount => _redoSteps.length;

  /// The steps that can be undone, oldest first.
  List<MPTextUndoStep> get undoSteps =>
      List<MPTextUndoStep>.unmodifiable(_undoSteps);

  /// The steps that can be redone, the next one first.
  List<MPTextUndoStep> get redoSteps =>
      List<MPTextUndoStep>.unmodifiable(_redoSteps.reversed);

  /// Replaces the history: [undoSteps] oldest first, [redoSteps] with the
  /// next one first.
  void load({
    List<MPTextUndoStep> undoSteps = const <MPTextUndoStep>[],
    List<MPTextUndoStep> redoSteps = const <MPTextUndoStep>[],
  }) {
    clear();
    _undoSteps.addAll(undoSteps);
    _redoSteps.addAll(redoSteps.reversed);
    _isSealed = true;
  }

  /// The next change starts a step of its own.
  void seal() {
    _isSealed = true;
  }

  void clear() {
    _undoSteps.clear();
    _redoSteps.clear();
    _isSealed = false;
    _textBeforeComposing = null;
    _selectionBeforeComposing = null;
  }

  /// Records the change of [oldText] into [newText]. Typing, Backspace and
  /// Delete join the previous step while they touch it and come within
  /// [mpTextUndoGroupMilliseconds] of it; [isCommand] makes a step of its
  /// own (decision 4). A change drops the steps that could be redone.
  /// While [isComposing], nothing is recorded: the change that ends the
  /// composition is recorded from the text before it began.
  void record({
    required String oldText,
    required String newText,
    MPTextSelection? selectionBefore,
    MPTextSelection? selectionAfter,
    bool isCommand = false,
    int? groupID,
    bool isComposing = false,
  }) {
    if (isComposing) {
      if (_textBeforeComposing == null) {
        _textBeforeComposing = oldText;
        _selectionBeforeComposing = selectionBefore;
      }

      return;
    }

    final String? textBeforeComposing = _textBeforeComposing;

    if (textBeforeComposing != null) {
      oldText = textBeforeComposing;
      selectionBefore = _selectionBeforeComposing;
      _textBeforeComposing = null;
      _selectionBeforeComposing = null;
    }

    if (oldText == newText) {
      return;
    }

    final int maxPrefix = (oldText.length < newText.length)
        ? oldText.length
        : newText.length;
    int prefix = 0;

    while ((prefix < maxPrefix) &&
        (oldText.codeUnitAt(prefix) == newText.codeUnitAt(prefix))) {
      prefix++;
    }

    int suffix = 0;

    while ((suffix < (oldText.length - prefix)) &&
        (suffix < (newText.length - prefix)) &&
        (oldText.codeUnitAt(oldText.length - 1 - suffix) ==
            newText.codeUnitAt(newText.length - 1 - suffix))) {
      suffix++;
    }

    final String removed = oldText.substring(prefix, oldText.length - suffix);
    final String inserted = newText.substring(prefix, newText.length - suffix);
    final DateTime now = _clock();
    final bool hadRedo = _redoSteps.isNotEmpty;

    _redoSteps.clear();

    final bool canJoin =
        !isCommand && (groupID == null) && !_isSealed && !hadRedo;

    _isSealed = false;

    if (canJoin &&
        _join(
          prefix,
          removed,
          inserted,
          selectionAfter: selectionAfter,
          now: now,
        )) {
      return;
    }

    _undoSteps.add(
      MPTextUndoStep(
        offset: prefix,
        removed: removed,
        inserted: inserted,
        selectionBefore: selectionBefore,
        selectionAfter: selectionAfter,
        groupID: groupID,
        isCommand: isCommand,
        time: now,
      ),
    );
  }

  /// Adds the change to the last step when it continues it: more typing at
  /// its end, Backspace at its end, or Delete after a deletion.
  bool _join(
    int offset,
    String removed,
    String inserted, {
    required MPTextSelection? selectionAfter,
    required DateTime now,
  }) {
    if (_undoSteps.isEmpty) {
      return false;
    }

    final MPTextUndoStep last = _undoSteps.last;

    if (last.isCommand ||
        (last.groupID != null) ||
        (now.difference(last.time).inMilliseconds >
            mpTextUndoGroupMilliseconds)) {
      return false;
    }

    final int lastEnd = last.offset + last.inserted.length;
    final bool isTyping = removed.isEmpty && inserted.isNotEmpty;
    final bool isDeletion = inserted.isEmpty && removed.isNotEmpty;

    if (isTyping && (offset == lastEnd)) {
      last.inserted += inserted;
    } else if (isDeletion && ((offset + removed.length) == lastEnd)) {
      if (removed.length <= last.inserted.length) {
        last.inserted = last.inserted.substring(
          0,
          last.inserted.length - removed.length,
        );
      } else {
        final int before = removed.length - last.inserted.length;

        last.removed = removed.substring(0, before) + last.removed;
        last.offset -= before;
        last.inserted = '';
      }
    } else if (isDeletion && last.inserted.isEmpty && (offset == lastEnd)) {
      last.removed += removed;
    } else {
      return false;
    }

    last.selectionAfter = selectionAfter;
    last.time = now;

    return true;
  }

  /// The step [undo], or with [redo] [redo], would apply to [currentText];
  /// null when there is none or it doesn't fit. Changes nothing.
  MPTextUndoStep? nextStep(String currentText, {required bool redo}) {
    final MPTextUndoStep? step = (redo ? _redoSteps : _undoSteps).lastOrNull;

    return ((step != null) &&
            _holds(
              currentText,
              step.offset,
              redo ? step.removed : step.inserted,
            ))
        ? step
        : null;
  }

  /// The text [undo], or with [redo] [redo], would give from [currentText],
  /// without doing it; null when there is no step to undo or redo on it.
  String? textAfterNextStep(String currentText, {required bool redo}) {
    final MPTextUndoStep? step = nextStep(currentText, redo: redo);

    if (step == null) {
      return null;
    }

    final String old = redo ? step.removed : step.inserted;

    return currentText.replaceRange(
      step.offset,
      step.offset + old.length,
      redo ? step.inserted : step.removed,
    );
  }

  /// Undoes the last step on [currentText]; null when there is none, or
  /// when [currentText] no longer holds what the step inserted, which drops
  /// the history.
  MPTextUndoResult? undo(String currentText) {
    _textBeforeComposing = null;
    _selectionBeforeComposing = null;

    if (_undoSteps.isEmpty) {
      return null;
    }

    final MPTextUndoStep step = _undoSteps.last;

    if (!_holds(currentText, step.offset, step.inserted)) {
      clear();

      return null;
    }

    _undoSteps.removeLast();
    _redoSteps.add(step);
    _isSealed = true;

    final int end = step.offset + step.removed.length;

    return MPTextUndoResult(
      currentText.replaceRange(
        step.offset,
        step.offset + step.inserted.length,
        step.removed,
      ),
      step.selectionBefore ?? (start: end, end: end),
    );
  }

  /// Redoes the last undone step on [currentText]; null when there is none,
  /// or when [currentText] no longer holds what it removed, which drops the
  /// history.
  MPTextUndoResult? redo(String currentText) {
    _textBeforeComposing = null;
    _selectionBeforeComposing = null;

    if (_redoSteps.isEmpty) {
      return null;
    }

    final MPTextUndoStep step = _redoSteps.last;

    if (!_holds(currentText, step.offset, step.removed)) {
      clear();

      return null;
    }

    _redoSteps.removeLast();
    _undoSteps.add(step);
    _isSealed = true;

    final int end = step.offset + step.inserted.length;

    return MPTextUndoResult(
      currentText.replaceRange(
        step.offset,
        step.offset + step.removed.length,
        step.inserted,
      ),
      step.selectionAfter ?? (start: end, end: end),
    );
  }

  static bool _holds(String text, int offset, String piece) =>
      ((offset + piece.length) <= text.length) &&
      (text.substring(offset, offset + piece.length) == piece);
}
