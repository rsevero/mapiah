// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_desktop_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_window_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th2_file_tabs_page_test_aux.dart';
import 'th_test_aux.dart';

const String _fixture =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 0 0 station -id p1 -name 1\n'
    '  line wall -id l1\n'
    '    -50 0\n'
    '    50 0\n'
    '  endline\n'
    'endscrap\n';

void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();
  late List<MethodCall> pointerMoves;

  setUp(() {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    pointerMoves = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(MPDesktopAux.channel, (
          MethodCall call,
        ) async {
          if (call.method == MPDesktopAux.movePointerMethod) {
            pointerMoves.add(call);
          }

          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(MPDesktopAux.channel, null);
  });

  /// Clicks where the point and the line are, which opens the dialog, and
  /// returns the controller and the position of the click in the window.
  Future<(TH2FileEditController, Offset)> clickBothElements(
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final TH2FileEditController controller = mpLocator.mpGeneralController
        .getTH2FileEditController(
          filename: p.join(Directory.systemTemp.path, 'mapiah-t4226.th2'),
          fileBytes: Uint8List.fromList(utf8.encode(_fixture)),
        );

    await tester.runAsync(controller.load);
    await tester.pumpWidget(
      buildTH2FileTabsPageTestApp(th2FileEditController: controller),
    );
    await tester.pumpAndSettle();

    final Offset clickPosition =
        tester.getTopLeft(
          find.byKey(ValueKey('MPListenerWidget|${controller.th2FileMPID}')),
        ) +
        controller.offsetCanvasToScreen(Offset.zero);

    await tester.tapAt(clickPosition);
    await tester.pumpAndSettle();
    expect(find.byType(RadioListTile<int>), findsNWidgets(3));
    expect(pointerMoves, isEmpty);

    return (controller, clickPosition);
  }

  void expectPointerMovedTo(Offset position) {
    final Map<Object?, Object?> arguments =
        pointerMoves.single.arguments as Map<Object?, Object?>;

    expect(
      arguments[MPDesktopAux.pointerXKey] as double,
      moreOrLessEquals(position.dx, epsilon: 0.01),
    );
    expect(
      arguments[MPDesktopAux.pointerYKey] as double,
      moreOrLessEquals(position.dy, epsilon: 0.01),
    );
  }

  testWidgets('choosing an element moves the pointer back over it', (
    WidgetTester tester,
  ) async {
    final (TH2FileEditController controller, Offset clickPosition) =
        await clickBothElements(tester);
    final int lineMPID = controller.th2File.mpIDByTHID('l1')!;

    await tester.tap(
      find.byKey(
        ValueKey('MPMultipleElementsClickedWidget|RadioListTile|$lineMPID'),
      ),
    );
    await tester.pumpAndSettle();

    expect(controller.selectionController.mpSelectedElementsLogical.keys, <int>[
      lineMPID,
    ]);
    expectPointerMovedTo(clickPosition);
  });

  testWidgets('so does choosing all of them', (WidgetTester tester) async {
    final (TH2FileEditController controller, Offset clickPosition) =
        await clickBothElements(tester);

    await tester.tap(find.byType(RadioListTile<int>).first);
    await tester.pumpAndSettle();

    expect(
      controller.selectionController.mpSelectedElementsLogical,
      hasLength(2),
    );
    expectPointerMovedTo(clickPosition);
  });

  testWidgets('closing the dialog without choosing leaves the pointer alone', (
    WidgetTester tester,
  ) async {
    final (TH2FileEditController controller, _) = await clickBothElements(
      tester,
    );

    controller.overlayWindowController.setShowOverlayWindow(
      MPWindowType.multipleElementsClicked,
      false,
    );
    await tester.pumpAndSettle();

    expect(controller.selectionController.mpSelectedElementsLogical, isEmpty);
    expect(pointerMoves, isEmpty);
  });
}
