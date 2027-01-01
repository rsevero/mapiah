// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/widgets/th_project_tree_row_context_menu_widget.dart';
import 'package:material_ui/material_ui.dart';

import 'mp_mac_control_press_test_aux.dart';

void main() {
  group('a click with the Control key on a row of the project tree', () {
    late int taps;

    Future<void> pumpRow(WidgetTester tester) async {
      taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: THProjectTreeRowContextMenuWidget(
              rowId: 'row',
              menuChildrenBuilder: () => <Widget>[
                MenuItemButton(onPressed: () {}, child: const Text('Rename')),
              ],
              child: InkWell(
                onTap: () => taps++,
                child: const SizedBox(width: 200, height: 40),
              ),
            ),
          ),
        ),
      );
    }

    Future<void> controlClick(WidgetTester tester) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await mpTapWithMacControlPress(tester, find.byType(InkWell).first);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
    }

    testWidgets('opens its menu, and the row does not get the click', (
      WidgetTester tester,
    ) async {
      await pumpRow(tester);
      await controlClick(tester);

      expect(find.text('Rename'), findsOneWidget);
      expect(taps, 0);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets(
      'is a plain click for the row elsewhere',
      (WidgetTester tester) async {
        await pumpRow(tester);
        await controlClick(tester);

        expect(find.text('Rename'), findsNothing);
        expect(taps, 1);
      },
      variant: const TargetPlatformVariant(<TargetPlatform>{
        TargetPlatform.linux,
        TargetPlatform.windows,
      }),
    );

    testWidgets('with Command, stays a click for the row', (
      WidgetTester tester,
    ) async {
      await pumpRow(tester);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await mpTapWithMacControlPress(tester, find.byType(InkWell).first);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();

      expect(find.text('Rename'), findsNothing);
      expect(taps, 1);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('without the key, is a plain click for the row', (
      WidgetTester tester,
    ) async {
      await pumpRow(tester);
      await tester.tap(find.byType(InkWell).first);
      await tester.pumpAndSettle();

      expect(find.text('Rename'), findsNothing);
      expect(taps, 1);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  });

  testWidgets('a click on the row of an open menu closes it', (
    WidgetTester tester,
  ) async {
    int taps = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: THProjectTreeRowContextMenuWidget(
            rowId: 'row',
            menuChildrenBuilder: () => <Widget>[
              MenuItemButton(onPressed: () {}, child: const Text('Rename')),
            ],
            child: InkWell(
              onTap: () => taps++,
              child: const SizedBox(width: 400, height: 40),
            ),
          ),
        ),
      ),
    );

    final Finder row = find.byType(InkWell).first;

    await tester.tap(row, buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    expect(find.text('Rename'), findsOneWidget);

    await tester.tapAt(tester.getTopLeft(row) + const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('Rename'), findsNothing);
    expect(taps, 1);

    await tester.tap(row, buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    await tester.tapAt(
      tester.getTopLeft(row) + const Offset(10, 10),
      buttons: kSecondaryButton,
    );
    await tester.pumpAndSettle();
    expect(find.text('Rename'), findsOneWidget);
  });
}
