// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th2_hierarchy_aux.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/painters/th_point_painter.dart';
import 'package:mapiah/src/widgets/mp_non_selected_elements_widget.dart';
import 'package:mapiah/src/widgets/mp_non_selected_scraps_widget.dart';
import 'package:material_ui/material_ui.dart';

import 'th_test_aux.dart';

/// Issue #47: Therion draws the first element of a scrap last, on top of the
/// following ones. Mapiah's canvas, new scraps and pasted or duplicated
/// elements follow that rule.
const String _fixture =
    'encoding utf-8\n'
    'scrap s1 -projection plan\n'
    '  point 1 1 station -id p1 -name 1\n'
    '  line border -id b1 -close on\n'
    '    0 0\n'
    '    10 0\n'
    '    10 10\n'
    '    0 0\n'
    '  endline\n'
    '  area water -id a1\n'
    '    b1\n'
    '  endarea\n'
    '  point 7 7 station -id p3 -name 3\n'
    'endscrap\n'
    '# between scraps\n'
    'scrap s2 -projection plan\n'
    '  point 5 5 station -id p2 -name 2\n'
    '  point 6 6 station -id p4 -name 4\n'
    'endscrap\n'
    '# trailing comment\n';

void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();

  late TH2FileEditController controller;

  TH2File th2File() => controller.th2File;

  int id(String thID) => th2File().mpIDByTHID(thID)!;

  THScrap scrap(String thID) => th2File().elementByMPID(id(thID)) as THScrap;

  /// Describes a child list with thIDs or element type names.
  List<String> describe(List<int> childrenMPIDs) {
    return childrenMPIDs.map((int childMPID) {
      final THElement element = th2File().elementByMPID(childMPID);

      if (element is THScrap) {
        return element.thID;
      }

      if (th2File().hasTHIDByElement(element)) {
        return th2File().thidByMPID(childMPID);
      }

      return element.elementType.name;
    }).toList();
  }

  List<String> childrenOf(String scrapTHID) =>
      describe(scrap(scrapTHID).childrenMPIDs);

  List<String> fileChildren() => describe(th2File().childrenMPIDs);

  Future<void> load() async {
    mpLocator.mpGeneralController.reset();
    controller = mpLocator.mpGeneralController.getTH2FileEditController(
      filename: '/tmp/mapiah-t4001.th2',
      fileBytes: Uint8List.fromList(utf8.encode(_fixture)),
    );
    await controller.load();
    expect(controller.isBroken, isFalse);
  }

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    await mpLocator.mpSettingsController.initialized;
    await load();
  });

  /// Positions of the point painters, in painting order.
  List<Offset> pointPainterPositions(List<CustomPainter> painters) => painters
      .whereType<THPointPainter>()
      .map((THPointPainter painter) => painter.position)
      .toList();

  group('canvas paint order', () {
    test('the active scrap paints its first element last', () {
      final List<CustomPainter> painters = <CustomPainter>[];

      MPNonSelectedElementsWidget(
        key: const ValueKey('t4001'),
        th2FileEditController: controller,
      ).addChildrenPainters(
        parent: scrap('s1'),
        painters: painters,
        isFromActiveScrap: false,
        showDirectionTicks: false,
      );

      expect(pointPainterPositions(painters), const <Offset>[
        Offset(7, 7),
        Offset(1, 1),
      ]);
      expect(painters.last, isA<THPointPainter>());
    });

    test('inactive scraps are painted from the last one to the first one', () {
      controller.setActiveScrap(id('s2'));

      final List<CustomPainter> painters = <CustomPainter>[];

      MPNonSelectedScrapsWidget(
        key: const ValueKey('t4001'),
        th2FileEditController: controller,
      ).addChildrenPainters(
        parent: th2File(),
        painters: painters,
        isFromActiveScrap: false,
      );

      /// Only s1 is inactive: its first point is painted last.
      expect(pointPainterPositions(painters), const <Offset>[
        Offset(7, 7),
        Offset(1, 1),
      ]);

      controller.setActiveScrap(id('s1'));
      painters.clear();

      MPNonSelectedScrapsWidget(
        key: const ValueKey('t4001'),
        th2FileEditController: controller,
      ).addChildrenPainters(
        parent: th2File(),
        painters: painters,
        isFromActiveScrap: false,
      );

      expect(pointPainterPositions(painters), const <Offset>[
        Offset(6, 6),
        Offset(5, 5),
      ]);
    });
  });

  group('new scrap position', () {
    test('right after the active scrap, or after the last scrap', () {
      expect(
        TH2HierarchyAux.newScrapPositionInFile(th2File(), id('s1')),
        th2File().childrenMPIDs.indexOf(id('s1')) + 1,
      );
      expect(
        TH2HierarchyAux.newScrapPositionInFile(th2File(), id('s2')),
        th2File().childrenMPIDs.indexOf(id('s2')) + 1,
      );
      expect(
        TH2HierarchyAux.newScrapPositionInFile(th2File(), 0),
        th2File().childrenMPIDs.indexOf(id('s2')) + 1,
      );
    });

    test('Add scrap inserts the scrap right after the active scrap', () {
      controller.setActiveScrap(id('s1'));

      final List<int> before = List<int>.of(th2File().childrenMPIDs);

      controller.elementEditController.createScrap(thID: 'new');

      final List<String> children = fileChildren();

      expect(children.indexOf('new'), children.indexOf('s1') + 1);
      expect(children.indexOf('new'), lessThan(children.indexOf('comment')));
      expect(children.where((String c) => c == 'comment').length, 2);
      expect(children.last, 'comment');

      controller.undo();

      expect(th2File().childrenMPIDs, before);
    });

    test('with the last scrap active, the new scrap goes after it', () {
      controller.setActiveScrap(id('s2'));
      controller.elementEditController.createScrap(thID: 'new');

      final List<String> children = fileChildren();

      expect(children.indexOf('new'), children.indexOf('s2') + 1);
      expect(children.last, 'comment');
    });
  });

  group('paste and duplicate position', () {
    test('duplicated elements go to the start, in clipboard order', () {
      controller.setActiveScrap(id('s1'));

      final List<int> before = List<int>.of(scrap('s1').childrenMPIDs);

      controller.selectionController.setSelectedElements(<THElement>[
        th2File().elementByMPID(id('p3')),
        th2File().elementByMPID(id('p1')),
      ]);

      final List<int> pastedMPIDs = controller.copyPasteController
          .duplicateSelectedElements();

      expect(pastedMPIDs.length, 2);
      expect(scrap('s1').childrenMPIDs.take(2).toList(), pastedMPIDs);
      expect(
        (th2File().elementByMPID(
          pastedMPIDs[0],
        ) as THPoint).position.coordinates,
        const Offset(7, 7),
      );
      expect(
        (th2File().elementByMPID(
          pastedMPIDs[1],
        ) as THPoint).position.coordinates,
        const Offset(1, 1),
      );
      expect(childrenOf('s1').sublist(2), <String>[
        'p1',
        'b1',
        'a1',
        'p3',
        'endscrap',
      ]);

      controller.undo();

      expect(scrap('s1').childrenMPIDs, before);
    });

    test(
      'a duplicated area goes on top of the original with its border line',
      () {
        controller.setActiveScrap(id('s1'));
        controller.selectionController.setSelectedElements(<THElement>[
          th2File().elementByMPID(id('a1')),
        ]);

        final List<int> pastedMPIDs = controller.copyPasteController
            .duplicateSelectedElements();
        final List<int> children = scrap('s1').childrenMPIDs;

        /// Duplicates go right before the selected element, which is the
        /// insertion anchor (docs/plans/2026-11-30-xtherion-insertion-position.md).
        expect(pastedMPIDs.length, 2);
        expect(children.sublist(2, 4), pastedMPIDs);
        expect(th2File().elementByMPID(pastedMPIDs[0]), isA<THLine>());
        expect(th2File().elementByMPID(pastedMPIDs[1]), isA<THArea>());
        expect(children.take(2).toList(), <int>[id('p1'), id('b1')]);
        expect(children.sublist(4), <int>[id('a1'), id('p3'), children.last]);
      },
    );

    test('a pasted scrap goes right after the active scrap', () {
      controller.setActiveScrap(id('s1'));
      controller.copyPasteController.copyScrap(id('s2'));

      final List<int> pastedMPIDs = controller.copyPasteController
          .pasteElements();

      expect(pastedMPIDs.length, 1);

      final List<int> fileChildrenMPIDs = th2File().childrenMPIDs;

      expect(
        fileChildrenMPIDs.indexOf(pastedMPIDs.first),
        fileChildrenMPIDs.indexOf(id('s1')) + 1,
      );
      expect(fileChildren().last, 'comment');
    });
  });
}
