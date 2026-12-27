// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:typed_data';

import 'package:mapiah/src/constants/mp_constants.dart';

/// A range of 0-based lines: [start] included, [end] excluded.
class THTextLineRange {
  final int start;

  final int end;

  const THTextLineRange(this.start, this.end);

  @override
  bool operator ==(Object other) =>
      (other is THTextLineRange) &&
      (other.start == start) &&
      (other.end == end);

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'THTextLineRange($start, $end)';
}

/// The lines of a text that differ from an earlier version of it.
class THTextLineDiff {
  /// The lines of the current text put where the earlier text had none,
  /// sorted.
  final List<THTextLineRange> addedLines;

  /// The lines of the current text that replace lines of the earlier one,
  /// sorted. They may be more or fewer than the lines they replace.
  final List<THTextLineRange> modifiedLines;

  /// Where lines of the earlier text were removed with nothing put in their
  /// place: each is the 0-based line of the current text the removed lines
  /// were right before, or the current line count when they were at the end.
  final List<int> removalLines;

  const THTextLineDiff({
    this.addedLines = const <THTextLineRange>[],
    this.modifiedLines = const <THTextLineRange>[],
    this.removalLines = const <int>[],
  });

  static const THTextLineDiff empty = THTextLineDiff();

  bool get isEmpty =>
      addedLines.isEmpty && modifiedLines.isEmpty && removalLines.isEmpty;

  @override
  bool operator ==(Object other) =>
      (other is THTextLineDiff) &&
      _listEquals(other.addedLines, addedLines) &&
      _listEquals(other.modifiedLines, modifiedLines) &&
      _listEquals(other.removalLines, removalLines);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(addedLines),
    Object.hashAll(modifiedLines),
    Object.hashAll(removalLines),
  );

  @override
  String toString() =>
      'THTextLineDiff(added: $addedLines, modified: $modifiedLines, '
      'removed: $removalLines)';
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) {
    return false;
  }

  for (int index = 0; index < a.length; index++) {
    if (a[index] != b[index]) {
      return false;
    }
  }

  return true;
}

/// Compares [current] with [saved] line by line. Lines are split at `\n`; a
/// `\r` before it stays part of its line, so CRLF text compares as it is.
///
/// The lines both texts share at their start and end are skipped, and the
/// rest is compared with Myers' diff. When that rest is longer than
/// [maxMiddleLines] on both sides, or needs more than [maxEditDistance]
/// line insertions and removals, all of it counts as modified.
THTextLineDiff thTextLineDiff({
  required String saved,
  required String current,
  int maxMiddleLines = mpTextLineDiffMaxMiddleLines,
  int maxEditDistance = mpTextLineDiffMaxEditDistance,
}) {
  if (saved == current) {
    return THTextLineDiff.empty;
  }

  final List<String> savedLines = saved.split('\n');
  final List<String> currentLines = current.split('\n');
  final int savedCount = savedLines.length;
  final int currentCount = currentLines.length;
  int prefix = 0;

  while ((prefix < savedCount) &&
      (prefix < currentCount) &&
      (savedLines[prefix] == currentLines[prefix])) {
    prefix++;
  }

  int suffix = 0;

  while ((suffix < (savedCount - prefix)) &&
      (suffix < (currentCount - prefix)) &&
      (savedLines[savedCount - 1 - suffix] ==
          currentLines[currentCount - 1 - suffix])) {
    suffix++;
  }

  final int savedEnd = savedCount - suffix;
  final int currentEnd = currentCount - suffix;
  final int savedMiddle = savedEnd - prefix;
  final int currentMiddle = currentEnd - prefix;

  if (currentMiddle == 0) {
    return THTextLineDiff(removalLines: <int>[prefix]);
  }

  if (savedMiddle == 0) {
    return THTextLineDiff(
      addedLines: <THTextLineRange>[THTextLineRange(prefix, currentEnd)],
    );
  }

  final THTextLineDiff wholeMiddle = THTextLineDiff(
    modifiedLines: <THTextLineRange>[THTextLineRange(prefix, currentEnd)],
  );

  if ((savedMiddle > maxMiddleLines) && (currentMiddle > maxMiddleLines)) {
    return wholeMiddle;
  }

  final List<_THLineEdit>? edits = _myersEdits(
    savedLines: savedLines,
    currentLines: currentLines,
    savedStart: prefix,
    savedEnd: savedEnd,
    currentStart: prefix,
    currentEnd: currentEnd,
    maxEditDistance: maxEditDistance,
  );

  if (edits == null) {
    return wholeMiddle;
  }

  return _diffFromEdits(edits);
}

