// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_ide_bridge_connection.dart';
import 'package:mapiah/src/auxiliary/mp_ide_bridge_framing.dart';

/// A connected pair: Mapiah's side as an [MPIDEBridgeConnection] and the
/// raw socket of the other side.
class _Pair {
  final MPIDEBridgeConnection connection;
  final Socket peer;
  final List<Map<String, Object?>> peerReceived;
  final List<(String, Map<String, Object?>)> notifications;
  final Completer<void> closed;
  final ServerSocket server;

  _Pair({
    required this.connection,
    required this.peer,
    required this.peerReceived,
    required this.notifications,
    required this.closed,
    required this.server,
  });

  void peerSend(Map<String, Object?> message) {
    peer.add(MPIDEBridgeFraming.encode(message));
  }

  Future<Map<String, Object?>> peerWaitFor(
    bool Function(Map<String, Object?>) test,
  ) async {
    final Stopwatch stopwatch = Stopwatch()..start();

    while (stopwatch.elapsed < const Duration(seconds: 5)) {
      for (final Map<String, Object?> message in peerReceived) {
        if (test(message)) {
          return message;
        }
      }
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }

    throw TimeoutException('No matching message');
  }

  Future<void> dispose() async {
    connection.close();
    peer.destroy();
    await server.close();
  }
}

Future<_Pair> _connect() async {
  final ServerSocket server = await ServerSocket.bind(
    InternetAddress.loopbackIPv4,
    0,
  );
  final Completer<Socket> accepted = Completer<Socket>();

  server.listen(accepted.complete);

  final Socket socket = await Socket.connect('127.0.0.1', server.port);
  final Socket peer = await accepted.future;
  final List<Map<String, Object?>> peerReceived = <Map<String, Object?>>[];
  final MPIDEBridgeFrameDecoder decoder = MPIDEBridgeFrameDecoder();
  final List<(String, Map<String, Object?>)> notifications =
      <(String, Map<String, Object?>)>[];
  final Completer<void> closed = Completer<void>();

  peer.listen((List<int> chunk) {
    for (final String body in decoder.add(chunk)) {
      peerReceived.add(jsonDecode(body) as Map<String, Object?>);
    }
  }, onError: (Object _) {});

  final MPIDEBridgeConnection connection = MPIDEBridgeConnection(
    socket: socket,
    onRequest: (String method, Map<String, Object?> params) async {
      if (method == 'echo') {
        return params;
      }
      if (method == 'fail') {
        throw StateError('boom');
      }
      throw MPIDEBridgeRPCException(
        code: MPIDEBridgeErrorCode.methodNotFound,
        message: 'Method not found: $method',
      );
    },
    onNotification: (String method, Map<String, Object?> params) {
      notifications.add((method, params));
    },
    onClosed: () {
      if (!closed.isCompleted) {
        closed.complete();
      }
    },
    onError: (String message, Object? error) {},
  );

  return _Pair(
    connection: connection,
    peer: peer,
    peerReceived: peerReceived,
    notifications: notifications,
    closed: closed,
    server: server,
  );
}

