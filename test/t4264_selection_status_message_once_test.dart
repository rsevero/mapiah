// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

const int _pointsCount = 40;

/// Counts how many times the message with the selected elements is built.
class _CountingLocalizations extends AppLocalizationsEn {
  int messagesCount = 0;

  @override
  String mpNonEmptySelectionStateAreasLinesAndPointsStatusBarMessage(
    Object pointsAmount,
    Object linesAmount,
    Object areaAmount,
  ) {
    messagesCount++;

    return super.mpNonEmptySelectionStateAreasLinesAndPointsStatusBarMessage(
      pointsAmount,
      linesAmount,
      areaAmount,
    );
  }
}

void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  /// Counting the selected elements for each one that is added takes a time
  /// that grows with the square of their number.
  test('a change of the whole selection counts it a fixed number of times, '
      'also with elements already selected', () async {
    final MPLocator mpLocator = MPLocator();
    final _CountingLocalizations localizations = _CountingLocalizations();

    mpLocator.appLocalizations = localizations;
    addTearDown(() => mpLocator.appLocalizations = AppLocalizationsEn());
    mpLocator.mpGeneralController.reset();

    final TH2FileEditController controller = mpLocator.mpGeneralController
        .getTH2FileEditController(
          filename: p.join(Directory.systemTemp.path, 'mapiah-t4264.th2'),
          fileBytes: Uint8List.fromList(
            utf8.encode(
              <String>[
                'encoding utf-8',
                'scrap s1',
                for (int i = 0; i < _pointsCount; i++)
                  '  point ${i * 10} 0 station',
                'endscrap',
                '',
              ].join('\n'),
            ),
          ),
        );

    await controller.load();
    controller.setActiveScrap(controller.th2File.mpIDByTHID('s1')!);

    final List<THPoint> points = controller.th2File.getPoints().toList();
    final List<THPoint> firstHalf = points.sublist(0, _pointsCount ~/ 2);
    final List<THPoint> secondHalf = points.sublist(_pointsCount ~/ 2);

    int messagesOf(void Function() change) {
      final int before = localizations.messagesCount;

      change();

      return localizations.messagesCount - before;
    }

    controller.selectionController.setSelectedElements(
      firstHalf,
      setState: true,
    );
    expect(
      messagesOf(
        () => controller.selectionController.setSelectedElements(
          secondHalf,
          setState: true,
        ),
      ),
      inInclusiveRange(1, 3),
    );
    expect(
      controller.selectionController.mpSelectedElementsLogical.keys,
      unorderedEquals(secondHalf.map((THPoint point) => point.mpID)),
    );
    expect(controller.statusBarMessage, contains('${secondHalf.length} point'));

    expect(
      messagesOf(controller.selectionController.selectAllElements),
      inInclusiveRange(1, 3),
    );
    expect(controller.statusBarMessage, contains('$_pointsCount point'));
  });
}