enum _THLineEditKind { keep, insert, remove }

class _THLineEdit {
  final _THLineEditKind kind;

  /// The current text's line for [keep] and [insert]; for [remove], the
  /// current text's line the removed line was right before.
  final int currentLine;

  const _THLineEdit(this.kind, this.currentLine);
}

/// Myers' O(ND) diff of the two line ranges, as edits in text order, or null
/// when it needs more than [maxEditDistance] edits.
List<_THLineEdit>? _myersEdits({
  required List<String> savedLines,
  required List<String> currentLines,
  required int savedStart,
  required int savedEnd,
  required int currentStart,
  required int currentEnd,
  required int maxEditDistance,
}) {
  final int n = savedEnd - savedStart;
  final int m = currentEnd - currentStart;
  final int maxD = (n + m < maxEditDistance) ? n + m : maxEditDistance;
  final int offset = maxD + 1;
  final Int32List v = Int32List((2 * maxD) + 3);
  final List<Int32List> trace = <Int32List>[];
  int? finalD;

  for (int d = 0; d <= maxD; d++) {
    trace.add(Int32List.fromList(v.sublist(offset - d - 1, offset + d + 2)));

    for (int k = -d; k <= d; k += 2) {
      int x;

      if ((k == -d) || ((k != d) && (v[offset + k - 1] < v[offset + k + 1]))) {
        x = v[offset + k + 1];
      } else {
        x = v[offset + k - 1] + 1;
      }

      int y = x - k;

      while ((x < n) &&
          (y < m) &&
          (savedLines[savedStart + x] == currentLines[currentStart + y])) {
        x++;
        y++;
      }

      v[offset + k] = x;

      if ((x >= n) && (y >= m)) {
        finalD = d;
        break;
      }
    }

    if (finalD != null) {
      break;
    }
  }

  if (finalD == null) {
    return null;
  }

  final List<_THLineEdit> reversed = <_THLineEdit>[];
  int x = n;
  int y = m;

  for (int d = finalD; d > 0; d--) {
    /// trace[d] holds v as it was before step d, for k from -d - 1 to d + 1.
    final Int32List previous = trace[d];
    int previousValue(int k) => previous[k + d + 1];
    final int k = x - y;
    final int previousK;

    if ((k == -d) ||
        ((k != d) && (previousValue(k - 1) < previousValue(k + 1)))) {
      previousK = k + 1;
    } else {
      previousK = k - 1;
    }

    final int previousX = previousValue(previousK);
    final int previousY = previousX - previousK;

    while ((x > previousX) && (y > previousY)) {
      x--;
      y--;
      reversed.add(_THLineEdit(_THLineEditKind.keep, currentStart + y));
    }

    if (x == previousX) {
      y--;
      reversed.add(_THLineEdit(_THLineEditKind.insert, currentStart + y));
    } else {
      x--;
      reversed.add(_THLineEdit(_THLineEditKind.remove, currentStart + y));
    }
  }

  while ((x > 0) && (y > 0)) {
    x--;
    y--;
    reversed.add(_THLineEdit(_THLineEditKind.keep, currentStart + y));
  }

  return reversed.reversed.toList();
}

/// The added and modified ranges and the removal lines of [edits]. A removal
/// next to an insertion is a modification, already shown by the inserted
/// lines, so it gives no removal line.
THTextLineDiff _diffFromEdits(List<_THLineEdit> edits) {
  final List<THTextLineRange> added = <THTextLineRange>[];
  final List<THTextLineRange> modified = <THTextLineRange>[];
  final List<int> removals = <int>[];
  int index = 0;

  while (index < edits.length) {
    if (edits[index].kind == _THLineEditKind.keep) {
      index++;
      continue;
    }

    /// A run of insertions and removals between two kept lines.
    int runStart = -1;
    int runEnd = -1;
    bool hasRemoval = false;
    int removalLine = edits[index].currentLine;

    while ((index < edits.length) &&
        (edits[index].kind != _THLineEditKind.keep)) {
      final _THLineEdit edit = edits[index];

      if (edit.kind == _THLineEditKind.insert) {
        if (runStart == -1) {
          runStart = edit.currentLine;
        }
        runEnd = edit.currentLine + 1;
      } else {
        hasRemoval = true;
        removalLine = edit.currentLine;
      }

      index++;
    }

    if (runStart != -1) {
      (hasRemoval ? modified : added).add(THTextLineRange(runStart, runEnd));
    } else if (hasRemoval) {
      removals.add(removalLine);
    }
  }

  return THTextLineDiff(
    addedLines: added,
    modifiedLines: modified,
    removalLines: removals,
  );
}
