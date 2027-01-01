// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:mapiah/src/auxiliary/mp_autosave_store.dart';
import 'package:mapiah/src/auxiliary/mp_directory_aux.dart';
import 'package:mapiah/src/auxiliary/mp_encoding_aux.dart';
import 'package:mapiah/src/auxiliary/mp_log.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/mp_settings_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mobx/mobx.dart';
import 'package:path/path.dart' as p;

/// Whether a pointer gesture is in progress anywhere in the app, so the
/// auto save tick can wait for it to end instead of serializing files in
/// the middle of a drag.
abstract interface class MPPointerActivity {
  bool get isPointerDown;

  /// Called when the last pressed pointer goes up or is cancelled.
  VoidCallback? get onPointersReleased;
  set onPointersReleased(VoidCallback? callback);

  void dispose();
}

/// The real [MPPointerActivity]: follows every pointer event of the app
/// through the gesture binding's global route, which sees each event after
/// the widgets under it.
class MPGlobalPointerActivity implements MPPointerActivity {
  final Set<int> _pressedPointers = <int>{};
  bool _isDisposed = false;

  @override
  VoidCallback? onPointersReleased;

  MPGlobalPointerActivity() {
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointerEvent);
  }

  @override
  bool get isPointerDown => _pressedPointers.isNotEmpty;

  void _onPointerEvent(PointerEvent event) {
    switch (event) {
      case PointerDownEvent():
      case PointerPanZoomStartEvent():
        _pressedPointers.add(event.pointer);
      case PointerUpEvent():
      case PointerCancelEvent():
      case PointerPanZoomEndEvent():
        if (_pressedPointers.remove(event.pointer) &&
            _pressedPointers.isEmpty) {
          onPointersReleased?.call();
        }
      default:
        return;
    }
  }

  @override
  void dispose() {
    if (_isDisposed) {
      return;
    }

    _isDisposed = true;
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointerEvent);
  }
}

/// One file's backup: its entry number and the change key it was taken at.
class _MPAutosaveBackup {
  final int number;
  final Object changeKey;

  const _MPAutosaveBackup({required this.number, required this.changeKey});
}

/// Writes the auto save backups of the running Mapiah: see
/// `docs/plans/2026-12-08-auto-save-backups.md`, decisions 1, 2, 5 and 6,
/// and step 5.3.
///
/// Every [MPSettingsControllerBase.autosaveIntervalMinutes] minutes it backs
/// up each open `.th2` file with unsaved changes and each project text file
/// with unsaved text, but only those that changed since their last backup,
/// and never during a pointer gesture. A file's backup is deleted as soon
/// as the file has no unsaved changes anymore (saved, undone, discarded) or
/// its controller goes (tab or project closed). [endSession] deletes them
/// all, on a normal quit.
///
/// Not a MobX store: it only observes the other controllers.
class MPAutosaveController {
  final MPSettingsController settingsController;
  final MPGeneralController generalController;
  final THProjectController projectController;
  final Future<Directory> Function() _autosaveDirectory;
  final MPAutosaveSessionProbe _probe;
  MPPointerActivity? _pointerActivity;

  MPAutosaveStore? _store;
  MPAutosaveSession? _session;
  final Completer<void> _ready = Completer<void>();
  final Map<TH2FileEditController, _MPAutosaveBackup> _th2Backups =
      <TH2FileEditController, _MPAutosaveBackup>{};
  final Map<String, _MPAutosaveBackup> _textBackups =
      <String, _MPAutosaveBackup>{};
  final List<ReactionDisposer> _disposers = <ReactionDisposer>[];

  Timer? _timer;
  Duration? _timerInterval;

  /// A tick came during a pointer gesture: it runs when the gesture ends.
  bool _isTickWaitingForPointers = false;

  bool _isStarted = false;
  bool _isEnded = false;

  /// Serializes every file operation of the session, so a deletion never
  /// overtakes the write it undoes.
  Future<void> _queue = Future<void>.value();

  int _writeCount = 0;

  MPAutosaveController({
    required this.settingsController,
    required this.generalController,
    required this.projectController,
    Future<Directory> Function()? autosaveDirectory,
    MPAutosaveSessionProbe probe = const MPAutosaveFileLockProbe(),
    MPPointerActivity? pointerActivity,
  }) : _autosaveDirectory = autosaveDirectory ?? MPDirectoryAux.autosave,
       _probe = probe,
       _pointerActivity = pointerActivity;

