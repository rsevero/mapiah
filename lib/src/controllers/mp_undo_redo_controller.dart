// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_command_changed_elements_aux.dart';
import 'package:mapiah/src/auxiliary/mp_text_edit_base.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/auxiliary/mp_text_undo_history.dart';
import 'package:mapiah/src/auxiliary/mp_text_undo_steps_aux.dart';
import 'package:mapiah/src/auxiliary/th2_file_contents_patch_aux.dart';
import 'package:mapiah/src/auxiliary/th2_packed_contents.dart';
import 'package:mapiah/src/auxiliary/th2_text_apply_session.dart';
import 'package:mapiah/src/auxiliary/mp_undo_step_image_paths_aux.dart';
import 'package:mapiah/src/commands/mp_command.dart';
import 'package:mapiah/src/commands/types/mp_command_description_type.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/commands/mp_undo_redo_command.dart';
import 'package:mapiah/src/commands/mp_undo_step.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:mobx/mobx.dart';

part 'mp_undo_redo_controller.g.dart';

class MPUndoRedoController = MPUndoRedoControllerBase
    with _$MPUndoRedoController;

abstract class MPUndoRedoControllerBase with Store {
  @readonly
  TH2File _th2File;

  @readonly
  TH2FileEditController _th2FileEditController;

  MPUndoRedoControllerBase(TH2FileEditController th2FileEditController)
    : _th2FileEditController = th2FileEditController,
      _th2File = th2FileEditController.th2File;

  final List<MPUndoStep> _undos = <MPUndoStep>[];
  final List<MPUndoStep> _redos = <MPUndoStep>[];

  /// The last state number given.
  int _lastState = 0;

  /// The state the drawing is in now.
  int _currentState = 0;

  /// The state the drawing was in when it was loaded or last saved.
  int _savedState = 0;

  /// Whether the drawing isn't in its saved state.
  bool get hasUnsavedSteps => _currentState != _savedState;

  bool _isUndoingOrRedoing = false;

  /// Whether an undo or a redo is running: no command may be executed then, as
  /// the stacks are being changed.
  bool get isUndoingOrRedoing => _isUndoingOrRedoing;

  bool get hasUndo => _undos.isNotEmpty;
  bool get hasRedo => _redos.isNotEmpty;
  int get undoCount => _undos.length;

  /// The step [undo] would undo, or null.
  MPUndoStep? get nextUndo => _undos.isEmpty ? null : _undos.last;

  /// The step [redo] would redo, or null.
  MPUndoStep? get nextRedo => _redos.isEmpty ? null : _redos.last;

  /// The number of the state the drawing is in now.
  int get currentState => _currentState;

  @visibleForTesting
  List<MPUndoRedoCommand> get undosForTesting => _commandsOf(_undos);

  @visibleForTesting
  List<MPUndoRedoCommand> get redosForTesting => _commandsOf(_redos);

  static List<MPUndoRedoCommand> _commandsOf(List<MPUndoStep> steps) =>
      UnmodifiableListView<MPUndoRedoCommand>(
        steps.map((MPUndoStep step) => step.command).toList(),
      );

  /// Whether the stacks may change now; logs and fails an assertion when
  /// not (text mode outside an authorized mutation).
  bool _isStackChangeAllowed(String operation) {
    if (_th2FileEditController.isModelMutationAllowed) {
      return true;
    }

    final String message =
        'MPUndoRedoController.$operation rejected: model mutations are not '
        'allowed in text mode.';

    mpLocator.mpLog.e(message);
    assert(false, message);

    return false;
  }

