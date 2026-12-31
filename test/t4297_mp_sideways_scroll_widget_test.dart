// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/widgets/mp_sideways_scroll_widget.dart';
import 'package:material_ui/material_ui.dart';

/// What scrolls sideways only where it can't get as narrow as its room.
void main() {
  const EdgeInsets padding = EdgeInsets.fromLTRB(16, 0, 16, 16);
  const double partHeight = 20;
  final String longText = 'word ' * 8;
  const Key contentKey = ValueKey<String>('content');

  late ScrollController controller;

  setUp(() => controller = ScrollController());

  tearDown(() => controller.dispose());

  /// A window at most [room] wide that is as wide as its content: parts that
  /// can't get narrower than [partWidth], and [text], which can.
  Future<void> pumpWindow(
    WidgetTester tester, {
    required double room,
    required double partWidth,
    String text = '',
  }) => tester.pumpWidget(
    MaterialApp(
      home: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: room, maxHeight: 800),
          child: IntrinsicWidth(
            stepHeight: 4,
            child: MPSidewaysScrollWidget(
              controller: controller,
              padding: padding,
              barColor: Colors.black,
              child: Column(
                key: contentKey,
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      SizedBox(width: partWidth, height: partHeight),
                    ],
                  ),
                  Text(text),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  double windowWidth(WidgetTester tester) =>
      tester.getSize(find.byType(MPSidewaysScrollWidget)).width;

  double contentWidth(WidgetTester tester) =>
      tester.getSize(find.byKey(contentKey)).width;

  testWidgets('a window with room is as wide as its content', (
    WidgetTester tester,
  ) async {
    await pumpWindow(tester, room: 320, partWidth: 100);
    expect(windowWidth(tester), 100 + padding.horizontal);
    expect(contentWidth(tester), 100);
    expect(controller.position.maxScrollExtent, 0);
  });

  testWidgets('a long text takes more lines instead of scrolling', (
    WidgetTester tester,
  ) async {
    await pumpWindow(tester, room: 320, partWidth: 100, text: longText);
    expect(windowWidth(tester), 320);
    expect(contentWidth(tester), 320 - padding.horizontal);
    expect(controller.position.maxScrollExtent, 0);
    expect(
      tester.getSize(find.byType(MPSidewaysScrollWidget)).height,
      greaterThanOrEqualTo(
        tester.getSize(find.byKey(contentKey)).height + padding.vertical,
      ),
      reason: 'the height counts the lines of the text',
    );
  });

  testWidgets('what can\'t get narrower scrolls, with a bar', (
    WidgetTester tester,
  ) async {
    await pumpWindow(tester, room: 320, partWidth: 500, text: longText);
    expect(tester.takeException(), isNull);
    expect(windowWidth(tester), 320);
    expect(contentWidth(tester), 500);
    expect(controller.position.maxScrollExtent, 500 + padding.horizontal - 320);
    expect(
      tester.widget<Scrollbar>(find.byType(Scrollbar)).thumbVisibility,
      isTrue,
    );
  });

  testWidgets('it follows the room, as in a window first shown with a width of '
      'one pixel, and the content', (WidgetTester tester) async {
    await pumpWindow(tester, room: 1, partWidth: 100, text: longText);
    expect(contentWidth(tester), greaterThanOrEqualTo(100));
    await pumpWindow(tester, room: 320, partWidth: 100, text: longText);
    expect(contentWidth(tester), 320 - padding.horizontal);
    await pumpWindow(tester, room: 240, partWidth: 100, text: longText);
    expect(contentWidth(tester), 240 - padding.horizontal);
    await pumpWindow(tester, room: 240, partWidth: 300, text: longText);
    expect(contentWidth(tester), 300);
    await pumpWindow(tester, room: 240, partWidth: 100);
    expect(windowWidth(tester), 100 + padding.horizontal);
    expect(contentWidth(tester), 100);
  });
}
