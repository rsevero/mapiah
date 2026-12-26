// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/auxiliary/mp_command_option_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/mp_settings_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'th2_file_tabs_page_test_aux.dart';
import 'th_test_aux.dart';

class _FakePathProviderPlatform extends PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async {
    return '/tmp';
  }
}

/// The buttons that do what the B, V, Ctrl+H, Ctrl+Alt+Z and Ctrl+Alt+R
/// shortcuts do.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = _FakePathProviderPlatform();

  final MPLocator mpLocator = MPLocator();
  final AppLocalizationsEn loc = AppLocalizationsEn();

  // 1 station point, 2 lines (border + contour), 1 area in the first scrap.
  const String pointLineAreaFile =
      '2026-03-18-002-two_scraps_with_point_line_area.th2';
  // A single `line slope` with no options.
  const String slopeLineFile = '2026-02-17-001-slope_straight_line.th2';

  MPSettingsController settings() => mpLocator.mpSettingsController;

  void resetViewSettings() {
    settings().resetBool(MPSettingID.TH2Edit_ShowLoupe);
    settings().resetBool(
      MPSettingID.TH2Edit_ShowDirectionTicksOnNonSelectedLines,
    );
  }

  group('UI: option toggle, view and hide/show buttons', () {
    setUp(() async {
      THTestAux.ensureTestEnvironment();
      mpLocator.appLocalizations = AppLocalizationsEn();
      mpLocator.mpGeneralController.reset();
      await settings().initialized;
      resetViewSettings();
    });

    tearDown(resetViewSettings);

    Future<TH2FileEditController> pumpEditor(
      WidgetTester tester,
      String filename,
    ) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final TH2FileEditController th2Controller = mpLocator.mpGeneralController
          .getTH2FileEditController(filename: THTestAux.testPath(filename));

      await tester.runAsync(() async {
        await th2Controller.load();
      });

      await tester.pumpWidget(
        buildTH2FileTabsPageTestApp(th2FileEditController: th2Controller),
      );
      await tester.pumpAndSettle();

      th2Controller.zoomOneToOne();
      th2Controller.setActiveScrap(
        th2Controller.th2File.getScraps().first.mpID,
      );
      await tester.pumpAndSettle();

      return th2Controller;
    }

    testWidgets('border button toggles the border option on a slope line', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController th2Controller = await pumpEditor(
        tester,
        slopeLineFile,
      );
      final TH2File th2File = th2Controller.th2File;
      final int lineMPID = th2File.getLines().first.mpID;

      th2Controller.selectionController.setSelectedElements(<THElement>[
        th2File.lineByMPID(lineMPID),
      ], setState: true);
      await tester.pumpAndSettle();

      expect(
        MPCommandOptionAux.isSlopeBorderOn(th2File.lineByMPID(lineMPID)),
        isFalse,
      );

      await tester.tap(
        find.byTooltip(
          MPShortcut.toggleBorder.tooltip(
            loc.th2FileEditPageToggleSlopeBorderOption,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        MPCommandOptionAux.isSlopeBorderOn(th2File.lineByMPID(lineMPID)),
        isTrue,
      );

      await tester.tap(
        find.byTooltip(
          MPShortcut.toggleBorder.tooltip(
            loc.th2FileEditPageToggleSlopeBorderOption,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        MPCommandOptionAux.isSlopeBorderOn(th2File.lineByMPID(lineMPID)),
        isFalse,
      );
    });

    testWidgets('border and visibility buttons work in single line edit', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController th2Controller = await pumpEditor(
        tester,
        slopeLineFile,
      );
      final TH2File th2File = th2Controller.th2File;
      final int lineMPID = th2File.getLines().first.mpID;

      th2Controller.selectionController.setSelectedElements(<THElement>[
        th2File.lineByMPID(lineMPID),
      ]);
      th2Controller.stateController.setState(
        MPTH2FileEditStateType.editSingleLine,
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byTooltip(
          MPShortcut.toggleBorder.tooltip(
            loc.th2FileEditPageToggleSlopeBorderOption,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        MPCommandOptionAux.isSlopeBorderOn(th2File.lineByMPID(lineMPID)),
        isTrue,
      );

      await tester.tap(
        find.byTooltip(
          MPShortcut.toggleVisibility.tooltip(
            loc.th2FileEditPageToggleVisibilityOption,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        MPCommandOptionAux.isTHVisible(th2File.lineByMPID(lineMPID)),
        isFalse,
      );
    });

    testWidgets('visibility button toggles the visibility option', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController th2Controller = await pumpEditor(
        tester,
        pointLineAreaFile,
      );
      final TH2File th2File = th2Controller.th2File;
      final int pointMPID = th2File.getPoints().first.mpID;

      th2Controller.selectionController.setSelectedElements(<THElement>[
        th2File.pointByMPID(pointMPID),
      ], setState: true);
      await tester.pumpAndSettle();

      expect(
        MPCommandOptionAux.isTHVisible(th2File.pointByMPID(pointMPID)),
        isTrue,
      );

      await tester.tap(
        find.byTooltip(
          MPShortcut.toggleVisibility.tooltip(
            loc.th2FileEditPageToggleVisibilityOption,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        MPCommandOptionAux.isTHVisible(th2File.pointByMPID(pointMPID)),
        isFalse,
      );

      await tester.tap(
        find.byTooltip(
          MPShortcut.toggleVisibility.tooltip(
            loc.th2FileEditPageToggleVisibilityOption,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        MPCommandOptionAux.isTHVisible(th2File.pointByMPID(pointMPID)),
        isTrue,
      );
    });

    testWidgets('hide button hides the selection; show all brings it back', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController th2Controller = await pumpEditor(
        tester,
        pointLineAreaFile,
      );
      final TH2File th2File = th2Controller.th2File;
      final int pointMPID = th2File.getPoints().first.mpID;

      // Nothing hidden yet: the show all button is disabled.
      expect(th2Controller.isInSelectEmptySelectionState, isTrue);
      expect(
        tester
            .widget<FloatingActionButton>(
              find.ancestor(
                of: find.byTooltip(
                  MPShortcut.toggleHidden.tooltip(
                    loc.th2FileEditPageShowAllHiddenElements,
                  ),
                ),
                matching: find.byType(FloatingActionButton),
              ),
            )
            .onPressed,
        isNull,
      );

      th2Controller.selectionController.setSelectedElements(<THElement>[
        th2File.pointByMPID(pointMPID),
      ], setState: true);
      await tester.pumpAndSettle();

      await tester.tap(
        find.byTooltip(
          MPShortcut.toggleHidden.tooltip(
            loc.th2FileEditPageHideSelectedElements,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        th2Controller.hideElementController.isElementVisible(pointMPID),
        isFalse,
      );
      expect(th2Controller.isInSelectEmptySelectionState, isTrue);

      await tester.tap(
        find.byTooltip(
          MPShortcut.toggleHidden.tooltip(
            loc.th2FileEditPageShowAllHiddenElements,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        th2Controller.hideElementController.isElementVisible(pointMPID),
        isTrue,
      );
      expect(th2Controller.hideElementController.allElementsVisible, isTrue);
    });

    testWidgets('loupe and direction ticks buttons toggle their settings', (
      WidgetTester tester,
    ) async {
      await pumpEditor(tester, pointLineAreaFile);

      final bool loupeBefore = settings().showLoupe;
      final bool ticksBefore = settings().getBoolWithDefault(
        MPSettingID.TH2Edit_ShowDirectionTicksOnNonSelectedLines,
      );

      await tester.tap(
        find.byTooltip(
          MPShortcut.toggleLoupe.tooltip(loc.th2FileEditPageToggleLoupe),
        ),
      );
      await tester.pumpAndSettle();

      expect(settings().showLoupe, !loupeBefore);

      await tester.tap(
        find.byTooltip(
          MPShortcut.toggleDirectionTicks.tooltip(
            loc.th2FileEditPageToggleDirectionTicks,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        settings().getBoolWithDefault(
          MPSettingID.TH2Edit_ShowDirectionTicksOnNonSelectedLines,
        ),
        !ticksBefore,
      );

      await tester.tap(
        find.byTooltip(
          MPShortcut.toggleLoupe.tooltip(loc.th2FileEditPageToggleLoupe),
        ),
      );
      await tester.tap(
        find.byTooltip(
          MPShortcut.toggleDirectionTicks.tooltip(
            loc.th2FileEditPageToggleDirectionTicks,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(settings().showLoupe, loupeBefore);
      expect(
        settings().getBoolWithDefault(
          MPSettingID.TH2Edit_ShowDirectionTicksOnNonSelectedLines,
        ),
        ticksBefore,
      );
    });
  });
}