  /// [textSteps] are the small steps of a text edit, and [text] the one it
  /// led to: see [MPUndoStep.textSteps]. [groupID] is the one of a project
  /// command: see [MPUndoStep.groupID].
  void add(
    MPCommand command, {
    List<MPTextUndoStep> textSteps = const <MPTextUndoStep>[],
    String? text,
    int? groupID,
  }) {
    if (!_isStackChangeAllowed('add')) {
      return;
    }

    _undoneText = null;

    final MPUndoRedoCommand undo = command.getUndoRedoCommand(
      _th2FileEditController,
    );

    if (_redos.isNotEmpty) {
      final int redoLastIndex = _redos.length - 1;
      final List<MPUndoStep> undoFromRedoSteps = <MPUndoStep>[];
      final List<MPUndoStep> redoFromRedoSteps = <MPUndoStep>[];

      /// To keep the complete history of user actions we add to the undo list
      /// all redo commands with their respective undo commands:
      ///
      /// 1. Iterate over the redo list starting from last to first.
      /// 2. Get opposite of redo command.
      /// 3. Create a new redo command with the original redo command map and
      ///    the undo command description type to properly describe this new
      ///    redo command.
      /// 4. Create lists with the new undo and redo commands. They are this
      ///    file's only, not of the project command that made the originals.
      for (int i = redoLastIndex; i >= 0; i--) {
        final MPUndoStep redoOriginal = _redos[i];
        final MPCommand redoCommandOriginal = redoOriginal.command.undoCommand;
        final MPUndoRedoCommand redoFinal = redoOriginal.command.copyWith(
          mapUndo: redoCommandOriginal
              .copyWith(
                descriptionType:
                    MPCommandDescriptionType.getOppositeDescription(
                      redoCommandOriginal.descriptionType,
                    ),
              )
              .toMap(),
        );

        redoFromRedoSteps.add(redoOriginal.withCommand(redoFinal).withoutGroup);
        undoFromRedoSteps.add(redoOriginal.reversed.withoutGroup);
      }

      /// 5. Add the new undo commands to the undo list.
      _undos.addAll(undoFromRedoSteps);

      /// 6. Add the new redo commands in reverse order to the undo list.
      for (int i = redoLastIndex; i >= 0; i--) {
        _undos.add(redoFromRedoSteps[i]);
      }

      /// 7. Clear the redo list.
      _redos.clear();
    }

    final int newState = ++_lastState;

    _undos.add(
      MPUndoStep(
        command: undo,
        fromState: newState,
        toState: _currentState,
        textSteps: textSteps,
        textBase: ((text == null) || textSteps.isEmpty)
            ? null
            : MPTextEditBase(state: newState, text: text),
        groupID: groupID,
      ),
    );
    _currentState = newState;
  }

  void execute(MPCommand command, {int? groupID}) {
    if (!_isStackChangeAllowed('execute')) {
      return;
    }

    command.execute(_th2FileEditController);
    add(command, groupID: groupID);
  }

  /// The steps that bring back text typed and undone in text mode, and the
  /// state of the drawing whose text they start from. The drawing never had
  /// that text. A new change drops them.
  ({int state, List<MPTextUndoStep> steps})? _undoneText;

  void keepUndoneText(List<MPTextUndoStep> steps) {
    if (steps.isNotEmpty) {
      _undoneText = (state: _currentState, steps: steps);
    }
  }

  /// The undone text to redo in the current state; empty when there is none.
  List<MPTextUndoStep> get undoneText {
    final ({int state, List<MPTextUndoStep> steps})? undoneText = _undoneText;

    return ((undoneText == null) || (undoneText.state != _currentState))
        ? const <MPTextUndoStep>[]
        : undoneText.steps;
  }

  void dropUndoneText() {
    _undoneText = null;
  }

  static bool _isTextEdit(MPUndoStep step) =>
      step.command.mapUndo['commandType'] ==
      MPCommandType.replaceTH2FileContents.name;

  /// The elements the last [executeTextEdit] changed.
  Set<int> _lastTextEditMPIDs = const <int>{};

  Set<int> get lastTextEditMPIDs => _lastTextEditMPIDs;

  /// Applies [text]: [after] is the drawing of that text, and [before] the one
  /// it replaces. [textSteps] lead to [text] from the drawing's text, and
  /// [tidySteps] are what Mapiah tidied in it. [loadedEdit] is the text edit of the history
  /// that text mode was halfway through, if any.
  ///
  /// As in any text editor, typing drops the text that was undone. When
  /// changes made on the canvas were undone too, every undone step is copied
  /// back into the history instead, as [add] does.
  void executeTextEdit({
    required Map<String, dynamic> before,
    required Map<String, dynamic> after,
    required String text,
    required List<MPTextUndoStep> textSteps,
    required List<MPTextUndoStep> tidySteps,
    required TH2LoadedTextEdit? loadedEdit,
  }) {
    if (!_isStackChangeAllowed('executeTextEdit')) {
      return;
    }

    final Map<String, dynamic> newContents =
        TH2FileContentsPatchAux.sharingEqualElements(after, reference: before);

    _lastTextEditMPIDs = MPCommandChangedElementsAux.changedByTextEdit(
      before: before,
      after: newContents,
    );
    _th2FileEditController.bumpModelRevision();
    _th2FileEditController.elementEditController.executeReplaceTH2FileContents(
      newContents,
    );

    final bool dropsRedos = _redos.every(_isTextEdit);

    /// A split keeps the states of both ends, and the undone text with them.
    if ((loadedEdit != null) && loadedEdit.typedSteps.isEmpty) {
      _splitTextEdit(
        before: before,
        middle: newContents,
        middleText: text,
        loadedEdit: loadedEdit,
        tidySteps: tidySteps,
      );

      return;
    }

    if ((loadedEdit != null) && dropsRedos) {
      _replaceTextEdit(
        before: before,
        end: newContents,
        endText: text,
        loadedEdit: loadedEdit,
        tidySteps: tidySteps,
      );
    } else {
      if (dropsRedos) {
        _redos.clear();
      }

      add(
        _textEditCommand(from: before, to: newContents),
        textSteps: textSteps,
        text: text,
      );
    }

    _undoneText = null;
  }

