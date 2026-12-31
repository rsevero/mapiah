// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart' show SchedulerPhase;
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/widgets/interfaces/mp_actuator_interface.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_window_host.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_overlay_window_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_selection_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/mp_window_type.dart';
import 'package:mapiah/src/controllers/th2_file_edit_option_edit_controller.dart';
import 'package:mapiah/src/multi_window/mp_content_sized_panel_widget.dart';
import 'package:mapiah/src/multi_window/mp_measured_panel_widget.dart';
import 'package:mapiah/src/widgets/mp_material_app_widget.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/widgets/types/mp_option_state_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_fr.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_pt.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/elements/types/mp_end_control_point_type.dart';
import 'package:mapiah/src/selectable/mp_selectable.dart';
import 'package:mapiah/src/widgets/mp_default_options_overlay_window_widget.dart';
import 'package:mapiah/src/elements/parts/th_position_part.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/widgets/mp_line_segment_type_widget.dart';
import 'package:mapiah/src/widgets/mp_overlay_window_widget.dart';
import 'package:mapiah/src/widgets/mp_popped_out_overlay_window_scope.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:mapiah/src/widgets/mp_pla_type_options_overlay_window_widget.dart';
import 'package:mapiah/src/widgets/types/mp_widget_position_type.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'mp_shortcut_test_aux.dart';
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

  @override
  bool isMovedByContent = false;

  final List<String> moves = <String>[];

  @override
  void startMove() => moves.add('start');

  @override
  void move() => moves.add('move');
}

/// A sub-panel opened by [_FakePanelHost] (step 7C2).
class _FakeSubPanel extends _FakePanel {
  final MPPanelHandle parent;

  _FakeSubPanel({
    required this.parent,
    required super.anchorRect,
    required super.builder,
    required super.onClosed,
  }) : super(owner: (parent as _FakePanel).owner, title: '', size: Size.zero);
}

/// A host that shows several windows and panels, recording the panels.
class _FakePanelHost implements MPWindowHost {
  final List<_FakePanel> panels = <_FakePanel>[];
  final List<_FakeSubPanel> subPanels = <_FakeSubPanel>[];
  bool showsSubPanels = true;

  /// Where Flutter was in its frame when each panel was opened.
  final List<SchedulerPhase> openingPhases = <SchedulerPhase>[];

  @override
  bool get supportsMultipleWindows => true;

  @override
  Future<void> openWindow(
    MPWorkspaceWindowController window, {
    Size? size,
  }) async {}

  @override
  void updateTitle(MPWorkspaceWindowController window) {}

  @override
  void toggleFullScreen(MPWorkspaceWindowController window) {}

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

    openingPhases.add(WidgetsBinding.instance.schedulerPhase);
    panels.add(panel);

    return panel;
  }

  @override
  bool get supportsSubPanels => showsSubPanels;

  @override
  MPPanelHandle openSubPanel({
    required MPPanelHandle parent,
    required Rect anchorRect,
    required WidgetBuilder builder,
    required VoidCallback onClosed,
  }) {
    final _FakeSubPanel subPanel = _FakeSubPanel(
      parent: parent,
      anchorRect: anchorRect,
      builder: builder,
      onClosed: onClosed,
    );

    subPanels.add(subPanel);

    return subPanel;
  }
}

/// A drawing that would use every key, and records the ones it gets.
class _KeyRecordingActuator implements MPActuatorInterface {
  final List<LogicalKeyboardKey> keys = <LogicalKeyboardKey>[];

  @override
  bool onKeyDownEvent(KeyDownEvent event) {
    keys.add(event.logicalKey);

    return true;
  }

  @override
  bool onKeyUpEvent(KeyUpEvent event) => true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Detachable file tabs, phase 3A, step 7C
/// (`docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md`):
/// an overlay window opens in a panel, a window of its own, where the host
/// shows panels.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = _FakePathProviderPlatform();

  final MPLocator mpLocator = MPLocator();

  late _FakePanelHost host;
  late TH2FileEditController fileController;
  late TH2FileEditOverlayWindowController overlayWindowController;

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

    fileController = th2Controller;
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

    final bool isInPanel = mpLocator.mpWindowHost.supportsDetachedPanels;

