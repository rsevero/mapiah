// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'th2_file_tabs_page_test_aux.dart';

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
  const ValueKey<String> zoomTextKey = ValueKey('mpZoomPercentageText');
  const ValueKey<String> zoomFieldKey = ValueKey('mpZoomPercentageTextField');

  group('UI: editable zoom percentage in the bottom status bar', () {
    setUp(() {
      mpLocator.appLocalizations = AppLocalizationsEn();
      MPTextToUser.initialize();
      mpLocator.mpGeneralController.reset();
    });

    Future<TH2FileEditController> pumpPage(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final String testFilename =
          './test/auxiliary/2026-02-17-001-slope_straight_line.th2';
      final TH2FileEditController th2Controller = mpLocator.mpGeneralController
          .getTH2FileEditController(filename: testFilename);

      await tester.runAsync(() async {
        await th2Controller.load();
      });

      await tester.pumpWidget(
        buildTH2FileTabsPageTestApp(th2FileEditController: th2Controller),
      );
      await tester.pump();
      th2Controller.setCanvasScale(1.0);
      await tester.pump();

      return th2Controller;
    }

    testWidgets('typing a percentage and pressing Enter sets the zoom', (
      tester,
    ) async {
      final TH2FileEditController th2Controller = await pumpPage(tester);

      expect(find.textContaining('100%'), findsOneWidget);

      await tester.tap(find.byKey(zoomTextKey));
      await tester.pumpAndSettle();

      expect(find.byKey(zoomFieldKey), findsOneWidget);

      await tester.enterText(find.byKey(zoomFieldKey), '250');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(th2Controller.canvasScale, closeTo(2.5, 1e-12));
      expect(find.byKey(zoomFieldKey), findsNothing);
      expect(find.textContaining('250%'), findsOneWidget);
    });

    testWidgets('the label shows the typed value without rounding to fives', (
      tester,
    ) async {
      final TH2FileEditController th2Controller = await pumpPage(tester);

      await tester.tap(find.byKey(zoomTextKey));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(zoomFieldKey), '123');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(th2Controller.canvasScale, closeTo(1.23, 1e-12));
      expect(find.textContaining('123%'), findsOneWidget);
    });

    for (final double scale in [0.005, 1.0, 12.345, 123.45]) {
      testWidgets('the field shows its whole text while editing ($scale)', (
        tester,
      ) async {
        final TH2FileEditController th2Controller = await pumpPage(tester);

        th2Controller.setCanvasScale(scale);
        await tester.pump();
        await tester.tap(find.byKey(zoomTextKey));
        await tester.pumpAndSettle();

        final RenderEditable renderEditable = tester
            .renderObject<RenderEditable>(
              find.descendant(
                of: find.byKey(zoomFieldKey),
                matching: find.byWidgetPredicate(
                  (Widget widget) =>
                      widget.runtimeType.toString() == '_Editable',
                ),
              ),
            );

        expect(renderEditable.text?.toPlainText(), isNotEmpty);
        expect(
          renderEditable.size.width,
          greaterThanOrEqualTo(
            renderEditable.getMaxIntrinsicWidth(double.infinity),
          ),
          reason: 'The typed text must not be cut horizontally.',
        );
        expect(
          renderEditable.size.height,
          greaterThanOrEqualTo(renderEditable.preferredLineHeight),
          reason: 'The typed text must not be cut vertically.',
        );
      });
    }

    testWidgets('Escape cancels the edit and keeps the zoom', (tester) async {
      final TH2FileEditController th2Controller = await pumpPage(tester);

      await tester.tap(find.byKey(zoomTextKey));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(zoomFieldKey), '300');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(th2Controller.canvasScale, closeTo(1.0, 1e-12));
      expect(find.byKey(zoomFieldKey), findsNothing);
    });

    testWidgets('an invalid value leaves the zoom unchanged', (tester) async {
      final TH2FileEditController th2Controller = await pumpPage(tester);

      await tester.tap(find.byKey(zoomTextKey));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(zoomFieldKey), 'abc');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(th2Controller.canvasScale, closeTo(1.0, 1e-12));
      expect(find.byKey(zoomFieldKey), findsNothing);
    });
  });
}