void main() {
  test('a request is answered with its result', () async {
    final _Pair pair = await _connect();

    addTearDown(pair.dispose);

    final Future<Object?> answer = pair.connection.request('initialize', {
      'token': 't',
    });
    final Map<String, Object?> sent = await pair.peerWaitFor(
      (Map<String, Object?> message) => message['method'] == 'initialize',
    );

    expect(sent['jsonrpc'], '2.0');
    expect(sent['params'], <String, Object?>{'token': 't'});
    pair.peerSend(<String, Object?>{
      'jsonrpc': '2.0',
      'id': sent['id'],
      'result': <String, Object?>{'ok': true},
    });
    expect(await answer, <String, Object?>{'ok': true});
  });

  test('an error answer fails the request', () async {
    final _Pair pair = await _connect();

    addTearDown(pair.dispose);

    final Future<Object?> answer = pair.connection.request('x', {});
    final Map<String, Object?> sent = await pair.peerWaitFor(
      (Map<String, Object?> message) => message['method'] == 'x',
    );

    pair.peerSend(<String, Object?>{
      'jsonrpc': '2.0',
      'id': sent['id'],
      'error': <String, Object?>{'code': -32601, 'message': 'nope'},
    });
    await expectLater(
      answer,
      throwsA(
        isA<MPIDEBridgeRPCException>().having(
          (MPIDEBridgeRPCException e) => e.code,
          'code',
          -32601,
        ),
      ),
    );
  });

  test('closing the socket fails the pending requests', () async {
    final _Pair pair = await _connect();

    addTearDown(pair.dispose);

    final Future<Object?> answer = pair.connection.request('initialize', {});

    await pair.peerWaitFor(
      (Map<String, Object?> message) => message['method'] == 'initialize',
    );
    pair.peer.destroy();
    await expectLater(answer, throwsA(isA<MPIDEBridgeClosedException>()));
    await pair.closed.future.timeout(const Duration(seconds: 5));
    expect(pair.connection.isClosed, isTrue);
  });

  test('incoming requests are dispatched and answered', () async {
    final _Pair pair = await _connect();

    addTearDown(pair.dispose);

    pair.peerSend(<String, Object?>{
      'jsonrpc': '2.0',
      'id': 7,
      'method': 'echo',
      'params': <String, Object?>{'a': 'é'},
    });

    final Map<String, Object?> answer = await pair.peerWaitFor(
      (Map<String, Object?> message) => message['id'] == 7,
    );

    expect(answer['result'], <String, Object?>{'a': 'é'});
  });

  test('an unknown request gets -32601, a failing one -32603', () async {
    final _Pair pair = await _connect();

    addTearDown(pair.dispose);

    pair.peerSend(<String, Object?>{
      'jsonrpc': '2.0',
      'id': 'a',
      'method': 'future/method',
      'params': <String, Object?>{},
    });
    pair.peerSend(<String, Object?>{
      'jsonrpc': '2.0',
      'id': 'b',
      'method': 'fail',
    });

    final Map<String, Object?> unknown = await pair.peerWaitFor(
      (Map<String, Object?> message) => message['id'] == 'a',
    );
    final Map<String, Object?> failing = await pair.peerWaitFor(
      (Map<String, Object?> message) => message['id'] == 'b',
    );

    expect((unknown['error']! as Map<String, Object?>)['code'], -32601);
    expect((failing['error']! as Map<String, Object?>)['code'], -32603);
  });

  test('notifications are dispatched and never answered', () async {
    final _Pair pair = await _connect();

    addTearDown(pair.dispose);

    pair.peerSend(<String, Object?>{
      'jsonrpc': '2.0',
      'method': 'some/notification',
      'params': <String, Object?>{'x': 1, 'unknownField': true},
    });
    pair.peerSend(<String, Object?>{
      'jsonrpc': '2.0',
      'id': 9,
      'method': 'echo',
      'params': <String, Object?>{},
    });
    await pair.peerWaitFor(
      (Map<String, Object?> message) => message['id'] == 9,
    );

    expect(pair.notifications, hasLength(1));
    expect(pair.notifications.single.$1, 'some/notification');
    expect(pair.peerReceived, hasLength(1));
  });

  test('a body that is not JSON gets a parse error', () async {
    final _Pair pair = await _connect();

    addTearDown(pair.dispose);

    final List<int> body = utf8.encode('{not json');

    pair.peer.add(<int>[
      ...ascii.encode('Content-Length: ${body.length}\r\n\r\n'),
      ...body,
    ]);

    final Map<String, Object?> answer = await pair.peerWaitFor(
      (Map<String, Object?> message) => message.containsKey('error'),
    );

    expect((answer['error']! as Map<String, Object?>)['code'], -32700);
    expect(pair.connection.isClosed, isFalse);
  });

  test('a stream that can not be framed closes the connection', () async {
    final _Pair pair = await _connect();

    addTearDown(pair.dispose);

    pair.peer.add(ascii.encode('Content-Length: nope\r\n\r\n'));
    await pair.closed.future.timeout(const Duration(seconds: 5));
    expect(pair.connection.isClosed, isTrue);
  });
}