    expect(host.panels, hasLength(isInPanel ? 1 : 0));
    expect(
      find.byType(MPDefaultOptionsOverlayWindowWidget),
      isInPanel ? findsNothing : findsOneWidget,
    );
  }

  void useSingleWindowHost() =>
      mpLocator.mpWindowHost = const MPSingleWindowHost();

  group('which overlay windows pop out', () {
    testWidgets('the option panels, only where the host shows panels', (
      WidgetTester tester,
    ) async {
      await pumpPageWithDefaultOptions(tester);

      const Set<MPWindowType> panelTypes = <MPWindowType>{
        MPWindowType.changeImage,
        MPWindowType.commandOptions,
        MPWindowType.defaultOptions,
        MPWindowType.lineSegmentOptions,
        MPWindowType.lineSegmentTypes,
        MPWindowType.multipleElementsClicked,
        MPWindowType.multipleEndControlPointsClicked,
        MPWindowType.plaTypes,
        MPWindowType.scrapOptions,
        MPWindowType.snapTargets,
      };

      for (final MPWindowType type in MPWindowType.values) {
        expect(
          overlayWindowController.opensInPanel(type),
          panelTypes.contains(type),
          reason: type.name,
        );
      }

      useSingleWindowHost();

      for (final MPWindowType type in MPWindowType.values) {
        expect(overlayWindowController.opensInPanel(type), isFalse);
      }
    });

    testWidgets('not one that isn\'t shown', (WidgetTester tester) async {
      await pumpPageWithDefaultOptions(tester);

      expect(
        overlayWindowController.canPopOut(MPWindowType.snapTargets),
        isFalse,
      );
    });
  });

  testWidgets('an overlay window opens in a panel, never seen in the drawing '
      'area', (WidgetTester tester) async {
    await pumpPageWithDefaultOptions(tester);
    overlayWindowController.setShowOverlayWindow(
      MPWindowType.defaultOptions,
      false,
    );
    await tester.pumpAndSettle();
    host.panels.clear();

    overlayWindowController.setShowOverlayWindow(
      MPWindowType.defaultOptions,
      true,
    );

    /// The frame that measures it, hidden, doesn't open the panel: on Windows,
    /// a native window created inside a frame breaks that frame.
    await tester.pump();
    expect(host.panels, isEmpty);

    /// Still hidden in a frame drawn before the panel opens.
    await tester.pump();
    expect(host.panels, isEmpty);
    expect(
      tester
          .widget<Visibility>(
            find
                .descendant(
                  of: find.byType(MPOverlayWindowWidget),
                  matching: find.byType(Visibility),
                )
                .first,
          )
          .visible,
      isFalse,
    );

    await tester.pump(Duration.zero);
    expect(find.byType(MPDefaultOptionsOverlayWindowWidget), findsNothing);
    expect(host.openingPhases, everyElement(SchedulerPhase.idle));
    expect(host.panels.single.title, 'Default options');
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

  testWidgets('an overlay window closed before its panel opens opens none', (
    WidgetTester tester,
  ) async {
    await pumpPageWithDefaultOptions(tester);
    overlayWindowController.setShowOverlayWindow(
      MPWindowType.defaultOptions,
      false,
    );
    await tester.pumpAndSettle();
    host.panels.clear();

    overlayWindowController.setShowOverlayWindow(
      MPWindowType.defaultOptions,
      true,
    );
    await tester.pump();
    overlayWindowController.setShowOverlayWindow(
      MPWindowType.defaultOptions,
      false,
    );
    await tester.pumpAndSettle();

    expect(host.panels, isEmpty);
    expect(overlayWindowController.overlayWindows, isEmpty);
  });

  testWidgets('the panel shows the same content, without its frame in the '
      'drawing area', (WidgetTester tester) async {
    await pumpPageWithDefaultOptions(tester);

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

    /// Its rows aren't under the drawing area: they are measured in the
    /// panel's window, where their second-level windows open (step 7C2).
    expect(
      MPInteractionAux.getWidgetRectFromContext(
        widgetContext: tester.element(
          find.byType(MPDefaultOptionsOverlayWindowWidget),
        ),
        ancestorGlobalKey: fileController.getTH2FileWidgetGlobalKey(),
      ),
      isNotNull,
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

  testWidgets('hiding it, as the auto-dismiss does, closes the panel', (
    WidgetTester tester,
  ) async {
    await pumpPageWithDefaultOptions(tester);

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

    overlayWindowController.clearOverlayWindows();
    await tester.pumpAndSettle();

    expect(host.panels.single.closeCount, 1);
    expect(overlayWindowController.overlayWindows, isEmpty);
  });

  testWidgets('a panel closed by itself hides its overlay window', (
    WidgetTester tester,
  ) async {
    await pumpPageWithDefaultOptions(tester);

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

  testWidgets('it opens in a panel again the next time', (
    WidgetTester tester,
  ) async {
    await pumpPageWithDefaultOptions(tester);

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

    expect(find.byType(MPDefaultOptionsOverlayWindowWidget), findsNothing);
    expect(host.panels, hasLength(2));
    expect(host.panels.first.isClosed, isTrue);
    expect(host.panels.last.isClosed, isFalse);
  });

  group('second-level windows of a popped-out panel (step 7C2)', () {
    const Offset rowEdge = Offset(240, 60);

    void showPLATypesFromPanel() =>
        overlayWindowController.showPLATypeOverlayWindow(
          outerAnchorPosition: rowEdge,
          elementType: THElementType.point,
          selectedPLAType: null,
          fromPoppedOutType: MPWindowType.defaultOptions,
        );

    testWidgets('open as a sub-panel of the panel, at the clicked row', (
      WidgetTester tester,
    ) async {
      await pumpPageWithDefaultOptions(tester);

      showPLATypesFromPanel();
      await tester.pumpAndSettle();

      expect(host.subPanels, hasLength(1));
      expect(host.subPanels.single.parent, same(host.panels.single));
      expect(
        host.subPanels.single.anchorRect,
        Rect.fromPoints(rowEdge, rowEdge),
      );
      expect(
        find.byType(MPPLATypeOptionsOverlayWindowWidget),
        findsNothing,
        reason: 'not in the drawing area',
      );
      expect(
        overlayWindowController.isPoppedOut(MPWindowType.plaTypes),
        isTrue,
      );
      expect(
        overlayWindowController.getIsOverlayWindowShown(MPWindowType.plaTypes),
        isTrue,
      );
    });

    /// The size of [optionType]'s list on its window's first frame, the one
    /// that gives the window its size, in a window that fits its content.
    Future<Size> firstFrameSize(
      WidgetTester tester,
      THCommandOptionType optionType,
    ) async {
      overlayWindowController.showOptionChoicesOverlayWindow(
        outerAnchorPosition: rowEdge,
        optionInfo: MPOptionInfo(
          type: optionType,
          state: MPOptionStateType.unset,
        ),
        fromPoppedOutType: MPWindowType.defaultOptions,
      );

      final GlobalKey key = GlobalKey();

      await tester.pumpWidget(
        Align(
          key: UniqueKey(),
          alignment: Alignment.topLeft,
          child: MPContentSizedPanelWidget(
            key: key,
            child: MPMaterialAppWidget(
              navigatorKey: GlobalKey<NavigatorState>(),
              home: Builder(builder: host.subPanels.last.builder),
            ),
          ),
        ),
      );

      return tester.getSize(find.byKey(key));
    }

    testWidgets('a window told its content\'s size gets it, whatever its own '
        'size', (WidgetTester tester) async {
      final List<Size> sizes = <Size>[];

      Future<void> pumpContent(Size size) => tester.pumpWidget(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 50,
            height: 50,
            child: MPMeasuredPanelWidget(
              onSize: sizes.add,
              child: SizedBox.fromSize(size: size),
            ),
          ),
        ),
      );

      await pumpContent(const Size(200, 100));
      await pumpContent(const Size(200, 100));
      await pumpContent(const Size(200, 160));
      await pumpContent(const Size(2000, 2000));

      expect(sizes, <Size>[
        const Size(200, 100),
        const Size(200, 160),
        mpSubPanelMaxSize,
      ]);
    });

    testWidgets('a short list gets a window as small as its content', (
      WidgetTester tester,
    ) async {
      await pumpPageWithDefaultOptions(tester);

      final Size size = await firstFrameSize(tester, THCommandOptionType.close);

      expect(find.byType(RadioListTile<String>), findsNWidgets(4));
      expect(size.width, lessThan(250));
      expect(size.height, lessThan(400));
    });

    testWidgets('the window grows with its content', (
      WidgetTester tester,
    ) async {
      await pumpPageWithDefaultOptions(tester);

      final Size size = await firstFrameSize(
        tester,
        THCommandOptionType.dateValue,
      );

      expect(find.byType(TextField), findsNothing);
      await tester.tap(find.byType(RadioListTile<String>).last);
      await tester.pumpAndSettle();

      expect(find.byType(TextField), findsWidgets);
      expect(
        tester.getSize(find.byType(MPContentSizedPanelWidget)).height,
        greaterThan(size.height),
      );
      expect(
        tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position
            .maxScrollExtent,
        0,
        reason: 'nothing is hidden',
      );
    });

    for (final THCommandOptionType optionType in THCommandOptionType.values) {
      testWidgets('the ${optionType.name} list shows whole in its window', (
        WidgetTester tester,
      ) async {
        await pumpPageWithDefaultOptions(tester);

        final Size size = await firstFrameSize(tester, optionType);

        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(size.width, greaterThanOrEqualTo(mpOverlayWindowMinWidth));
        expect(size.width, lessThan(1280), reason: 'not the whole screen');
        expect(size.height, lessThan(720), reason: 'not the whole screen');
        expect(
          tester
              .state<ScrollableState>(find.byType(Scrollable).first)
              .position
              .maxScrollExtent,
          0,
          reason: 'nothing is hidden',
        );
      });
    }

    /// Too many sketches for a window without a bar.
    THCommandOption tenSketches() =>
        THSketchCommandOption.fromStringWithParentMPID(
          parentMPID: mpParentMPIDPlaceholder,
          filename: 'sketch.png',
          pointList: <String>['1', '2'],
        ).copyWith(
          sketches: <THSketchSpec>[
            for (int i = 0; i < 10; i++)
              THSketchSpec(
                filename: 'sketch-$i.png',
                point: THPositionPart.fromStringList(list: <String>['$i', '2']),
              ),
          ],
        );

    /// Opens [optionInfo]'s window from a panel, and shows it as a sub-panel of
    /// the largest size it can have on Linux and macOS.
    Future<void> pumpSmallSubPanel(
      WidgetTester tester,
      MPOptionInfo optionInfo,
    ) async {
      overlayWindowController.showOptionChoicesOverlayWindow(
        outerAnchorPosition: rowEdge,
        optionInfo: optionInfo,
        fromPoppedOutType: MPWindowType.defaultOptions,
      );
      await tester.pumpAndSettle();

      /// The window's own size, which its menus have to fit in.
      tester.view.physicalSize = mpSubPanelMaxSize;
      await tester.pumpWidget(
        Align(
          key: UniqueKey(),
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints.loose(mpSubPanelMaxSize),
            child: MPContentSizedPanelWidget(
              child: MPMaterialAppWidget(
                navigatorKey: GlobalKey<NavigatorState>(),
                home: Builder(builder: host.subPanels.last.builder),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    /// The bars and lists that scroll sideways in the window, without the text
    /// fields, which scroll their own text.
    Iterable<ScrollableState> sidewaysScrollables(WidgetTester tester) => tester
        .stateList<ScrollableState>(
          find.byWidgetPredicate(
            (Widget widget) =>
                (widget is Scrollable) && (widget.axis == Axis.horizontal),
          ),
        )
        .where(
          (ScrollableState state) =>
              state.context.findAncestorWidgetOfExactType<EditableText>() ==
              null,
        );

    /// Checks that [target], once scrolled into view, is whole in the window's
    /// width and gets the clicks.
    Future<void> expectInReach(WidgetTester tester, Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();

      final Rect rect = tester.getRect(target);

      expect(rect.left, greaterThanOrEqualTo(0), reason: '$target');
      expect(
        rect.right,
        lessThanOrEqualTo(mpSubPanelMaxSize.width),
        reason: '$target',
      );
      expect(target.hitTestable(), findsOne);
    }

    for (final AppLocalizations texts in <AppLocalizations>[
      AppLocalizationsEn(),
      AppLocalizationsFr(),
      AppLocalizationsPt(),
    ]) {
      for (final double textScale in <double>[1, 2]) {
        testWidgets('the sketches only scroll up and down in the smallest '
            'sub-panel (${texts.localeName}, '
            '${(textScale * 100).round()} %)', (WidgetTester tester) async {
          await pumpPageWithDefaultOptions(tester);
          mpLocator.appLocalizations = texts;

          const String loadedImage = 'images/sketch-0.png';
          final TH2File th2File = fileController.th2File;
          final MPRasterImageInsertConfig image = MPRasterImageInsertConfig(
            parentMPID: th2File.mpID,
            filename: loadedImage,
            xx: 0,
            yy: 0,
          );

          th2File
            ..addElement(image)
            ..addElementToParent(image, elementPositionInParent: 1);
          tester.platformDispatcher.textScaleFactorTestValue = textScale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          final THCommandOption option = tenSketches();

          await pumpSmallSubPanel(
            tester,
            MPOptionInfo(
              type: option.type,
              state: MPOptionStateType.set,
              option: option,
            ),
          );

          Finder part(String name) =>
              find.byKey(ValueKey<String>('MPSketchOptionWidget|$name'));

          expect(tester.takeException(), isNull);

          /// With the message of a coordinate that is missing.
          await tester.ensureVisible(part('Y|0'));
          await tester.enterText(part('Y|0'), '');
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.text(texts.mpSketchCoordinateInvalid), findsOne);
          expect(sidewaysScrollables(tester), isEmpty);

          for (final String name in <String>[
            'Filename|0',
            'Remove|0',
            'X|0',
            'Y|0',
            'Remove|9',
            'AddLoadedImage',
            'AddFromFile',
          ]) {
            await expectInReach(tester, part(name));
          }
          await expectInReach(
            tester,
            find.widgetWithText(ElevatedButton, texts.mpButtonCancel),
          );

          await tester.ensureVisible(part('AddLoadedImage'));
          await tester.pumpAndSettle();
          await tester.tap(part('AddLoadedImage'));
          await tester.pumpAndSettle();
          await expectInReach(
            tester,
            find.widgetWithText(MenuItemButton, loadedImage),
          );
          await tester.tap(part('AddLoadedImage'));
          await tester.pumpAndSettle();

          await tester.ensureVisible(part('Remove|0'));
          await tester.pumpAndSettle();
          await tester.tap(part('Remove|0'));
          await tester.pumpAndSettle();
          expect(part('Remove|9'), findsNothing);
          await expectInReach(
            tester,
            find.widgetWithText(ElevatedButton, texts.mpButtonOK),
          );
        });
      }
    }

    /// Those that get narrower or go to another line instead.
    const Set<THCommandOptionType> fittingTypes = <THCommandOptionType>{
      THCommandOptionType.author,
      THCommandOptionType.copyright,
      THCommandOptionType.dateValue,
      THCommandOptionType.from,
      THCommandOptionType.sketch,
      THCommandOptionType.station,
      THCommandOptionType.stations,
      THCommandOptionType.subtype,
    };

    /// What can be clicked or typed in in an option window. A menu of units has
    /// a copy of its items, hidden, to know its width.
    Finder controls() => find.byElementPredicate((Element element) {
      final Widget widget = element.widget;

      return (widget is TextField) ||
          (widget is Radio<String>) ||
          ((widget is ButtonStyleButton) &&
              (element.findAncestorWidgetOfExactType<DropdownMenu<String>>() ==
                  null));
    });

    /// Checks that everything in the window can be used, and that a bar shows
    /// when it takes scrolling sideways.
    Future<void> expectUsable(
      WidgetTester tester,
      THCommandOptionType type,
    ) async {
      expect(tester.takeException(), isNull);
      expect(
        find
            .byKey(const ValueKey<String>('MPOverlayWindowCloseButton'))
            .hitTestable(),
        findsOne,
      );

      final double sidewaysExtent = sidewaysScrollables(tester)
          .map((ScrollableState state) => state.position.maxScrollExtent)
          .fold(0, math.max);

      if (sidewaysExtent > 0) {
        expect(fittingTypes, isNot(contains(type)));
        expect(
          tester
              .widgetList<Scrollbar>(find.byType(Scrollbar))
              .where((Scrollbar bar) => bar.thumbVisibility ?? false),
          hasLength(1),
        );
      }

      for (int i = 0; i < controls().evaluate().length; i++) {
        final Finder control = controls().at(i);

        /// Its center, as a field can be wider than the window.
        await Scrollable.ensureVisible(tester.element(control), alignment: 0.5);
        await tester.pumpAndSettle();
        expect(control.hitTestable(), findsOne, reason: '$control');
      }
    }

    for (final double textScale in <double>[1, 2]) {
      for (final THCommandOptionType type in THCommandOptionType.values) {
        testWidgets('everything in the ${type.name} window can be used in the '
            'smallest sub-panel (${(textScale * 100).round()} %)', (
          WidgetTester tester,
        ) async {
          await pumpPageWithDefaultOptions(tester);
          tester.platformDispatcher.textScaleFactorTestValue = textScale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await pumpSmallSubPanel(
            tester,
            MPOptionInfo(type: type, state: MPOptionStateType.unset),
          );
          await expectUsable(tester, type);

          final Finder choices = find.byType(RadioListTile<String>);

          for (int i = 0; i < choices.evaluate().length; i++) {
            await tester.ensureVisible(choices.at(i));
            await tester.pumpAndSettle();
            await tester.tap(find.byType(Radio<String>).at(i));
            await tester.pumpAndSettle();
            await expectUsable(tester, type);
          }
        });
      }
    }

    testWidgets('hiding it closes the sub-panel', (WidgetTester tester) async {
      await pumpPageWithDefaultOptions(tester);
      showPLATypesFromPanel();
      await tester.pumpAndSettle();

      overlayWindowController.setShowOverlayWindow(
        MPWindowType.plaTypes,
        false,
      );
      await tester.pumpAndSettle();

      expect(host.subPanels.single.closeCount, 1);
      expect(host.panels.first.closeCount, 0);
      expect(
        overlayWindowController.isPoppedOut(MPWindowType.plaTypes),
        isFalse,
      );
    });

    testWidgets('a sub-panel closed by itself hides it', (
      WidgetTester tester,
    ) async {
      await pumpPageWithDefaultOptions(tester);
      showPLATypesFromPanel();
      await tester.pumpAndSettle();

      host.subPanels.single.onClosed();
      await tester.pumpAndSettle();

      expect(
        overlayWindowController.getIsOverlayWindowShown(MPWindowType.plaTypes),
        isFalse,
      );
      expect(
        overlayWindowController.getIsOverlayWindowShown(
          MPWindowType.defaultOptions,
        ),
        isTrue,
      );
    });

    for (final bool isInPanel in <bool>[false, true]) {
      testWidgets('closing the window it was opened from closes it too, '
          '${isInPanel ? 'in a panel' : 'in the drawing area'}', (
        WidgetTester tester,
      ) async {
        if (!isInPanel) {
          useSingleWindowHost();
        }
        await pumpPageWithDefaultOptions(tester);

        overlayWindowController.showPLATypeOverlayWindow(
          outerAnchorPosition: rowEdge,
          elementType: THElementType.point,
          selectedPLAType: null,
          openerType: MPWindowType.defaultOptions,
        );
        await tester.pumpAndSettle();

        expect(
          overlayWindowController.getIsOverlayWindowShown(
            MPWindowType.plaTypes,
          ),
          isTrue,
        );

        overlayWindowController.setShowOverlayWindow(
          MPWindowType.defaultOptions,
          false,
        );
        await tester.pumpAndSettle();

        expect(
          overlayWindowController.getIsOverlayWindowShown(
            MPWindowType.plaTypes,
          ),
          isFalse,
        );
      });
    }

    testWidgets('where the host shows no sub-panels, it opens in a panel of '
        'its own', (WidgetTester tester) async {
      await pumpPageWithDefaultOptions(tester);
      host.showsSubPanels = false;

      showPLATypesFromPanel();
      await tester.pumpAndSettle();

      expect(host.subPanels, isEmpty);
      expect(host.panels, hasLength(2));
      expect(find.byType(MPPLATypeOptionsOverlayWindowWidget), findsNothing);
      expect(
        overlayWindowController.isPoppedOut(MPWindowType.plaTypes),
        isTrue,
      );
    });

    testWidgets('opened from the drawing area, it stays there', (
      WidgetTester tester,
    ) async {
      useSingleWindowHost();
      await pumpPageWithDefaultOptions(tester);

      overlayWindowController.showPLATypeOverlayWindow(
        outerAnchorPosition: rowEdge,
        elementType: THElementType.point,
        selectedPLAType: null,
        openerType: MPWindowType.defaultOptions,
      );
      await tester.pumpAndSettle();

      expect(host.subPanels, isEmpty);
      expect(find.byType(MPPLATypeOptionsOverlayWindowWidget), findsOneWidget);
    });
  });

  group('the buttons (step 7D)', () {
    const ValueKey<String> closeKey = ValueKey<String>(
      'MPOverlayWindowCloseButton',
    );

    Future<void> pumpPanel(WidgetTester tester, _FakePanel panel) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Builder(builder: panel.builder),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('no button in the drawing area', (WidgetTester tester) async {
      useSingleWindowHost();
      await pumpPageWithDefaultOptions(tester);

      expect(
        find.descendant(
          of: find.byType(MPOverlayWindowWidget),
          matching: find.byKey(closeKey),
        ),
        findsNothing,
      );
    });

    testWidgets('close is the only button of the panel\'s title', (
      WidgetTester tester,
    ) async {
      await pumpPageWithDefaultOptions(tester);
      await pumpPanel(tester, host.panels.single);

      expect(
        find.descendant(
          of: find
              .ancestor(of: find.byKey(closeKey), matching: find.byType(Row))
              .first,
          matching: find.byType(IconButton),
        ),
        findsOneWidget,
      );
      expect(find.byTooltip('Close'), findsOneWidget);
    });

    testWidgets('its title moves a panel without the system\'s title bar', (
      WidgetTester tester,
    ) async {
      await pumpPageWithDefaultOptions(tester);

      final _FakePanel panel = host.panels.single..isMovedByContent = true;

      await pumpPanel(tester, panel);

      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.text('Default options')),
        kind: PointerDeviceKind.mouse,
      );

      await gesture.moveBy(const Offset(10, 5));
      await gesture.up();

      expect(panel.moves, <String>['start', 'move']);
      expect(panel.isClosed, isFalse);
    });

    testWidgets('on macOS the mouse is an open hand over its title, closed '
        'during the drag', (WidgetTester tester) async {
      await pumpPageWithDefaultOptions(tester);

      final _FakePanel panel = host.panels.single..isMovedByContent = true;

      await pumpPanel(tester, panel);

      final TestGesture gesture = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      MouseCursor? cursor() =>
          RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);

      await gesture.addPointer(
        location: tester.getCenter(find.text('Default options')),
      );
      await tester.pump();
      expect(cursor(), SystemMouseCursors.grab);

      await gesture.down(tester.getCenter(find.text('Default options')));
      await tester.pump();
      expect(cursor(), SystemMouseCursors.grabbing);

      await gesture.moveBy(const Offset(10, 5));
      await tester.pump();
      expect(cursor(), SystemMouseCursors.grabbing);

      await gesture.up();
      await tester.pump();
      expect(cursor(), SystemMouseCursors.grab);
      await gesture.removePointer();
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('in the drawing area its title has no drag pointer, and the '
        'secondary button still moves it', (WidgetTester tester) async {
      useSingleWindowHost();
      await pumpPageWithDefaultOptions(tester);

      final Finder title = find.descendant(
        of: find.byType(MPOverlayWindowWidget),
        matching: find.text('Default options'),
      );
      final Offset start = tester.getCenter(title);
      final TestGesture gesture = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryMouseButton,
      );
      MouseCursor? cursor() =>
          RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);

      await gesture.addPointer(location: start);
      await tester.pump();
      expect(cursor(), SystemMouseCursors.basic);

      await gesture.down(start);
      await gesture.moveBy(const Offset(-20, -10));
      await tester.pump();
      expect(cursor(), SystemMouseCursors.basic);
      expect(tester.getCenter(title), isNot(start));

      await gesture.up();
      await gesture.removePointer();
    });

    testWidgets('its title does nothing with the system\'s title bar', (
      WidgetTester tester,
    ) async {
      await pumpPageWithDefaultOptions(tester);
      await pumpPanel(tester, host.panels.single);
      await tester.drag(find.text('Default options'), const Offset(10, 5));

      expect(host.panels.single.moves, isEmpty);
    });

    testWidgets('close hides it', (WidgetTester tester) async {
      await pumpPageWithDefaultOptions(tester);
      await pumpPanel(tester, host.panels.single);

      await tester.tap(find.byKey(closeKey));
      await tester.pump();

      expect(host.panels.single.isClosed, isTrue);
      expect(
        overlayWindowController.getIsOverlayWindowShown(
          MPWindowType.defaultOptions,
        ),
        isFalse,
      );
    });

    testWidgets('a second-level window has close', (WidgetTester tester) async {
      await pumpPageWithDefaultOptions(tester);
      overlayWindowController.showPLATypeOverlayWindow(
        outerAnchorPosition: const Offset(240, 60),
        elementType: THElementType.point,
        selectedPLAType: null,
        fromPoppedOutType: MPWindowType.defaultOptions,
      );
      await tester.pumpAndSettle();
      await pumpPanel(tester, host.subPanels.single);

      expect(find.byType(MPPLATypeOptionsOverlayWindowWidget), findsOneWidget);
      expect(find.byKey(closeKey), findsOneWidget);
    });
  });

  testWidgets('an overlay window builds while the drawing area is gone, as '
      'when the page goes away', (WidgetTester tester) async {
    await pumpPageWithDefaultOptions(tester);

    final double drawingAreaHeight = fileController.screenBoundingBox.height;

    expect(drawingAreaHeight, greaterThan(0));

    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Stack(
          children: <Widget>[
            MPDefaultOptionsOverlayWindowWidget(
              th2FileEditController: fileController,
              outerAnchorPosition: Offset.zero,
              innerAnchorType: MPWidgetPositionType.topLeft,
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(fileController.getTH2FileWidgetGlobalKey().currentContext, isNull);
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(MPOverlayWindowWidget)).height,
      lessThanOrEqualTo(drawingAreaHeight),
    );
  });

  group('the panel fits its content', () {
    Future<void> pumpPageWithLine(
      WidgetTester tester, {
      double devicePixelRatio = 1,
      Size pageSize = const Size(1600, 1400),
      Size screenSize = const Size(2000, 8000),
    }) async {
      MPTextToUser.initialize();
      tester.view.devicePixelRatio = devicePixelRatio;
      tester.view.physicalSize = pageSize * devicePixelRatio;
      tester.view.display.devicePixelRatio = devicePixelRatio;
      tester.view.display.size = screenSize * devicePixelRatio;
      addTearDown(() {
        tester.view.display.reset();
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      fileController = mpLocator.mpGeneralController.getTH2FileEditController(
        filename: './test/auxiliary/2025-10-27-001-straight_line.th2',
      );
      overlayWindowController = fileController.overlayWindowController;
      await tester.runAsync(() async {
        await fileController.load();
      });
      await tester.pumpWidget(
        buildTH2FileTabsPageTestApp(th2FileEditController: fileController),
      );
      await tester.pumpAndSettle();
    }

    void selectLinePoint() {
      final THLine line = fileController.th2File.getLines().first;
      final THLineSegment lineSegment = line.getLineSegments(
        fileController.th2File,
      )[3];

      fileController.selectionController.setSelectedElements(<THElement>[line]);
      fileController.selectionController.setSelectedEndControlPoint(
        MPSelectableEndControlPoint(
          lineSegment: lineSegment,
          th2fileEditController: fileController,
          position: lineSegment.endPoint.coordinates,
          type: MPEndControlPointType.endPointStraight,
        ),
      );
    }

    void show(MPWindowType type) {
      switch (type) {
        case MPWindowType.commandOptions:
          fileController.selectionController.setSelectedElements(<THElement>[
            fileController.th2File.getLines().first,
          ]);
          fileController.optionEditController.showOptionsOverlayWindow();
        case MPWindowType.lineSegmentOptions:
          selectLinePoint();
          overlayWindowController.perfomToggleLineSegmentOptionsOverlayWindow();
        case MPWindowType.lineSegmentTypes:
          selectLinePoint();
          overlayWindowController
              .perfomToggleLineSegmentTypeOptionsOverlayWindow(
                outerAnchorPosition: Offset.zero,
              );
        case MPWindowType.multipleElementsClicked:
          final THLine line = fileController.th2File.getLines().first;

          fileController.selectionController.clickedElements
            ..clear()
            ..[line.mpID] = line;
          overlayWindowController.setShowOverlayWindow(type, true);
        case MPWindowType.multipleEndControlPointsClicked:
          fileController.selectionController.clickedEndControlPoints
            ..clear()
            ..addAll(
              fileController.th2File
                  .getLines()
                  .first
                  .getLineSegments(fileController.th2File)
                  .take(2)
                  .map(
                    (THLineSegment lineSegment) => MPSelectableEndControlPoint(
                      lineSegment: lineSegment,
                      th2fileEditController: fileController,
                      position: lineSegment.endPoint.coordinates,
                      type: MPEndControlPointType.endPointStraight,
                    ),
                  ),
            );
          overlayWindowController.setShowOverlayWindow(type, true);
        case MPWindowType.plaTypes:
          overlayWindowController.showPLATypeOverlayWindow(
            outerAnchorPosition: Offset.zero,
            elementType: THElementType.point,
            selectedPLAType: null,
          );
        case MPWindowType.scrapOptions:
          overlayWindowController.performShowScrapOptionsOverlayWindow(
            scrapMPID: fileController.th2File.getScraps().first.mpID,
            outerAnchorPosition: Offset.zero,
            innerAnchorType: MPWidgetPositionType.topLeft,
          );
        default:
          overlayWindowController.setShowOverlayWindow(type, true);
      }
    }

    /// Shows the panel at its size, as Windows does: with a whole number of
    /// pixels, without the fraction of the size asked for.
    Future<void> pumpPanelAtItsSize(WidgetTester tester) async {
      final Size panelSize =
          host.panels.single.size * tester.view.devicePixelRatio;

      tester.view.physicalSize = Size(
        panelSize.width.floorToDouble(),
        panelSize.height.floorToDouble(),
      );
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Builder(builder: host.panels.single.builder),
        ),
      );
      await tester.pumpAndSettle();
    }

    double scrollExtent(WidgetTester tester, {Axis axis = Axis.vertical}) =>
        tester
            .state<ScrollableState>(
              find
                  .descendant(
                    of: find.byType(MPOverlayWindowWidget),
                    matching: find.byWidgetPredicate(
                      (Widget widget) =>
                          (widget is Scrollable) && (widget.axis == axis),
                    ),
                  )
                  .first,
            )
            .position
            .maxScrollExtent;

    testWidgets('the line segment types open with the popped-out line segment '
        'options, and close with them', (WidgetTester tester) async {
      await pumpPageWithLine(tester);
      show(MPWindowType.lineSegmentOptions);
      await tester.pumpAndSettle();
      await pumpPanelAtItsSize(tester);

      await tester.tap(find.byType(MPLineSegmentTypeWidget));

      expect(host.subPanels.single.parent, same(host.panels.single));
      expect(
        overlayWindowController.isSubPanel(MPWindowType.lineSegmentTypes),
        isTrue,
      );

      overlayWindowController.setShowOverlayWindow(
        MPWindowType.lineSegmentOptions,
        false,
      );

      expect(
        overlayWindowController.getIsOverlayWindowShown(
          MPWindowType.lineSegmentTypes,
        ),
        isFalse,
      );
      expect(host.subPanels.single.isClosed, isTrue);
    });

    for (final MPWindowType type
        in TH2FileEditOverlayWindowControllerBase.poppableOverlayWindowTypes) {
      for (final double devicePixelRatio in <double>[1, 1.25, 1.5]) {
        testWidgets('${type.name} at $devicePixelRatio', (
          WidgetTester tester,
        ) async {
          await pumpPageWithLine(tester, devicePixelRatio: devicePixelRatio);
          show(type);
          await tester.pumpAndSettle();
          await pumpPanelAtItsSize(tester);

          expect(tester.takeException(), isNull);
          expect(scrollExtent(tester), 0);
          expect(scrollExtent(tester, axis: Axis.horizontal), 0);

          /// Made as small as it can be, it scrolls instead of overflowing.
          tester.view.physicalSize =
              mpMultiWindowMinPanelSize * devicePixelRatio;
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
        });
      }
    }

    for (final MPWindowType type
        in TH2FileEditOverlayWindowControllerBase.poppableOverlayWindowTypes) {
      testWidgets('${type.name} opens where it does in the drawing area', (
        WidgetTester tester,
      ) async {
        useSingleWindowHost();
        await pumpPageWithLine(tester);
        show(type);
        await tester.pumpAndSettle();

        final Rect drawingAreaRect = tester.getRect(
          find
              .descendant(
                of: find.byType(MPOverlayWindowWidget),
                matching: find.byType(Material),
              )
              .first,
        );

        overlayWindowController.clearOverlayWindows();
        await tester.pumpAndSettle();
        mpLocator.mpWindowHost = host;
        show(type);
        await tester.pumpAndSettle();

        final Rect panelRect = host.panels.single.anchorRect!;

        /// The close button makes the title a little higher, and a window as
        /// narrow as its title wider: it then moves to stay in the drawing
        /// area.
        expect(
          panelRect.width - drawingAreaRect.width,
          inInclusiveRange(-0.001, 48),
        );
        expect(
          panelRect.left,
          moreOrLessEquals(
            drawingAreaRect.left,
            epsilon: panelRect.width - drawingAreaRect.width + 0.001,
          ),
        );
        expect(
          panelRect.top,
          moreOrLessEquals(
            drawingAreaRect.top,
            epsilon: panelRect.height - drawingAreaRect.height + 0.001,
          ),
        );
      });
    }

    for (final MPWindowType type in <MPWindowType>[
      MPWindowType.multipleElementsClicked,
      MPWindowType.multipleEndControlPointsClicked,
    ]) {
      testWidgets('a choice in ${type.name}\'s panel ends the wait for it and '
          'closes the panel', (WidgetTester tester) async {
        await pumpPageWithLine(tester);

        final TH2FileEditSelectionController selectionController =
            fileController.selectionController;

        selectionController.selectionCanBeMultiple = true;
        selectionController.multipleClickedSemaphore = Completer<void>();
        show(type);
        await tester.pumpAndSettle();
        await pumpPanelAtItsSize(tester);

        expect(
          selectionController.multipleClickedSemaphore.isCompleted,
          isFalse,
        );

        /// The first choice is _All_.
        await tester.tap(find.byType(RadioListTile<int>).last);
        await tester.pump();

        expect(
          selectionController.multipleClickedSemaphore.isCompleted,
          isTrue,
        );
        expect(host.panels.single.closeCount, 1);
        expect(overlayWindowController.getIsOverlayWindowShown(type), isFalse);

        if (type == MPWindowType.multipleElementsClicked) {
          expect(
            selectionController.multipleElementsClickedChoice,
            fileController.th2File.getLines().first.mpID,
          );
        } else {
          expect(
            selectionController
                .multipleEndControlPointsClickedChoice
                .endControlPoint,
            same(selectionController.clickedEndControlPoints.last),
          );
        }
      });

      testWidgets('${type.name}\'s panel closed without a choice ends the '
          'wait too', (WidgetTester tester) async {
        await pumpPageWithLine(tester);

        final TH2FileEditSelectionController selectionController =
            fileController.selectionController;

        selectionController.multipleClickedSemaphore = Completer<void>();
        show(type);
        await tester.pumpAndSettle();
        host.panels.single.onClosed();
        await tester.pumpAndSettle();

        expect(
          selectionController.multipleClickedSemaphore.isCompleted,
          isTrue,
        );
        expect(overlayWindowController.getIsOverlayWindowShown(type), isFalse);
      });
    }

    testWidgets('also when the drawing area is too low for it', (
      WidgetTester tester,
    ) async {
      await pumpPageWithLine(tester, pageSize: const Size(1280, 500));
      show(MPWindowType.snapTargets);
      await tester.pumpAndSettle();

      expect(
        host.panels.single.size.height,
        greaterThan(
          host.panels.single.anchorRect!.height + mpPanelSizeRoundingMargin,
        ),
      );

      await pumpPanelAtItsSize(tester);

      expect(tester.takeException(), isNull);
      expect(scrollExtent(tester), 0);
    });

    testWidgets('up to the screen\'s height', (WidgetTester tester) async {
      const Size screenSize = Size(1920, 1080);

      await pumpPageWithLine(
        tester,
        pageSize: const Size(1280, 500),
        screenSize: screenSize,
      );
      show(MPWindowType.plaTypes);
      await tester.pumpAndSettle();
      await pumpPanelAtItsSize(tester);

      expect(
        host.panels.single.size.height,
        screenSize.height - mpPanelScreenMargin,
      );
      expect(tester.takeException(), isNull);
      expect(scrollExtent(tester), greaterThan(0));
    });
  });

  group('keys (step 7E)', () {
    /// The panel's own window, next to the workspace window.
    Future<void> pumpPanelWindow(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Builder(builder: host.panels.last.builder),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('a key the panel doesn\'t use goes to the drawing', (
      WidgetTester tester,
    ) async {
      await pumpPageWithDefaultOptions(tester);
      await pumpPanelWindow(tester);

      final double scale = fileController.canvasScale;

      await tester.sendKeyEvent(LogicalKeyboardKey.equal, character: '=');
      await tester.pumpAndSettle();

      expect(fileController.canvasScale, greaterThan(scale));
      expect(host.panels.single.isClosed, isFalse);
    });

    testWidgets('Esc in a panel only closes it: the drawing doesn\'t get it', (
      WidgetTester tester,
    ) async {
      await pumpPageWithDefaultOptions(tester);
      fileController.stateController.setState(MPTH2FileEditStateType.addPoint);
      await pumpPanelWindow(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(host.panels.single.closeCount, 1);
      expect(
        fileController.stateController.state.type,
        MPTH2FileEditStateType.addPoint,
      );
    });

    testWidgets('Esc closes a snap targets panel, which a click on the canvas '
        'leaves open', (WidgetTester tester) async {
      await pumpPageWithDefaultOptions(tester);
      overlayWindowController.setShowOverlayWindow(
        MPWindowType.defaultOptions,
        false,
      );
      overlayWindowController.setShowOverlayWindow(
        MPWindowType.snapTargets,
        true,
      );
      await tester.pumpAndSettle();
      await pumpPanelWindow(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(host.panels, hasLength(2));
      expect(host.panels.last.closeCount, 1);
    });

    for (final LogicalKeyboardKey key in <LogicalKeyboardKey>[
      LogicalKeyboardKey.delete,
      LogicalKeyboardKey.backspace,
    ]) {
      testWidgets('${key.keyLabel} deletes nothing with an option window open '
          'in the drawing area', (WidgetTester tester) async {
        useSingleWindowHost();
        await pumpPageWithDefaultOptions(tester);

        final THPoint point = THPoint.pointTypeFromString(
          parentMPID: fileController.activeScrapID,
          pointTypeString: 'air-draught',
          position: THPositionPart(coordinates: Offset.zero),
        );

        fileController.elementEditController
          ..executeAddElement(newElement: point)
          ..afterAddElement(point);
        fileController.selectionController.setSelectedElements(<THElement>[
          point,
        ]);
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();

        expect(fileController.th2File.hasElementByMPID(point.mpID), isTrue);
        expect(
          find.byType(MPDefaultOptionsOverlayWindowWidget),
          findsOneWidget,
        );

        overlayWindowController.setShowOverlayWindow(
          MPWindowType.defaultOptions,
          false,
        );
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();

        expect(
          fileController.th2File.hasElementByMPID(point.mpID),
          isFalse,
          reason: 'with the window closed, it deletes',
        );
      });

      testWidgets('${key.keyLabel} in a panel deletes nothing in the drawing', (
        WidgetTester tester,
      ) async {
        await pumpPageWithDefaultOptions(tester);

        final THPoint point = THPoint.pointTypeFromString(
          parentMPID: fileController.activeScrapID,
          pointTypeString: 'air-draught',
          position: THPositionPart(coordinates: Offset.zero),
        );

        fileController.elementEditController
          ..executeAddElement(newElement: point)
          ..afterAddElement(point);
        fileController.selectionController.setSelectedElements(<THElement>[
          point,
        ]);
        await pumpPanelWindow(tester);
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();

        expect(fileController.th2File.hasElementByMPID(point.mpID), isTrue);
        expect(host.panels.single.isClosed, isFalse);

        /// The same key in the drawing deletes it.
        fileController.stateController.onKeyDownEvent(
          KeyDownEvent(
            physicalKey: PhysicalKeyboardKey.delete,
            logicalKey: key,
            timeStamp: Duration.zero,
          ),
        );
        expect(fileController.th2File.hasElementByMPID(point.mpID), isFalse);
      });
    }

    testWidgets('Esc closes an option window in the drawing area', (
      WidgetTester tester,
    ) async {
      useSingleWindowHost();
      await pumpPageWithDefaultOptions(tester);
      fileController.stateController.setState(MPTH2FileEditStateType.addPoint);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(find.byType(MPDefaultOptionsOverlayWindowWidget), findsNothing);
      expect(
        fileController.stateController.state.type,
        MPTH2FileEditStateType.addPoint,
        reason: 'the first Esc only closes it',
      );
      expect(
        overlayWindowController.getIsOverlayWindowShown(
          MPWindowType.defaultOptions,
        ),
        isFalse,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(
        fileController.stateController.state.type,
        MPTH2FileEditStateType.selectEmptySelection,
      );
    });

    testWidgets('Esc in a panel closes it and its second-level window', (
      WidgetTester tester,
    ) async {
      await pumpPageWithDefaultOptions(tester);
      overlayWindowController.showPLATypeOverlayWindow(
        outerAnchorPosition: const Offset(240, 60),
        elementType: THElementType.point,
        selectedPLAType: null,
        fromPoppedOutType: MPWindowType.defaultOptions,
      );
      await pumpPanelWindow(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(host.panels.first.closeCount, 1);
      expect(host.subPanels.single.closeCount, 1);
      expect(overlayWindowController.overlayWindows, isEmpty);
    });

    testWidgets(
      'Page Down in a panel scrolls it: the drawing doesn\'t get it',
      (WidgetTester tester) async {
        final _KeyRecordingActuator actuator = _KeyRecordingActuator();
        final ScrollController scroll = ScrollController();

        addTearDown(scroll.dispose);
        await tester.pumpWidget(
          MaterialApp(
            home: MPPanelKeyForwardingWidget(
              actuator: actuator,
              autofocus: false,
              child: SingleChildScrollView(
                controller: scroll,
                child: const Focus(
                  autofocus: true,
                  child: SizedBox(height: 5000, width: 100),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
        await tester.pumpAndSettle();

        expect(scroll.offset, greaterThan(0));
        expect(actuator.keys, isEmpty);
      },
    );

    testWidgets('the main modifier+W in a panel closes it, not the tab', (
      WidgetTester tester,
    ) async {
      final LogicalKeyboardKey modifier = MPShortcutTestAux.mainModifier;

      await pumpPageWithDefaultOptions(tester);
      await pumpPanelWindow(tester);
      await tester.sendKeyDownEvent(modifier);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyW);
      await tester.sendKeyUpEvent(modifier);
      await tester.pumpAndSettle();

      expect(host.panels.single.closeCount, 1);
      expect(
        MPLocator().mpGeneralController.mainWindow.openFileOrder,
        contains(fileController.filename),
      );
    }, variant: TargetPlatformVariant.desktop());

    testWidgets('the main modifier+K in a panel asks for the shortcuts', (
      WidgetTester tester,
    ) async {
      final LogicalKeyboardKey modifier = MPShortcutTestAux.mainModifier;

      await pumpPageWithDefaultOptions(tester);

      int callCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: MPPanelKeyForwardingWidget(
            actuator: fileController.stateController,
            onKeyboardShortcuts: () => callCount++,
            child: const SizedBox.expand(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(modifier);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(modifier);
      await tester.pumpAndSettle();

      expect(callCount, 1);
    }, variant: TargetPlatformVariant.desktop());

    testWidgets('a key typed in a text field of the panel stays there', (
      WidgetTester tester,
    ) async {
      await pumpPageWithDefaultOptions(tester);
      fileController.stateController.setState(MPTH2FileEditStateType.addPoint);

      final FocusNode textFocus = FocusNode();

      addTearDown(textFocus.dispose);

      /// A text field inside the panel's key forwarding, as an option's
      /// value editor is.
      await tester.pumpWidget(
        MaterialApp(
          home: MPPanelKeyForwardingWidget(
            actuator: fileController.stateController,
            child: Material(child: TextField(focusNode: textFocus)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      /// The user clicks into the field to type.
      textFocus.requestFocus();
      await tester.pumpAndSettle();

      expect(textFocus.hasPrimaryFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(
        fileController.stateController.state.type,
        MPTH2FileEditStateType.addPoint,
      );
    });
  });
}
