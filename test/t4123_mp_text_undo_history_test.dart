// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_text_undo_history.dart';
import 'package:mapiah/src/constants/mp_constants.dart';

/// Step 1 of `docs/plans/2026-12-16-text-file-undo-history.md`: the undo
/// history of one text file.
void main() {
  late DateTime now;
  late MPTextUndoHistory history;
  late String text;

  /// Changes [text] to [newText] after [pause] milliseconds, recording it.
  void change(
    String newText, {
    int pause = 10,
    bool isCommand = false,
    int? groupID,
  }) {
    now = now.add(Duration(milliseconds: pause));
    history.record(
      oldText: text,
      newText: newText,
      selectionAfter: (start: newText.length, end: newText.length),
      isCommand: isCommand,
      groupID: groupID,
    );
    text = newText;
  }

  void undo() => text = history.undo(text)!.text;

  void redo() => text = history.redo(text)!.text;

  setUp(() {
    now = DateTime(2026, 12, 16);
    history = MPTextUndoHistory(clock: () => now);
    text = 'survey a\n';
  });

  test('typing without a long pause is one step', () {
    change('survey a\nc');
    change('survey a\nce');
    change('survey a\ncen');

    expect(history.undoCount, 1);

    undo();

    expect(text, 'survey a\n');
    expect(history.canUndo, isFalse);
    expect(history.canRedo, isTrue);

    redo();

    expect(text, 'survey a\ncen');
  });

  test('a pause, a jump or a command starts a new step', () {
    change('survey a\nc');
    change('survey a\nce', pause: mpTextUndoGroupMilliseconds + 1);
    change('Xsurvey a\nce');
    change('Xsurvey a\nce\nendsurvey', isCommand: true);
    change('Xsurvey a\nce\nendsurvey!');

    expect(history.undoCount, 5);

    undo();
    expect(text, 'Xsurvey a\nce\nendsurvey');
    undo();
    expect(text, 'Xsurvey a\nce');
    undo();
    expect(text, 'survey a\nce');
    undo();
    expect(text, 'survey a\nc');
    undo();
    expect(text, 'survey a\n');
  });

  test('Backspace and Delete join the step they continue', () {
    change('survey a\nab');
    change('survey a\na');
    change('survey a\n');
    change('survey ');

    expect(history.undoCount, 1);
    expect(history.undoSteps.single.removed, 'a\n');

    undo();
    expect(text, 'survey a\n');

    text = 'abcdef';
    history.clear();
    change('abdef');
    change('abef');

    expect(history.undoCount, 1);

    undo();
    expect(text, 'abcdef');
  });

  test('a replacement keeps only the changed piece and the selections', () {
    text = 'line 1\r\nfix 2 0 0 0\r\nline 3\r\n';
    history.record(
      oldText: text,
      newText: 'line 1\r\nfix 20 0 0 0\r\nline 3\r\n',
      selectionBefore: (start: 12, end: 13),
      selectionAfter: (start: 14, end: 14),
      isCommand: true,
      groupID: 7,
    );

    final MPTextUndoStep step = history.undoSteps.single;

    expect(step.offset, 13);
    expect(step.removed, '');
    expect(step.inserted, '0');
    expect(step.groupID, 7);

    final MPTextUndoResult undone = history.undo(
      'line 1\r\nfix 20 0 0 0\r\nline 3\r\n',
    )!;

    expect(undone.text, text);
    expect(undone.selection, (start: 12, end: 13));
    expect(history.redo(undone.text)!.selection, (start: 14, end: 14));
  });

  test('a change after undo drops the redo steps and starts a new step', () {
    change('survey a\nx');
    undo();
    change('survey a\ny');

    expect(history.canRedo, isFalse);
    expect(history.undoCount, 1);

    change('survey a\nyz');

    expect(history.undoCount, 1);
  });

  test('a text that no longer holds the step drops the history', () {
    change('survey a\nx');

    expect(history.undo('something else'), isNull);
    expect(history.canUndo, isFalse);
    expect(history.canRedo, isFalse);
  });

  test('a long history has no limit', () {
    for (int i = 0; i < 2000; i++) {
      change('$text$i', isCommand: true);
    }

    expect(history.undoCount, 2000);

    for (int i = 0; i < 2000; i++) {
      undo();
    }

    expect(text, 'survey a\n');
  });

  test('an input method composition is one step from the text before it '
      'to the committed one', () {
    history.record(oldText: text, newText: '${text}k', isComposing: true);
    history.record(
      oldText: '${text}k',
      newText: '${text}ka',
      isComposing: true,
    );
    history.record(oldText: '${text}ka', newText: '$textか');

    expect(history.undoCount, 1);
    expect(history.undoSteps.single.removed, '');
    expect(history.undoSteps.single.inserted, 'か');
    expect(history.undo('$textか')!.text, text);
  });
}
