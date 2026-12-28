// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_settings_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/mp_th2_edit_visualization_method.dart';
import 'package:mapiah/src/elements/types/th_area_type.dart';
import 'package:mapiah/src/elements/types/th_line_type.dart';
import 'package:mapiah/src/elements/types/th_point_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/painters/helpers/mp_base_layers_painters_aux.dart';
import 'package:mapiah/src/painters/types/mp_cullable_painter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

/// The side of the image each element is drawn into, and how much of the
/// canvas, in logical pixels, each of its pixels shows.
const int _imageSize = 400;
const double _logicalPixelsPerImagePixel = 20.0;

/// Symbols so large that the margin of 256 pixels doesn't hide a wrong reach.
const double _symbolUnit = 600.0;

/// Nothing is drawn outside the area that each element says it covers, for
/// every type in every symbol set: `THElementsPainter` only draws again what
/// is in that area when an element changes.
void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();
  const List<MPSettingID> unitSettings = <MPSettingID>[
    MPSettingID.TH2Edit_PointSymbolUnit,
    MPSettingID.TH2Edit_LineSymbolUnit,
    MPSettingID.TH2Edit_AreaSymbolUnit,
  ];

  setUp(() {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
  });

  tearDown(() {
    final MPSettingsController settings = mpLocator.mpSettingsController;

    settings.resetEnum(MPSettingID.TH2Edit_VisualizationMethod);
    for (final MPSettingID id in unitSettings) {
      settings.setDouble(id, settings.getDefaultDouble(id));
    }
  });

  Future<TH2FileEditController> open(
    String elements, {
    double canvasScale = 1.0,
    String scrapOptions = '',
  }) async {
    final TH2FileEditController controller = mpLocator.mpGeneralController
        .getTH2FileEditController(
          filename: p.join(Directory.systemTemp.path, 'mapiah-t4261.th2'),
          fileBytes: Uint8List.fromList(
            utf8.encode(
              'encoding utf-8\nscrap s1$scrapOptions\n$elements\nendscrap\n',
            ),
          ),
          forceNewController: true,
        );

    await controller.load();
    expect(controller.isBroken, isFalse);
    controller.devicePixelRatio = 1.0;
    controller.updateScreenSize(const Size(400, 300));
    controller.setCanvasScale(canvasScale);
    controller.centerCanvasOn(Offset.zero);
    controller.setActiveScrap(controller.th2File.mpIDByTHID('s1')!);

    return controller;
  }

  /// How many pixels each of the painters draws outside its area, for those
  /// that do. Expects each to draw something in the image.
  Future<List<String>> pixelsOutside(TH2FileEditController controller) async {
    final double canvasScale = controller.canvasScale;
    final double canvasUnitsPerPixel =
        _logicalPixelsPerImagePixel / canvasScale;
    final double margin = mpCanvasCullingElementMarginOnScreen / canvasScale;
    final List<String> failures = <String>[];
    final List<CustomPainter> painters = MPBaseLayersPaintersAux(
      th2FileEditController: controller,
    ).painters(ideBridgeController: null, onImageLoading: (_, _) {});

    for (int index = 0; index < painters.length; index++) {
      final CustomPainter painter = painters[index];
      final ui.PictureRecorder recorder = ui.PictureRecorder();
      final Canvas canvas = Canvas(recorder);

      canvas.translate(_imageSize / 2, _imageSize / 2);
      canvas.scale(1 / canvasUnitsPerPixel, -1 / canvasUnitsPerPixel);
      painter.paint(canvas, const Size(400, 300));

      final ui.Picture picture = recorder.endRecording();
      final ui.Image image = picture.toImageSync(_imageSize, _imageSize);
      final Uint32List pixels = (await image.toByteData())!.buffer
          .asUint32List();

      image.dispose();
      picture.dispose();

      /// One pixel more, which the edge may only partly cover.
      final Rect area = (painter as MPElementPainter).cullBounds.inflate(
        margin + canvasUnitsPerPixel,
      );
      int outside = 0;

      for (int i = 0; i < pixels.length; i++) {
        if (pixels[i] == 0) {
          continue;
        }

        final Offset position = Offset(
          ((i % _imageSize) + 0.5 - (_imageSize / 2)) * canvasUnitsPerPixel,
          ((_imageSize / 2) - (i ~/ _imageSize) - 0.5) * canvasUnitsPerPixel,
        );

        if (!area.contains(position)) {
          outside++;
        }
      }

      if (outside > 0) {
        failures.add('painter $index: $outside pixels outside $area');
      }
    }

    return failures;
  }

  const String linePoints =
      '    -300 -200\n    -100 150 100 -250 200 100\n    300 200\n';

  final Map<String, String> drawings = <String, String>{
    'points': <String>[
      for (final THPointType type in THPointType.values)
        if (type != THPointType.unknown)
          '  point 0 0 ${type.toFileString()} -orientation 30',
    ].join('\n'),
    'lines': <String>[
      for (final THLineType type in THLineType.values)
        if (type != THLineType.unknown)
          '  line ${type.toFileString()}\n$linePoints  endline',
    ].join('\n'),
    'areas': <String>[
      for (final THAreaType type in THAreaType.values)
        if (type != THAreaType.unknown)
          '  line border -id b${type.index} -close on\n    -300 -200\n'
              '    300 -200\n    0 300\n    -300 -200\n  endline\n'
              '  area ${type.toFileString()}\n    b${type.index}\n  endarea',
    ].join('\n'),
  };

  for (final MapEntry<String, String> drawing in drawings.entries) {
    test('${drawing.key} of every type, in every symbol set, draw nothing '
        'outside their area', () async {
      final MPSettingsController settings = mpLocator.mpSettingsController;

      for (final MPSettingID id in unitSettings) {
        settings.setDouble(id, _symbolUnit);
      }
      for (final MPTH2EditVisualizationMethod method
          in MPTH2EditVisualizationMethod.values) {
        settings.setEnum(MPSettingID.TH2Edit_VisualizationMethod, method);

        final TH2FileEditController controller = await open(drawing.value);

        expect(
          await pixelsOutside(controller),
          isEmpty,
          reason: '${drawing.key}, ${method.name}',
        );
      }
    });
  }

  test('labels draw nothing outside their area, however long their text is, '
      'in every alignment and size', () async {
    mpLocator.mpSettingsController.setEnum(
      MPSettingID.TH2Edit_VisualizationMethod,
      MPTH2EditVisualizationMethod.therionUIS,
    );

    const String longText =
        'A label with a text much longer than the usual margin of the drawing';
    final String labels = <String>[
      for (final String align in <String>[
        'center',
        'top',
        'bottom',
        'left',
        'right',
        'top-left',
        'top-right',
        'bottom-left',
        'bottom-right',
      ])
        for (final String size in <String>['xs', 'm', 'xl'])
          for (final String text in <String>[
            'a',
            longText,
            'one<br>two<br>$longText<br>four<br>five',
          ])
            '  point 0 0 label -text "$text" -align $align -scale $size',
      '  point 0 0 passage-height -value [+123456 -7]',
      '  point 0 0 passage-height -value 12345678',
    ].join('\n');
    final TH2FileEditController controller = await open(labels);

    expect(await pixelsOutside(controller), isEmpty);

    /// The area follows the text.
    final List<MPElementPainter> painters =
        MPBaseLayersPaintersAux(th2FileEditController: controller)
            .painters(ideBridgeController: null, onImageLoading: (_, _) {})
            .cast<MPElementPainter>();
    final Iterable<double> widths = painters.map(
      (MPElementPainter painter) => painter.cullBounds.width,
    );

    expect(widths.any((double width) => width < 100), isTrue);
    expect(widths.any((double width) => width > 1000), isTrue);
  });

  test('a handrail, drawn as long as a real distance, draws nothing outside '
      'its area', () async {
    mpLocator.mpSettingsController.setEnum(
      MPSettingID.TH2Edit_VisualizationMethod,
      MPTH2EditVisualizationMethod.therionSKBB,
    );

    final TH2FileEditController controller = await open(
      '  point 0 0 handrail',
      scrapOptions: ' -scale [0 0 1000 0 0 0 1 0 m]',
    );

    expect(await pixelsOutside(controller), isEmpty);
  });
}
