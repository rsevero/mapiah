// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';
import 'dart:io' as io show pid;
import 'dart:typed_data';

import 'package:mapiah/src/auxiliary/mp_log.dart';
import 'package:path/path.dart' as p;

/// The auto save backup store: each running Mapiah writes its backups in its
/// own session folder, and at startup finds the sessions whose Mapiah is
/// gone. See `docs/plans/2026-12-08-auto-save-backups.md`, decisions 3 and
/// 4, section 4 check 4 and step 5.2.

/// What a backup holds.
enum MPAutosaveEntryKind {
  /// A `.th2` file's model, serialized as Save writes it.
  th2,

  /// A `.th2` file's text-mode buffer, which may not parse.
  th2Text,

  /// A `thconfig` or `.th` file's text.
  text,
}

/// The description of one backup, kept as `<number>.json` next to its
/// content, `<number>.backup`.
class MPAutosaveEntry {
  /// Handed out by [MPAutosaveSession.nextEntryNumber]; names the files.
  final int number;
  final MPAutosaveEntryKind kind;

  /// The backed-up file's path; empty for a new file that has none.
  final String originalPath;

  /// Whether the file belongs to the project open in the session.
  final bool belongsToSessionProject;

  /// The name the file's tab shows.
  final String displayName;

  /// The encoding of the backup itself. Mapiah 1.7.0 and earlier wrote a
  /// `.th2` file's backup in the encoding of the file.
  final String encoding;

  /// The encoding of the backed-up file, which may lack characters of the
  /// backup. [encoding] when the description doesn't tell it.
  final String fileEncoding;
  final String lineEnding;

  /// The original file's modification time and size when it was opened or
  /// last saved, to tell at recovery whether it changed since. Null for a
  /// new file.
  final int? originalModifiedMS;
  final int? originalSize;

  /// When the backup was taken.
  final int backupTimeMS;

  const MPAutosaveEntry({
    required this.number,
    required this.kind,
    required this.originalPath,
    required this.belongsToSessionProject,
    required this.displayName,
    required this.encoding,
    String? fileEncoding,
    required this.lineEnding,
    required this.originalModifiedMS,
    required this.originalSize,
    required this.backupTimeMS,
  }) : fileEncoding = fileEncoding ?? encoding;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'number': number,
    'kind': kind.name,
    'originalPath': originalPath,
    'belongsToSessionProject': belongsToSessionProject,
    'displayName': displayName,
    'encoding': encoding,
    'fileEncoding': fileEncoding,
    'lineEnding': lineEnding,
    'originalModifiedMS': originalModifiedMS,
    'originalSize': originalSize,
    'backupTimeMS': backupTimeMS,
  };

  /// Throws a [FormatException] or [TypeError] for a description that isn't
  /// one.
  factory MPAutosaveEntry.fromJson(Map<String, dynamic> json) {
    return MPAutosaveEntry(
      number: json['number'] as int,
      kind: MPAutosaveEntryKind.values.byName(json['kind'] as String),
      originalPath: json['originalPath'] as String,
      belongsToSessionProject: json['belongsToSessionProject'] as bool,
      displayName: json['displayName'] as String,
      encoding: json['encoding'] as String,
      fileEncoding: json['fileEncoding'] as String?,
      lineEnding: json['lineEnding'] as String,
      originalModifiedMS: json['originalModifiedMS'] as int?,
      originalSize: json['originalSize'] as int?,
      backupTimeMS: json['backupTimeMS'] as int,
    );
  }

  @override
  bool operator ==(Object other) =>
      (other is MPAutosaveEntry) &&
      (other.number == number) &&
      (other.kind == kind) &&
      (other.originalPath == originalPath) &&
      (other.belongsToSessionProject == belongsToSessionProject) &&
      (other.displayName == displayName) &&
      (other.encoding == encoding) &&
      (other.fileEncoding == fileEncoding) &&
      (other.lineEnding == lineEnding) &&
      (other.originalModifiedMS == originalModifiedMS) &&
      (other.originalSize == originalSize) &&
      (other.backupTimeMS == backupTimeMS);

  @override
  int get hashCode => Object.hash(
    number,
    kind,
    originalPath,
    belongsToSessionProject,
    displayName,
    encoding,
    fileEncoding,
    lineEnding,
    originalModifiedMS,
    originalSize,
    backupTimeMS,
  );

  @override
  String toString() => 'MPAutosaveEntry(${toJson()})';
}

