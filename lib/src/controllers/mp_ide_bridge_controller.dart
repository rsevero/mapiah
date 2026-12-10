// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:io';

import 'package:mapiah/src/auxiliary/mp_ide_bridge_connection.dart';
import 'package:mapiah/src/auxiliary/mp_ide_bridge_endpoint.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_project/th2_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_file_node.dart';
import 'package:mobx/mobx.dart';
import 'package:path/path.dart' as p;

part 'mp_ide_bridge_controller.g.dart';

/// Opens the connection to the IDE.
typedef MPIDEBridgeSocketConnector = Future<Socket> Function(
  MPIDEBridgeEndpoint endpoint,
);

/// What one open `.th2` tab last told the IDE.
class _MPIDEBridgeDocumentState {
  final TH2FileEditController? controller;
  final bool isDirty;
  final int diskTextRevision;

  const _MPIDEBridgeDocumentState({
    required this.controller,
    required this.isDirty,
    required this.diskTextRevision,
  });
}

class MPIDEBridgeController = MPIDEBridgeControllerBase
    with _$MPIDEBridgeController;

/// The live link with an IDE: Mapiah connects to the IDE named by
/// `--ide_bridge`, tells it about its open `.th2` files and lets it open
/// files and raise the window. Knows files, nothing about the IDE's
/// projects. Does nothing unless [start] is called. See
/// `docs/ide_bridge_protocol.md`.
abstract class MPIDEBridgeControllerBase with Store {
  MPIDEBridgeControllerBase({
    MPGeneralController? generalController,
    MPIDEBridgeSocketConnector? connectSocket,
    Future<void> Function()? raiseWindow,
    this.clientVersion = '',
  }) : _generalController = generalController,
       _connectSocket = connectSocket ?? _defaultConnectSocket,
       raiseWindow = raiseWindow ?? _noRaiseWindow;

  final MPGeneralController? _generalController;
  final MPIDEBridgeSocketConnector _connectSocket;

  /// Raises Mapiah's window. The app sets the platform's.
  Future<void> Function() raiseWindow;

  /// Sent as the client's version in `initialize`.
  String clientVersion;

  /// Whether the bridge was asked for, connected or not.
  @readonly
  bool _isEnabled = false;

  @readonly
  bool _isConnected = false;

  /// The IDE's name, from its answer to `initialize`, while connected.
  @readonly
  String? _peerName;

  MPIDEBridgeConnection? _connection;
  final List<ReactionDisposer> _reactionDisposers = <ReactionDisposer>[];

  Map<String, _MPIDEBridgeDocumentState> _documents =
      <String, _MPIDEBridgeDocumentState>{};

  MPGeneralController get _general =>
      _generalController ?? MPLocator().mpGeneralController;

  static Future<Socket> _defaultConnectSocket(MPIDEBridgeEndpoint endpoint) {
    return Socket.connect(
      endpoint.host,
      endpoint.port,
      timeout: mpIDEBridgeConnectTimeout,
    );
  }

  static Future<void> _noRaiseWindow() async {}

  /// Connects to the IDE at [endpoint] and shakes hands with [token]. A
  /// failure is only logged: Mapiah works as without the bridge, and the
  /// status bar says the link is off. Returns whether the link is up.
  Future<bool> start({
    required MPIDEBridgeEndpoint endpoint,
    required String token,
  }) async {
    _setEnabled();

    final Socket socket;

    try {
      socket = await _connectSocket(endpoint);
    } on Object catch (error) {
      _log('Could not connect to the IDE at $endpoint', error);

      return false;
    }

    final MPIDEBridgeConnection connection = MPIDEBridgeConnection(
      socket: socket,
      onRequest: _onRequest,
      onNotification: _onNotification,
      onClosed: _onConnectionClosed,
      onError: _log,
    );

    _connection = connection;

    return _handshake(connection: connection, token: token);
  }

  @action
  void _setEnabled() {
    _isEnabled = true;
  }

