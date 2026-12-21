// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_ide_bridge_overlay.dart';
import 'package:mapiah/src/controllers/mp_ide_bridge_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/painters/th_elements_painter.dart';
import 'package:mapiah/src/widgets/mp_base_layers_widget.dart';
import 'package:mapiah/src/widgets/mp_ide_bridge_overlay_widget.dart';
import 'package:material_ui/material_ui.dart';

import 'ide_bridge_test_aux.dart';
import 'th2_file_tabs_page_test_aux.dart';
import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

/// An invented drawing. Lines, 1-based: 3 p1, 4–8 l1, 9 p2, 11 scrap s2,
/// 12 p3.
const String _text =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 1 1 station -id p1 -name 1@a\n'
    '  line wall -id l1\n'
    '    0 0\n'
    '    10 0\n'
    '    10 10\n'
    '  endline\n'
    '  point 5 5 label -id p2 -text "x"\n'
    'endscrap\n'
    'scrap s2\n'
    '  point 5 5 station -id p3 -name 2@a\n'
    'endscrap\n';

/// The IDE bridge's highlight layers, `overlay/set` and `overlay/clear`:
/// their items, their mapping to elements, their tooltips, and their layer
/// on the canvas and in the loupe.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  late IDEBridgeFakePeer peer;
  late MPIDEBridgeController bridge;
  late IDEBridgeFakePointerActivity pointer;

  setUp(() async {
    await TH2TextModeTestAux.setUp();
    pointer = IDEBridgeFakePointerActivity();
    peer = await IDEBridgeFakePeer.start();
    bridge = MPIDEBridgeController(
      pointerActivityFactory: () => pointer,
      clientVersion: '9.9.9',
    );
    MPLocator().setIDEBridgeControllerForTesting(bridge);
  });

  tearDown(() async {
    bridge.stop();
    await peer.close();
    MPLocator().setIDEBridgeControllerForTesting(null);
  });

  Future<void> connect() async {
    expect(
      await bridge.start(endpoint: peer.endpoint, token: 'secret'),
      isTrue,
    );
  }

  /// Waits until the link is down.
  Future<void> waitForClose() async {
    final Stopwatch stopwatch = Stopwatch()..start();

    while (bridge.isConnected &&
        (stopwatch.elapsed < const Duration(seconds: 5))) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  }

  int mpIDOf(TH2FileEditController controller, String thID) =>
      controller.th2File.mpIDByTHID(thID)!;

  test('overlay items map to their elements, styles in order', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );
    final Map<int, MPIDEBridgeElementOverlay> overlays =
        MPIDEBridgeOverlayAux.elementOverlays(
          layers: <String, List<MPIDEBridgeOverlayItem>>{
            'git': const <MPIDEBridgeOverlayItem>[
              MPIDEBridgeOverlayItem(
                firstLine: 3,
                lastLine: 8,
                style: MPIDEBridgeOverlayStyle.modified,
                tooltip: 'changed',
              ),
            ],
            'stations': const <MPIDEBridgeOverlayItem>[
              MPIDEBridgeOverlayItem(
                firstLine: 3,
                lastLine: 3,
                style: MPIDEBridgeOverlayStyle.equated,
                tooltip: '= 3@entrance',
              ),
              MPIDEBridgeOverlayItem(
                firstLine: 40,
                lastLine: 40,
                style: MPIDEBridgeOverlayStyle.error,
                tooltip: 'not placed',
              ),
            ],
          },
          lineMap: controller.diskLineMap!,
          th2File: controller.th2File,
        );
    final MPIDEBridgeElementOverlay p1 = overlays[mpIDOf(controller, 'p1')]!;
    final MPIDEBridgeElementOverlay l1 = overlays[mpIDOf(controller, 'l1')]!;

    expect(overlays.keys.toSet(), <int>{
      mpIDOf(controller, 'p1'),
      mpIDOf(controller, 'l1'),
    });
    expect(p1.styles, <MPIDEBridgeOverlayStyle>[
      MPIDEBridgeOverlayStyle.modified,
      MPIDEBridgeOverlayStyle.equated,
    ]);
    expect(p1.tooltips, <String>['changed', '= 3@entrance']);
    expect(l1.styles, <MPIDEBridgeOverlayStyle>[
      MPIDEBridgeOverlayStyle.modified,
    ]);

    /// Once, though five of the item's lines belong to the line.
    expect(l1.tooltips, <String>['changed']);
  });

  test('overlay items are parsed leniently', () {
    expect(
      MPIDEBridgeOverlayItem.tryParse(<String, Object?>{
        'firstLine': 12,
        'style': 'removed',
        'extra': true,
      }),
      const MPIDEBridgeOverlayItem(
        firstLine: 12,
        lastLine: 12,
        style: MPIDEBridgeOverlayStyle.removed,
      ),
    );
    expect(
      MPIDEBridgeOverlayItem.tryParse(<String, Object?>{
        'firstLine': 12,
        'lastLine': 11,
        'style': 'added',
      }),
      isNull,
    );
    expect(
      MPIDEBridgeOverlayItem.tryParse(<String, Object?>{
        'firstLine': 1,
        'style': 'sparkly',
      }),
      isNull,
    );
  });

  test('overlays are kept per file and layer', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );
    final String file = controller.th2File.filename;
    final int p1 = controller.th2File.mpIDByTHID('p1')!;

    await connect();
    peer.notify('overlay/set', <String, Object?>{
      'file': file,
      'layer': 'git',
      'items': <Object?>[
        <String, Object?>{'firstLine': 3, 'lastLine': 3, 'style': 'added'},
      ],
    });
    peer.notify('overlay/set', <String, Object?>{
      'file': file,
      'layer': 'diagnostics',
      'items': <Object?>[
        <String, Object?>{
          'firstLine': 3,
          'style': 'error',
          'tooltip': 'Station 1@a not found',
        },
      ],
    });
    await peer.request(r'$/ping', <String, Object?>{});

    Map<int, MPIDEBridgeElementOverlay> overlays = bridge.elementOverlaysOf(
      controller,
    );

    expect(overlays.keys, <int>[p1]);
    expect(overlays[p1]!.styles, <MPIDEBridgeOverlayStyle>[
      MPIDEBridgeOverlayStyle.error,
      MPIDEBridgeOverlayStyle.added,
    ]);
    expect(overlays[p1]!.tooltips, <String>['Station 1@a not found']);

    /// The tooltip shows only with the mouse on the element.
    final THPoint point = controller.th2File.elementByTHID('p1') as THPoint;

    controller.setActiveScrapByChildElement(point);
    expect(
      MPIDEBridgeOverlayTooltipWidget.tooltipsAt(
        controller: controller,
        screenPosition: controller.offsetCanvasToScreen(
          point.position.coordinates,
        ),
        overlays: overlays,
      ),
      <String>['Station 1@a not found'],
    );
    expect(
      MPIDEBridgeOverlayTooltipWidget.tooltipsAt(
        controller: controller,
        screenPosition: controller.offsetCanvasToScreen(
          point.position.coordinates + const Offset(1000, 1000),
        ),
        overlays: overlays,
      ),
      isEmpty,
    );

    peer.notify('overlay/clear', <String, Object?>{'layer': 'diagnostics'});
    await peer.request(r'$/ping', <String, Object?>{});
    overlays = bridge.elementOverlaysOf(controller);

    expect(overlays[p1]!.styles, <MPIDEBridgeOverlayStyle>[
      MPIDEBridgeOverlayStyle.added,
    ]);

    peer.notify('overlay/clear', <String, Object?>{
      'layer': 'git',
      'file': file,
    });
    await peer.request(r'$/ping', <String, Object?>{});

    expect(bridge.elementOverlaysOf(controller), isEmpty);
  });

  test('a closed link clears the overlays', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );

    await connect();
    peer.notify('overlay/set', <String, Object?>{
      'file': controller.th2File.filename,
      'layer': 'git',
      'items': <Object?>[
        <String, Object?>{'firstLine': 3, 'style': 'added'},
      ],
    });
    await peer.request(r'$/ping', <String, Object?>{});
    expect(bridge.elementOverlaysOf(controller), isNotEmpty);

    peer.notify('shutdown', <String, Object?>{});
    await waitForClose();

    expect(bridge.isConnected, isFalse);
    expect(bridge.elementOverlaysOf(controller), isEmpty);
  });

  testWidgets('the halos are a layer of the canvas, also in the loupe, '
      'kept on pans', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final TH2FileEditController controller = (await tester.runAsync(
      () => TH2TextModeTestAux.open(_text, openTab: false),
    ))!;
    final int mpID = controller.th2FileMPID;

    await tester.pumpWidget(
      buildTH2FileTabsPageTestApp(th2FileEditController: controller),
    );
    await tester.pumpAndSettle();
    controller.zoomOneToOne();
    await tester.pump();

    final TestGesture gesture = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
    );

    addTearDown(gesture.removePointer);
    await gesture.addPointer(location: Offset.zero);
    await gesture.moveTo(
      tester.getTopLeft(find.byKey(ValueKey('MPListenerWidget|$mpID'))) +
          const Offset(500, 200),
    );
    await tester.pump();

    final Finder loupe = find.byKey(ValueKey('MPLoupe|$mpID'));

    expect(find.byType(MPBaseLayersWidget), findsNWidgets(2));
    expect(
      find.descendant(of: loupe, matching: find.byType(MPBaseLayersWidget)),
      findsOneWidget,
    );
    expect(find.byType(MPIDEBridgeOverlayTooltipWidget), findsOneWidget);
    expect(
      find.descendant(
        of: loupe,
        matching: find.byType(MPIDEBridgeOverlayTooltipWidget),
      ),
      findsNothing,
    );

    bridge.setOverlay(<String, Object?>{
      'file': controller.th2File.filename,
      'layer': 'git',
      'items': <Object?>[
        <String, Object?>{'firstLine': 4, 'lastLine': 8, 'style': 'modified'},
      ],
    });
    await tester.pump();

    /// The halos are one of the painters of the layers under the selected
    /// elements, between the scraps and the elements.
    Iterable<MPIDEBridgeOverlayPainter> halosPaintersOf(String key) =>
        (tester
                    .widget<CustomPaint>(
                      find.descendant(
                        of: find.byKey(ValueKey(key)),
                        matching: find.byType(CustomPaint),
                      ),
                    )
                    .painter!
                as THElementsPainter)
            .painters
            .whereType<MPIDEBridgeOverlayPainter>();

    CustomPainter halosPainter() =>
        halosPaintersOf('MPBaseLayersWidget|$mpID').single;

    expect(halosPaintersOf('loupe|MPBaseLayersWidget|$mpID'), hasLength(1));

    final CustomPainter beforePan = halosPainter();

    /// A pan repaints the same halos; a zoom makes them again.
    controller.moveCanvasByScreenDelta(const Offset(10, 0));
    await tester.pump();
    expect(halosPainter(), same(beforePan));

    controller.setCanvasScale(controller.canvasScale * 2.0);
    await tester.pump();
    expect(halosPainter(), isNot(same(beforePan)));
  });
}
