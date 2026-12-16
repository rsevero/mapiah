// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_ide_bridge_endpoint.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/commands/factories/mp_command_factory.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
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

/// The IDE bridge's link: handshake, `$/ping`, `document/*`,
/// `document/open` (also of a tab in another workspace window) and
/// `window/focus`, against a fake IDE.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  late IDEBridgeFakePeer peer;
  late MPIDEBridgeController bridge;
  late int raiseCount;

  setUp(() async {
    await TH2TextModeTestAux.setUp();
    raiseCount = 0;
    peer = await IDEBridgeFakePeer.start();
    bridge = MPIDEBridgeController(
      raiseWindow: () async {
        raiseCount++;
      },
      clientVersion: '9.9.9',
    );
  });

  tearDown(() async {
    bridge.stop();
    await peer.close();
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

  test('the handshake sends initialize then initialized', () async {
    await connect();

    final Map<String, Object?> initialize = peer
        .withMethod('initialize')
        .single;

    expect(initialize['params'], <String, Object?>{
      'protocolVersion': 1,
      'token': 'secret',
      'client': <String, Object?>{'name': 'Mapiah', 'version': '9.9.9'},
      'capabilities': mpIDEBridgeCapabilities,
    });
    expect(await peer.waitForMethod('initialized'), isNotNull);
    expect(bridge.isEnabled, isTrue);
    expect(bridge.isConnected, isTrue);
    expect(bridge.peerName, 'FakeIDE');
  });

  test('a wrong token leaves the link off', () async {
    final bool isLinked = await bridge.start(
      endpoint: peer.endpoint,
      token: 'wrong',
    );

    expect(isLinked, isFalse);
    expect(bridge.isEnabled, isTrue);
    expect(bridge.isConnected, isFalse);
    expect(bridge.peerName, isNull);
  });

  test('no IDE listening leaves the link off', () async {
    final ServerSocket server = await ServerSocket.bind(
      InternetAddress.loopbackIPv4,
      0,
    );
    final int port = server.port;

    await server.close();

    expect(
      await bridge.start(
        endpoint: MPIDEBridgeEndpoint(host: '127.0.0.1', port: port),
        token: 'secret',
      ),
      isFalse,
    );
    expect(bridge.isConnected, isFalse);
  });

  test('ping is answered and unknown requests get -32601', () async {
    await connect();

    final Map<String, Object?> ping = await peer.request(
      r'$/ping',
      <String, Object?>{},
    );
    final Map<String, Object?> unknown = await peer.request(
      'future/thing',
      <String, Object?>{},
    );

    expect(ping['result'], <String, Object?>{});
    expect((unknown['error']! as Map<String, Object?>)['code'], -32601);
  });

  test('open files are announced, then closes and saves', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );
    final String file = controller.th2File.filename;

    await connect();

    final Map<String, Object?> opened = await peer.waitForMethod(
      'document/opened',
    );

    expect(opened['params'], <String, Object?>{'file': file});

    final THElement p2 = controller.th2File.elementByTHID('p2');

    controller.setActiveScrapByChildElement(p2);
    controller.execute(
      MPCommandFactory.removeElements(
        mpIDs: <int>[p2.mpID],
        th2File: controller.th2File,
      ),
    );

    expect(
      (await peer.waitForMethod('document/dirty'))['params'],
      <String, Object?>{'file': file, 'dirty': true},
    );

    await controller.saveTH2File();

    expect(
      (await peer.waitForMethod('document/saved'))['params'],
      <String, Object?>{'file': file},
    );
    expect(
      (await peer.waitForMethod('document/dirty', after: 1))['params'],
      <String, Object?>{'file': file, 'dirty': false},
    );

    controller.close();

    expect(
      (await peer.waitForMethod('document/closed'))['params'],
      <String, Object?>{'file': file},
    );
  });

  test('document/open opens a file in a tab and raises the window', () async {
    final Directory directory = TH2TextModeTestAux.tempDirectory();
    final String file = p.join(directory.path, 'second.th2');

    File(file).writeAsStringSync(_text);
    await connect();

    final Map<String, Object?> answer = await peer.request('document/open', {
      'file': file,
    });
    final Map<String, Object?> missing = await peer.request('document/open', {
      'file': p.join(directory.path, 'missing.th2'),
      'focus': false,
    });

    expect(answer['result'], <String, Object?>{'ok': true});
    expect((missing['result']! as Map<String, Object?>)['ok'], isFalse);
    expect(locator.mpGeneralController.hasOpenTab(file), isTrue);
    expect(raiseCount, 1);
    expect(
      (await peer.waitForMethod('document/opened'))['params'],
      <String, Object?>{'file': p.normalize(file)},
    );
  });

  test('a tab moved to another window stays open, and shows there', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );
    final String file = controller.th2File.filename;
    final MPGeneralController general = locator.mpGeneralController;

    await connect();
    await peer.waitForMethod('document/opened');

    final MPWorkspaceWindowController window = general.addWorkspaceWindow();

    general.moveFileTab(filename: file, targetWindow: window);
    general.setActiveWindow(general.mainWindow);

    final Map<String, Object?> answer = await peer.request('document/open', {
      'file': file,
      'focus': false,
    });

    expect(answer['result'], <String, Object?>{'ok': true});
    expect(general.windowForFile(file), same(window));
    expect(general.activeWindow, same(window));
    expect(window.activeFilename, file);
    expect(general.mainWindow.openFileOrder, isEmpty);
    expect(peer.withMethod('document/opened'), hasLength(1));
    expect(peer.withMethod('document/closed'), isEmpty);
  });

  test('window/focus raises the window', () async {
    await connect();
    peer.notify('window/focus', <String, Object?>{});
    await peer.request(r'$/ping', <String, Object?>{});

    expect(raiseCount, 1);
  });

  test('a closed link clears the state', () async {
    await connect();
    peer.notify('shutdown', <String, Object?>{});
    await waitForClose();

    expect(bridge.isConnected, isFalse);
    expect(bridge.isEnabled, isTrue);
    expect(bridge.peerName, isNull);
  });
}