  Future<bool> _handshake({
    required MPIDEBridgeConnection connection,
    required String token,
  }) async {
    final Object? result;

    try {
      result = await connection.request('initialize', <String, Object?>{
        'protocolVersion': mpIDEBridgeProtocolVersion,
        'token': token,
        'client': <String, Object?>{
          'name': mpIDEBridgeClientName,
          'version': clientVersion,
        },
        'capabilities': mpIDEBridgeCapabilities,
      });
    } on Object catch (error) {
      _log('The IDE refused or did not answer the handshake', error);
      connection.close();

      return false;
    }

    final String? peerName = _peerNameOf(result);

    if (peerName == null) {
      _log('The IDE answered the handshake with an unknown protocol', result);
      connection.close();

      return false;
    }

    connection.notify('initialized', <String, Object?>{});
    _setConnected(peerName);
    _startWatching();

    return true;
  }

  /// The server name of an `initialize` result of a protocol version Mapiah
  /// speaks, or `null`.
  static String? _peerNameOf(Object? result) {
    if (result is! Map<String, Object?>) {
      return null;
    }

    if (result['protocolVersion'] != mpIDEBridgeProtocolVersion) {
      return null;
    }

    final Object? server = result['server'];
    final Object? name = (server is Map<String, Object?>)
        ? server['name']
        : null;

    return ((name is String) && name.isNotEmpty) ? name : 'IDE';
  }

  @action
  void _setConnected(String peerName) {
    _isConnected = true;
    _peerName = peerName;
  }

  /// Closes the link, telling the IDE first.
  void stop() {
    final MPIDEBridgeConnection? connection = _connection;

    if ((connection == null) || connection.isClosed) {
      return;
    }

    connection.notify('shutdown', <String, Object?>{});
    connection.close();
  }

  void _onConnectionClosed() {
    MPLocator().mpLog.i('IDE bridge: the link with the IDE closed');
    _stopWatching();
    _connection = null;
    _setDisconnected();
  }

  @action
  void _setDisconnected() {
    _isConnected = false;
    _peerName = null;
  }

  void _log(String message, Object? error) {
    MPLocator().mpLog.w('IDE bridge: $message', error: error);
  }

  void _notify(String method, Map<String, Object?> params) {
    _connection?.notify(method, params);
  }

  /// Answers the IDE's requests.
  Future<Object?> _onRequest(String method, Map<String, Object?> params) async {
    switch (method) {
      case r'$/ping':
        return <String, Object?>{};
      case 'document/open':
        return _openDocument(params);
      default:
        throw MPIDEBridgeRPCException(
          code: MPIDEBridgeErrorCode.methodNotFound,
          message: 'Method not found: $method',
        );
    }
  }

  /// Handles the IDE's notifications; unknown ones are ignored.
  void _onNotification(String method, Map<String, Object?> params) {
    switch (method) {
      case 'window/focus':
        unawaited(raiseWindow());
      case 'shutdown':
        _connection?.close();
      default:
        return;
    }
  }

  /// The path as Mapiah keys its files: absolute and normalized.
  static String _normalize(String path) => p.normalize(p.absolute(path));

  /// Whether [a] and [b] name the same file: the same normalized path, the
  /// same apart from case on Windows, or the same once symbolic links are
  /// resolved.
  static bool _isSameFile(String a, String b) {
    if (a == b) {
      return true;
    }

    if (Platform.isWindows && (a.toLowerCase() == b.toLowerCase())) {
      return true;
    }

    final String? resolvedA = _resolve(a);

    return (resolvedA != null) && (resolvedA == _resolve(b));
  }

  static String? _resolve(String path) {
    try {
      return File(path).resolveSymbolicLinksSync();
    } on FileSystemException {
      return null;
    }
  }

  /// The key of the open `.th2` tab of [path], or `null` when it has none.
  String? openTH2TabFor(String path) {
    final String normalized = _normalize(path);

    for (final String tab in _openTH2Files()) {
      if (_isSameFile(tab, normalized)) {
        return tab;
      }
    }

    return null;
  }

  /// The open `.th2` tabs that have a file, in every workspace window: new
  /// files have none yet. Moving a tab to another window keeps it here.
  List<String> _openTH2Files() {
    return <String>[
      for (final String filename in _general.allOpenFiles)
        if (isTH2Tab(filename) && !filename.startsWith(mpNewFilePrefix))
          filename,
    ];
  }

