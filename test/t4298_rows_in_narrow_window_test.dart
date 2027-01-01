// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_ide_bridge_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_fr.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_pt.dart';
import 'package:mapiah/src/pages/mp_settings_page.dart';
import 'package:mapiah/src/pages/th2_file_properties_page.dart';
import 'package:mapiah/src/widgets/mp_dialog_buttons_widget.dart';
import 'package:mapiah/src/widgets/mp_search_select_dialog_widget.dart';
import 'package:mapiah/src/widgets/th2_file_edit_bottom_status_bar_widget.dart';
import 'package:material_ui/material_ui.dart';

import 'mp_test_font_aux.dart';
import 'th_test_aux.dart';

class _LinkedIDEBridgeController extends MPIDEBridgeController {
  @override
  bool get isEnabled => true;

  @override
  bool get isConnected => true;

  @override
  String? get peerName => 'IntelliJ IDEA';
}

/// Rows that were wider than a narrow window, or than any with a large text.
/// A row that is too wide throws, which fails its test.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  /// The test font is much wider than a real one.
  late final bool hasFont;

  setUpAll(() async {
    hasFont = await MPTestFontAux.loadTestProportionalFont();
    await mpLocator.mpSettingsController.initialized;
  });

  tearDown(() {
    mpLocator.setIDEBridgeControllerForTesting(null);
    mpLocator.appLocalizations = AppLocalizationsEn();
    MPTextToUser.initialize();
  });

  late TH2FileEditController fileController;

  Future<void> pump(
    WidgetTester tester, {
    required Widget Function() build,
    required AppLocalizations texts,
    required double width,
    required double textScale,
  }) async {
    expect(hasFont, isTrue, reason: 'Roboto is in the Flutter SDK');
    mpLocator.appLocalizations = texts;
    MPTextToUser.initialize();
    fileController = mpLocator.mpGeneralController
        .getTH2FileEditControllerForNewFile(
          scrapTHID: 'scrap-rows',
          scrapOptions: const [],
          encoding: mpDefaultEncoding,
        );
    tester.view.physicalSize = Size(width, 3000);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(fontFamily: mpTestProportionalFontFamily),
        locale: Locale(texts.localeName),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: build(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Widget statusBar() {
    fileController.setMovingMousePosition(const Offset(12345.67, -12345.67));

    return Scaffold(
      bottomNavigationBar: TH2FileEditBottomStatusBarWidget(
        th2FileEditController: fileController,
      ),
    );
  }

  Widget searchDialog() => Scaffold(
    body: Padding(
      padding: const EdgeInsets.all(mpOverlayWindowPadding),
      child: MPSearchSelectDialogWidget(
        th2FileEditController: fileController,
        onPressedClose: () {},
      ),
    ),
  );

  Future<void> showSearchOptions(
    WidgetTester tester,
    AppLocalizations texts,
  ) async {
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    Finder tile(String label) => find.widgetWithText(CheckboxListTile, label);
    final Finder all = tile(texts.th2FileEditPageSearchSelectAll);

    if (tester.widget<CheckboxListTile>(all.first).value ?? false) {
      await tester.tap(all.first);
      await tester.pumpAndSettle();
    }
    await tester.tap(tile(texts.th2FileEditPageSearchSelectByOption).first);
    await tester.pumpAndSettle();
  }

  Finder optionStates() =>
      find.byWidgetPredicate((Widget widget) => widget is SegmentedButton);

  for (final AppLocalizations texts in <AppLocalizations>[
    AppLocalizationsEn(),
    AppLocalizationsFr(),
    AppLocalizationsPt(),
  ]) {
    for (final double textScale in <double>[1, 2]) {
      for (final double width in <double>[mpMinWindowSize.width, 800, 1280]) {
        final String variant =
            '(${texts.localeName}, ${(textScale * 100).round()} %, '
            '${width.round()} px)';

        testWidgets('the settings page fits $variant', (
          WidgetTester tester,
        ) async {
          await pump(
            tester,
            build: () => const MPSettingsPage(),
            texts: texts,
            width: width,
            textScale: textScale,
          );
          expect(tester.takeException(), isNull);
        });

        testWidgets('the file properties page fits $variant', (
          WidgetTester tester,
        ) async {
          await pump(
            tester,
            build: () =>
                TH2FilePropertiesPage(th2FileEditController: fileController),
            texts: texts,
            width: width,
            textScale: textScale,
          );
          expect(tester.takeException(), isNull);
        });

        for (final bool isLinked in <bool>[false, true]) {
          testWidgets('the status bar fits, ${isLinked ? 'with' : 'without'} '
              'an IDE $variant', (WidgetTester tester) async {
            if (isLinked) {
              mpLocator.setIDEBridgeControllerForTesting(
                _LinkedIDEBridgeController(),
              );
            }
            await pump(
              tester,
              build: statusBar,
              texts: texts,
              width: width,
              textScale: textScale,
            );
            expect(tester.takeException(), isNull);
            expect(find.byIcon(Icons.link), isLinked ? findsOne : findsNothing);
          });
        }

        testWidgets('the options of Search and select fit $variant', (
          WidgetTester tester,
        ) async {
          await pump(
            tester,
            build: searchDialog,
            texts: texts,
            width: width,
            textScale: textScale,
          );
          await showSearchOptions(tester, texts);
          expect(tester.takeException(), isNull);
          expect(optionStates(), findsWidgets);
          expect(
            tester.getRect(optionStates().first).right,
            lessThanOrEqualTo(width),
          );
        });
      }
    }
  }

  testWidgets('a wide window shows each row on one line, whole', (
    WidgetTester tester,
  ) async {
    final AppLocalizations texts = AppLocalizationsEn();

    await pump(
      tester,
      build: searchDialog,
      texts: texts,
      width: 1280,
      textScale: 1,
    );
    await showSearchOptions(tester, texts);

    final Finder row = find.ancestor(
      of: optionStates().first,
      matching: find.byType(Wrap),
    );
    final Rect name = tester.getRect(
      find.descendant(of: row.first, matching: find.byType(SizedBox)).first,
    );

    expect(tester.getRect(optionStates().first).left, name.right);

    mpLocator.setIDEBridgeControllerForTesting(_LinkedIDEBridgeController());
    await pump(
      tester,
      build: statusBar,
      texts: texts,
      width: 1280,
      textScale: 1,
    );

    for (final String text in <String>['12345', 'IntelliJ IDEA']) {
      final RenderBox box = tester.renderObject<RenderBox>(
        find.textContaining(text),
      );

      expect(
        box.size.width,
        greaterThanOrEqualTo(
          box.getMaxIntrinsicWidth(double.infinity).floorToDouble(),
        ),
        reason: text,
      );
    }
  });

  testWidgets('a button apart is at the left, or above where it has no room', (
    WidgetTester tester,
  ) async {
    Future<(Rect, Rect)> rectsIn(double width) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: MPDialogButtonsWidget(
                buttons: <MPDialogButton>[
                  MPDialogButton(
                    label: 'Apart',
                    onPressed: () {},
                    role: MPDialogButtonRole.apart,
                  ),
                  MPDialogButton(
                    label: 'Main',
                    onPressed: () {},
                    role: MPDialogButtonRole.main,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      return (
        tester.getRect(find.widgetWithText(TextButton, 'Apart')),
        tester.getRect(find.widgetWithText(TextButton, 'Main')),
      );
    }

    final (Rect apart, Rect main) = await rectsIn(600);

    expect(apart.left, 0);
    expect(main.right, 600);
    expect(main.center.dy, apart.center.dy);

    final (Rect apartAbove, Rect mainBelow) = await rectsIn(120);

    expect(mainBelow.top, greaterThanOrEqualTo(apartAbove.bottom));
  });
}
