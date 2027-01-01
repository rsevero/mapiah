// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_mouse_cursor_aux.dart';
import 'package:mapiah/src/controllers/mp_window_host.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/mp_pan_mouse_button.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/widgets/mp_detached_line_simplification_widget.dart';
import 'package:mapiah/src/widgets/mp_interactive_line_simplification_dialog_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'th2_file_tabs_page_test_aux.dart';

class _FakePathProviderPlatform extends PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async {
    return '/tmp';
  }
}

class _FakePanel implements MPPanelHandle {
  final Size size;
  final WidgetBuilder builder;
  final VoidCallback onClosed;
  final List<String> moves = <String>[];
  bool isClosed = false;

  _FakePanel({
    required this.size,
    required this.builder,
    required this.onClosed,
  });

  @override
  void close() => isClosed = true;

  @override
  bool get isMovedByContent => true;

  @override
  void startMove() => moves.add('start');

  @override
  void move() => moves.add('move');
}

/// A host that shows panels, recording them.
class _FakePanelHost extends MPSingleWindowHost {
  final List<_FakePanel> panels = <_FakePanel>[];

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
      size: size,
      builder: builder,
      onClosed: onClosed,
    );

    panels.add(panel);

    return panel;
  }
}

/// The interactive Simplify lines dialog in a window of its own, where the
/// host shows panels: the drawing can then be zoomed and panned, but not
/// changed.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = _FakePathProviderPlatform();

  final MPLocator mpLocator = MPLocator();
  final Finder barrier = find.byType(MPDetachedLineSimplificationWidget);

  late _FakePanelHost host;
  late TH2FileEditController controller;
  late int lineMPID;
  late int originalCount;

  setUp(() {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    host = _FakePanelHost();
    mpLocator.mpWindowHost = host;
  });

  tearDown(() {
    mpLocator.mpWindowHost = const MPSingleWindowHost();
    mpLocator.mpGeneralController.reset();
  });

  int segmentCount() => controller.th2File
      .lineByMPID(lineMPID)
      .getLineSegmentMPIDs(controller.th2File)
      .length;

  Offset drawingCenter(WidgetTester tester) =>
      tester.getCenter(find.byKey(controller.getTH2FileWidgetGlobalKey()));

  Future<_FakePanel> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    controller = mpLocator.mpGeneralController.getTH2FileEditController(
      filename: './test/auxiliary/2025-10-27-001-straight_line.th2',
    );
    await tester.runAsync(controller.load);
    await tester.pumpWidget(
      buildTH2FileTabsPageTestApp(th2FileEditController: controller),
    );
    await tester.pumpAndSettle();
    controller.zoomOneToOne();

    final THLine line = controller.th2File.getLines().first;

    lineMPID = line.mpID;
    originalCount = segmentCount();
    controller.selectionController.setSelectedElements(<THLine>[
      line,
    ], setState: true);
    await tester.pumpAndSettle();
    controller.openInteractiveLineSimplificationDialog();
    await tester.pumpAndSettle();

    return host.panels.single;
  }

  /// Shows only the panel's content, as its own window does.
  Future<void> pumpPanel(WidgetTester tester, _FakePanel panel) async {
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Builder(builder: panel.builder),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('it opens in a panel with the size of its content, not over the '
      'drawing', (WidgetTester tester) async {
    final _FakePanel panel = await open(tester);

    expect(barrier, findsOneWidget);
    expect(
      find.byType(MPInteractiveLineSimplificationDialogWidget),
      findsNothing,
    );
    expect(panel.size.width, 721);
    expect(panel.size.height, inInclusiveRange(300, 720));
    expect(segmentCount(), lessThan(originalCount));
  });

  testWidgets('the wheel zooms the drawing, keeping the result and its '
      'tolerance', (WidgetTester tester) async {
    await open(tester);

    final double scale = controller.canvasScale;
    final double tolerance = controller.elementEditController
        .getLineSimplifyEpsilonOnCanvasIncrease();
    final int count = segmentCount();

    await tester.sendEventToBinding(
      PointerScrollEvent(
        position: drawingCenter(tester),
        scrollDelta: const Offset(0, -20),
      ),
    );
    await tester.pumpAndSettle();

    expect(controller.canvasScale, greaterThan(scale));
    expect(
      controller.elementEditController.getLineSimplifyEpsilonOnCanvasIncrease(),
      tolerance,
    );
    expect(segmentCount(), count);
    expect(barrier, findsOneWidget);
  });

  testWidgets('a drag with the button that pans moves the drawing, and one '
      'with the main button moves nothing', (WidgetTester tester) async {
    await open(tester);

    final MPPanMouseButton panButton =
        mpLocator.mpSettingsController.getEnumWithDefault(
          MPSettingID.TH2Edit_PanMouseButton,
        ) as MPPanMouseButton;

    for (final int button in <int>[
      kPrimaryButton,
      (panButton == MPPanMouseButton.right)
          ? kSecondaryButton
          : kTertiaryButton,
    ]) {
      final Offset translation = controller.canvasTranslation;
      final TestGesture gesture = await tester.startGesture(
        drawingCenter(tester),
        kind: PointerDeviceKind.mouse,
        buttons: button,
      );

      await gesture.moveBy(const Offset(40, 30));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(
        controller.canvasTranslation,
        (button == kPrimaryButton) ? translation : isNot(translation),
      );
      expect(barrier, findsOneWidget);
    }
  });

  testWidgets('a trackpad pinch zooms and a two-finger drag pans', (
    WidgetTester tester,
  ) async {
    await open(tester);

    final double scale = controller.canvasScale;
    final Offset translation = controller.canvasTranslation;
    final TestGesture gesture = await tester.createGesture(
      kind: PointerDeviceKind.trackpad,
    );

    await gesture.panZoomStart(drawingCenter(tester));
    await gesture.panZoomUpdate(
      drawingCenter(tester),
      pan: const Offset(40, 30),
    );
    expect(controller.canvasTranslation, isNot(translation));

    /// The first change of the finger distance only starts the zoom.
    for (final double pinchScale in <double>[1.5, 2]) {
      await gesture.panZoomUpdate(
        drawingCenter(tester),
        pan: const Offset(40, 30),
        scale: pinchScale,
      );
    }
    await gesture.panZoomEnd();
    await tester.pumpAndSettle();

    expect(controller.canvasScale, greaterThan(scale));
  });

  testWidgets('the zoom keys act on the drawing, and those that change the '
      'file do nothing', (WidgetTester tester) async {
    await open(tester);

    final double scale = controller.canvasScale;
    final int undoCount = controller.undoCount;

    await tester.sendKeyEvent(LogicalKeyboardKey.equal, character: '=');
    expect(controller.canvasScale, greaterThan(scale));

    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();

    expect(controller.undoCount, undoCount);
    expect(controller.th2File.getLines().first.mpID, lineMPID);
    expect(barrier, findsOneWidget);
  });

  for (final String way in <String>['click', 'window']) {
    testWidgets('closed by $way, it keeps the result', (
      WidgetTester tester,
    ) async {
      final _FakePanel panel = await open(tester);

      switch (way) {
        case 'click':
          await tester.tapAt(drawingCenter(tester));
        case 'window':
          panel.onClosed();
      }

      await tester.pumpAndSettle();

      expect(barrier, findsNothing);
      expect(panel.isClosed, isTrue);
      expect(segmentCount(), lessThan(originalCount));
      expect(controller.isInteractiveLineSimplificationDialogOpen.value, false);
    });
  }

  for (final bool isInPanel in <bool>[false, true]) {
    testWidgets('Esc in the ${isInPanel ? 'panel' : 'drawing'} restores the '
        'line', (WidgetTester tester) async {
      final _FakePanel panel = await open(tester);

      if (isInPanel) {
        final BuildContext context = tester.element(barrier);
        final OverlayEntry entry = OverlayEntry(
          builder: (_) => panel.builder(context),
        );

        Overlay.of(context).insert(entry);
        await tester.pumpAndSettle();
        await tester.tap(find.byType(Slider));
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        entry.remove();
      } else {
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      }

      await tester.pumpAndSettle();

      expect(barrier, findsNothing);
      expect(panel.isClosed, isTrue);
      expect(segmentCount(), originalCount);
    });
  }

  testWidgets('Cancel in the panel restores the line', (
    WidgetTester tester,
  ) async {
    final _FakePanel panel = await open(tester);
    final BuildContext context = tester.element(barrier);
    final MPInteractiveLineSimplificationDialogWidget dialog =
        (panel.builder(context) as Focus).child
            as MPInteractiveLineSimplificationDialogWidget;

    dialog.onResult(MPInteractiveLineSimplificationDialogResult.cancel);
    await tester.pumpAndSettle();

    expect(barrier, findsNothing);
    expect(panel.isClosed, isTrue);
    expect(segmentCount(), originalCount);
    expect(controller.hasUndo, isFalse);
  });

  testWidgets('its content fits the panel, whose title moves it', (
    WidgetTester tester,
  ) async {
    final _FakePanel panel = await open(tester);

    tester.view.physicalSize = panel.size;
    await pumpPanel(tester, panel);

    final ScrollableState scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    final Finder title = find.text(
      AppLocalizationsEn().th2FileEditPageInteractiveSimplifyLinesTitle,
    );

    expect(scrollable.position.maxScrollExtent, 0);

    final TestGesture gesture = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
      pointer: 1,
    );

    await gesture.addPointer(location: tester.getCenter(title));
    await tester.pump();
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      MPMouseCursorAux.move,
    );
    await gesture.down(tester.getCenter(title));
    await gesture.moveBy(const Offset(10, 5));
    await gesture.up();
    await gesture.removePointer();

    expect(panel.moves, <String>['start', 'move']);
  });
}