  /// The running Mapiah's session, once [start] opened it.
  MPAutosaveSession? get session => _session;

  /// The timer's interval, or null while backups are off or the session
  /// isn't running.
  Duration? get timerInterval => _timerInterval;

  /// How many backups were written.
  @visibleForTesting
  int get writeCount => _writeCount;

  /// Completes when every file operation asked for so far is done.
  Future<void> get idle => _queue;

  /// Opens this Mapiah's session and starts following the files and the
  /// interval setting. Call after the settings have loaded. When the
  /// session can't be opened, backups stay off for this run (logged).
  Future<void> start() async {
    if (_isStarted) {
      return;
    }

    _isStarted = true;

    try {
      await _start();
    } finally {
      _ready.complete();
    }
  }

  /// Completes once [start] has finished, whether the session opened or
  /// not.
  Future<void> get ready => _ready.future;

  /// The backups of the sessions whose Mapiah is gone, never this one's.
  /// Waits for [start]; empty when this session couldn't be opened, since
  /// then this Mapiah's own folder can't be told apart. Their locks stay
  /// held until [finishRecoverable].
  Future<List<MPAutosaveRecoverable>> findRecoverable() async {
    /// Never started, as in tests that don't run the app: nothing to find.
    if (!_isStarted) {
      return const <MPAutosaveRecoverable>[];
    }

    await ready;

    final MPAutosaveStore? store = _store;

    if ((store == null) || (_session == null)) {
      return const <MPAutosaveRecoverable>[];
    }

    return store.findRecoverable();
  }

  /// Deletes a dead session's backup: discarded, recovered or saved as a
  /// copy.
  Future<void> discardRecovered(MPAutosaveRecoverableEntry item) async {
    await _store?.discard(item);
  }

  /// Releases a dead session's lock, deleting its folder once it holds no
  /// backup.
  Future<void> finishRecoverable(MPAutosaveRecoverable recoverable) async {
    await _store?.finishRecoverable(recoverable);
  }

  Future<void> _start() async {
    final MPAutosaveSession session;

    try {
      final MPAutosaveStore store = MPAutosaveStore(
        root: await _autosaveDirectory(),
        probe: _probe,
      );

      session = await store.openSession();
      _store = store;
    } on Object catch (error, stackTrace) {
      MPLog.instance.e(
        'Auto save backups are off: their session could not be opened',
        error: error,
        stackTrace: stackTrace,
      );

      return;
    }

    if (_isEnded) {
      await session.deleteAll();

      return;
    }

    _session = session;

    final MPPointerActivity pointerActivity =
        _pointerActivity ?? MPGlobalPointerActivity();

    pointerActivity.onPointersReleased = _onPointersReleased;
    _pointerActivity = pointerActivity;

    _disposers.addAll(<ReactionDisposer>[
      reaction<int>(
        (_) => settingsController.getTrigger(
          MPSettingID.Main_AutoSaveIntervalMinutes,
        ),
        (_) => _applyInterval(),
      ),
      reaction<String>(
        (_) => projectController.rootConfigPath,
        _recordProject,
        fireImmediately: true,
      ),
      reaction<Set<TH2FileEditController>>(
        (_) => _th2ControllersWithUnsavedChanges(),
        _dropTH2BackupsExcept,
      ),
      reaction<Set<String>>(
        (_) => projectController.dirtyFilePaths.toSet(),
        _dropTextBackupsExcept,
      ),
      reaction<int>(
        (_) => projectController.fileMoveCount,
        (_) => _backUpMovedFile(),
      ),
    ]);

    _applyInterval();
  }

  /// The timer's callback: backs up the changed files, or, during a
  /// pointer gesture, waits for it to end. Does nothing while backups are
  /// off.
  void tick() {
    if (_isEnded || (_session == null) || (_timerInterval == null)) {
      return;
    }

    if (_pointerActivity?.isPointerDown ?? false) {
      _isTickWaitingForPointers = true;

      return;
    }

    _isTickWaitingForPointers = false;
    _enqueue(_backUpChangedFiles);
  }

  /// Backs up the changed files now, whatever the pointers do, and
  /// completes when done.
  Future<void> backupNow() {
    _enqueue(_backUpChangedFiles);

    return idle;
  }