/// A held lock on a session's `session.lock`.
abstract interface class MPAutosaveSessionLock {
  Future<void> release();
}

/// Takes session locks. Behind an interface so that tests can simulate
/// another process: on Linux and macOS a lock never conflicts with another
/// lock from the same process (section 4, check 4).
abstract interface class MPAutosaveSessionProbe {
  /// Locks [lockFile] without waiting: the held lock, or null when another
  /// process holds it, which means that session's Mapiah is still running.
  Future<MPAutosaveSessionLock?> tryLock(File lockFile);
}

/// The real probe: an exclusive lock through `RandomAccessFile.lock`, which
/// the operating system drops when the process ends, however it ends.
class MPAutosaveFileLockProbe implements MPAutosaveSessionProbe {
  const MPAutosaveFileLockProbe();

  @override
  Future<MPAutosaveSessionLock?> tryLock(File lockFile) async {
    /// Opened for writing: on Linux and macOS an exclusive lock needs it.
    final RandomAccessFile handle = await lockFile.open(mode: FileMode.append);

    try {
      await handle.lock(FileLock.exclusive);
    } on FileSystemException {
      await handle.close();

      return null;
    }

    return _MPAutosaveFileLock(handle);
  }
}

class _MPAutosaveFileLock implements MPAutosaveSessionLock {
  final RandomAccessFile _handle;
  bool _released = false;

  _MPAutosaveFileLock(this._handle);

  @override
  Future<void> release() async {
    if (_released) {
      return;
    }

    _released = true;

    try {
      await _handle.unlock();
    } finally {
      await _handle.close();
    }
  }
}

/// One backup found in a dead session.
class MPAutosaveRecoverableEntry {
  final MPAutosaveEntry entry;
  final File backupFile;

  const MPAutosaveRecoverableEntry({
    required this.entry,
    required this.backupFile,
  });
}

/// A dead session's backups.
class MPAutosaveRecoverable {
  final Directory sessionDirectory;

  /// The root configuration file of the project open in that session, or
  /// null without one.
  final String? projectRootPath;
  final List<MPAutosaveRecoverableEntry> entries;

  const MPAutosaveRecoverable({
    required this.sessionDirectory,
    required this.projectRootPath,
    required this.entries,
  });
}

const String _lockFileName = 'session.lock';
const String _sessionFileName = 'session.json';
const String _projectRootPathKey = 'projectRootPath';
const String _backupExtension = '.backup';
const String _descriptionExtension = '.json';
const String _temporarySuffix = '.tmp';

/// Writes [bytes] to [file] through a temporary file in the same folder,
/// flushed and then renamed over [file], so a crash during the write leaves
/// the previous [file] whole.
Future<void> _writeAtomically(File file, List<int> bytes) async {
  final File temporaryFile = File('${file.path}$_temporarySuffix');

  await temporaryFile.writeAsBytes(bytes, flush: true);
  await temporaryFile.rename(file.path);
}

/// The running Mapiah's own session folder.
class MPAutosaveSession {
  final Directory directory;
  final MPAutosaveSessionLock _lock;
  int _lastEntryNumber = 0;

  MPAutosaveSession._(this.directory, this._lock);

  /// A number for a newly backed-up file, never reused in this session.
  int nextEntryNumber() => ++_lastEntryNumber;

  /// Records the root configuration file of the open project, or null when
  /// none is open.
  Future<void> setProject(String? rootPath) async {
    await _writeAtomically(
      File(p.join(directory.path, _sessionFileName)),
      utf8.encode(jsonEncode(<String, dynamic>{_projectRootPathKey: rootPath})),
    );
  }

