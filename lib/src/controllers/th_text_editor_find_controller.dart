// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:ui' show TextRange;

import 'package:mapiah/src/auxiliary/mp_text_undo_history.dart';
import 'package:mapiah/src/controllers/mp_find_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_buffer.dart';
import 'package:mobx/mobx.dart';

part 'th_text_editor_find_controller.g.dart';

class THTextEditorFindController = THTextEditorFindControllerBase
    with _$THTextEditorFindController;

/// Find/replace state of one text editor buffer. Replacements go through the
/// buffer's `setContent`, so one replacement updates the buffer's dirty
/// state, tracking and validation once.
abstract class THTextEditorFindControllerBase extends MPFindController
    with Store {
  final THTextEditorBuffer _buffer;

  THTextEditorFindControllerBase(this._buffer);

  @override
  String get content => _buffer.content;

  @observable
  String replaceQuery = '';

  @override
  @action
  void closeFindBar() {
    super.closeFindBar();
    replaceQuery = '';
  }

  @action
  void setReplaceQuery(String query) {
    replaceQuery = query;
  }

  @action
  void replaceActiveMatch() {
    if (_buffer.isReadOnly) {
      return;
    }

    final List<TextRange> matches = findMatches;
    final int? index = activeMatchIndex;

    if (index == null || index < 0 || index >= matches.length) {
      return;
    }

    final TextRange match = matches[index];

    _buffer.setContent(
      _buffer.content.replaceRange(match.start, match.end, replaceQuery),
      cursorOffset: match.start + replaceQuery.length,
      undoMode: MPTextUndoMode.command,
    );
    clampActiveMatchIndex();
  }

  @action
  void replaceAllMatches() {
    if (_buffer.isReadOnly) {
      return;
    }

    final List<TextRange> matches = findMatches;

    if (matches.isEmpty) {
      return;
    }

    final String content = _buffer.content;
    final StringBuffer buffer = StringBuffer();
    int cursor = 0;

    for (final TextRange match in matches) {
      buffer
        ..write(content.substring(cursor, match.start))
        ..write(replaceQuery);
      cursor = match.end;
    }

    final int lastReplacementEnd = buffer.length;

    buffer.write(content.substring(cursor));
    _buffer.setContent(
      buffer.toString(),
      cursorOffset: lastReplacementEnd,
      undoMode: MPTextUndoMode.command,
    );
    activeMatchIndex = null;
  }

  /// Clears the find state of a session that ended.
  @action
  void reset() {
    closeFindBar();
    findCaseSensitive = false;
  }
}