  /// Stops the backups and deletes the session folder: a normal quit,
  /// after the unsaved-changes guard has let it go on. Safe to call more
  /// than once.
  Future<void> endSession() async {
    if (_isEnded) {
      return;
    }

    _isEnded = true;

    for (final ReactionDisposer disposer in _disposers) {
      disposer();
    }

    _disposers.clear();
    _stopTimer();
    _pointerActivity?.dispose();
    _pointerActivity = null;

    await _queue;

    /// Crashed sessions found but not finished keep their backups for the
    /// next start. Their open lock files would stop their folders from
    /// being deleted on Windows.
    try {
      await _store?.releaseRecoverable();
    } on Object catch (error, stackTrace) {
      MPLog.instance.e(
        "Couldn't release the locks of the crashed auto save sessions",
        error: error,
        stackTrace: stackTrace,
      );
    }

    try {
      await _session?.deleteAll();
    } on Object catch (error, stackTrace) {
      MPLog.instance.e(
        "Couldn't delete the auto save session folder",
        error: error,
        stackTrace: stackTrace,
      );
    }

    _th2Backups.clear();
    _textBackups.clear();
  }

  void _enqueue(Future<void> Function() work) {
    _queue = _queue.then((_) => work()).catchError((
      Object error,
      StackTrace stackTrace,
    ) {
      MPLog.instance.e(
        'An auto save backup operation failed',
        error: error,
        stackTrace: stackTrace,
      );
    });
  }

  void _onPointersReleased() {
    if (_isTickWaitingForPointers) {
      tick();
    }
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
    _timerInterval = null;
    _isTickWaitingForPointers = false;
  }

  /// Restarts the timer with the interval setting; 0 stops it and deletes
  /// the session's backups.
  void _applyInterval() {
    _stopTimer();

    if (_isEnded || (_session == null)) {
      return;
    }

    final int minutes = settingsController.autosaveIntervalMinutes;

    if (minutes == 0) {
      _deleteAllBackups();

      return;
    }

    final Duration interval = Duration(minutes: minutes);

    _timerInterval = interval;
    _timer = Timer.periodic(interval, (Timer _) => tick());
  }

  void _recordProject(String rootConfigPath) {
    final MPAutosaveSession? session = _session;

    if (session == null) {
      return;
    }

    _enqueue(
      () => session.setProject(rootConfigPath.isEmpty ? null : rootConfigPath),
    );
  }

  Set<TH2FileEditController> _th2ControllersWithUnsavedChanges() {
    return generalController.th2FileEditControllers
        .where(
          (TH2FileEditController controller) => controller.hasUnsavedChanges,
        )
        .toSet();
  }

  void _dropTH2BackupsExcept(Set<TH2FileEditController> keep) {
    final List<TH2FileEditController> dropped = _th2Backups.keys
        .where((TH2FileEditController controller) => !keep.contains(controller))
        .toList();

    for (final TH2FileEditController controller in dropped) {
      _deleteBackup(_th2Backups.remove(controller)!.number);
    }
  }

  void _dropTextBackupsExcept(Set<String> dirtyPaths) {
    final List<String> dropped = _textBackups.keys
        .where((String path) => !dirtyPaths.contains(path))
        .toList();

    for (final String path in dropped) {
      _deleteBackup(_textBackups.remove(path)!.number);
    }
  }

  /// A backup names the file it is of: one with unsaved changes that got
  /// another path is backed up again at once, not at the next [tick].
  void _backUpMovedFile() {
    if (_timerInterval != null) {
      _enqueue(_backUpChangedFiles);
    }
  }

  void _deleteAllBackups() {
    final List<int> numbers = <int>[
      for (final _MPAutosaveBackup backup in _th2Backups.values) backup.number,
      for (final _MPAutosaveBackup backup in _textBackups.values) backup.number,
    ];

    _th2Backups.clear();
    _textBackups.clear();

    for (final int number in numbers) {
      _deleteBackup(number);
    }
  }

  void _deleteBackup(int number) {
    final MPAutosaveSession? session = _session;

    if (session == null) {
      return;
    }

    _enqueue(() => session.delete(number));
  }

