// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:mapiah/src/auxiliary/mp_ide_bridge_endpoint.dart';
import 'package:mapiah/src/auxiliary/mp_ide_bridge_framing.dart';
import 'package:mapiah/src/controllers/mp_autosave_controller.dart';
import 'package:material_ui/material_ui.dart';

/// A pointer activity the test drives.
class IDEBridgeFakePointerActivity implements MPPointerActivity {
  @override
  bool isPointerDown = false;

  @override
  VoidCallback? onPointersReleased;

  bool isDisposed = false;

  /// Lifts the pointer, as the end of a drag does.
  void release() {
    isPointerDown = false;
    onPointersReleased?.call();
  }

  @override
  void dispose() {
    isDisposed = true;
  }
}

/// A fake IDE for the IDE bridge's controller tests: listens on a loopback
/// port, answers `initialize` when the token matches (and closes the socket
/// without answering when it doesn't, as the protocol says), records every
/// message Mapiah sends and can send messages to Mapiah.
class IDEBridgeFakePeer {
  final String expectedToken;
  final String serverName;
  final ServerSocket _server;
  final MPIDEBridgeFrameDecoder _decoder = MPIDEBridgeFrameDecoder();
  final List<Map<String, Object?>> received = <Map<String, Object?>>[];
  final StreamController<Map<String, Object?>> _messages =
      StreamController<Map<String, Object?>>.broadcast();
  final Completer<void> _connected = Completer<void>();
  Socket? _socket;
  int _nextRequestID = 1000;

  IDEBridgeFakePeer._(this._server, this.expectedToken, this.serverName) {
    _server.listen(_onConnection);
  }

  static Future<IDEBridgeFakePeer> start({
    String expectedToken = 'secret',
    String serverName = 'FakeIDE',
  }) async {
    final ServerSocket server = await ServerSocket.bind(
      InternetAddress.loopbackIPv4,
      0,
    );

    return IDEBridgeFakePeer._(server, expectedToken, serverName);
  }

  MPIDEBridgeEndpoint get endpoint =>
      MPIDEBridgeEndpoint(host: '127.0.0.1', port: _server.port);

  /// Completes when Mapiah connected.
  Future<void> get connected => _connected.future;

  void _onConnection(Socket socket) {
    _socket = socket;
    if (!_connected.isCompleted) {
      _connected.complete();
    }
    socket.listen((List<int> chunk) {
      for (final String body in _decoder.add(chunk)) {
        _onMessage(jsonDecode(body) as Map<String, Object?>);
      }
    }, onError: (Object _) {});
  }

  void _onMessage(Map<String, Object?> message) {
    received.add(message);
    _messages.add(message);

    if (message['method'] != 'initialize') {
      return;
    }

    final Map<String, Object?> params =
        message['params']! as Map<String, Object?>;

    if (params['token'] != expectedToken) {
      _socket?.destroy();

      return;
    }

    send(<String, Object?>{
      'jsonrpc': '2.0',
      'id': message['id'],
      'result': <String, Object?>{
        'protocolVersion': 1,
        'server': <String, Object?>{'name': serverName, 'version': '0.0.1'},
        'capabilities': <String>['reveal'],
      },
    });
  }

  void send(Map<String, Object?> message) {
    _socket?.add(MPIDEBridgeFraming.encode(message));
  }

  void notify(String method, Map<String, Object?> params) {
    send(<String, Object?>{
      'jsonrpc': '2.0',
      'method': method,
      'params': params,
    });
  }

  /// Sends a request and waits for Mapiah's answer.
  Future<Map<String, Object?>> request(
    String method,
    Map<String, Object?> params,
  ) {
    final int id = _nextRequestID++;
    final Future<Map<String, Object?>> answer = waitFor(
      (Map<String, Object?> message) =>
          (message['id'] == id) && !message.containsKey('method'),
    );

    send(<String, Object?>{
      'jsonrpc': '2.0',
      'id': id,
      'method': method,
      'params': params,
    });

    return answer;
  }

  /// The messages received with [method], in order.
  List<Map<String, Object?>> withMethod(String method) => received
      .where((Map<String, Object?> message) => message['method'] == method)
      .toList();

  /// The first message, already received or still to come, that [test]
  /// accepts. Fails after [timeout].
  Future<Map<String, Object?>> waitFor(
    bool Function(Map<String, Object?> message) test, {
    Duration timeout = const Duration(seconds: 5),
  }) {
    for (final Map<String, Object?> message in received) {
      if (test(message)) {
        return Future<Map<String, Object?>>.value(message);
      }
    }

    return _messages.stream.firstWhere(test).timeout(timeout);
  }

  /// The next message with [method], counting those already received after
  /// the first [after] of them.
  Future<Map<String, Object?>> waitForMethod(
    String method, {
    int after = 0,
    Duration timeout = const Duration(seconds: 5),
  }) async {
    final Stopwatch stopwatch = Stopwatch()..start();

    while (stopwatch.elapsed < timeout) {
      final List<Map<String, Object?>> matching = withMethod(method);

      if (matching.length > after) {
        return matching[after];
      }

      await Future<void>.delayed(const Duration(milliseconds: 10));
    }

    throw TimeoutException('No "$method" message', timeout);
  }

  Future<void> close() async {
    _socket?.destroy();
    await _server.close();
    await _messages.close();
  }
}
