// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/auxiliary/mp_text_undo_history.dart';
import 'package:mapiah/src/auxiliary/mp_text_undo_steps_aux.dart';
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

  /// [textSteps] are the small steps of a text edit: see
  /// [MPUndoStep.textSteps].
  void add(
    MPCommand command, {
    List<MPTextUndoStep> textSteps = const <MPTextUndoStep>[],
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
      /// 4. Create lists with the new undo and redo commands.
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

        redoFromRedoSteps.add(redoOriginal.withCommand(redoFinal));
        undoFromRedoSteps.add(redoOriginal.reversed);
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
      ),
    );
    _currentState = newState;
  }

  void execute(MPCommand command) {
    if (!_isStackChangeAllowed('execute')) {
      return;
    }

    command.execute(_th2FileEditController);
    add(command);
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

  /// Applies a text: [command] replaces the drawing by the one of that text.
  /// [textSteps] lead to it from the drawing's text, and [tidySteps] are
  /// what Mapiah tidied in it. [loadedEdit] is the text edit of the history
  /// that text mode was halfway through, if any.
  ///
  /// As in any text editor, typing drops the text that was undone. When
  /// changes made on the canvas were undone too, every undone step is copied
  /// back into the history instead, as [add] does.
  void executeTextEdit(
    MPReplaceTH2FileContentsCommand command, {
    required List<MPTextUndoStep> textSteps,
    required List<MPTextUndoStep> tidySteps,
    required TH2LoadedTextEdit? loadedEdit,
  }) {
    if (!_isStackChangeAllowed('executeTextEdit')) {
      return;
    }

    command.execute(_th2FileEditController);

    final bool dropsRedos = _redos.every(_isTextEdit);

    /// A split keeps the states of both ends, and the undone text with them.
    if ((loadedEdit != null) && loadedEdit.typedSteps.isEmpty) {
      _splitTextEdit(command.after, loadedEdit, tidySteps);

      return;
    }

    if ((loadedEdit != null) && dropsRedos) {
      _replaceTextEdit(command.after, loadedEdit, tidySteps);
    } else {
      if (dropsRedos) {
        _redos.clear();
      }

      add(command, textSteps: textSteps);
    }

    _undoneText = null;
  }

  /// Splits the text edit text mode is halfway through at [middle]: its first
  /// part can be undone and its second one redone.
  void _splitTextEdit(
    Map<String, dynamic> middle,
    TH2LoadedTextEdit loadedEdit,
    List<MPTextUndoStep> tidySteps,
  ) {
    final MPUndoStep step = _takeLoadedStep(loadedEdit);
    final MPReplaceTH2FileContentsCommand toStart = _textCommandOf(step);
    final int middleState = ++_lastState;

    _undos.add(
      _textEditStep(
        toStart.copyWith(before: middle),
        fromState: middleState,
        toState: step.toState,
        textSteps: <MPTextUndoStep>[...loadedEdit.keptSteps, ...tidySteps],
      ),
    );
    _redos.add(
      _textEditStep(
        toStart.copyWith(after: middle),
        fromState: step.fromState,
        toState: middleState,
        textSteps: <MPTextUndoStep>[
          ...MPTextUndoStepsAux.inverseOfAll(tidySteps),
          ...loadedEdit.undoneSteps,
        ],
      ).reversed,
    );
    _currentState = middleState;
  }

  /// Ends the text edit text mode was halfway through at [end], after what
  /// was typed there, and drops the undone text.
  void _replaceTextEdit(
    Map<String, dynamic> end,
    TH2LoadedTextEdit loadedEdit,
    List<MPTextUndoStep> tidySteps,
  ) {
    final MPUndoStep step = _takeLoadedStep(loadedEdit);
    final int endState = ++_lastState;

    _redos.clear();
    _undos.add(
      _textEditStep(
        _textCommandOf(step).copyWith(before: end),
        fromState: endState,
        toState: step.toState,
        textSteps: <MPTextUndoStep>[
          ...loadedEdit.keptSteps,
          ...loadedEdit.typedSteps,
          ...tidySteps,
        ],
      ),
    );
    _currentState = endState;
  }

  /// Takes the step of [loadedEdit] out of its stack, as the one that undoes
  /// it.
  MPUndoStep _takeLoadedStep(TH2LoadedTextEdit loadedEdit) =>
      loadedEdit.isRedo ? _redos.removeLast().reversed : _undos.removeLast();

  static MPReplaceTH2FileContentsCommand _textCommandOf(MPUndoStep step) =>
      step.command.undoCommand as MPReplaceTH2FileContentsCommand;

  static MPUndoStep _textEditStep(
    MPReplaceTH2FileContentsCommand undoCommand, {
    required int fromState,
    required int toState,
    required List<MPTextUndoStep> textSteps,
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
    required String Function(Map<String, dynamic> snapshot) textOf,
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