  /// `document/open`: opens [params]' file in a tab, or shows its tab, and
  /// raises the window unless `focus` is false.
  Future<Map<String, Object?>> _openDocument(
    Map<String, Object?> params,
  ) async {
    final Object? file = params['file'];

    if ((file is! String) || file.isEmpty) {
      return <String, Object?>{'ok': false, 'error': 'No file given'};
    }

    final String? error = _openTH2File(file);

    if (error != null) {
      return <String, Object?>{'ok': false, 'error': error};
    }

    if (params['focus'] != false) {
      await _raiseWindowOf(file);
    }

    return <String, Object?>{'ok': true};
  }

  /// Raises Mapiah's window, then brings forward the workspace window with
  /// [path]'s tab, when there are several.
  Future<void> _raiseWindowOf(String path) async {
    await raiseWindow();

    final String? tab = openTH2TabFor(path);
    final MPWorkspaceWindowController? window = (tab == null)
        ? null
        : _general.windowForFile(tab);

    if (window != null) {
      MPLocator().mpWindowHost.activate(window);
    }
  }

  /// Opens [path] in a tab, or activates its tab. Returns why it couldn't,
  /// or `null` when it did.
  String? _openTH2File(String path) {
    final String? openTab = openTH2TabFor(path);

    if (openTab != null) {
      _general.addFileTab(openTab);

      return null;
    }

    final String normalized = _normalize(path);

    if (p.extension(normalized).toLowerCase() != '.th2') {
      return 'Not a .th2 file: $path';
    }

    if (!File(normalized).existsSync()) {
      return 'File not found: $path';
    }

    final THProjectFileNode? node = MPLocator().thProjectController
        .nodeByCanonicalPath(normalized);

    if (node is TH2FileNode) {
      _general.getTH2FileEditController(filename: normalized);
      _general.addFileTab(normalized);
    } else {
      _general.openStandaloneTH2File(normalized);
    }

    return null;
  }

  void _startWatching() {
    _documents = <String, _MPIDEBridgeDocumentState>{};
    _reactionDisposers.add(autorun((_) => _onDocumentsChanged()));
  }

  void _stopWatching() {
    for (final ReactionDisposer dispose in _reactionDisposers) {
      dispose();
    }
    _reactionDisposers.clear();
  }

  /// Tells the IDE which `.th2` tabs opened or closed, and which were saved
  /// or changed their unsaved state, since the last run.
  void _onDocumentsChanged() {
    final Map<String, _MPIDEBridgeDocumentState> current =
        <String, _MPIDEBridgeDocumentState>{};

    for (final String filename in _openTH2Files()) {
      final TH2FileEditController? controller = _general
          .getTH2FileEditControllerIfExists(filename);

      current[filename] = _MPIDEBridgeDocumentState(
        controller: controller,
        isDirty: controller?.hasUnsavedChanges ?? false,
        diskTextRevision: controller?.diskTextRevision ?? 0,
      );
    }

    final Map<String, _MPIDEBridgeDocumentState> previous = _documents;

    _documents = current;

    for (final String filename in previous.keys) {
      if (!current.containsKey(filename)) {
        _notify('document/closed', <String, Object?>{'file': filename});
      }
    }

    for (final MapEntry<String, _MPIDEBridgeDocumentState> entry
        in current.entries) {
      _notifyDocumentChanges(
        filename: entry.key,
        before: previous[entry.key],
        after: entry.value,
      );
    }
  }

  void _notifyDocumentChanges({
    required String filename,
    required _MPIDEBridgeDocumentState? before,
    required _MPIDEBridgeDocumentState after,
  }) {
    if (before == null) {
      _notify('document/opened', <String, Object?>{'file': filename});
      if (after.isDirty) {
        _notify('document/dirty', <String, Object?>{
          'file': filename,
          'dirty': true,
        });
      }

      return;
    }

    /// A reload replaces the controller: not a save.
    final bool isSameController = identical(
      before.controller,
      after.controller,
    );

    if (isSameController &&
        (before.diskTextRevision != after.diskTextRevision)) {
      _notify('document/saved', <String, Object?>{'file': filename});
    }

    if (before.isDirty != after.isDirty) {
      _notify('document/dirty', <String, Object?>{
        'file': filename,
        'dirty': after.isDirty,
      });
    }
  }
}