  /// Splits the text edit text mode is halfway through at [middle]: its first
  /// part can be undone and its second one redone. [before] is the drawing
  /// [middle] replaced, one of the edit's ends.
  void _splitTextEdit({
    required Map<String, dynamic> before,
    required Map<String, dynamic> middle,
    required String middleText,
    required TH2LoadedTextEdit loadedEdit,
    required List<MPTextUndoStep> tidySteps,
  }) {
    final MPUndoStep step = _takeLoadedStep(loadedEdit);
    final ({Map<String, dynamic> start, Map<String, dynamic> end}) ends =
        _endsOf(step, contents: before, isAtStart: loadedEdit.isRedo);
    final int middleState = ++_lastState;
    final MPTextEditBase textBase = MPTextEditBase(
      state: middleState,
      text: middleText,
    );

    _undos.add(
      _textEditStep(
        _textEditCommand(from: middle, to: ends.start),
        fromState: middleState,
        toState: step.toState,
        textSteps: <MPTextUndoStep>[...loadedEdit.keptSteps, ...tidySteps],
        textBase: textBase,
      ),
    );
    _redos.add(
      _textEditStep(
        _textEditCommand(from: ends.end, to: middle),
        fromState: step.fromState,
        toState: middleState,
        textSteps: <MPTextUndoStep>[
          ...MPTextUndoStepsAux.inverseOfAll(tidySteps),
          ...loadedEdit.undoneSteps,
        ],
        textBase: textBase,
      ).reversed,
    );
    _currentState = middleState;
  }

  /// Ends the text edit text mode was halfway through at [end], after what
  /// was typed there, and drops the undone text. [before] is the drawing
  /// [end] replaced, one of the edit's ends.
  void _replaceTextEdit({
    required Map<String, dynamic> before,
    required Map<String, dynamic> end,
    required String endText,
    required TH2LoadedTextEdit loadedEdit,
    required List<MPTextUndoStep> tidySteps,
  }) {
    final MPUndoStep step = _takeLoadedStep(loadedEdit);
    final ({Map<String, dynamic> start, Map<String, dynamic> end}) ends =
        _endsOf(step, contents: before, isAtStart: loadedEdit.isRedo);
    final int endState = ++_lastState;

    _redos.clear();
    _undos.add(
      _textEditStep(
        _textEditCommand(from: end, to: ends.start),
        fromState: endState,
        toState: step.toState,
        textSteps: <MPTextUndoStep>[
          ...loadedEdit.keptSteps,
          ...loadedEdit.typedSteps,
          ...tidySteps,
        ],
        textBase: MPTextEditBase(state: endState, text: endText),
      ),
    );
    _currentState = endState;
  }

  /// Takes the step of [loadedEdit] out of its stack, as the one that undoes
  /// it.
  MPUndoStep _takeLoadedStep(TH2LoadedTextEdit loadedEdit) =>
      loadedEdit.isRedo ? _redos.removeLast().reversed : _undos.removeLast();

  /// The whole drawings at the two ends of the text edit [step] undoes, one
  /// of which is [contents].
  static ({Map<String, dynamic> start, Map<String, dynamic> end}) _endsOf(
    MPUndoStep step, {
    required Map<String, dynamic> contents,
    required bool isAtStart,
  }) {
    final MPReplaceTH2FileContentsCommand toStart =
        step.command.undoCommand as MPReplaceTH2FileContentsCommand;

    return isAtStart
        ? (
            start: contents,
            end: TH2FileContentsPatchAux.apply(
              contents,
              from: toStart.after.unpack(),
              to: toStart.before.unpack(),
            ),
          )
        : (
            start: TH2FileContentsPatchAux.apply(
              contents,
              from: toStart.before.unpack(),
              to: toStart.after.unpack(),
            ),
            end: contents,
          );
  }

  /// The command that takes the whole drawing [from] to the whole drawing
  /// [to].
  static MPReplaceTH2FileContentsCommand _textEditCommand({
    required Map<String, dynamic> from,
    required Map<String, dynamic> to,
  }) {
    final TH2FileContentsPatch patch = TH2FileContentsPatchAux.between(
      from,
      to,
    );

    return MPReplaceTH2FileContentsCommand(
      before: TH2PackedContents(patch.before),
      after: TH2PackedContents(patch.after),
    );
  }

