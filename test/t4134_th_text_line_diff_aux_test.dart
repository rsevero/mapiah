// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/th_text_line_diff_aux.dart';

THTextLineDiff _diff(
  List<String> saved,
  List<String> current, {
  int? maxMiddleLines,
  int? maxEditDistance,
}) {
  if ((maxMiddleLines == null) && (maxEditDistance == null)) {
    return thTextLineDiff(saved: saved.join('\n'), current: current.join('\n'));
  }

  return thTextLineDiff(
    saved: saved.join('\n'),
    current: current.join('\n'),
    maxMiddleLines: maxMiddleLines ?? 1000000,
    maxEditDistance: maxEditDistance ?? 1000000,
  );
}

THTextLineDiff _expected({
  List<THTextLineRange> changed = const <THTextLineRange>[],
  List<int> removed = const <int>[],
}) => THTextLineDiff(changedLines: changed, removalLines: removed);

void main() {
  group('thTextLineDiff', () {
    test('identical texts have no changes', () {
      expect(
        thTextLineDiff(saved: 'a\nb\nc', current: 'a\nb\nc'),
        THTextLineDiff.empty,
      );
      expect(thTextLineDiff(saved: '', current: ''), THTextLineDiff.empty);
    });

    test('a modified line', () {
      expect(
        _diff(<String>['a', 'b', 'c'], <String>['a', 'B', 'c']),
        _expected(changed: <THTextLineRange>[const THTextLineRange(1, 2)]),
      );
    });

    test('inserted lines', () {
      expect(
        _diff(<String>['a', 'c'], <String>['a', 'b1', 'b2', 'c']),
        _expected(changed: <THTextLineRange>[const THTextLineRange(1, 3)]),
      );
    });

    test('a line inserted at the start and one at the end', () {
      expect(
        _diff(<String>['a', 'b'], <String>['x', 'a', 'b', 'y']),
        _expected(
          changed: <THTextLineRange>[
            const THTextLineRange(0, 1),
            const THTextLineRange(3, 4),
          ],
        ),
      );
    });

    test('removed lines mark the line after them', () {
      expect(
        _diff(<String>['a', 'b', 'c', 'd'], <String>['a', 'd']),
        _expected(removed: <int>[1]),
      );
    });

    test('a removal at the start and one at the end', () {
      expect(
        _diff(<String>['x', 'a', 'b'], <String>['a', 'b']),
        _expected(removed: <int>[0]),
      );
      expect(
        _diff(<String>['a', 'b', 'x'], <String>['a', 'b']),
        _expected(removed: <int>[2]),
      );
    });

    test('separate changes in one middle part', () {
      expect(
        _diff(
          <String>['a', 'b', 'c', 'd', 'e', 'f'],
          <String>['a', 'B', 'c', 'e', 'F', 'g'],
        ),
        _expected(
          changed: <THTextLineRange>[
            const THTextLineRange(1, 2),
            const THTextLineRange(4, 6),
          ],
          removed: <int>[3],
        ),
      );
    });

    test('a removal next to an insertion is a modification', () {
      expect(
        _diff(<String>['a', 'b', 'c', 'd'], <String>['a', 'X', 'd']),
        _expected(changed: <THTextLineRange>[const THTextLineRange(1, 2)]),
      );
    });

    test('CRLF line endings compare as they are', () {
      expect(
        thTextLineDiff(saved: 'a\r\nb\r\nc\r\n', current: 'a\r\nB\r\nc\r\n'),
        _expected(changed: <THTextLineRange>[const THTextLineRange(1, 2)]),
      );
      expect(
        thTextLineDiff(saved: 'a\r\nb', current: 'a\nb'),
        _expected(changed: <THTextLineRange>[const THTextLineRange(0, 1)]),
      );
    });

    test('an empty saved text makes every line changed', () {
      expect(
        thTextLineDiff(saved: '', current: 'a\nb'),
        _expected(changed: <THTextLineRange>[const THTextLineRange(0, 2)]),
      );
    });

    test('an emptied text marks its only line as changed', () {
      expect(
        thTextLineDiff(saved: 'a\nb', current: ''),
        _expected(changed: <THTextLineRange>[const THTextLineRange(0, 1)]),
      );
    });

    test('a middle part above the line limit is all changed', () {
      expect(
        _diff(
          <String>['a', 'b', 'c', 'd', 'z'],
          <String>['a', 'B', 'c', 'D', 'z'],
          maxMiddleLines: 2,
        ),
        _expected(changed: <THTextLineRange>[const THTextLineRange(1, 4)]),
      );
    });

    test('a diff above the edit distance limit is all changed', () {
      expect(
        _diff(
          <String>['a', 'b', 'c', 'd', 'z'],
          <String>['a', 'B', 'c', 'D', 'z'],
          maxEditDistance: 3,
        ),
        _expected(changed: <THTextLineRange>[const THTextLineRange(1, 4)]),
      );
      expect(
        _diff(
          <String>['a', 'b', 'c', 'd', 'z'],
          <String>['a', 'B', 'c', 'D', 'z'],
          maxEditDistance: 4,
        ),
        _expected(
          changed: <THTextLineRange>[
            const THTextLineRange(1, 2),
            const THTextLineRange(3, 4),
          ],
        ),
      );
    });

    test('a long file with scattered changes', () {
      final List<String> saved = <String>[
        for (int line = 0; line < 3000; line++) 'line $line',
      ];
      final List<String> current = List<String>.of(saved)
        ..[10] = 'changed'
        ..insert(1500, 'inserted')
        ..removeAt(2500);

      expect(
        _diff(saved, current),
        _expected(
          changed: <THTextLineRange>[
            const THTextLineRange(10, 11),
            const THTextLineRange(1500, 1501),
          ],
          removed: <int>[2500],
        ),
      );
    });
  });
}
