// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:mapiah/src/auxiliary/mp_text_common_ends_aux.dart';
import 'package:mapiah/src/auxiliary/th2_text_editor_lexer.dart';
import 'package:mapiah/src/auxiliary/th_text_editor_lexical_types.dart';

/// Where each logical line of a TH2 text starts and what the lexer knows
/// there, so that [tokensIn] reads only the lines asked for. [afterEdit] keeps
/// them for the lines an edit doesn't affect: reading a whole large file took
/// a large part of each key.
class TH2TextEditorLineStates {
  final String text;

  /// The offsets where the logical lines start, ascending, from 0.
  final List<int> _starts;

  /// The state of the lexer at each of [_starts].
  final List<TH2TextEditorLexState> _states;

  /// How many logical lines were read to find their states, so tests can tell
  /// how many a key takes.
  @visibleForTesting
  static int scannedLineCount = 0;

  TH2TextEditorLineStates._(this.text, this._starts, this._states);

  /// Reads the whole [text].
  factory TH2TextEditorLineStates.of(String text) {
    final List<int> starts = <int>[];
    final List<TH2TextEditorLexState> states = <TH2TextEditorLexState>[];
    final TH2TextEditorLexer lexer = TH2TextEditorLexer(
      text,
      collectsTokens: false,
    );

    while (!lexer.isAtEnd) {
      starts.add(lexer.offset);
      states.add(lexer.state);
      lexer.scanLogicalLine();
      scannedLineCount++;
    }

    return TH2TextEditorLineStates._(text, starts, states);
  }

  /// The states of [newText]: reads it from the first line that changed to
  /// the first one, after the change, that starts as it did in [text]. From
  /// there on, the lines are the same and so are their states.
  TH2TextEditorLineStates afterEdit(String newText) {
    final (int commonStart, int commonEnd) = MPTextCommonEndsAux.between(
      text,
      newText,
    );
    final int addedLength = newText.length - text.length;
    final int firstLine = _lineAt(commonStart);
    final List<int> starts = _starts.sublist(0, firstLine);
    final List<TH2TextEditorLexState> states = _states.sublist(0, firstLine);
    final TH2TextEditorLexer lexer = TH2TextEditorLexer(
      newText,
      start: _starts[firstLine],
      state: _states[firstLine],
      collectsTokens: false,
    );
    final int oldLineCount = _starts.length;
    int oldLine = firstLine + 1;

    while (!lexer.isAtEnd) {
      starts.add(lexer.offset);
      states.add(lexer.state);
      lexer.scanLogicalLine();
      scannedLineCount++;

      if (lexer.isAtEnd || (lexer.offset < (newText.length - commonEnd))) {
        continue;
      }

      final int oldOffset = lexer.offset - addedLength;

      while ((oldLine < oldLineCount) && (_starts[oldLine] < oldOffset)) {
        oldLine++;
      }

      if ((oldLine < oldLineCount) &&
          (_starts[oldLine] == oldOffset) &&
          _states[oldLine].isSameAs(lexer.state)) {
        for (int line = oldLine; line < oldLineCount; line++) {
          starts.add(_starts[line] + addedLength);
        }
        states.addAll(_states.getRange(oldLine, oldLineCount));

        break;
      }
    }

    return TH2TextEditorLineStates._(newText, starts, states);
  }

  /// The tokens of the logical lines that have some of the text from [start]
  /// to [end], with absolute offsets, as the whole text has them there.
  List<THTextEditorToken> tokensIn(int start, int end) {
    final int line = _lineAt(start);
    final TH2TextEditorLexer lexer = TH2TextEditorLexer(
      text,
      start: _starts[line],
      state: _states[line],
    );

    while (!lexer.isAtEnd && (lexer.offset < end)) {
      lexer.scanLogicalLine();
    }

    return lexer.tokens;
  }

  /// The last logical line that starts at or before [offset].
  int _lineAt(int offset) {
    int low = 0;
    int high = _starts.length - 1;

    while (low < high) {
      final int middle = (low + high + 1) ~/ 2;

      if (_starts[middle] <= offset) {
        low = middle;
      } else {
        high = middle - 1;
      }
    }

    return low;
  }
}