  /// Writes [entry]'s backup: the content first, then its description, each
  /// through a temporary file.
  Future<void> write(MPAutosaveEntry entry, Uint8List content) async {
    await _writeAtomically(_backupFile(entry.number), content);
    await _writeAtomically(
      _descriptionFile(entry.number),
      utf8.encode(jsonEncode(entry.toJson())),
    );
  }

  /// Deletes backup [number]. A file already gone, such as one deleted by
  /// hand, is fine.
  Future<void> delete(int number) async {
    for (final File file in <File>[
      _descriptionFile(number),
      _backupFile(number),
    ]) {
      try {
        await file.delete();
      } on PathNotFoundException {
        // Already gone.
      }
    }
  }

  /// Releases the session's lock and deletes its folder: a normal exit.
  Future<void> deleteAll() async {
    await _lock.release();

    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  }

  File _backupFile(int number) =>
      File(p.join(directory.path, '$number$_backupExtension'));

  File _descriptionFile(int number) =>
      File(p.join(directory.path, '$number$_descriptionExtension'));
}

/// The autosave folder: the running Mapiah's session and the dead ones.
class MPAutosaveStore {
  final Directory root;
  final MPAutosaveSessionProbe probe;

  /// The running Mapiah's process ID, in its session folder's name.
  final int pid;
  final DateTime Function() now;

  MPAutosaveSession? _session;

  /// Locks of dead sessions returned by [findRecoverable], by session
  /// folder path, kept until [finishRecoverable] or [releaseRecoverable] so
  /// another Mapiah starting at the same time doesn't recover them too.
  final Map<String, MPAutosaveSessionLock> _recoverableLocks =
      <String, MPAutosaveSessionLock>{};

  MPAutosaveStore({
    required this.root,
    this.probe = const MPAutosaveFileLockProbe(),
    int? pid,
    DateTime Function()? now,
  }) : pid = pid ?? io.pid,
       now = now ?? DateTime.now;

  MPAutosaveSession? get session => _session;

  /// Creates this Mapiah's session folder, `<start ms>-<pid>`, and takes its
  /// lock for the whole run.
  Future<MPAutosaveSession> openSession() async {
    final Directory directory = Directory(
      p.join(root.path, '${now().millisecondsSinceEpoch}-$pid'),
    );

    await directory.create(recursive: true);

    /// Created before it is locked, so the folder never looks like a
    /// session that crashed while being created.
    final File lockFile = File(p.join(directory.path, _lockFileName));

    await lockFile.create();

    final MPAutosaveSessionLock? lock = await probe.tryLock(lockFile);

    if (lock == null) {
      throw StateError('Could not lock the new session ${directory.path}');
    }

    final MPAutosaveSession session = MPAutosaveSession._(directory, lock);

    _session = session;

    return session;
  }

  /// The sessions, other than this Mapiah's own, whose Mapiah is gone and
  /// which hold backups. A session whose lock another process holds is
  /// still running and is left alone; a folder without `session.lock`
  /// crashed while being created and counts as dead. Unreadable entries are
  /// logged and skipped; a dead session folder with no backup at all is
  /// deleted.
  Future<List<MPAutosaveRecoverable>> findRecoverable() async {
    final List<MPAutosaveRecoverable> recoverable = <MPAutosaveRecoverable>[];

    if (!await root.exists()) {
      return recoverable;
    }

    final String? ownPath = _session == null
        ? null
        : p.normalize(_session!.directory.absolute.path);

    await for (final FileSystemEntity candidate in root.list()) {
      if (candidate is! Directory) {
        continue;
      }

      if (p.normalize(candidate.absolute.path) == ownPath) {
        continue;
      }

      final File lockFile = File(p.join(candidate.path, _lockFileName));
      MPAutosaveSessionLock? lock;

      if (await lockFile.exists()) {
        lock = await probe.tryLock(lockFile);

        if (lock == null) {
          continue;
        }
      }

      final List<File> backupFiles = await _backupFilesIn(candidate);

      if (backupFiles.isEmpty) {
        await lock?.release();
        await candidate.delete(recursive: true);
        continue;
      }

      final List<MPAutosaveRecoverableEntry> entries =
          <MPAutosaveRecoverableEntry>[];

      for (final File backupFile in backupFiles) {
        final MPAutosaveEntry? entry = await _readDescription(backupFile);

        if (entry != null) {
          entries.add(
            MPAutosaveRecoverableEntry(entry: entry, backupFile: backupFile),
          );
        }
      }

      if (entries.isEmpty) {
        await lock?.release();
        continue;
      }

      if (lock != null) {
        _recoverableLocks[candidate.path] = lock;
      }

      entries.sort(
        (MPAutosaveRecoverableEntry a, MPAutosaveRecoverableEntry b) =>
            a.entry.number.compareTo(b.entry.number),
      );
      recoverable.add(
        MPAutosaveRecoverable(
          sessionDirectory: candidate,
          projectRootPath: await _readProjectRootPath(candidate),
          entries: entries,
        ),
      );
    }

    recoverable.sort(
      (MPAutosaveRecoverable a, MPAutosaveRecoverable b) =>
          a.sessionDirectory.path.compareTo(b.sessionDirectory.path),
    );

    return recoverable;
  }

