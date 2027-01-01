// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/painters/helpers/mp_base_layers_painters_aux.dart';
import 'package:mapiah/src/painters/th_elements_painter.dart';
import 'package:mapiah/src/painters/types/mp_canvas_recording.dart';
import 'package:mapiah/src/widgets/mp_base_layers_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobx/mobx.dart' as mobx;
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

const Size _screenSize = Size(400, 300);

const String _fixture = '''encoding utf-8
scrap s1
  point 10 10 station -name p1
  point 40 10 label -text "abc"
  point -40 20 stalactite
  line wall -id w1
    -80 -60
    80 -60
  endline
  line slope
    -80 60
    0 40 20 70 80 60
  endline
  line border -id b1 -close on
    -30 -30
    30 -30
    30 -5
    -30 -30
  endline
  area water
    b1
  endarea
endscrap
scrap s2
  point 20 20 station -name p2
endscrap
''';

/// A change of only the selection keeps the painters of the other elements.
void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();

  setUp(() {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
  });

  Future<TH2FileEditController> openDrawing() async {
    final TH2FileEditController controller = mpLocator.mpGeneralController
        .getTH2FileEditController(
          filename: p.join(Directory.systemTemp.path, 'mapiah-t4260.th2'),
          fileBytes: Uint8List.fromList(utf8.encode(_fixture)),
        );

    await controller.load();
    expect(controller.isBroken, isFalse);
    controller.devicePixelRatio = 1.0;
    controller.updateScreenSize(_screenSize);
    controller.setCanvasScale(2.0);
    controller.centerCanvasOn(Offset.zero);
    controller.setActiveScrap(controller.th2File.mpIDByTHID('s1')!);

    return controller;
  }

  /// The current recording, observed as the canvas does.
  MPCanvasRecording Function() observe(TH2FileEditController controller) {
    late MPCanvasRecording recording;

    addTearDown(
      mobx.autorun((_) {
        recording = controller.baseLayersRecordingAux.recording;
      }).call,
    );

    return () => recording;
  }

  Future<Uint8List> pixels(
    TH2FileEditController controller,
    List<CustomPainter> painters,
  ) async {
    final ui.PictureRecorder recorder = ui.PictureRecorder();

    THElementsPainter(
      painters: painters,
      th2FileEditController: controller,
    ).paint(Canvas(recorder), _screenSize);

    final ui.Picture picture = recorder.endRecording();
    final ui.Image image = picture.toImageSync(
      _screenSize.width.toInt(),
      _screenSize.height.toInt(),
    );
    final ByteData bytes = (await image.toByteData())!;

    image.dispose();
    picture.dispose();

    return bytes.buffer.asUint8List();
  }

  /// [recording] draws the same as painters built from nothing.
  Future<void> expectUpToDate(
    TH2FileEditController controller,
    MPCanvasRecording recording,
  ) async {
    final List<CustomPainter> fresh = MPBaseLayersPaintersAux(
      th2FileEditController: controller,
    ).painters(ideBridgeController: null, onImageLoading: (_, _) {});

    final List<CustomPainter> all = <CustomPainter>[
      ...controller
          .baseLayersRecordingAux
          .imagesAndInactiveScrapsRecording
          .painters,
      ...recording.painters,
    ];

    expect(all, hasLength(fresh.length));

    final Uint8List drawn = await pixels(controller, all);

    expect(drawn.any((int value) => value != 0), isTrue);
    expect(drawn, await pixels(controller, fresh));
  }

  int keptCount(MPCanvasRecording before, MPCanvasRecording after) {
    final Set<CustomPainter> old = Set<CustomPainter>.identity()
      ..addAll(before.painters);

    return after.painters.where(old.contains).length;
  }

  List<THElement> selectable(TH2FileEditController controller) => <THElement>[
    ...controller.th2File.getPoints().where(controller.isFromActiveScrap),
    ...controller.th2File.getLines(),
    ...controller.th2File.getAreas(),
  ];

  test('selecting each element after another keeps the painters of the '
      'others, and draws the same as from nothing', () async {
    final TH2FileEditController controller = await openDrawing();
    final MPCanvasRecording Function() current = observe(controller);
    final int all = current().painters.length;

    for (final THElement element in selectable(controller)) {
      MPCanvasRecording before = current();

      controller.selectionController.setSelectedElements(<THElement>[
        element,
      ], setState: true);
      expect(current(), isNot(same(before)));
      expect(keptCount(before, current()), greaterThanOrEqualTo(all - 3));
      await expectUpToDate(controller, current());

      before = current();
      controller.selectionController.deselectAllElements();
      expect(current().painters, hasLength(all));
      expect(keptCount(before, current()), greaterThanOrEqualTo(all - 2));
      expect(keptCount(before, current()), lessThan(all));
      await expectUpToDate(controller, current());
    }
  });

  test('a zoom, a redraw, another active scrap or a setting builds all the '
      'painters again, also with a selection change', () async {
    final TH2FileEditController controller = await openDrawing();
    final MPCanvasRecording Function() current = observe(controller);
    final THElement wall = controller.th2File.getLines().first;
    const MPSettingID settingID = MPSettingID.TH2Edit_ShowLinePoints;
    final bool oldSetting = mpLocator.mpSettingsController.getBoolWithDefault(
      settingID,
    );

    addTearDown(
      () => mpLocator.mpSettingsController.setBool(settingID, oldSetting),
    );

    final List<(String, void Function())> changes = <(String, void Function())>[
      ('zoom', () => controller.setCanvasScale(3.0)),
      ('redraw', controller.triggerNonSelectedElementsRedraw),
      (
        'setting',
        () {
          /// As the settings page does.
          mpLocator.mpSettingsController.setBool(settingID, !oldSetting);
          mpLocator.mpGeneralController.triggerAllOpenTH2FilesRedraw();
        },
      ),
      (
        'active scrap',
        () => controller.setActiveScrap(controller.th2File.mpIDByTHID('s2')!),
      ),
    ];

    for (final (String name, void Function() change) in changes) {
      /// Kept painters, before the change.
      controller.selectionController.setSelectedElements(<THElement>[wall]);
      controller.selectionController.deselectAllElements();

      final MPCanvasRecording before = current();

      mobx.runInAction(() {
        change();
        controller.selectionController.setSelectedElements(<THElement>[wall]);
      });
      expect(keptCount(before, current()), 0, reason: name);
      await expectUpToDate(controller, current());
      controller.selectionController.deselectAllElements();
    }
  });

  test('a command that asks for no redraw is seen at the next selection '
      'change', () async {
    final TH2FileEditController controller = await openDrawing();
    final MPCanvasRecording Function() current = observe(controller);
    final MPCanvasRecording before = current();

    controller.bumpModelRevision();
    expect(current(), same(before));

    controller.selectionController.setSelectedElements(<THElement>[
      controller.th2File.getLines().first,
    ]);
    expect(keptCount(before, current()), 0);
  });

  testWidgets('several changes before a frame prepare the drawing once', (
    WidgetTester tester,
  ) async {
    final TH2FileEditController controller = (await tester.runAsync(
      openDrawing,
    ))!;

    await tester.pumpWidget(
      MaterialApp(home: MPBaseLayersWidget(th2FileEditController: controller)),
    );

    final int before = controller.baseLayersRecordingAux.debugRecordingsCount;

    controller.triggerNonSelectedElementsRedraw();
    controller.selectionController.setSelectedElements(<THElement>[
      controller.th2File.getLines().first,
    ], setState: true);
    controller.triggerAllElementsRedraw();
    await tester.pump();

    expect(controller.baseLayersRecordingAux.debugRecordingsCount, before + 1);
  });
}
