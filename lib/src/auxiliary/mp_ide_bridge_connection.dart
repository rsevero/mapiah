// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:mapiah/src/auxiliary/mp_ide_bridge_framing.dart';
import 'package:mapiah/src/constants/mp_constants.dart';

/// JSON-RPC 2.0 error codes the IDE bridge sends.
class MPIDEBridgeErrorCode {
  static const int parseError = -32700;
  static const int invalidRequest = -32600;
  static const int methodNotFound = -32601;
  static const int invalidParams = -32602;
  static const int internalError = -32603;
}

/// An error answer to a request, sent or received.
class MPIDEBridgeRPCException implements Exception {
  final int code;
  final String message;

  const MPIDEBridgeRPCException({required this.code, required this.message});

  @override
  String toString() => 'MPIDEBridgeRPCException($code): $message';
}

/// The request was not answered because the connection closed first.
class MPIDEBridgeClosedException implements Exception {
  const MPIDEBridgeClosedException();

  @override
  String toString() => 'MPIDEBridgeClosedException: the connection closed';
}

/// Answers one incoming request with its result, or throws an
/// [MPIDEBridgeRPCException]. A method it doesn't know throws one with
/// [MPIDEBridgeErrorCode.methodNotFound].
typedef MPIDEBridgeRequestHandler = Future<Object?> Function(
  String method,
  Map<String, Object?> params,
);

/// Handles one incoming notification. Unknown methods are ignored.
typedef MPIDEBridgeNotificationHandler = void Function(
  String method,
  Map<String, Object?> params,
);

/// One JSON-RPC 2.0 peer over a socket, with LSP-style framing: sends
/// requests and notifications, answers incoming requests and dispatches
/// incoming notifications. Knows nothing about Mapiah.
class MPIDEBridgeConnection {
  final Socket _socket;
  final MPIDEBridgeRequestHandler onRequest;
  final MPIDEBridgeNotificationHandler onNotification;

  /// Called once, when the connection closes for any reason.
  final void Function() onClosed;

  /// Receives what went wrong: unreadable messages and socket errors.
  final void Function(String message, Object? error) onError;

  final MPIDEBridgeFrameDecoder _decoder = MPIDEBridgeFrameDecoder();
  final Map<int, Completer<Object?>> _pendingRequests =
      <int, Completer<Object?>>{};
  late final StreamSubscription<List<int>> _subscription;
  int _nextRequestID = 1;
  bool _isClosed = false;

  MPIDEBridgeConnection({
    required Socket socket,
    required this.onRequest,
    required this.onNotification,
    required this.onClosed,
    required this.onError,
  }) : _socket = socket {
    _subscription = _socket.listen(
      _onBytes,
      onError: (Object error) {
        onError('IDE bridge socket error', error);
        close();
      },
      onDone: close,
      cancelOnError: true,
    );
  }

  bool get isClosed => _isClosed;

  /// Sends a request and waits for its answer, at most [timeout]. Throws
  /// [MPIDEBridgeRPCException] for an error answer,
  /// [MPIDEBridgeClosedException] when the connection closes first and
  /// [TimeoutException] when no answer comes in time.
  Future<Object?> request(
    String method,
    Map<String, Object?> params, {
    Duration timeout = mpIDEBridgeRequestTimeout,
  }) {
    if (_isClosed) {
      return Future<Object?>.error(const MPIDEBridgeClosedException());
    }

    final int id = _nextRequestID++;
    final Completer<Object?> completer = Completer<Object?>();

    _pendingRequests[id] = completer;
    _send(<String, Object?>{
      'jsonrpc': '2.0',
      'id': id,
      'method': method,
      'params': params,
    });

    return completer.future.timeout(
      timeout,
      onTimeout: () {
        _pendingRequests.remove(id);
        throw TimeoutException('No answer to "$method"', timeout);
      },
    );
  }

  /// Sends a notification. Does nothing once closed.
  void notify(String method, Map<String, Object?> params) {
    _send(<String, Object?>{
      'jsonrpc': '2.0',
      'method': method,
      'params': params,
    });
  }

