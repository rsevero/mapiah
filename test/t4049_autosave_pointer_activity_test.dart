// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/controllers/mp_autosave_controller.dart';
import 'package:material_ui/material_ui.dart';

/// `MPGlobalPointerActivity`: the auto save controller's check for a
/// gesture in progress, so a backup never runs during a drag. See
/// `docs/plans/2026-12-08-auto-save-backups.md`, decision 5.
void main() {
  late MPGlobalPointerActivity activity;
  late int releases;

  Future<void> pumpTarget(WidgetTester tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox.expand(),
      ),
    );
    activity = MPGlobalPointerActivity();
    releases = 0;
    activity.onPointersReleased = () => releases++;
    addTearDown(activity.dispose);
  }

  testWidgets('a pointer is down from pointer down to pointer up', (
    WidgetTester tester,
  ) async {
    await pumpTarget(tester);
    expect(activity.isPointerDown, isFalse);

    final TestGesture gesture = await tester.startGesture(const Offset(10, 10));

    expect(activity.isPointerDown, isTrue);

    await gesture.moveBy(const Offset(50, 0));
    expect(activity.isPointerDown, isTrue);
    expect(releases, 0);

    await gesture.up();
    expect(activity.isPointerDown, isFalse);
    expect(releases, 1);
  });

  testWidgets('a cancelled pointer counts as released', (
    WidgetTester tester,
  ) async {
    await pumpTarget(tester);

    final TestGesture gesture = await tester.startGesture(const Offset(10, 10));

    await gesture.cancel();
    expect(activity.isPointerDown, isFalse);
    expect(releases, 1);
  });

  testWidgets('with two pointers, released only when both are up', (
    WidgetTester tester,
  ) async {
    await pumpTarget(tester);

    final TestGesture first = await tester.startGesture(
      const Offset(10, 10),
      pointer: 1,
    );
    final TestGesture second = await tester.startGesture(
      const Offset(60, 60),
      pointer: 2,
    );

    await first.up();
    expect(activity.isPointerDown, isTrue);
    expect(releases, 0);

    await second.up();
    expect(activity.isPointerDown, isFalse);
    expect(releases, 1);
  });

  testWidgets('a trackpad pan counts until it ends', (
    WidgetTester tester,
  ) async {
    await pumpTarget(tester);

    final TestGesture pan = await tester.createGesture(
      kind: PointerDeviceKind.trackpad,
    );

    await pan.panZoomStart(const Offset(10, 10));
    expect(activity.isPointerDown, isTrue);

    await pan.panZoomUpdate(const Offset(10, 10), pan: const Offset(30, 0));
    await pan.panZoomEnd();
    expect(activity.isPointerDown, isFalse);
    expect(releases, 1);
  });

  testWidgets('after dispose it stops listening', (WidgetTester tester) async {
    await pumpTarget(tester);
    activity.dispose();

    final TestGesture gesture = await tester.startGesture(const Offset(10, 10));

    expect(activity.isPointerDown, isFalse);
    await gesture.up();
    expect(releases, 0);
  });
}
