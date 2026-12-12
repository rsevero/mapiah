// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'th2_file_tabs_page_test_aux.dart';
import 'th_test_aux.dart';

class _FakePathProviderPlatform extends PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async {
    return '/tmp';
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = _FakePathProviderPlatform();

  final MPLocator mpLocator = MPLocator();

  /// The top right buttons of each row, from left to right, by the end of
  /// their hero tags.
  const List<String> firstRowHeroTagEnds = <String>[
    '_search_select',
    '_remove',
    '_undo',
    '_redo',
  ];
  const List<String> secondRowHeroTagEnds = <String>[
    '_text_mode',
    '_toggle_loupe',
    '_toggle_direction_ticks',
    '_snap',
    '_default_options',
  ];

  Rect buttonRect(WidgetTester tester, String heroTagEnd) {
    final Finder finder = find.byWidgetPredicate(
      (Widget widget) =>
          (widget is FloatingActionButton) &&
          (widget.heroTag is String) &&
          (widget.heroTag as String).endsWith(heroTagEnd),
    );

    expect(finder, findsOneWidget, reason: 'Button $heroTagEnd');

    return tester.getRect(finder);
  }

  void expectSingleRowInOrder(WidgetTester tester, List<String> heroTagEnds) {
    final List<Rect> rects = heroTagEnds
        .map((String heroTagEnd) => buttonRect(tester, heroTagEnd))
        .toList();

    for (int i = 1; i < rects.length; i++) {
      expect(
        rects[i].center.dy,
        rects.first.center.dy,
        reason: '${heroTagEnds[i]} is on the same row as ${heroTagEnds[0]}',
      );
      expect(
        rects[i].left,
        greaterThan(rects[i - 1].right),
        reason: '${heroTagEnds[i]} is right of ${heroTagEnds[i - 1]}',
      );
    }
  }

  group('UI: top right buttons in two rows', () {
    setUp(() {
      mpLocator.appLocalizations = AppLocalizationsEn();
      mpLocator.mpGeneralController.reset();
    });

    testWidgets(
      'text, loupe, direction ticks, snap and default options are on a second row',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1280, 720);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final String testFilename = THTestAux.testPath(
          '2025-10-07-002-point.th2',
        );
        final TH2FileEditController th2Controller = mpLocator
            .mpGeneralController
            .getTH2FileEditController(filename: testFilename);

        await tester.runAsync(() async {
          await th2Controller.load();
        });

        await tester.pumpWidget(
          buildTH2FileTabsPageTestApp(th2FileEditController: th2Controller),
        );
        await tester.pumpAndSettle();

        expectSingleRowInOrder(tester, firstRowHeroTagEnds);
        expectSingleRowInOrder(tester, secondRowHeroTagEnds);

        final Rect firstRowLast = buttonRect(tester, firstRowHeroTagEnds.last);
        final Rect secondRowLast = buttonRect(
          tester,
          secondRowHeroTagEnds.last,
        );

        expect(secondRowLast.top, greaterThan(firstRowLast.bottom));
        expect(secondRowLast.right, firstRowLast.right);
      },
    );
  });
}
