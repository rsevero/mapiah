// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:io';
import 'dart:ui' show Offset;

import 'package:mapiah/src/auxiliary/mp_ide_bridge_connection.dart';
import 'package:mapiah/src/auxiliary/mp_ide_bridge_endpoint.dart';
import 'package:mapiah/src/auxiliary/mp_ide_bridge_line_aux.dart';
import 'package:mapiah/src/auxiliary/mp_ide_bridge_overlay.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_platform.dart';
import 'package:mapiah/src/auxiliary/th2_text_element_locator.dart';
import 'package:mapiah/src/auxiliary/th2_text_line_map.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_autosave_controller.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/th2_edit_mode.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_project/th2_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_file_node.dart';
import 'package:mapiah/src/selected/mp_selected_element.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/types/mp_button_type.dart';
import 'package:mobx/mobx.dart';
import 'package:path/path.dart' as p;

part 'mp_ide_bridge_controller.g.dart';

/// Asks whether to drop the unsaved changes of [filename], changed on disk
/// by [peerName], and load it from disk. True loads it.
typedef MPIDEBridgeReloadPrompt = Future<bool> Function({
  required String filename,
  required String peerName,
});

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
/// `--ide_bridge`, tells it about its open `.th2` files and its selection,
/// and lets it reveal elements by line, draw highlight overlays and reload
/// files. Knows files, lines and elements, nothing about the IDE's projects.
/// Does nothing unless [start] is called. See
/// `docs/ide_bridge_protocol.md`.
abstract class MPIDEBridgeControllerBase with Store {
  MPIDEBridgeControllerBase({
    MPGeneralController? generalController,
    MPIDEBridgeSocketConnector? connectSocket,
    MPIDEBridgeReloadPrompt? confirmReload,
    Future<void> Function()? raiseWindow,
    MPPointerActivity Function()? pointerActivityFactory,
    this.clientVersion = '',
  }) : _generalController = generalController,
       _connectSocket = connectSocket ?? _defaultConnectSocket,
       confirmReload = confirmReload ?? _cancelReload,
       raiseWindow = raiseWindow ?? _noRaiseWindow,
       _pointerActivityFactory =
           pointerActivityFactory ?? MPGlobalPointerActivity.new;

  final MPGeneralController? _generalController;
  final MPIDEBridgeSocketConnector _connectSocket;
  final MPPointerActivity Function() _pointerActivityFactory;

  /// Asks before a dirty file is reloaded. The app sets the dialog.
  MPIDEBridgeReloadPrompt confirmReload;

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

  /// Advances whenever an overlay layer changes.
  @readonly
  int _overlaysRevision = 0;

  MPIDEBridgeConnection? _connection;
  MPPointerActivity? _pointerActivity;
  final List<ReactionDisposer> _reactionDisposers = <ReactionDisposer>[];

  /// The overlay layers of each file, by file and layer name.
  final Map<String, Map<String, List<MPIDEBridgeOverlayItem>>> _overlays =
      <String, Map<String, List<MPIDEBridgeOverlayItem>>>{};

  /// The last [elementOverlaysOf] of each file, with what it was mapped
  /// from.
  final Map<String, (Object, Map<int, MPIDEBridgeElementOverlay>)>
  _elementOverlaysCache =
      <String, (Object, Map<int, MPIDEBridgeElementOverlay>)>{};

  Map<String, _MPIDEBridgeDocumentState> _documents =
      <String, _MPIDEBridgeDocumentState>{};

  Timer? _selectionTimer;
  String? _lastSelectionSignature;
  TH2FileEditController? _lastSelectionController;
  int _selectionSeq = 0;
  String _pendingSelectionCause = 'user';
  int? _pendingSelectionInReplyTo;
  int? _revealSeqInProgress;

  final Set<String> _reloadsInProgress = <String>{};
  final Set<String> _reloadsRequestedAgain = <String>{};

  MPGeneralController get _general =>
      _generalController ?? MPLocator().mpGeneralController;

  static Future<Socket> _defaultConnectSocket(MPIDEBridgeEndpoint endpoint) {
    return Socket.connect(
      endpoint.host,
      endpoint.port,
      timeout: mpIDEBridgeConnectTimeout,
    );
  }

  static Future<bool> _cancelReload({
    required String filename,
    required String peerName,
  }) async => false;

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
    _overlays.clear();
    _elementOverlaysCache.clear();
    _overlaysRevision++;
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
      case 'reveal':
        unawaited(reveal(params));
      case 'overlay/set':
        setOverlay(params);
      case 'overlay/clear':
        clearOverlay(params);
      case 'document/reload':
        final Object? file = params['file'];