  static MPUndoStep _textEditStep(
    MPReplaceTH2FileContentsCommand undoCommand, {
    required int fromState,
    required int toState,
    required List<MPTextUndoStep> textSteps,
    required MPTextEditBase textBase,
  }) => MPUndoStep(
    command: MPUndoRedoCommand(
      mapUndo: undoCommand.toMap(),
      mapRedo: undoCommand
          .copyWith(before: undoCommand.after, after: undoCommand.before)
          .toMap(),
    ),
    fromState: fromState,
    toState: toState,
    textSteps: textSteps,
    textBase: textBase,
  );

  void executeSubstitutingLastUndo(MPCommand command) {
    if (!_isStackChangeAllowed('executeSubstitutingLastUndo')) {
      return;
    }

    if (_undos.isEmpty) {
      return;
    }

    final MPUndoStep lastUndo = _undos.removeLast();
    final MPCommand undoCommand = lastUndo.command.undoCommand;

    undoCommand.execute(_th2FileEditController);
    _currentState = lastUndo.toState;
    command.execute(_th2FileEditController);

    add(command);
  }

  /// The drawing as it is now was saved. The steps are kept.
  void markSaved() {
    _savedState = _currentState;
  }

  /// The steps with every image path replaced by the one [newPathOf] gives,
  /// for [installSteps]. Changes nothing: a _Save as_ prepares them before it
  /// writes the file, and installs them once it is written.
  ({List<MPUndoStep> undos, List<MPUndoStep> redos}) stepsWithImagePaths({
    required String Function(String filename) newPathOf,
    required Iterable<int> changedImageMPIDs,
    required String Function(Map<String, dynamic> contents) textOf,
  }) {
    final List<List<MPUndoStep>> stacks = MPUndoStepImagePathsAux.rewrite(
      <List<MPUndoStep>>[_undos, _redos],
      newPathOf: newPathOf,
      changedImageMPIDs: changedImageMPIDs,
      textOf: textOf,
    );

    return (undos: stacks.first, redos: stacks.last);
  }

  void installSteps(({List<MPUndoStep> undos, List<MPUndoStep> redos}) steps) {
    /// The undone text has no drawing to take its new image paths from.
    if (!listEquals(_undos, steps.undos) || !listEquals(_redos, steps.redos)) {
      _undoneText = null;
    }

    _undos
      ..clear()
      ..addAll(steps.undos);
    _redos
      ..clear()
      ..addAll(steps.redos);
  }

  /// Drops every step: the drawing as it is now counts as the saved one.
  void clearUndoRedoStack() {
    _undos.clear();
    _redos.clear();
    _undoneText = null;
    _savedState = _currentState;
  }

  void undo() {
    if (!_isStackChangeAllowed('undo')) {
      return;
    }

    if (_undos.isEmpty) {
      return;
    }

    final MPUndoStep lastUndo = _undos.removeLast();

    _executeUndoOrRedo(lastUndo);

    _redos.add(lastUndo.reversed);
    _th2FileEditController.triggerAllElementsRedraw();
  }

  /// Executes the command of [step], an undo or a redo, and goes back to the
  /// selection state.
  void _executeUndoOrRedo(MPUndoStep step) {
    _isUndoingOrRedoing = true;

    try {
      step.command.undoCommand.execute(_th2FileEditController);
      _currentState = step.toState;

      _th2FileEditController.stateController.setState(
        MPTH2FileEditStateType.selectEmptySelection,
      );
    } finally {
      _isUndoingOrRedoing = false;
    }
  }

  void revertLastUndoWithoutRedo() {
    if (!_isStackChangeAllowed('revertLastUndoWithoutRedo')) {
      return;
    }

    if (_undos.isEmpty) {
      return;
    }

    final MPUndoStep lastUndo = _undos.removeLast();
    final MPCommand command = lastUndo.command.undoCommand;

    command.execute(_th2FileEditController);
    _currentState = lastUndo.toState;

    _th2FileEditController.triggerAllElementsRedraw();
  }

  void redo() {
    if (!_isStackChangeAllowed('redo')) {
      return;
    }

    if (_redos.isEmpty) {
      return;
    }

    final MPUndoStep lastRedo = _redos.removeLast();

    _executeUndoOrRedo(lastRedo);

    _th2FileEditController.triggerAllElementsRedraw();
    _undos.add(lastRedo.reversed);
  }

  String _undoRedoDescription(MPUndoStep step) {
    return MPTextToUser.getCommandDescription(
      step.command.undoCommand.descriptionType,
    );
  }

  String get undoDescription {
    if (_undos.isEmpty) {
      return '';
    }

    return _undoRedoDescription(_undos.last);
  }

  String get redoDescription {
    if (undoneText.isNotEmpty) {
      return MPTextToUser.getCommandDescription(
        MPReplaceTH2FileContentsCommand.defaultDescriptionType,
      );
    }

    if (_redos.isEmpty) {
      return '';
    }

    return _undoRedoDescription(_redos.last);
  }
}
