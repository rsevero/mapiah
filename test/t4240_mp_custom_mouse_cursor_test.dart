// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_custom_mouse_cursor_aux.dart';
import 'package:native_mouse_cursor/native_mouse_cursor.dart';

const MethodChannel _channel = MethodChannel('native_mouse_cursor');

void main() {
  final List<MethodCall> calls = <MethodCall>[];

  Iterable<Map<Object?, Object?>> argumentsOf(String method) => calls
      .where((MethodCall call) => call.method == method)
      .map((MethodCall call) => call.arguments as Map<Object?, Object?>);

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (MethodCall call) async {
          calls.add(call);

          return null;
        });
  });

  tearDown(() {
    NativeMouseCursor.disposeAll();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
  });

  Future<void> waitForCreations(WidgetTester tester, int count) async {
    await tester.runAsync(() async {
      for (int i = 0; i < 200; i++) {
        if (argumentsOf('createCursor').length >= count) {
          break;
        }
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      await Future<void>.delayed(const Duration(milliseconds: 10));
    });
    await tester.pump();
  }

  test('without the custom cursors the system ones are shown', () {
    expect(
      MPCustomMouseCursorAux.resolve(MPCustomMouseCursorAux.addPoint),
      SystemMouseCursors.precise,
    );
    expect(
      MPCustomMouseCursorAux.resolve(SystemMouseCursors.grab),
      SystemMouseCursors.grab,
    );
    MPCustomMouseCursorAux.updateDevicePixelRatio(2);
    expect(calls, isEmpty);
  });

  testWidgets('it replaces the system one with the mouse still, also after a '
      'change of scale', (WidgetTester tester) async {
    await tester.pumpWidget(
      Observer(
        builder: (_) => MouseRegion(
          cursor: MPCustomMouseCursorAux.resolve(
            MPCustomMouseCursorAux.addPoint,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
    final TestGesture mouse = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
    );
    await mouse.addPointer(location: const Offset(100, 100));
    await tester.pump();
    expect(argumentsOf('setCursor'), isEmpty);

    await tester.runAsync(
      () async => MPCustomMouseCursorAux.register(devicePixelRatio: 1),
    );
    await waitForCreations(tester, 1);
    expect(
      argumentsOf('setCursor').last['key'],
      argumentsOf('createCursor').last['key'],
    );

    await tester.runAsync(
      () async => MPCustomMouseCursorAux.updateDevicePixelRatio(2),
    );
    await waitForCreations(tester, 2);
    expect(argumentsOf('createCursor').last['devicePixelRatio'], 2);
    expect(
      argumentsOf('setCursor').last['key'],
      argumentsOf('createCursor').last['key'],
    );
  });

  for (final double scale in <double>[1, 1.25, 1.5, 2, 3]) {
    testWidgets('at scale $scale it clicks where the lines cross', (
      WidgetTester tester,
    ) async {
      await tester.runAsync(
        () async => MPCustomMouseCursorAux.register(devicePixelRatio: scale),
      );
      await waitForCreations(tester, 1);

      final Map<Object?, Object?> cursor = argumentsOf('createCursor').single;
      final ByteData pixels = (await tester.runAsync(() async {
        final ui.Codec codec = await ui.instantiateImageCodec(
          cursor['buffer']! as Uint8List,
        );

        final ui.FrameInfo frame = await codec.getNextFrame();

        return (await frame.image.toByteData())!;
      }))!;
      final int width = cursor['width']! as int;
      int alphaAt(int x, int y) => pixels.getUint8((((y * width) + x) * 4) + 3);
      int redAt(int x, int y) => pixels.getUint8(((y * width) + x) * 4);
      final int hotX = cursor['hotX']! as int;
      final int hotY = cursor['hotY']! as int;

      expect(alphaAt(hotX, hotY), 255);
      expect(redAt(hotX, hotY), lessThan(128));
      expect(alphaAt(0, 0), 0);
    });
  }
}
