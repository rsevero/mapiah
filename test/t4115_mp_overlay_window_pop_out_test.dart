// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_window_host.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_overlay_window_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/mp_window_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/widgets/mp_default_options_overlay_window_widget.dart';
import 'package:mapiah/src/widgets/mp_overlay_window_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'th2_file_tabs_page_test_aux.dart';

class _FakePathProviderPlatform extends PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async {
    return '/tmp';
  }
}

/// A panel opened by [_FakePanelHost].
class _FakePanel implements MPPanelHandle {
  final MPWorkspaceWindowController owner;
  final String title;
  final Size size;
  final Rect? anchorRect;
  final WidgetBuilder builder;
  final VoidCallback onClosed;
  int closeCount = 0;

  _FakePanel({
    required this.owner,
    required this.title,
    required this.size,
    required this.anchorRect,
    required this.builder,
    required this.onClosed,
  });

  bool get isClosed => closeCount > 0;

  @override
  void close() {
    closeCount++;
  }
}

/// A host that shows several windows and panels, recording the panels.
class _FakePanelHost implements MPWindowHost {
  final List<_FakePanel> panels = <_FakePanel>[];

  @override
  bool get supportsMultipleWindows => true;

  @override
  Future<void> openWindow(
    MPWorkspaceWindowController window, {
    Size? size,
  }) async {}

  @override
  void setTitle(MPWorkspaceWindowController window, String title) {}

  @override
  void activate(MPWorkspaceWindowController window) {}

  @override
  void destroy(MPWorkspaceWindowController window) {}

  @override
  bool get supportsDetachedPanels => true;

  @override
  MPPanelHandle openPanel({
    required MPWorkspaceWindowController owner,
    required String title,
    required Size size,
    Rect? anchorRect,
    required WidgetBuilder builder,
    required VoidCallback onClosed,
  }) {
    final _FakePanel panel = _FakePanel(
      owner: owner,
      title: title,
      size: size,
      anchorRect: anchorRect,
      builder: builder,
      onClosed: onClosed,
    );

    panels.add(panel);

    return panel;
  }
}

