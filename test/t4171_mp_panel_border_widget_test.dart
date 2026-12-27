// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

// Flutter's multi-window API is experimental.
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: implementation_imports

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/src/widgets/_window_linux.dart' show WindowDragEdge;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/multi_window/mp_panel_border_widget.dart';

void main() {
  const Size windowSize = Size(300, 200);

  Future<({List<WindowDragEdge> resizes, List<Offset> presses})> pumpBorder(
    WidgetTester tester,
  ) async {
    final List<WindowDragEdge> resizes = <WindowDragEdge>[];
    final List<Offset> presses = <Offset>[];

    tester.view
      ..physicalSize = windowSize
      ..devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MPPanelBorderWidget(
        onResize: resizes.add,
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (PointerDownEvent event) =>
              presses.add(event.position),
        ),
      ),
    );

    return (resizes: resizes, presses: presses);
  }

  testWidgets('each edge and corner resizes the window from its side', (
    WidgetTester tester,
  ) async {
    final ({List<WindowDragEdge> resizes, List<Offset> presses}) border =
        await pumpBorder(tester);
    final Map<Offset, WindowDragEdge> edges = <Offset, WindowDragEdge>{
      const Offset(1, 1): WindowDragEdge.northWest,
      const Offset(150, 1): WindowDragEdge.north,
      const Offset(299, 1): WindowDragEdge.northEast,
      const Offset(1, 100): WindowDragEdge.west,
      const Offset(299, 100): WindowDragEdge.east,
      const Offset(1, 199): WindowDragEdge.southWest,
      const Offset(150, 199): WindowDragEdge.south,
      const Offset(299, 199): WindowDragEdge.southEast,
    };

    for (final Offset position in edges.keys) {
      await tester.tapAt(position);
    }

    expect(border.resizes, edges.values);
    expect(border.presses, isEmpty);
  });

  testWidgets('the content gets the presses inside the border', (
    WidgetTester tester,
  ) async {
    final ({List<WindowDragEdge> resizes, List<Offset> presses}) border =
        await pumpBorder(tester);

    await tester.tapAt(const Offset(150, 100));
    await tester.tapAt(const Offset(20, 20));

    expect(border.presses, hasLength(2));
    expect(border.resizes, isEmpty);
  });

  testWidgets('the window is rounded: nothing is painted in its corners', (
    WidgetTester tester,
  ) async {
    const Key boundaryKey = ValueKey<String>('boundary');

    tester.view
      ..physicalSize = windowSize
      ..devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      RepaintBoundary(
        key: boundaryKey,
        child: MPPanelBorderWidget(
          onResize: (_) {},
          child: const ColoredBox(color: Color(0xFFFFFFFF)),
        ),
      ),
    );

    final ByteData pixels = (await tester.runAsync<ByteData?>(() async {
      final ui.Image image = await tester
          .renderObject<RenderRepaintBoundary>(find.byKey(boundaryKey))
          .toImage();
      final ByteData? data = await image.toByteData();

      image.dispose();

      return data;
    }))!;
    const int bytesPerPixel = 4;
    const int alphaOffset = 3;

    int alphaAt(int x, int y) => pixels.getUint8(
      (((y * windowSize.width.toInt()) + x) * bytesPerPixel) + alphaOffset,
    );

    for (final (int x, int y) in <(int, int)>[
      (1, 1),
      (298, 1),
      (1, 198),
      (298, 198),
    ]) {
      expect(alphaAt(x, y), 0, reason: 'corner at $x, $y');
    }

    expect(alphaAt(150, 100), 255);
    expect(alphaAt(150, 0), 255, reason: 'the line along the edge');
  });
}
