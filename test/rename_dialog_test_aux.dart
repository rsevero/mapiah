// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/constants/mp_constants.dart';

/// Lets the plan of a rename dialog arrive: it waits for a pause in typing,
/// and then for the project's files, which are read in real time.
Future<void> settleRenamePlan(WidgetTester tester) async {
  const int rounds = 3;

  await tester.pump();
  await tester.pump(const Duration(milliseconds: mpTypingPauseMilliseconds));

  for (int round = 0; round < rounds; round++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump();
  }

  await tester.pumpAndSettle();
}