  Future<void> _backUpChangedFiles() async {
    final MPAutosaveSession? session = _session;

    if (_isEnded || (session == null)) {
      return;
    }

    for (final TH2FileEditController controller
        in generalController.th2FileEditControllers) {
      await _backUpTH2(session, controller);
    }

    final List<MapEntry<String, String>> pendingTexts = projectController
        .pendingTextContents
        .entries
        .toList();

    for (final MapEntry<String, String> pending in pendingTexts) {
      await _backUpText(session, pending.key, pending.value);
    }
  }

  Future<void> _backUpTH2(
    MPAutosaveSession session,
    TH2FileEditController controller,
  ) async {
    if (controller.isDisposed || !controller.hasUnsavedChanges) {
      return;
    }

    final Object changeKey = (
      controller.th2File.filename,
      controller.autosaveChangeKey,
    );
    final _MPAutosaveBackup? previous = _th2Backups[controller];

    if ((previous != null) && (previous.changeKey == changeKey)) {
      return;
    }

    final ({MPAutosaveEntryKind kind, String text})? content = controller
        .autosaveText();

    if (content == null) {
      return;
    }

    final int number = previous?.number ?? session.nextEntryNumber();
    final String filename = controller.th2File.filename;
    final bool isNewFile = controller.th2File.isNewFile;
    final String originalPath = isNewFile ? '' : _canonical(filename);
    final FileStat? originalStat = isNewFile
        ? null
        : await _existingFileStat(originalPath);

    await session.write(
      MPAutosaveEntry(
        number: number,
        kind: content.kind,
        originalPath: originalPath,
        belongsToSessionProject:
            !isNewFile &&
            projectController.projectOwnedCanonicalPaths.contains(originalPath),
        displayName: p.basename(filename),
        encoding: mpDefaultEncoding,
        fileEncoding: controller.th2File.encoding,
        lineEnding: controller.th2File.lineEnding,
        originalModifiedMS: originalStat?.modified.millisecondsSinceEpoch,
        originalSize: originalStat?.size,
        backupTimeMS: DateTime.now().millisecondsSinceEpoch,
      ),

      /// In UTF-8, which has every character: the encoding of the file may
      /// lack one, and then the file can't be saved either.
      MPEncodingAux.encode(content.text, mpDefaultEncoding),
    );
    _writeCount++;
    _th2Backups[controller] = _MPAutosaveBackup(
      number: number,
      changeKey: changeKey,
    );

    /// Saved, discarded or closed while the backup was being written.
    if (controller.isDisposed ||
        !controller.hasUnsavedChanges ||
        !generalController.th2FileEditControllers.contains(controller)) {
      _th2Backups.remove(controller);
      await session.delete(number);
    }
  }

  Future<void> _backUpText(
    MPAutosaveSession session,
    String path,
    String text,
  ) async {
    final Object changeKey = (
      projectController.rootConfigPath,
      projectController.textRevisionOf(path),
    );
    final _MPAutosaveBackup? previous = _textBackups[path];

    if ((previous != null) && (previous.changeKey == changeKey)) {
      return;
    }

    final int number = previous?.number ?? session.nextEntryNumber();
    final FileStat? originalStat = await _existingFileStat(path);

    await session.write(
      MPAutosaveEntry(
        number: number,
        kind: MPAutosaveEntryKind.text,
        originalPath: path,
        belongsToSessionProject: true,
        displayName: p.basename(path),
        encoding: mpDefaultEncoding,
        lineEnding: text.contains(mpWindowsLineBreak)
            ? mpWindowsLineBreak
            : mpUnixLineBreak,
        originalModifiedMS: originalStat?.modified.millisecondsSinceEpoch,
        originalSize: originalStat?.size,
        backupTimeMS: DateTime.now().millisecondsSinceEpoch,
      ),
      MPEncodingAux.encode(text, mpDefaultEncoding),
    );
    _writeCount++;
    _textBackups[path] = _MPAutosaveBackup(
      number: number,
      changeKey: changeKey,
    );

    /// Saved, reverted or closed while the backup was being written.
    if (!projectController.pendingTextContents.containsKey(path)) {
      _textBackups.remove(path);
      await session.delete(number);
    }
  }

  static String _canonical(String path) =>
      THProjectPathResolver.canonicalize(p.absolute(path));

  /// [path]'s stat, or null when it isn't an existing file.
  static Future<FileStat?> _existingFileStat(String path) async {
    final FileStat stat = await FileStat.stat(path);

    return (stat.type == FileSystemEntityType.file) ? stat : null;
  }
}