        if (file is String) {
          unawaited(reloadDocument(file));
        }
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

    if (MPPlatform.isWindows && (a.toLowerCase() == b.toLowerCase())) {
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

  /// The controller of the active tab of the active workspace window, when
  /// it is a `.th2` file's.
  TH2FileEditController? _activeTH2Controller() {
    return _th2ControllerOfTab(_general.activeWindow.activeFilename);
  }

  /// The controller of [filename]'s tab, when it is a `.th2` file's.
  TH2FileEditController? _th2ControllerOfTab(String? filename) {
    if ((filename == null) ||
        !isTH2Tab(filename) ||
        filename.startsWith(mpNewFilePrefix)) {
      return null;
    }

    return _general.getTH2FileEditControllerIfExists(filename);
  }

  /// The `.th2` files shown by the workspace windows, each its active tab:
  /// the active window's first, then the others' in window order.
  List<String> _shownTH2Files() {
    final List<MPWorkspaceWindowController> windows =
        <MPWorkspaceWindowController>[
          _general.activeWindow,
          ..._general.windows,
        ];
    final List<String> shown = <String>[];

    for (final MPWorkspaceWindowController window in windows) {
      final String? filename = window.activeFilename;

      if ((filename != null) &&
          !shown.contains(filename) &&
          (_th2ControllerOfTab(filename) != null)) {
        shown.add(filename);
      }
    }

    return shown;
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

  /// `reveal`: selects the elements that own the lines of [params]'
  /// targets and moves the view to show them.
  Future<void> reveal(Map<String, Object?> params) async {
    final Object? seq = params['seq'];
    final bool mayOpen = params['open'] == true;
    final List<({String file, int firstLine, int lastLine})> targets =
        _revealTargetsOf(params['targets']);
    final String? tab = _revealTab(targets: targets, mayOpen: mayOpen);

    if (tab == null) {
      return;
    }

    final TH2FileEditController? controller = await _loadedController(tab);

    if (controller == null) {
      return;
    }

    _general.addFileTab(tab);

    final bool isRevealed = _revealInController(
      controller: controller,
      targets: <({int firstLine, int lastLine})>[
        for (final ({String file, int firstLine, int lastLine}) target
            in targets)
          if (_isSameFile(_normalize(target.file), tab))
            (firstLine: target.firstLine, lastLine: target.lastLine),
      ],
      seq: (seq is int) ? seq : null,
    );

    if (isRevealed && (params['focus'] == true)) {
      await _raiseWindowOf(tab);
    }
  }

  static List<({String file, int firstLine, int lastLine})> _revealTargetsOf(
    Object? rawTargets,
  ) {
    final List<({String file, int firstLine, int lastLine})> targets =
        <({String file, int firstLine, int lastLine})>[];

    if (rawTargets is! List<Object?>) {
      return targets;
    }

    for (final Object? rawTarget in rawTargets.take(
      mpIDEBridgeMaxItemsPerMessage,
    )) {
      if (rawTarget is! Map<String, Object?>) {
        continue;
      }

      final Object? file = rawTarget['file'];
      final Object? firstLine = rawTarget['firstLine'];
      final Object? lastLine = rawTarget['lastLine'] ?? firstLine;

      if ((file is String) && (firstLine is int) && (lastLine is int)) {
        targets.add((file: file, firstLine: firstLine, lastLine: lastLine));
      }
    }

    return targets;
  }

  /// The tab a reveal shows: one already shown when a target is in it
  /// (the active window's active tab first, then the other windows'),
  /// otherwise the first target's open tab, opening it with [mayOpen].
  String? _revealTab({
    required List<({String file, int firstLine, int lastLine})> targets,
    required bool mayOpen,
  }) {
    for (final String shownFile in _shownTH2Files()) {
      for (final ({String file, int firstLine, int lastLine}) target
          in targets) {
        if (_isSameFile(_normalize(target.file), shownFile)) {
          return shownFile;
        }
      }
    }

    for (final ({String file, int firstLine, int lastLine}) target in targets) {
      final String? tab = openTH2TabFor(target.file);

      if (tab != null) {
        return tab;
      }

      if (mayOpen && (_openTH2File(target.file) == null)) {
        return openTH2TabFor(target.file);
      }
    }

    return null;
  }

  /// The loaded controller of [filename], waiting for its load, or `null`
  /// when it doesn't load into a valid drawing.
  Future<TH2FileEditController?> _loadedController(String filename) async {
    final TH2FileEditController controller = _general.getTH2FileEditController(
      filename: filename,
    );

    if (!controller.isFileLoaded) {
      try {
        await controller.load();
      } on Object catch (error) {
        _log('Could not load $filename to reveal in it', error);

        return null;
      }
    }

    if (controller.isDisposed || controller.isBroken) {
      return null;
    }

    return controller;
  }

  /// Selects the elements that own [targets]' lines in [controller] and
  /// moves the view to show them. Returns whether any was found.
  bool _revealInController({
    required TH2FileEditController controller,
    required List<({int firstLine, int lastLine})> targets,
    required int? seq,
  }) {
    final TH2TextLineMap? lineMap = controller.diskLineMap;

    if (lineMap == null) {
      return false;
    }

    final List<TH2TextLocation> locations = <TH2TextLocation>[
      for (final ({int firstLine, int lastLine}) target in targets)
        ...MPIDEBridgeLineAux.locateLines(
          firstLine: target.firstLine,
          lastLine: target.lastLine,
          lineMap: lineMap,
          th2File: controller.th2File,
        ),
    ];
    final MPIDEBridgeRevealPlan? plan = MPIDEBridgeLineAux.planReveal(
      locations.toSet().toList(),
    );

    if (plan == null) {
      return false;
    }

    _revealSeqInProgress = seq;
    try {
      _applyRevealPlan(controller: controller, plan: plan);
    } finally {
      _revealSeqInProgress = null;
    }
    _scheduleSelection(cause: 'reveal', inReplyTo: seq);

    return true;
  }

  void _applyRevealPlan({
    required TH2FileEditController controller,
    required MPIDEBridgeRevealPlan plan,
  }) {
    if (controller.editMode == TH2EditMode.text) {
      final int mpID = plan.elementMPIDs.isEmpty
          ? plan.scrapMPID
          : plan.elementMPIDs.first;

      controller.moveTextCursorToElement(mpID, requestFocus: false);

      return;
    }

    final TH2TextLocation? singleLocation = plan.singleLocation;

    if (singleLocation != null) {
      _leaveCreationMode(controller);
      controller.applyTextLocation(singleLocation);
    } else {
      _leaveCreationMode(controller);
      controller.setActiveScrap(plan.scrapMPID);
      controller.selectionController.setSelectedElements(<THElement>[
        for (final int mpID in plan.elementMPIDs)
          controller.th2File.elementByMPID(mpID),
      ], setState: true);
    }

    if (plan.elementMPIDs.isEmpty) {
      controller.revealScraps(<int>[plan.scrapMPID]);
    } else {
      controller.revealSelection();
    }
  }

  /// Leaves the element creation modes, as a click on the element tree
  /// does, so the reveal's selection shows.
  void _leaveCreationMode(TH2FileEditController controller) {
    final List<int> strayScraps = controller
        .selectionController
        .mpSelectedElementsLogical
        .entries
        .where(
          (MapEntry<int, MPSelectedElement> entry) =>
              entry.value is MPSelectedScrap,
        )
        .map((MapEntry<int, MPSelectedElement> entry) => entry.key)
        .toList();

    if (strayScraps.isNotEmpty) {
      controller.selectionController.removeSelectedElementsByMPIDs(strayScraps);
    }

    controller.stateController.onButtonPressed(MPButtonType.select);
  }

  /// `overlay/set`: replaces one layer of one file.
  @action
  void setOverlay(Map<String, Object?> params) {
    final Object? file = params['file'];
    final Object? layer = params['layer'];
    final Object? rawItems = params['items'];

    if ((file is! String) || (layer is! String)) {
      return;
    }

    final List<MPIDEBridgeOverlayItem> items = <MPIDEBridgeOverlayItem?>[
      if (rawItems is List<Object?>)
        for (final Object? rawItem in rawItems.take(
          mpIDEBridgeMaxItemsPerMessage,
        ))
          MPIDEBridgeOverlayItem.tryParse(rawItem),
    ].nonNulls.toList();
    final String key = openTH2TabFor(file) ?? _normalize(file);
    final Map<String, List<MPIDEBridgeOverlayItem>> layers = _overlays
        .putIfAbsent(key, () => <String, List<MPIDEBridgeOverlayItem>>{});

    if (items.isEmpty) {
      layers.remove(layer);
    } else {
      layers[layer] = List<MPIDEBridgeOverlayItem>.unmodifiable(items);
    }

    if (layers.isEmpty) {
      _overlays.remove(key);
    }

    _overlaysRevision++;
  }

  /// `overlay/clear`: removes a layer of one file, or of every file.
  @action
  void clearOverlay(Map<String, Object?> params) {
    final Object? file = params['file'];
    final Object? layer = params['layer'];

    if (layer is! String) {
      return;
    }

    final List<String> keys = (file is String)
        ? <String>[openTH2TabFor(file) ?? _normalize(file)]
        : _overlays.keys.toList();

    for (final String key in keys) {
      final Map<String, List<MPIDEBridgeOverlayItem>>? layers = _overlays[key];

      layers?.remove(layer);
      if ((layers != null) && layers.isEmpty) {
        _overlays.remove(key);
      }
    }

    _overlaysRevision++;
  }

  /// The overlay layers of [filename], by layer name. Reads
  /// [overlaysRevision], so an observer reruns when they change.
  Map<String, List<MPIDEBridgeOverlayItem>> overlayLayersOf(String filename) {
    // Tracked read: overlay changes must rerun observers of this lookup.
    _overlaysRevision;

    return _overlays[filename] ??
        const <String, List<MPIDEBridgeOverlayItem>>{};
  }

  /// The overlay of each element of [controller]'s file that owns a line
  /// of one of its overlay items, mapped through the file's map of its
  /// text on disk. Empty when the file has no overlays or no such map.
  /// Mapped again only when the overlays, the model or the text on disk
  /// changed; reads them all, so an observer reruns when they change.
  Map<int, MPIDEBridgeElementOverlay> elementOverlaysOf(
    TH2FileEditController controller,
  ) {
    final String filename = controller.th2File.filename;
    final Map<String, List<MPIDEBridgeOverlayItem>> layers = overlayLayersOf(
      filename,
    );
    final Object key = (
      controller,
      _overlaysRevision,
      controller.modelRevision,
      controller.structureRevision,
      controller.diskTextRevision,
    );
    final (Object, Map<int, MPIDEBridgeElementOverlay>)? cached =
        _elementOverlaysCache[filename];

    if ((cached != null) && (cached.$1 == key)) {
      return cached.$2;
    }

    final TH2TextLineMap? lineMap = controller.diskLineMap;
    final Map<int, MPIDEBridgeElementOverlay> overlays =
        (layers.isEmpty || (lineMap == null) || controller.isBroken)
        ? const <int, MPIDEBridgeElementOverlay>{}
        : MPIDEBridgeOverlayAux.elementOverlays(
            layers: layers,
            lineMap: lineMap,
            th2File: controller.th2File,
          );

    _elementOverlaysCache[filename] = (key, overlays);

    return overlays;
  }

  @action
  void _dropOverlaysOf(String filename) {
    _elementOverlaysCache.remove(filename);
    if (_overlays.remove(filename) != null) {
      _overlaysRevision++;
    }
  }

  /// `document/reload`: reloads [path] from disk, keeping the view. A file
  /// with unsaved changes is reloaded only if the user agrees. A file that
  /// isn't open is left alone.
  Future<void> reloadDocument(String path) async {
    final String key = openTH2TabFor(path) ?? _normalize(path);

    if (_reloadsInProgress.contains(key)) {
      _reloadsRequestedAgain.add(key);

      return;
    }

    _reloadsInProgress.add(key);
    try {
      for (int attempt = 0; attempt < 2; attempt++) {
        _reloadsRequestedAgain.remove(key);
        await _reloadOnce(key);
        if (!_reloadsRequestedAgain.contains(key)) {
          break;
        }
      }
    } finally {
      _reloadsInProgress.remove(key);
      _reloadsRequestedAgain.remove(key);
    }
  }

  Future<void> _reloadOnce(String filename) async {
    final TH2FileEditController? controller = _general
        .getTH2FileEditControllerIfExists(filename);

    if (controller == null) {
      return;
    }

    if (controller.hasUnsavedChanges) {
      if (_general.hasOpenTab(filename)) {
        _general.addFileTab(filename);
      }

      final bool loadsFromDisk = await confirmReload(
        filename: filename,
        peerName: _peerName ?? 'IDE',
      );

      if (!loadsFromDisk) {
        return;
      }
    }

    await _reloadKeepingView(filename);
  }

  /// Reloads [filename] and shows the new drawing as the old one was shown.
  Future<void> _reloadKeepingView(String filename) async {
    final TH2FileEditController? previous = _general
        .getTH2FileEditControllerIfExists(filename);
    final bool hasView =
        (previous != null) && !previous.canvasScaleTranslationUndefined;
    final double scale = previous?.canvasScale ?? 1.0;
    final double centerX = previous?.canvasCenterX ?? 0.0;
    final double centerY = previous?.canvasCenterY ?? 0.0;

    /// The replacement happens before the first await, so the new
    /// controller is set up before its first layout.
    final Future<TH2FileEditController> reload = _general.reloadTH2File(
      filename,
    );

    if (hasView) {
      _general
          .getTH2FileEditControllerIfExists(filename)
          ?.setCanvasView(center: Offset(centerX, centerY), scale: scale);
    }

    try {
      await reload;
    } on Object catch (error) {
      _log('Reload of $filename failed', error);
    }
  }

  void _startWatching() {
    _pointerActivity = _pointerActivityFactory();
    _documents = <String, _MPIDEBridgeDocumentState>{};
    _reactionDisposers.add(autorun((_) => _onDocumentsChanged()));
    _lastSelectionSignature = null;
    _lastSelectionController = null;
    _reactionDisposers.add(autorun((_) => _onSelectionChanged()));
  }

  void _stopWatching() {
    for (final ReactionDisposer dispose in _reactionDisposers) {
      dispose();
    }
    _reactionDisposers.clear();
    _selectionTimer?.cancel();
    _selectionTimer = null;
    _pointerActivity?.onPointersReleased = null;
    _pointerActivity?.dispose();
    _pointerActivity = null;
    _lastSelectionController = null;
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
        _dropOverlaysOf(filename);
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

  /// Schedules a `selection/changed` when the selection changed. The first
  /// run only records the starting point.
  ///
  /// Opening, switching or reloading a tab is not a selection change by the
  /// user: it is only reported when the newly active tab has a selection.
  void _onSelectionChanged() {
    final TH2FileEditController? controller = _activeTH2Controller();
    final List<int> selectedMPIDs = (controller == null)
        ? const <int>[]
        : (controller.selectionController.mpSelectedElementsLogical.keys
              .toList()
            ..sort());
    final String signature = (controller == null)
        ? ''
        : '${controller.th2File.filename}|${selectedMPIDs.join(',')}';
    final String? previous = _lastSelectionSignature;
    final TH2FileEditController? previousController = _lastSelectionController;

    _lastSelectionSignature = signature;
    _lastSelectionController = controller;

    if ((previous == null) || (previous == signature) || (controller == null)) {
      return;
    }

    if (!identical(previousController, controller) && selectedMPIDs.isEmpty) {
      return;
    }

    final int? revealSeq = _revealSeqInProgress;

    _scheduleSelection(
      cause: (revealSeq == null) ? 'user' : 'reveal',
      inReplyTo: revealSeq,
    );
  }

  /// Sends `selection/changed` once the selection has been still for
  /// [mpIDEBridgeSelectionDebounce] and no pointer is down.
  void _scheduleSelection({required String cause, required int? inReplyTo}) {
    _pendingSelectionCause = cause;
    _pendingSelectionInReplyTo = inReplyTo;
    _selectionTimer?.cancel();
    _selectionTimer = Timer(mpIDEBridgeSelectionDebounce, _onSelectionSettled);
  }

  void _onSelectionSettled() {
    _selectionTimer = null;

    final MPPointerActivity? pointerActivity = _pointerActivity;

    if ((pointerActivity != null) && pointerActivity.isPointerDown) {
      /// A drag is going on: send once it ends.
      pointerActivity.onPointersReleased = () {
        pointerActivity.onPointersReleased = null;
        _selectionTimer?.cancel();
        _selectionTimer = Timer(
          mpIDEBridgeSelectionDebounce,
          _onSelectionSettled,
        );
      };

      return;
    }

    final TH2FileEditController? controller = _activeTH2Controller();

    if (controller == null) {
      return;
    }

    _notify(
      'selection/changed',
      selectionMessage(
        controller: controller,
        seq: ++_selectionSeq,
        cause: _pendingSelectionCause,
        inReplyTo: _pendingSelectionInReplyTo,
      ),
    );
  }

  /// The params of a `selection/changed` for [controller]'s selection.
  static Map<String, Object?> selectionMessage({
    required TH2FileEditController controller,
    required int seq,
    required String cause,
    required int? inReplyTo,
  }) {
    final TH2File th2File = controller.th2File;
    final TH2TextLineMap? lineMap = controller.diskLineMap;
    final List<Map<String, Object?>> elements = <Map<String, Object?>>[];

    for (final int mpID
        in controller.selectionController.mpSelectedElementsLogical.keys) {
      final THElement? element = th2File.tryElementByMPID(mpID);

      if (element == null) {
        continue;
      }

      elements.add(
        MPIDEBridgeLineAux.describeElement(
          element: element,
          th2File: th2File,
          lineMap: lineMap,
        ),
      );
    }

    return <String, Object?>{
      'seq': seq,
      'file': th2File.filename,
      'dirty': controller.hasUnsavedChanges,
      'cause': cause,
      'inReplyTo': ?inReplyTo,
      'elements': elements,
    };
  }
}
