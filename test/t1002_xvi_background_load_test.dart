// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_user_interaction_controller.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/xvi/xvi_file.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/xvi_file_parser.dart';

import 'th_test_aux.dart';

const String _xviPath =
    './xvi/2026-04-23-001-xvi-station_name_with_underscore_and_accent.xvi';

Future<TH2FileEditController> _parseController({
  required String th2Filename,
  String xviPath = _xviPath,
}) async {
  final String filename = THTestAux.testPath(th2Filename);
  final String th2Content =
      '''
encoding utf-8
##XTHERION## xth_me_image_insert {0 1 1.0} {0 0} "$xviPath" 0 {}
scrap first_scrap
  point 10 20 station -name TherionA
endscrap
''';
  final TH2FileParser parser = TH2FileParser();
  final Uint8List fileBytes = utf8.encode(th2Content);

  mpLocator.mpGeneralController.reset();

  final (TH2File _, bool isSuccessful, List<String> errors) = await parser
      .parse(filename, fileBytes: fileBytes, forceNewController: true);

  expect(isSuccessful, isTrue, reason: 'Parser errors: $errors');

  final TH2FileEditController controller = mpLocator.mpGeneralController
      .getTH2FileEditController(filename: filename);

  controller.updateScreenSize(const Size(1280.0, 720.0));

  return controller;
}

MPRuntimeXVIImageInsertConfigMixin _xviImage(TH2FileEditController controller) {
  return controller.th2File.getImages().single.asXVIImage!;
}

void main() {
  THTestAux.ensureTestEnvironment();

  setUp(() {
    mpLocator.appLocalizations = AppLocalizationsEn();
  });

  group('XVIFileParser.parseInBackground', () {
    test('reads the same file as parse', () async {
      final String path = THTestAux.testPath(
        'xvi/2025-07-10-005-xvi-complete_file.xvi',
      );
      final (XVIFile? expected, bool _, List<String> _) = XVIFileParser().parse(
        path,
      );
      final (XVIFile? xviFile, bool isSuccessful, List<String> errors) =
          await XVIFileParser.parseInBackground(path);

      expect(isSuccessful, isTrue, reason: 'Errors: $errors');
      expect(xviFile, expected);
    });

    test('reads the bytes it is given', () async {
      final (
        XVIFile? xviFile,
        bool isSuccessful,
        List<String> _,
      ) = await XVIFileParser.parseInBackground(
        'picked.xvi',
        fileBytes: utf8.encode('set XVIgrids {1.0 m}\n'),
      );

      expect(isSuccessful, isTrue);
      expect(xviFile!.gridSizeLength, 1.0);
    });

    test('reports a missing file', () async {
      final (XVIFile? xviFile, bool isSuccessful, List<String> errors) =
          await XVIFileParser.parseInBackground('/no/such/file.xvi');

      expect(isSuccessful, isFalse);
      expect(xviFile, isNull);
      expect(errors, isNotEmpty);
    });
  });

  group('XVI image background load', () {
    test('getXVIFile returns null until the background load ends', () async {
      final TH2FileEditController controller = await _parseController(
        th2Filename: 'mapiah_xvi_background_load_get.th2',
      );
      final MPRuntimeXVIImageInsertConfigMixin image = _xviImage(controller);

      expect(image.getXVIFile(controller), isNull);

      final XVIFile? loadedXVIFile = await image.loadXVIFile(controller);

      expect(loadedXVIFile, isNotNull);
      expect(identical(image.getXVIFile(controller), loadedXVIFile), isTrue);
      expect(loadedXVIFile!.stations.single.name, '3R9_nó_agua');
    });

    test('starts a single load however often it is asked for', () async {
      final TH2FileEditController controller = await _parseController(
        th2Filename: 'mapiah_xvi_background_load_single.th2',
      );
      final MPRuntimeXVIImageInsertConfigMixin image = _xviImage(controller);

      image.getXVIFile(controller);

      final Future<XVIFile?> firstLoad = image.loadXVIFile(controller);
      final Future<XVIFile?> secondLoad = image.loadXVIFile(controller);

      expect(identical(firstLoad, secondLoad), isTrue);
      expect(identical(await firstLoad, await secondLoad), isTrue);
    });

    test('the loaded file updates bounds, stations and redraws', () async {
      final TH2FileEditController controller = await _parseController(
        th2Filename: 'mapiah_xvi_background_load_updates.th2',
      );
      final MPRuntimeXVIImageInsertConfigMixin image = _xviImage(controller);
      final TH2FileEditUserInteractionController userInteractionController =
          controller.userInteractionController;

      expect(image.getBoundingBox(controller), isNull);
      expect(
        userInteractionController.getXVIStationPointNameCoordinateCache(),
        isEmpty,
      );

      final int redrawTriggerBefore = controller.redrawTriggerImages;

      await image.loadXVIFile(controller);

      expect(image.getBoundingBox(controller), isNotNull);
      expect(controller.redrawTriggerImages, isNot(redrawTriggerBefore));
      expect(
        userInteractionController.getXVIStationPointNameCoordinateCache().map(
          (MPStationPointNameCoordinateRecord record) => record.name,
        ),
        contains('3R9_nó_agua'),
      );
    });

    test('a copy made during the load gets the same file', () async {
      final TH2FileEditController controller = await _parseController(
        th2Filename: 'mapiah_xvi_background_load_copy.th2',
      );
      final MPRuntimeXVIImageInsertConfigMixin image = _xviImage(controller);

      image.getXVIFile(controller);

      final MPRuntimeXVIImageInsertConfigMixin copy = image
          .copyWithImageInsertConfigBase()
          .asXVIImage!;

      image.copyRuntimeImageCacheTo(
        targetImage: copy,
        th2FileEditController: controller,
      );

      final XVIFile? imageXVIFile = await image.loadXVIFile(controller);
      final XVIFile? copyXVIFile = await copy.loadXVIFile(controller);

      expect(imageXVIFile, isNotNull);
      expect(identical(copyXVIFile, imageXVIFile), isTrue);
    });

    test('a file that fails to load is not loaded again', () async {
      final TH2FileEditController controller = await _parseController(
        th2Filename: 'mapiah_xvi_background_load_missing.th2',
        xviPath: './xvi/no_such_file.xvi',
      );
      final MPRuntimeXVIImageInsertConfigMixin image = _xviImage(controller);
      final Future<XVIFile?> firstLoad = image.loadXVIFile(controller);

      expect(await firstLoad, isNull);
      expect(image.getXVIFile(controller), isNull);
      expect(identical(image.loadXVIFile(controller), firstLoad), isTrue);
    });

    test('loadXVIFiles loads every XVI image of the file', () async {
      final TH2FileEditController controller = await _parseController(
        th2Filename: 'mapiah_xvi_background_load_all.th2',
      );

      await controller.loadXVIFiles();

      expect(_xviImage(controller).getXVIFile(controller), isNotNull);
    });
  });
}
