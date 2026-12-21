// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_typing_pause.dart';
import 'package:mapiah/src/constants/mp_constants.dart';

void main() {
  const Duration pause = Duration(milliseconds: mpTypingPauseMilliseconds);
  const Duration keystroke = Duration(milliseconds: 60);

  group('MPTypingPause', () {
    testWidgets('runs only the last action, once typing pauses', (
      WidgetTester tester,
    ) async {
      final MPTypingPause typingPause = MPTypingPause();
      final List<String> searched = <String>[];

      for (final String typed in <String>['l', 'li', 'lin', 'line']) {
        typingPause.schedule(() => searched.add(typed));
        await tester.pump(keystroke);
      }

      expect(searched, isEmpty);
      expect(typingPause.isPending, isTrue);

      await tester.pump(pause);

      expect(searched, <String>['line']);
      expect(typingPause.isPending, isFalse);
    });

    testWidgets('flush runs a waiting action at once, and only once', (
      WidgetTester tester,
    ) async {
      final MPTypingPause typingPause = MPTypingPause();
      int runs = 0;

      typingPause.schedule(() => runs++);
      typingPause.flush();

      expect(runs, 1);
      expect(typingPause.isPending, isFalse);

      await tester.pump(pause * 2);
      typingPause.flush();

      expect(runs, 1);
    });

    testWidgets('cancel drops a waiting action', (WidgetTester tester) async {
      final MPTypingPause typingPause = MPTypingPause();
      int runs = 0;

      typingPause.schedule(() => runs++);
      typingPause.cancel();
      await tester.pump(pause * 2);

      expect(runs, 0);
      expect(typingPause.isPending, isFalse);
    });

    testWidgets('an action may schedule the next one', (
      WidgetTester tester,
    ) async {
      final MPTypingPause typingPause = MPTypingPause();
      final List<int> runs = <int>[];

      typingPause.schedule(() {
        runs.add(1);
        typingPause.schedule(() => runs.add(2));
      });
      await tester.pump(pause);

      expect(runs, <int>[1]);
      expect(typingPause.isPending, isTrue);

      await tester.pump(pause);

      expect(runs, <int>[1, 2]);
    });
  });
}
