// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:ui' show TextRange;

import 'package:mapiah/src/auxiliary/th_text_search_aux.dart';
import 'package:mobx/mobx.dart';

part 'mp_find_controller.g.dart';

/// The state of a find bar: what it looks for and the active match. Shared by
/// the text editors and the help pages, so both search in the same way.
abstract class MPFindController = MPFindControllerBase with _$MPFindController;

abstract class MPFindControllerBase with Store {
  /// The text searched.
  String get content;

  @observable
  String findQuery = '';

  @observable
  bool findCaseSensitive = false;

  @observable
  bool isFindBarVisible = false;

  @observable
  int? activeMatchIndex;

  /// Changes each time [findQuery] or [findCaseSensitive] changes, so the
  /// editor moves its selection to the active match even when
  /// [activeMatchIndex] stays the same but now names another range.
  @observable
  int findQueryRevision = 0;

  /// Non-overlapping, left-to-right occurrences of [findQuery] in [content].
  /// A plain substring scan — no regex support. Delegates to the shared
  /// [findPlainTextMatches] helper so single-file and multi-file search have
  /// identical semantics.
  @computed
  List<TextRange> get findMatches => findPlainTextMatches(
    content: content,
    query: findQuery,
    caseSensitive: findCaseSensitive,
  );

  @action
  void openFindBar() {
    isFindBarVisible = true;
    clampActiveMatchIndex();

    if (activeMatchIndex == null && findMatches.isNotEmpty) {
      activeMatchIndex = 0;
    }
  }

  @action
  void closeFindBar() {
    isFindBarVisible = false;
    findQuery = '';
    activeMatchIndex = null;
  }

  /// Sets [findQuery] and makes its first match the active one, so typing
  /// the search term jumps to its first occurrence.
  @action
  void setFindQuery(String query) {
    if (query == findQuery) {
      return;
    }

    findQuery = query;
    findQueryRevision++;
    activeMatchIndex = findMatches.isEmpty ? null : 0;
  }

  @action
  void setFindCaseSensitive(bool value) {
    findCaseSensitive = value;
    findQueryRevision++;
    clampActiveMatchIndex();
  }

  @action
  void findNext() {
    final List<TextRange> matches = findMatches;

    if (matches.isEmpty) {
      activeMatchIndex = null;

      return;
    }

    final int currentIndex = activeMatchIndex ?? -1;

    activeMatchIndex = (currentIndex + 1) % matches.length;
  }

  @action
  void findPrevious() {
    final List<TextRange> matches = findMatches;

    if (matches.isEmpty) {
      activeMatchIndex = null;

      return;
    }

    final int currentIndex = activeMatchIndex ?? 0;

    activeMatchIndex = (currentIndex - 1 + matches.length) % matches.length;
  }

  @action
  void clampActiveMatchIndex() {
    final List<TextRange> matches = findMatches;

    if (matches.isEmpty) {
      activeMatchIndex = null;
    } else if (activeMatchIndex != null &&
        activeMatchIndex! >= matches.length) {
      activeMatchIndex = matches.length - 1;
    }
  }
}
