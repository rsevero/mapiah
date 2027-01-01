// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_autosave_store.dart';
import 'package:path/path.dart' as p;

/// A probe whose locks live in memory: a lock file is "held" while its path
/// is in [heldPaths]. Forgetting a path simulates the process that held it
/// dying, so the store tests stay in one process (auto save plan, §4
/// check 4).
class _FakeProbe implements MPAutosaveSessionProbe {
  final Set<String> heldPaths = <String>{};
  final List<String> released = <String>[];

  /// Grants every lock, even held ones, to check the store never probes its
  /// own session.
  bool grantEverything = false;

  @override
  Future<MPAutosaveSessionLock?> tryLock(File lockFile) async {
    final String path = p.normalize(lockFile.absolute.path);

    if (!grantEverything && heldPaths.contains(path)) {
      return null;
    }

    heldPaths.add(path);

    return _FakeLock(this, path);
  }

  /// The process holding [sessionDirectory]'s lock died.
  void crash(Directory sessionDirectory) {
    heldPaths.remove(
      p.normalize(p.join(sessionDirectory.absolute.path, 'session.lock')),
    );
  }
}

class _FakeLock implements MPAutosaveSessionLock {
  final _FakeProbe probe;
  final String path;

  _FakeLock(this.probe, this.path);

  @override
  Future<void> release() async {
    probe.heldPaths.remove(path);
    probe.released.add(path);
  }
}

MPAutosaveEntry _entry(
  int number, {
  MPAutosaveEntryKind kind = MPAutosaveEntryKind.th2,
  String originalPath = '/caves/a.th2',
}) {
  return MPAutosaveEntry(
    number: number,
    kind: kind,
    originalPath: originalPath,
    belongsToSessionProject: true,
    displayName: p.basename(originalPath),
    encoding: 'UTF-8',
    lineEnding: '\n',
    originalModifiedMS: 1000,
    originalSize: 42,
    backupTimeMS: 2000,
  );
}

Uint8List _bytes(String text) => Uint8List.fromList(utf8.encode(text));

