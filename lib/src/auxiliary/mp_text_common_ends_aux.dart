// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

/// What two versions of a text have in common around an edit.
class MPTextCommonEndsAux {
  /// How many code units [oldText] and [newText] have in common at their start
  /// and, in the rest of them, at their end.
  static (int start, int end) between(String oldText, String newText) {
    final int shortest = (oldText.length < newText.length)
        ? oldText.length
        : newText.length;
    int start = 0;

    while ((start < shortest) &&
        (oldText.codeUnitAt(start) == newText.codeUnitAt(start))) {
      start++;
    }

    int end = 0;

    while ((end < (shortest - start)) &&
        (oldText.codeUnitAt(oldText.length - 1 - end) ==
            newText.codeUnitAt(newText.length - 1 - end))) {
      end++;
    }

    return (start, end);
  }
}
