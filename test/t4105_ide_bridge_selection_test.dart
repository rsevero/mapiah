// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/mp_ide_bridge_controller.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:path/path.dart' as p;

import 'ide_bridge_test_aux.dart';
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

/// The IDE bridge's `selection/changed` and `reveal` (also in workspace
/// windows other than the active one), against a fake IDE.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  late IDEBridgeFakePeer peer;
  late MPIDEBridgeController bridge;
  late int raiseCount;
  late IDEBridgeFakePointerActivity pointer;

  setUp(() async {
    await TH2TextModeTestAux.setUp();
    raiseCount = 0;
    pointer = IDEBridgeFakePointerActivity();
    peer = await IDEBridgeFakePeer.start();
    bridge = MPIDEBridgeController(
      pointerActivityFactory: () => pointer,
      raiseWindow: () async {
        raiseCount++;
      },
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

  test('a selection is sent once it settles, with its lines', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );
    final THElement p1 = controller.th2File.elementByTHID('p1');
    final THElement l1 = controller.th2File.elementByTHID('l1');

    await connect();
    controller.setActiveScrapByChildElement(p1);
    controller.selectionController.setSelectedElements(<THElement>[
      p1,
    ], setState: true);
    controller.selectionController.setSelectedElements(<THElement>[
      p1,
      l1,
    ], setState: true);

    final Map<String, Object?> message = await peer.waitForMethod(
      'selection/changed',
    );
    final Map<String, Object?> params =
        message['params']! as Map<String, Object?>;

    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(peer.withMethod('selection/changed'), hasLength(1));
    expect(params['file'], controller.th2File.filename);
    expect(params['dirty'], isFalse);
    expect(params['cause'], 'user');
    expect(params.containsKey('inReplyTo'), isFalse);
    expect(params['seq'], isA<int>());
    expect((params['elements']! as List<Object?>).toSet(), <Object?>{
      <String, Object?>{
        'kind': 'point',
        'type': 'station',
        'id': 'p1',
        'name': '1@a',
        'scrap': 's1',
        'firstLine': 3,
        'lastLine': 3,
      },
      <String, Object?>{
        'kind': 'line',
        'type': 'wall',
        'id': 'l1',
        'scrap': 's1',
        'firstLine': 4,
        'lastLine': 8,
      },
    });
  });

  test('a selection made during a drag is sent after it', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );
    final THElement p1 = controller.th2File.elementByTHID('p1');

    await connect();
    pointer.isPointerDown = true;
    controller.setActiveScrapByChildElement(p1);
    controller.selectionController.setSelectedElements(<THElement>[
      p1,
    ], setState: true);
    await Future<void>.delayed(const Duration(milliseconds: 400));

    expect(peer.withMethod('selection/changed'), isEmpty);

    pointer.release();

    expect(await peer.waitForMethod('selection/changed'), isNotNull);
  });

  test('reveal selects the owners of the lines and answers', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );
    final String file = controller.th2File.filename;
    final THElement p3 = controller.th2File.elementByTHID('p3');

    await connect();
    peer.notify('reveal', <String, Object?>{
      'seq': 41,
      'targets': <Object?>[
        <String, Object?>{'file': file, 'firstLine': 12, 'lastLine': 12},
      ],
    });

    final Map<String, Object?> message = await peer.waitForMethod(
      'selection/changed',
    );
    final Map<String, Object?> params =
        message['params']! as Map<String, Object?>;

    expect(controller.activeScrapID, p3.parentMPID);
    expect(controller.selectionController.mpSelectedElementsLogical.keys, <int>[
      p3.mpID,
    ]);
    expect(params['cause'], 'reveal');
    expect(params['inReplyTo'], 41);
    expect(raiseCount, 0);
  });

  test('reveal of several lines selects all their elements', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );
    final String file = controller.th2File.filename;

    await connect();
    peer.notify('reveal', <String, Object?>{
      'seq': 1,
      'targets': <Object?>[
        <String, Object?>{'file': file, 'firstLine': 3, 'lastLine': 3},
        <String, Object?>{'file': file, 'firstLine': 9, 'lastLine': 9},
        <String, Object?>{'file': '/no/such/file.th2', 'firstLine': 1},
      ],
      'focus': true,
    });
    await peer.waitForMethod('selection/changed');

    expect(
      controller.selectionController.mpSelectedElementsLogical.keys.toSet(),
      <int>{
        controller.th2File.mpIDByTHID('p1')!,
        controller.th2File.mpIDByTHID('p2')!,
      },
    );
    expect(raiseCount, 1);
  });

  test(
    'reveal prefers a file shown by a window, the active one first',
    () async {
      final TH2FileEditController first = await TH2TextModeTestAux.open(_text);
      final TH2FileEditController second = await TH2TextModeTestAux.open(
        _text,
        name: 'second.th2',
      );
      final String firstFile = first.th2File.filename;
      final String secondFile = second.th2File.filename;
      final MPGeneralController general = MPLocator().mpGeneralController;
      final MPWorkspaceWindowController window = general.addWorkspaceWindow();

      general.moveFileTab(filename: firstFile, targetWindow: window);
      general.setActiveWindow(general.mainWindow);
      await connect();
      peer.notify('reveal', <String, Object?>{
        'seq': 5,
        'targets': <Object?>[
          <String, Object?>{'file': firstFile, 'firstLine': 12},
          <String, Object?>{'file': secondFile, 'firstLine': 3},
        ],
      });

      final Map<String, Object?> inSecond = await peer.waitForMethod(
        'selection/changed',
      );

      expect((inSecond['params']! as Map<String, Object?>)['file'], secondFile);
      expect(second.selectionController.mpSelectedElementsLogical.keys, <int>[
        second.th2File.mpIDByTHID('p1')!,
      ]);
      expect(first.selectionController.mpSelectedElementsLogical, isEmpty);

      peer.notify('reveal', <String, Object?>{
        'seq': 6,
        'targets': <Object?>[
          <String, Object?>{'file': firstFile, 'firstLine': 12},
        ],
      });

      final Map<String, Object?> inFirst = await peer.waitForMethod(
        'selection/changed',
        after: 1,
      );

      expect((inFirst['params']! as Map<String, Object?>)['file'], firstFile);
      expect((inFirst['params']! as Map<String, Object?>)['inReplyTo'], 6);
      expect(first.selectionController.mpSelectedElementsLogical.keys, <int>[
        first.th2File.mpIDByTHID('p3')!,
      ]);
      expect(general.activeWindow, same(window));
      expect(general.mainWindow.activeFilename, secondFile);
    },
  );

  test('reveal of a file that is not open changes nothing', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );

    await connect();
    peer.notify('reveal', <String, Object?>{
      'seq': 2,
      'targets': <Object?>[
        <String, Object?>{
          'file': p.join(Directory.systemTemp.path, 'other.th2'),
          'firstLine': 3,
        },
      ],
    });
    await peer.request(r'$/ping', <String, Object?>{});
    await Future<void>.delayed(const Duration(milliseconds: 300));

    expect(controller.selectionController.mpSelectedElementsLogical, isEmpty);
    expect(peer.withMethod('selection/changed'), isEmpty);
  });

  test('a closed link stops watching the pointer', () async {
    await connect();
    peer.notify('shutdown', <String, Object?>{});
    await waitForClose();

    expect(bridge.isConnected, isFalse);
    expect(pointer.isDisposed, isTrue);
  });
}
