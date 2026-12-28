// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_image_transform_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/painters/mp_element_transform_handles_painter.dart';
import 'package:mapiah/src/painters/th_elements_painter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th2_file_tabs_page_test_aux.dart';
import 'th_test_aux.dart';

/// Moves of the mouse over the drawing that change nothing visible must not
/// make Flutter draw a frame: each frame draws the whole window again.
void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();
  late TH2FileEditController controller;

  /// A drawing with a line, a station and [extraLines] more lines.
  Future<void> openDrawing(WidgetTester tester, {int extraLines = 0}) async {
    final StringBuffer content = StringBuffer(
      'encoding utf-8\nscrap s1\n'
      '  line wall -id l1\n    0 0\n    50 80\n  endline\n'
      '  point 200 40 station -name st1\n',
    );

    for (int i = 0; i < extraLines; i++) {
      content.write(
        '  line wall\n    ${i % 90} 5\n    7 ${i % 70}\n  endline\n',
      );
    }
    content.write('endscrap\n');

    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    await tester.runAsync(() async {
      await mpLocator.mpSettingsController.initialized;
      controller = mpLocator.mpGeneralController.getTH2FileEditController(
        filename: p.join(Directory.systemTemp.path, 'mapiah-t4255.th2'),
        fileBytes: Uint8List.fromList(utf8.encode(content.toString())),
      );
      await controller.load();
    });
    mpLocator.mpSettingsController.setBool(
      MPSettingID.TH2Edit_ShowLoupe,
      false,
    );
    addTearDown(
      () => mpLocator.mpSettingsController.setBool(
        MPSettingID.TH2Edit_ShowLoupe,
        true,
      ),
    );
    await tester.pumpWidget(
      buildTH2FileTabsPageTestApp(th2FileEditController: controller),
    );
    await tester.pumpAndSettle();
  }

  /// Moves the mouse to [position], on the screen, and returns whether it
  /// asked for a frame.
  Future<bool> movesWithFrame(WidgetTester tester, Offset position) async {
    controller.performSetMousePosition(position);

    final bool hasFrame = tester.binding.hasScheduledFrame;

    await tester.pumpAndSettle();

    return hasFrame;
  }

  testWidgets('moves over an empty place draw no frame', (
    WidgetTester tester,
  ) async {
    await openDrawing(tester);
    await movesWithFrame(tester, const Offset(5, 5));

    for (int i = 0; i < 5; i++) {
      expect(await movesWithFrame(tester, Offset(6.0 + i, 5)), isFalse);
    }
  });

  testWidgets('the mouse pointer changes without a frame', (
    WidgetTester tester,
  ) async {
    await openDrawing(tester);

    final List<Object?> shownCursors = <Object?>[];

    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.mouseCursor,
      (MethodCall call) async {
        shownCursors.add((call.arguments as Map<Object?, Object?>)['kind']);

        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.mouseCursor,
        null,
      ),
    );

    final Offset canvasOrigin = tester.getTopLeft(
      find.byKey(
        ValueKey<String>('TH2FileWidgetStack|${controller.th2FileMPID}'),
      ),
    );
    final Offset overLine =
        canvasOrigin + controller.offsetCanvasToScreen(const Offset(25, 40));
    final Offset overNothing =
        canvasOrigin + controller.offsetCanvasToScreen(const Offset(100, 40));
    final TestGesture mouse = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
    );

    await mouse.addPointer(location: overNothing);
    await mouse.moveTo(overNothing + const Offset(1, 0));
    await tester.pumpAndSettle();
    expect(shownCursors.last, SystemMouseCursors.basic.kind);

    await mouse.moveTo(overLine);
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(shownCursors.last, SystemMouseCursors.click.kind);

    await mouse.moveTo(overNothing);
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(shownCursors.last, SystemMouseCursors.basic.kind);

    /// Out of the window, the drawing no longer changes the pointer.
    await mouse.removePointer();
    await tester.pumpAndSettle();
    shownCursors.clear();
    controller.setCanvasCursor(SystemMouseCursors.precise);
    expect(shownCursors, isEmpty);

    /// Back over the drawing, it shows the pointer of that moment.
    await mouse.addPointer(location: overLine);
    await mouse.moveTo(overLine + const Offset(1, 0));
    expect(shownCursors.last, SystemMouseCursors.click.kind);
    await mouse.removePointer();
    await tester.pumpAndSettle();
  });

  testWidgets('the station tooltip shows, follows the mouse and hides', (
    WidgetTester tester,
  ) async {
    await openDrawing(tester);

    final Offset station = controller.offsetCanvasToScreen(
      const Offset(200, 40),
    );
    final Finder name = find.textContaining(': st1');

    await movesWithFrame(tester, const Offset(5, 5));
    expect(name, findsNothing);

    expect(await movesWithFrame(tester, station), isTrue);
    expect(name, findsOneWidget);

    final double topBefore = tester.getTopLeft(name).dy;

    await movesWithFrame(tester, station - const Offset(0, 2));
    expect(tester.getTopLeft(name).dy, topBefore - 2);

    await movesWithFrame(tester, const Offset(5, 5));
    expect(name, findsNothing);
  });

  testWidgets('with a selection, only entering or leaving a handle draws', (
    WidgetTester tester,
  ) async {
    await openDrawing(tester);
    mpLocator.mpSettingsController.setBool(
      MPSettingID.TH2Edit_EnableElementTransforms,
      true,
    );
    addTearDown(
      () => mpLocator.mpSettingsController.setBool(
        MPSettingID.TH2Edit_EnableElementTransforms,
        false,
      ),
    );
    controller.selectionController.setSelectedElements(<THElement>[
      controller.th2File.elementByTHID('l1'),
    ], setState: true);
    await tester.pumpAndSettle();

    final MPImageTransformGeometry geometry =
        MPImageTransformGeometry.forCanvasBoundingBox(
          th2FileEditController: controller,
          canvasBoundingBox:
              controller.selectionController.selectedElementsBoundingBox,
        );
    final Offset handle = geometry.screenHandlePaths.values.first
        .getBounds()
        .center;

    expect(geometry.hitTestHandle(handle), isNotNull);
    expect(controller.showSelectionHandles, isTrue);
    expect(
      controller
          .moveScaleRotateElementController
          .shouldShowElementTransformHandles,
      isTrue,
    );
    await movesWithFrame(tester, const Offset(5, 5));
    expect(await movesWithFrame(tester, const Offset(6, 5)), isFalse);
    expect(await movesWithFrame(tester, handle), isTrue);
    expect(
      await movesWithFrame(tester, handle + const Offset(0.5, 0)),
      isFalse,
    );
    expect(await movesWithFrame(tester, const Offset(5, 5)), isTrue);

    /// They are drawn in screen coordinates: a pan with the mouse still, as
    /// with the keyboard, draws them again.
    final RenderObject handles = tester.renderObject(
      find
          .byWidgetPredicate(
            (Widget widget) =>
                (widget is CustomPaint) &&
                (widget.painter is MPElementTransformHandlesPainter),
          )
          .first,
    );

    expect(handles.debugNeedsPaint, isFalse);
    controller.moveCanvasByScreenDelta(const Offset(10, 0));
    expect(handles.debugNeedsPaint, isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('a drawing that stays the same is drawn into tiles, also '
      'after a zoom', (WidgetTester tester) async {
    await openDrawing(tester, extraLines: 400);

    THElementsPainter tiledPainter() => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((CustomPaint paint) => paint.painter)
        .whereType<THElementsPainter>()
        .singleWhere(
          (THElementsPainter painter) =>
              painter.rasterizeRecording && (painter.magnifiedArea == null),
        );

    await tester.pump(mpCanvasTilesIdleDelay);
    await tester.pump();
    expect(tiledPainter().debugTileCount, greaterThan(0));

    controller.setCanvasScale(controller.canvasScale * 1.5);
    controller.triggerAllElementsRedraw();
    await tester.pump();
    expect(tiledPainter().debugTileCount, 0);

    await tester.pump(mpCanvasTilesIdleDelay);
    await tester.pump();
    expect(tiledPainter().debugTileCount, greaterThan(0));
  });
}