  /// Releases the locks of the sessions [findRecoverable] returned.
  Future<void> releaseRecoverable() async {
    final List<MPAutosaveSessionLock> locks = List<MPAutosaveSessionLock>.of(
      _recoverableLocks.values,
    );

    _recoverableLocks.clear();

    for (final MPAutosaveSessionLock lock in locks) {
      await lock.release();
    }
  }

  /// Deletes [item]'s backup, content and description, from its dead
  /// session: discarded, recovered or saved as a copy. A file already gone
  /// is fine.
  Future<void> discard(MPAutosaveRecoverableEntry item) async {
    final File descriptionFile = File(
      p.setExtension(item.backupFile.path, _descriptionExtension),
    );

    for (final File file in <File>[descriptionFile, item.backupFile]) {
      try {
        await file.delete();
      } on PathNotFoundException {
        // Already gone.
      }
    }
  }

  /// Releases [recoverable]'s lock and, when its folder holds no backup
  /// anymore, deletes the folder. Its remaining backups stay for the next
  /// start.
  Future<void> finishRecoverable(MPAutosaveRecoverable recoverable) async {
    final Directory directory = recoverable.sessionDirectory;

    await _recoverableLocks.remove(directory.path)?.release();

    if (!await directory.exists()) {
      return;
    }

    if ((await _backupFilesIn(directory)).isEmpty) {
      await directory.delete(recursive: true);
    }
  }

  /// The `<number>.backup` files of [directory], temporary files excluded.
  Future<List<File>> _backupFilesIn(Directory directory) async {
    final List<File> backupFiles = <File>[];

    await for (final FileSystemEntity entity in directory.list()) {
      if ((entity is File) &&
          (p.extension(entity.path) == _backupExtension) &&
          (int.tryParse(p.basenameWithoutExtension(entity.path)) != null)) {
        backupFiles.add(entity);
      }
    }

    return backupFiles;
  }

  /// [backupFile]'s description, or null (logged) when it is missing or
  /// isn't one.
  Future<MPAutosaveEntry?> _readDescription(File backupFile) async {
    final File descriptionFile = File(
      p.setExtension(backupFile.path, _descriptionExtension),
    );

    try {
      final Object? json = jsonDecode(await descriptionFile.readAsString());

      return MPAutosaveEntry.fromJson(json! as Map<String, dynamic>);
    } on Object catch (error) {
      MPLog.instance.w(
        'Skipping the auto save backup ${backupFile.path}: its description '
        "can't be read ($error)",
      );

      return null;
    }
  }

  Future<String?> _readProjectRootPath(Directory directory) async {
    final File sessionFile = File(p.join(directory.path, _sessionFileName));

    if (!await sessionFile.exists()) {
      return null;
    }

    try {
      final Object? json = jsonDecode(await sessionFile.readAsString());

      return (json! as Map<String, dynamic>)[_projectRootPathKey] as String?;
    } on Object catch (error) {
      MPLog.instance.w(
        "Can't read the auto save session file ${sessionFile.path} ($error)",
      );

      return null;
    }
  }
}
