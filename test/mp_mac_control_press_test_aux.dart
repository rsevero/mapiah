// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_mac_control_press.dart';

/// A mouse whose events go through [MPMacControlPress], as those of the app do
/// in `MPWidgetsBinding`, which the tests don't have.
TestGesture mpMacControlPressMouse(WidgetTester tester) {
  final MPMacControlPress controlPress = MPMacControlPress();

  return TestGesture(
    dispatcher: (PointerEvent event) =>
        tester.sendEventToBinding(controlPress.convert(event)),
    kind: PointerDeviceKind.mouse,
    pointer: tester.nextPointer,
  );
}

Future<void> mpTapWithMacControlPress(
  WidgetTester tester,
  Finder finder,
) async {
  final TestGesture mouse = mpMacControlPressMouse(tester);

  await mouse.down(tester.getCenter(finder));
  await mouse.up();
}