/// Detachable file tabs, phase 3A, step 7C
/// (`docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md`):
/// an overlay window pops out of the drawing area into a panel, a window of
/// its own, and back.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = _FakePathProviderPlatform();

  final MPLocator mpLocator = MPLocator();

  late _FakePanelHost host;
  late TH2FileEditOverlayWindowController overlayWindowController;

  const Rect panelRect = Rect.fromLTWH(300, 120, 260, 340);

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    mpLocator.thProjectController.closeProject();
    await mpLocator.mpSettingsController.initialized;
    mpLocator.mpSettingsController.setBool(
      MPSettingID.Main_TelemetryConsent,
      false,
    );
    host = _FakePanelHost();
    mpLocator.mpWindowHost = host;
  });

  tearDown(() {
    mpLocator.mpWindowHost = const MPSingleWindowHost();
    mpLocator.mpGeneralController.reset();
  });

  Future<void> pumpPageWithDefaultOptions(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final TH2FileEditController th2Controller = mpLocator.mpGeneralController
        .getTH2FileEditControllerForNewFile(
          scrapTHID: 'scrap-pop-out',
          scrapOptions: const [],
          encoding: mpDefaultEncoding,
        );

    overlayWindowController = th2Controller.overlayWindowController;

    await tester.pumpWidget(
      buildTH2FileTabsPageTestApp(th2FileEditController: th2Controller),
    );
    await tester.pumpAndSettle();

    overlayWindowController.setShowOverlayWindow(
      MPWindowType.defaultOptions,
      true,
    );
    await tester.pumpAndSettle();

    expect(find.byType(MPDefaultOptionsOverlayWindowWidget), findsOneWidget);
  }

  void popOut() => overlayWindowController.popOutOverlayWindow(
    MPWindowType.defaultOptions,
    rect: panelRect,
    title: 'Default options',
  );

  group('which overlay windows pop out', () {
    testWidgets('the option panels, only where the host shows panels', (
      WidgetTester tester,
    ) async {
      await pumpPageWithDefaultOptions(tester);

      expect(
        overlayWindowController.canPopOut(MPWindowType.defaultOptions),
        isTrue,
      );
      expect(
        TH2FileEditOverlayWindowControllerBase.poppableOverlayWindowTypes,
        <MPWindowType>{
          MPWindowType.changeImage,
          MPWindowType.commandOptions,
          MPWindowType.defaultOptions,
          MPWindowType.lineSegmentOptions,
          MPWindowType.lineSegmentTypes,
          MPWindowType.plaTypes,
          MPWindowType.scrapOptions,
          MPWindowType.snapTargets,
        },
      );

      mpLocator.mpWindowHost = const MPSingleWindowHost();

      expect(
        overlayWindowController.canPopOut(MPWindowType.defaultOptions),
        isFalse,
      );
    });

    testWidgets('not one that isn\'t shown', (WidgetTester tester) async {
      await pumpPageWithDefaultOptions(tester);

      expect(
        overlayWindowController.canPopOut(MPWindowType.snapTargets),
        isFalse,
      );
    });
  });

  testWidgets('popping out moves the overlay window into a panel', (
    WidgetTester tester,
  ) async {
    await pumpPageWithDefaultOptions(tester);

    popOut();
    await tester.pumpAndSettle();

    expect(find.byType(MPDefaultOptionsOverlayWindowWidget), findsNothing);
    expect(host.panels, hasLength(1));
    expect(host.panels.single.title, 'Default options');
    expect(host.panels.single.size, panelRect.size);
    expect(host.panels.single.anchorRect, panelRect);
    expect(host.panels.single.owner, mpLocator.mpGeneralController.mainWindow);
    expect(
      overlayWindowController.isPoppedOut(MPWindowType.defaultOptions),
      isTrue,
    );
    expect(
      overlayWindowController.getIsOverlayWindowShown(
        MPWindowType.defaultOptions,
      ),
      isTrue,
    );
    expect(
      overlayWindowController.canPopOut(MPWindowType.defaultOptions),
      isFalse,
    );
  });

  testWidgets('the panel shows the same content, without its frame in the '
      'drawing area', (WidgetTester tester) async {
    await pumpPageWithDefaultOptions(tester);

    popOut();
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Builder(builder: host.panels.single.builder),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(MPDefaultOptionsOverlayWindowWidget), findsOneWidget);

    /// Its rows aren't under the drawing area, so the second-level windows
    /// they open fall back to the drawing area's center until step 7C2.
    expect(
      MPInteractionAux.getWidgetRectFromContext(
        widgetContext: tester.element(
          find.byType(MPDefaultOptionsOverlayWindowWidget),
        ),
      ),
      isNull,
    );
    expect(
      find.descendant(
        of: find.byType(MPOverlayWindowWidget),
        matching: find.byType(Positioned),
      ),
      findsNothing,
    );
    expect(
      find.ancestor(
        of: find.byType(MPOverlayWindowWidget),
        matching: find.byType(Positioned),
      ),
      findsNothing,
    );
  });

  testWidgets('putting it back closes the panel and shows it in the drawing '
      'area again', (WidgetTester tester) async {
    await pumpPageWithDefaultOptions(tester);

    popOut();
    await tester.pumpAndSettle();
    overlayWindowController.putBackOverlayWindow(MPWindowType.defaultOptions);
    await tester.pumpAndSettle();

    expect(host.panels.single.isClosed, isTrue);
    expect(find.byType(MPDefaultOptionsOverlayWindowWidget), findsOneWidget);
    expect(
      overlayWindowController.isPoppedOut(MPWindowType.defaultOptions),
      isFalse,
    );
  });

  testWidgets('hiding it, as the auto-dismiss does, closes the panel', (
    WidgetTester tester,
  ) async {
    await pumpPageWithDefaultOptions(tester);

    popOut();
    await tester.pumpAndSettle();
    overlayWindowController.closeAutoDismissOverlayWindows();
    await tester.pumpAndSettle();

    expect(host.panels.single.closeCount, 1);
    expect(
      overlayWindowController.getIsOverlayWindowShown(
        MPWindowType.defaultOptions,
      ),
      isFalse,
    );
    expect(overlayWindowController.overlayWindows, isEmpty);
    expect(find.byType(MPDefaultOptionsOverlayWindowWidget), findsNothing);
  });

  testWidgets('clearing the overlay windows, as a tab switch or move does, '
      'closes the panel', (WidgetTester tester) async {
    await pumpPageWithDefaultOptions(tester);

    popOut();
    await tester.pumpAndSettle();
    overlayWindowController.clearOverlayWindows();
    await tester.pumpAndSettle();

    expect(host.panels.single.closeCount, 1);
    expect(overlayWindowController.overlayWindows, isEmpty);
  });

  testWidgets('a panel closed by itself hides its overlay window', (
    WidgetTester tester,
  ) async {
    await pumpPageWithDefaultOptions(tester);

    popOut();
    await tester.pumpAndSettle();
    host.panels.single.onClosed();
    await tester.pumpAndSettle();

    expect(host.panels.single.closeCount, 0);
    expect(
      overlayWindowController.getIsOverlayWindowShown(
        MPWindowType.defaultOptions,
      ),
      isFalse,
    );
    expect(overlayWindowController.overlayWindows, isEmpty);
    expect(find.byType(MPDefaultOptionsOverlayWindowWidget), findsNothing);
  });

  testWidgets('it opens in the drawing area again the next time', (
    WidgetTester tester,
  ) async {
    await pumpPageWithDefaultOptions(tester);

    popOut();
    await tester.pumpAndSettle();
    overlayWindowController.setShowOverlayWindow(
      MPWindowType.defaultOptions,
      false,
    );
    await tester.pumpAndSettle();
    overlayWindowController.setShowOverlayWindow(
      MPWindowType.defaultOptions,
      true,
    );
    await tester.pumpAndSettle();

    expect(find.byType(MPDefaultOptionsOverlayWindowWidget), findsOneWidget);
    expect(host.panels, hasLength(1));
    expect(
      overlayWindowController.isPoppedOut(MPWindowType.defaultOptions),
      isFalse,
    );
  });
}