/// Auto save plan (§3 decisions 3 and 4, §4 check 4, §5.2, §6): the backup
/// store writes each running Mapiah's backups in its own session folder and
/// finds the sessions whose Mapiah is gone.
void main() {
  late Directory root;
  late _FakeProbe probe;

  setUp(() {
    root = Directory.systemTemp.createTempSync('mapiah_t4044_');
    probe = _FakeProbe();
  });

  tearDown(() {
    if (root.existsSync()) {
      root.deleteSync(recursive: true);
    }
  });

  MPAutosaveStore store({int pid = 100, int startMS = 5000}) => MPAutosaveStore(
    root: root,
    probe: probe,
    pid: pid,
    now: () => DateTime.fromMillisecondsSinceEpoch(startMS),
  );

  group('a session', () {
    test('lives in <start ms>-<pid>/ and holds its session.lock', () async {
      final MPAutosaveSession session = await store().openSession();

      expect(p.basename(session.directory.path), '5000-100');
      expect(
        File(p.join(session.directory.path, 'session.lock')).existsSync(),
        isTrue,
      );
      expect(
        probe.heldPaths,
        contains(
          p.normalize(p.join(session.directory.absolute.path, 'session.lock')),
        ),
      );
    });

    test('hands out entry numbers from 1', () async {
      final MPAutosaveSession session = await store().openSession();

      expect(session.nextEntryNumber(), 1);
      expect(session.nextEntryNumber(), 2);
    });

    test('writes the content and the description, without temporary files, '
        'and a second write replaces them', () async {
      final MPAutosaveSession session = await store().openSession();

      await session.write(_entry(1), _bytes('first'));
      await session.write(_entry(1), _bytes('second'));

      final List<String> names =
          session.directory
              .listSync()
              .map((FileSystemEntity e) => p.basename(e.path))
              .toList()
            ..sort();

      expect(names, <String>['1.backup', '1.json', 'session.lock']);
      expect(
        File(p.join(session.directory.path, '1.backup')).readAsStringSync(),
        'second',
      );
      expect(
        MPAutosaveEntry.fromJson(
          jsonDecode(
            File(p.join(session.directory.path, '1.json')).readAsStringSync(),
          ) as Map<String, dynamic>,
        ),
        _entry(1),
      );
    });

    test('records its project in session.json', () async {
      final MPAutosaveSession session = await store().openSession();
      final File sessionFile = File(
        p.join(session.directory.path, 'session.json'),
      );

      await session.setProject('/caves/thconfig');
      expect(jsonDecode(sessionFile.readAsStringSync()), <String, dynamic>{
        'projectRootPath': '/caves/thconfig',
      });

      await session.setProject(null);
      expect(jsonDecode(sessionFile.readAsStringSync()), <String, dynamic>{
        'projectRootPath': null,
      });
    });

    test('delete removes one backup', () async {
      final MPAutosaveSession session = await store().openSession();

      await session.write(_entry(1), _bytes('one'));
      await session.write(_entry(2), _bytes('two'));
      await session.delete(1);

      expect(
        File(p.join(session.directory.path, '1.backup')).existsSync(),
        isFalse,
      );
      expect(
        File(p.join(session.directory.path, '1.json')).existsSync(),
        isFalse,
      );
      expect(
        File(p.join(session.directory.path, '2.backup')).existsSync(),
        isTrue,
      );

      /// Deleting a backup that is already gone is fine.
      await session.delete(1);
      await session.delete(99);
    });

    test('deleteAll releases the lock and removes the folder', () async {
      final MPAutosaveSession session = await store().openSession();

      await session.write(_entry(1), _bytes('one'));
      await session.deleteAll();

      expect(session.directory.existsSync(), isFalse);
      expect(probe.heldPaths, isEmpty);
    });
  });

  group('findRecoverable', () {
    test(
      'skips a running session and finds it once its Mapiah is gone',
      () async {
        final MPAutosaveSession crashed = await store(pid: 1).openSession();

        await crashed.setProject('/caves/thconfig');
        await crashed.write(_entry(1), _bytes('drawing'));
        await crashed.write(
          _entry(
            2,
            kind: MPAutosaveEntryKind.text,
            originalPath: '/caves/thconfig',
          ),
          _bytes('source'),
        );

        final MPAutosaveStore other = store(pid: 2, startMS: 6000);

        await other.openSession();
        expect(await other.findRecoverable(), isEmpty);

        probe.crash(crashed.directory);

        final List<MPAutosaveRecoverable> found = await other.findRecoverable();

        expect(found, hasLength(1));
        expect(found.single.sessionDirectory.path, crashed.directory.path);
        expect(found.single.projectRootPath, '/caves/thconfig');
        expect(
          found.single.entries.map((MPAutosaveRecoverableEntry e) => e.entry),
          <MPAutosaveEntry>[
            _entry(1),
            _entry(
              2,
              kind: MPAutosaveEntryKind.text,
              originalPath: '/caves/thconfig',
            ),
          ],
        );
        expect(
          found.single.entries.first.backupFile.readAsStringSync(),
          'drawing',
        );
      },
    );

    test('never lists its own session', () async {
      final MPAutosaveStore own = store();
      final MPAutosaveSession session = await own.openSession();

      await session.write(_entry(1), _bytes('mine'));
      probe.grantEverything = true;

      expect(await own.findRecoverable(), isEmpty);
    });

    test('keeps the dead sessions\' locks until releaseRecoverable', () async {
      final MPAutosaveSession crashed = await store(pid: 1).openSession();

      await crashed.write(_entry(1), _bytes('drawing'));
      probe.crash(crashed.directory);

      final MPAutosaveStore first = store(pid: 2, startMS: 6000);
      final MPAutosaveStore second = store(pid: 3, startMS: 7000);

      expect(await first.findRecoverable(), hasLength(1));

      /// Another Mapiah starting at the same time doesn't get them too.
      expect(await second.findRecoverable(), isEmpty);

      await first.releaseRecoverable();
      expect(await second.findRecoverable(), hasLength(1));
    });

    test('discard deletes one backup; finishRecoverable releases the lock '
        'and deletes the folder only once it holds no backup', () async {
      final MPAutosaveSession crashed = await store(pid: 1).openSession();

      await crashed.write(_entry(1), _bytes('one'));
      await crashed.write(_entry(2), _bytes('two'));
      probe.crash(crashed.directory);

      final MPAutosaveStore recovering = store(pid: 2, startMS: 6000);
      final MPAutosaveRecoverable found =
          (await recovering.findRecoverable()).single;
      final String lockPath = p.normalize(
        p.join(crashed.directory.absolute.path, 'session.lock'),
      );

      await recovering.discard(found.entries.first);
      expect(
        File(p.join(crashed.directory.path, '1.backup')).existsSync(),
        isFalse,
      );
      expect(
        File(p.join(crashed.directory.path, '1.json')).existsSync(),
        isFalse,
      );

      /// Discarding one already gone is fine.
      await recovering.discard(found.entries.first);

      await recovering.finishRecoverable(found);
      expect(probe.released, contains(lockPath));
      expect(crashed.directory.existsSync(), isTrue, reason: 'backup 2 left');

      final MPAutosaveStore third = store(pid: 3, startMS: 7000);
      final MPAutosaveRecoverable again =
          (await third.findRecoverable()).single;

      expect(again.entries.single.entry.number, 2);
      await third.releaseRecoverable();

      final MPAutosaveStore last = store(pid: 4, startMS: 8000);
      final MPAutosaveRecoverable lastFound =
          (await last.findRecoverable()).single;

      await last.discard(lastFound.entries.single);
      await last.finishRecoverable(lastFound);
      expect(crashed.directory.existsSync(), isFalse);
    });

    test('a session folder without session.lock counts as dead', () async {
      final Directory folder = Directory(p.join(root.path, '1000-1'))
        ..createSync();

      File(p.join(folder.path, '1.backup')).writeAsStringSync('drawing');
      File(p.join(folder.path, '1.json'))
          .writeAsStringSync(jsonEncode(_entry(1).toJson()));

      final List<MPAutosaveRecoverable> found = await store().findRecoverable();

      expect(found, hasLength(1));
      expect(found.single.projectRootPath, isNull);
      expect(found.single.entries.single.entry, _entry(1));
    });

    test('skips entries whose description or content is missing or '
        'unreadable, keeping the folder', () async {
      final MPAutosaveSession crashed = await store(pid: 1).openSession();

      await crashed.write(_entry(1), _bytes('good'));
      await crashed.write(_entry(2), _bytes('no description'));
      await crashed.write(_entry(3), _bytes('bad description'));
      await crashed.write(_entry(4), _bytes('no content'));
      File(p.join(crashed.directory.path, '2.json')).deleteSync();
      File(p.join(crashed.directory.path, '3.json'))
          .writeAsStringSync('{not json');
      File(p.join(crashed.directory.path, '4.backup')).deleteSync();
      probe.crash(crashed.directory);

      final List<MPAutosaveRecoverable> found = await store(
        pid: 2,
        startMS: 6000,
      ).findRecoverable();

      expect(
        found.single.entries.map(
          (MPAutosaveRecoverableEntry e) => e.entry.number,
        ),
        <int>[1],
      );
      expect(
        File(p.join(crashed.directory.path, '2.backup')).existsSync(),
        isTrue,
      );
    });

    test('an interrupted write keeps the previous backup', () async {
      final MPAutosaveSession crashed = await store(pid: 1).openSession();

      await crashed.write(_entry(1), _bytes('previous'));

      /// The crash came while the next backup was being written.
      File(p.join(crashed.directory.path, '1.backup.tmp'))
          .writeAsStringSync('half');
      probe.crash(crashed.directory);

      final List<MPAutosaveRecoverable> found = await store(
        pid: 2,
        startMS: 6000,
      ).findRecoverable();

      expect(
        found.single.entries.single.backupFile.readAsStringSync(),
        'previous',
      );
    });

    test('deletes a dead session folder that holds no backup', () async {
      final MPAutosaveSession crashed = await store(pid: 1).openSession();

      await crashed.setProject('/caves/thconfig');
      probe.crash(crashed.directory);

      expect(await store(pid: 2, startMS: 6000).findRecoverable(), isEmpty);
      expect(crashed.directory.existsSync(), isFalse);
      expect(probe.heldPaths, isEmpty);
    });

    test(
      'ignores files in the autosave folder that aren\'t sessions',
      () async {
        File(p.join(root.path, 'stray.txt')).writeAsStringSync('x');

        expect(await store().findRecoverable(), isEmpty);
        expect(File(p.join(root.path, 'stray.txt')).existsSync(), isTrue);
      },
    );
  });

  test('MPAutosaveEntry round-trips through JSON', () {
    final MPAutosaveEntry entry = MPAutosaveEntry(
      number: 7,
      kind: MPAutosaveEntryKind.th2Text,
      originalPath: '',
      belongsToSessionProject: false,
      displayName: 'mapiah_new_file_3',
      encoding: 'UTF-8',
      fileEncoding: 'ISO8859-1',
      lineEnding: '\r\n',
      originalModifiedMS: null,
      originalSize: null,
      backupTimeMS: 123456,
    );

    expect(
      MPAutosaveEntry.fromJson(
        jsonDecode(jsonEncode(entry.toJson())) as Map<String, dynamic>,
      ),
      entry,
    );
  });

  test('a description without the encoding of the file, as Mapiah 1.7.0 and '
      'earlier wrote it, gives the one of the backup', () {
    final Map<String, dynamic> json = jsonDecode(
      '{"number":1,"kind":"th2","originalPath":"/caves/a.th2",'
      '"belongsToSessionProject":true,"displayName":"a.th2",'
      '"encoding":"ISO8859-1","lineEnding":"\\n",'
      '"originalModifiedMS":1000,"originalSize":42,'
      '"backupTimeMS":2000}',
    ) as Map<String, dynamic>;
    final MPAutosaveEntry entry = MPAutosaveEntry.fromJson(json);

    expect(entry.encoding, 'ISO8859-1');
    expect(entry.fileEncoding, 'ISO8859-1');

    /// Those versions read the same names in a new description.
    expect(entry.toJson().keys, containsAll(json.keys));
  });

  test('two descriptions with other encodings of the file differ', () {
    MPAutosaveEntry entry(String? fileEncoding) => MPAutosaveEntry(
      number: 1,
      kind: MPAutosaveEntryKind.th2,
      originalPath: '/caves/a.th2',
      belongsToSessionProject: true,
      displayName: 'a.th2',
      encoding: 'UTF-8',
      fileEncoding: fileEncoding,
      lineEnding: '\n',
      originalModifiedMS: 1000,
      originalSize: 42,
      backupTimeMS: 2000,
    );

    expect(entry(null), entry('UTF-8'));
    expect(entry(null).hashCode, entry('UTF-8').hashCode);
    expect(entry(null), isNot(entry('ISO8859-1')));
  });

  /// The real probe against another process, as a crash really happens
  /// (§4 check 4): the helper holds the lock until it is killed.
  test(
    'the file lock probe sees another process\'s lock and its end',
    () async {
      final String? flutterRoot = Platform.environment['FLUTTER_ROOT'];
      final String dart = flutterRoot == null
          ? 'dart'
          : p.join(
              flutterRoot,
              'bin',
              'cache',
              'dart-sdk',
              'bin',
              Platform.isWindows ? 'dart.exe' : 'dart',
            );
      final Directory sessionDirectory = Directory(p.join(root.path, '1000-1'))
        ..createSync();
      final File lockFile = File(p.join(sessionDirectory.path, 'session.lock'))
        ..createSync();
      final Process holder = await Process.start(dart, <String>[
        p.join('test', 'auxiliary', 'autosave_lock_holder.dart'),
        lockFile.path,
      ]);
      final Completer<void> locked = Completer<void>();

      holder.stdout.transform(utf8.decoder).listen((String text) {
        if (text.contains('locked') && !locked.isCompleted) {
          locked.complete();
        }
      });
      holder.stderr.drain<void>();

      try {
        await locked.future.timeout(const Duration(seconds: 60));

        const MPAutosaveFileLockProbe realProbe = MPAutosaveFileLockProbe();

        expect(await realProbe.tryLock(lockFile), isNull);
      } finally {
        holder.kill();
        await holder.exitCode;
      }

      const MPAutosaveFileLockProbe realProbe = MPAutosaveFileLockProbe();
      final Stopwatch waited = Stopwatch()..start();
      MPAutosaveSessionLock? lock = await realProbe.tryLock(lockFile);

      /// Windows drops the lock of a killed process when it gets to it, which
      /// can be after the process's end when the computer is busy.
      while ((lock == null) && (waited.elapsed < const Duration(seconds: 30))) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        lock = await realProbe.tryLock(lockFile);
      }

      expect(lock, isNotNull);
      await lock!.release();
    },
  );
}