  /// Closes the socket and fails the requests still waiting. Safe to call
  /// more than once.
  void close() {
    if (_isClosed) {
      return;
    }

    _isClosed = true;
    unawaited(_subscription.cancel());
    _socket.destroy();

    final List<Completer<Object?>> pending = _pendingRequests.values.toList();

    _pendingRequests.clear();
    for (final Completer<Object?> completer in pending) {
      if (!completer.isCompleted) {
        completer.completeError(const MPIDEBridgeClosedException());
      }
    }

    onClosed();
  }

  void _send(Map<String, Object?> message) {
    if (_isClosed) {
      return;
    }

    try {
      _socket.add(MPIDEBridgeFraming.encode(message));
    } on Object catch (error) {
      onError('IDE bridge send failed', error);
      close();
    }
  }

  void _onBytes(List<int> chunk) {
    final List<String> bodies;

    try {
      bodies = _decoder.add(chunk);
    } on Object catch (error) {
      /// The stream can't be framed any more: nothing after this can be
      /// read.
      onError('IDE bridge framing error', error);
      close();

      return;
    }

    for (final String body in bodies) {
      if (_isClosed) {
        return;
      }
      _onBody(body);
    }
  }

  void _onBody(String body) {
    final Object? decoded;

    try {
      decoded = jsonDecode(body);
    } on FormatException catch (error) {
      onError('IDE bridge message is not JSON', error);
      _sendError(
        id: null,
        code: MPIDEBridgeErrorCode.parseError,
        message: 'Parse error',
      );

      return;
    }

    if (decoded is! Map<String, Object?>) {
      _sendError(
        id: null,
        code: MPIDEBridgeErrorCode.invalidRequest,
        message: 'Invalid request',
      );

      return;
    }

    _onMessage(decoded);
  }

  void _onMessage(Map<String, Object?> message) {
    final Object? method = message['method'];
    final Object? id = message['id'];

    if (method is! String) {
      _onResponse(id: id, message: message);

      return;
    }

    final Object? rawParams = message['params'];
    final Map<String, Object?> params = (rawParams is Map<String, Object?>)
        ? rawParams
        : <String, Object?>{};

    if (!message.containsKey('id')) {
      _onNotification(method, params);

      return;
    }

    unawaited(_answer(id: id, method: method, params: params));
  }

  void _onNotification(String method, Map<String, Object?> params) {
    try {
      onNotification(method, params);
    } on Object catch (error) {
      onError('IDE bridge notification "$method" failed', error);
    }
  }

  Future<void> _answer({
    required Object? id,
    required String method,
    required Map<String, Object?> params,
  }) async {
    try {
      final Object? result = await onRequest(method, params);

      _send(<String, Object?>{'jsonrpc': '2.0', 'id': id, 'result': result});
    } on MPIDEBridgeRPCException catch (error) {
      _sendError(id: id, code: error.code, message: error.message);
    } on Object catch (error) {
      onError('IDE bridge request "$method" failed', error);
      _sendError(
        id: id,
        code: MPIDEBridgeErrorCode.internalError,
        message: error.toString(),
      );
    }
  }

  void _onResponse({
    required Object? id,
    required Map<String, Object?> message,
  }) {
    final Completer<Object?>? completer = (id is int)
        ? _pendingRequests.remove(id)
        : null;

    if (completer == null) {
      onError('IDE bridge answer to no pending request: id $id', null);

      return;
    }

    final Object? error = message['error'];

    if (error is Map<String, Object?>) {
      final Object? code = error['code'];
      final Object? errorMessage = error['message'];

      completer.completeError(
        MPIDEBridgeRPCException(
          code: (code is int) ? code : MPIDEBridgeErrorCode.internalError,
          message: (errorMessage is String) ? errorMessage : '',
        ),
      );

      return;
    }

    completer.complete(message['result']);
  }

  void _sendError({
    required Object? id,
    required int code,
    required String message,
  }) {
    _send(<String, Object?>{
      'jsonrpc': '2.0',
      'id': id,
      'error': <String, Object?>{'code': code, 'message': message},
    });
  }
}
