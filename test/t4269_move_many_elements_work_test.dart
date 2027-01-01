// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th2_file_warning_aux.dart';
import 'package:mapiah/src/commands/factories/mp_command_factory.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_user_interaction_controller.dart';
import 'package:mapiah/src/elements/parts/th_position_part.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

const int _stationsCount = 50;
const int _linesCount = 50;

/// What releasing the mouse after dragging many elements does only once, or
/// only for what changed.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();
  late TH2FileEditController controller;

  setUp(() async {
    final StringBuffer content = StringBuffer('encoding utf-8\nscrap t4269\n');

    for (int i = 0; i < _stationsCount; i++) {
      /// In the reverse order of their names.
      content.write(
        '  point $i ${i * 2} station -name t4269_${_stationsCount - i + 100}\n',
      );
    }
    for (int i = 0; i < _linesCount; i++) {
      content.write(
        '  line wall\n    $i 4269\n    ${i + 20} 4270\n  endline\n',
      );
    }
    content.write('  line wall -Close on\n    0 1\n    7 8\n  endline\n');
    content.write('endscrap\n');

    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    controller = mpLocator.mpGeneralController.getTH2FileEditController(
      filename: p.join(Directory.systemTemp.path, 'mapiah-t4269.th2'),
      fileBytes: Uint8List.fromList(utf8.encode(content.toString())),
    );
    await controller.load();
    expect(controller.isBroken, isFalse);
    controller.updateScreenSize(const Size(800, 600));
    controller.setActiveScrap(controller.th2File.mpIDByTHID('t4269')!);
  });

  void moveStations(Offset delta) {
    final List<THPoint> stations = controller.th2File.getPoints().toList();

    controller.selectionController.setSelectedElements(
      stations,
      setState: true,
    );
    controller.execute(
      MPCommandFactory.moveElementsFromReferenceElementExactPosition(
        mpSelectedElements:
            controller.selectionController.mpSelectedElementsLogical.values,
        referenceElement: stations.first,
        referenceElementFinalPosition: THPositionPart(
          coordinates: stations.first.position.coordinates + delta,
          decimalPositions: 2,
        ),
      ),
    );
  }

  test(
    'the stations are sorted once after moving many, when they are read',
    () {
      final TH2FileEditUserInteractionController interaction =
          controller.userInteractionController;

      List<(String, Offset)> stations() => interaction
          .getTherionStationPointNameCoordinateCache()
          .map(
            (MPStationPointNameCoordinateRecord record) =>
                (record.name, record.coordinates),
          )
          .toList();

      final List<(String, Offset)> before = stations();
      final int sortsCount = interaction.debugTherionStationSortsCount;

      expect(before, hasLength(_stationsCount));
      moveStations(const Offset(30, 20));
      expect(interaction.debugTherionStationSortsCount, sortsCount);
      expect(stations(), <(String, Offset)>[
        for (final (String name, Offset position) in before)
          (name, position + const Offset(30, 20)),
      ]);
      expect(interaction.debugTherionStationSortsCount, sortsCount + 1);

      /// The ones under the pointer are found where they are now.
      final (String name, Offset position) = stations()[10];

      expect(
        interaction
            .getStationPointNameCoordinateCacheUnderScreenPosition(
              controller.offsetCanvasToScreen(position),
            )
            .map((MPStationPointNameCoordinateRecord record) => record.name),
        contains(name),
      );
      expect(interaction.debugTherionStationSortsCount, sortsCount + 1);

      controller.undo();
      expect(stations(), before);
    },
  );

  test('the warnings only check again the lines that changed', () {
    List<String> warnings() =>
        TH2FileWarningAux.warningsOf(controller.th2File)
            .map((TH2FileWarning warning) => warning.toString())
            .toList();

    final List<String> before = warnings();
    final int checksCount = TH2FileWarningAux.debugLineChecksMadeCount;

    expect(before, hasLength(1));
    expect(checksCount, greaterThan(_linesCount));
    expect(warnings(), before);
    moveStations(const Offset(3, 4));
    expect(warnings(), before);
    controller.undo();
    expect(warnings(), before);
    expect(TH2FileWarningAux.debugLineChecksMadeCount, checksCount);
  });
}
