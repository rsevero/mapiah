// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_default_file_system_web.dart'
    as web_default;
import 'package:mapiah/src/auxiliary/mp_file_system.dart';
import 'package:mapiah/src/auxiliary/mp_local_file_system.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_memory_file_system.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

/// A file system to test, with an empty directory to work in.
class _Workspace {
  final MPFileSystem fileSystem;

  final String root;

  const _Workspace({required this.fileSystem, required this.root});
}

/// The entries of [entries] as paths relative to [root], sorted, with a
/// trailing `/` on directories.
List<String> _relativeEntries(List<MPFileSystemEntry> entries, String root) {
  final List<String> names = entries.map((MPFileSystemEntry entry) {
    final String relative = p.relative(entry.path, from: root);
    final String posix = p.split(relative).join('/');
    final bool isDirectory = (entry.type == MPFileSystemEntityType.directory);

    return isDirectory ? '$posix/' : posix;
  }).toList();

  names.sort();

  return names;
}

/// The tests every [MPFileSystem] passes, the same for all of them, run on
/// the workspace [create] makes; [delete] removes it.
void _defineContract({
  required String name,
  required _Workspace Function() create,
  required void Function(_Workspace workspace) delete,
}) {
  group('$name:', () {
    late _Workspace workspace;
    late MPFileSystem fs;
    late String root;

    setUp(() {
      workspace = create();
      fs = workspace.fileSystem;
      root = workspace.root;
    });

    tearDown(() => delete(workspace));

    test('a missing path is neither a file nor a directory', () async {
      final String path = p.join(root, 'missing.th2');

      expect(fs.fileExistsSync(path), isFalse);
      expect(await fs.fileExists(path), isFalse);
      expect(fs.directoryExistsSync(path), isFalse);
      expect(await fs.directoryExists(path), isFalse);
      expect(fs.typeSync(path), MPFileSystemEntityType.notFound);
      expect(await fs.type(path), MPFileSystemEntityType.notFound);
      expect(fs.statSync(path).type, MPFileSystemEntityType.notFound);
      expect(fs.statSync(path).size, -1);
      expect((await fs.stat(path)).size, -1);
    });

    test('writes and reads bytes, synchronously or not', () async {
      final String syncPath = p.join(root, 'sync.th2');
      final String asyncPath = p.join(root, 'async.th2');
      final List<int> bytes = <int>[0, 1, 2, 255];

      fs.writeAsBytesSync(syncPath, bytes, flush: true);
      await fs.writeAsBytes(asyncPath, bytes);

      expect(fs.readAsBytesSync(syncPath), bytes);
      expect(await fs.readAsBytes(asyncPath), bytes);
      expect(fs.fileExistsSync(syncPath), isTrue);
      expect(await fs.fileExists(asyncPath), isTrue);
      expect(fs.directoryExistsSync(syncPath), isFalse);
      expect(fs.typeSync(syncPath), MPFileSystemEntityType.file);
      expect(await fs.type(asyncPath), MPFileSystemEntityType.file);
    });

    test('creates an empty file, never over something', () async {
      final String syncPath = p.join(root, 'sync.th2');
      final String asyncPath = p.join(root, 'async.th2');
      final String folder = p.join(root, 'folder');

      fs.createFileSync(syncPath);
      await fs.createFile(asyncPath);
      fs.createDirectorySync(folder);

      expect(fs.readAsBytesSync(syncPath), isEmpty);
      expect(fs.readAsBytesSync(asyncPath), isEmpty);

      fs.writeAsStringSync(syncPath, 'kept');

      expect(
        () => fs.createFileSync(syncPath),
        throwsA(isA<PathExistsException>()),
      );
      await expectLater(
        fs.createFile(syncPath),
        throwsA(isA<PathExistsException>()),
      );
      expect(
        () => fs.createFileSync(folder),
        throwsA(isA<FileSystemException>()),
      );
      expect(fs.readAsStringSync(syncPath), 'kept');
      expect(fs.directoryExistsSync(folder), isTrue);
    });

    test('creating a file in a missing directory fails', () async {
      final String path = p.join(root, 'missing', 'a.th2');

      expect(
        () => fs.createFileSync(path),
        throwsA(isA<PathNotFoundException>()),
      );
      await expectLater(
        fs.createFile(path),
        throwsA(isA<PathNotFoundException>()),
      );
      expect(fs.directoryExistsSync(p.join(root, 'missing')), isFalse);
    });

    test('without links, following them or not changes nothing', () async {
      final String file = p.join(root, 'a.th2');
      final String folder = p.join(root, 'folder');
      final String missing = p.join(root, 'missing');

      fs.writeAsStringSync(file, 'a');
      fs.createDirectorySync(folder);
      fs.writeAsStringSync(p.join(folder, 'b.th2'), 'b');

      for (final (String path, MPFileSystemEntityType type)
          in <(String, MPFileSystemEntityType)>[
            (file, MPFileSystemEntityType.file),
            (folder, MPFileSystemEntityType.directory),
            (missing, MPFileSystemEntityType.notFound),
          ]) {
        expect(fs.typeSync(path, followLinks: false), type);
        expect(await fs.type(path, followLinks: false), type);
      }

      expect(
        _relativeEntries(
          fs.listDirectorySync(root, recursive: true, followLinks: false),
          root,
        ),
        <String>['a.th2', 'folder/', 'folder/b.th2'],
      );
      expect(
        _relativeEntries(
          await fs.listDirectory(root, followLinks: false),
          root,
        ),
        <String>['a.th2', 'folder/'],
      );
    });

    test('a write replaces the whole contents', () {
      final String path = p.join(root, 'a.th');

      fs.writeAsStringSync(path, 'a longer first text');
      fs.writeAsStringSync(path, 'short');

      expect(fs.readAsStringSync(path), 'short');
    });

    test('the bytes read are a copy of the stored ones', () {
      final String path = p.join(root, 'a.th');
      final Uint8List written = Uint8List.fromList(<int>[1, 2, 3]);

      fs.writeAsBytesSync(path, written);
      written[0] = 9;

      final Uint8List read = fs.readAsBytesSync(path);

      read[1] = 9;

      expect(fs.readAsBytesSync(path), <int>[1, 2, 3]);
    });

    test('writes and reads text in UTF-8 or another encoding', () async {
      final String utf8Path = p.join(root, 'utf8.th');
      final String latin1Path = p.join(root, 'latin1.th');
      const String text = 'survey grotte -title "Grotte à Éléonore"';

      fs.writeAsStringSync(utf8Path, text);
      await fs.writeAsString(latin1Path, text, encoding: latin1);

      expect(fs.readAsStringSync(utf8Path), text);
      expect(await fs.readAsString(utf8Path), text);
      expect(fs.readAsBytesSync(utf8Path), utf8.encode(text));
      expect(fs.readAsBytesSync(latin1Path), latin1.encode(text));
      expect(await fs.readAsString(latin1Path, encoding: latin1), text);
    });

    test('text that is not UTF-8 fails to read as UTF-8', () async {
      final String path = p.join(root, 'latin1.th');

      fs.writeAsBytesSync(path, latin1.encode('é'));

      expect(
        () => fs.readAsStringSync(path),
        throwsA(isA<FileSystemException>()),
      );
      await expectLater(
        fs.readAsString(path),
        throwsA(isA<FileSystemException>()),
      );
    });

    test('reading a missing file fails', () async {
      final String path = p.join(root, 'missing.th2');

      expect(
        () => fs.readAsBytesSync(path),
        throwsA(isA<PathNotFoundException>()),
      );
      await expectLater(
        fs.readAsBytes(path),
        throwsA(isA<PathNotFoundException>()),
      );
      expect(
        () => fs.readAsStringSync(path),
        throwsA(isA<PathNotFoundException>()),
      );
    });

    test('writing in a missing directory fails', () async {
      final String path = p.join(root, 'missing', 'a.th2');

      expect(
        () => fs.writeAsBytesSync(path, <int>[1]),
        throwsA(isA<FileSystemException>()),
      );
      await expectLater(
        fs.writeAsString(path, 'a'),
        throwsA(isA<FileSystemException>()),
      );
      expect(fs.typeSync(path), MPFileSystemEntityType.notFound);
    });

    test('reading or writing a directory as a file fails', () {
      final String path = p.join(root, 'folder');

      fs.createDirectorySync(path);

      expect(
        () => fs.readAsBytesSync(path),
        throwsA(isA<FileSystemException>()),
      );
      expect(
        () => fs.writeAsStringSync(path, 'a'),
        throwsA(isA<FileSystemException>()),
      );
    });

    test('stat gives the type and size of a file and a directory', () async {
      final String file = p.join(root, 'a.th2');
      final String folder = p.join(root, 'folder');
      final DateTime before = DateTime.now().subtract(
        const Duration(minutes: 1),
      );

      fs.writeAsBytesSync(file, <int>[1, 2, 3, 4, 5]);
      fs.createDirectorySync(folder);

      final MPFileStat fileStat = fs.statSync(file);

      expect(fileStat.type, MPFileSystemEntityType.file);
      expect(fileStat.size, 5);
      expect(fileStat.modified.isAfter(before), isTrue);
      expect((await fs.stat(file)).size, 5);
      expect(fs.statSync(folder).type, MPFileSystemEntityType.directory);
      expect((await fs.stat(folder)).type, MPFileSystemEntityType.directory);
    });

    test('copies a file, replacing the destination', () async {
      final String source = p.join(root, 'source.th');
      final String destination = p.join(root, 'destination.th');
      final String other = p.join(root, 'other.th');

      fs.writeAsStringSync(source, 'source');
      fs.writeAsStringSync(destination, 'old destination');

      fs.copyFileSync(source: source, destination: destination);
      await fs.copyFile(source: source, destination: other);

      expect(fs.readAsStringSync(source), 'source');
      expect(fs.readAsStringSync(destination), 'source');
      expect(fs.readAsStringSync(other), 'source');
    });

    test('copying a missing file fails', () async {
      final String source = p.join(root, 'missing.th');
      final String destination = p.join(root, 'destination.th');

      expect(
        () => fs.copyFileSync(source: source, destination: destination),
        throwsA(isA<FileSystemException>()),
      );
      await expectLater(
        fs.copyFile(source: source, destination: destination),
        throwsA(isA<FileSystemException>()),
      );
      expect(fs.fileExistsSync(destination), isFalse);
    });

    test('renames a file, replacing the destination', () async {
      final String first = p.join(root, 'first.th2');
      final String second = p.join(root, 'second.th2');
      final String third = p.join(root, 'third.th2');

      fs.writeAsStringSync(first, 'contents');
      fs.writeAsStringSync(second, 'old');

      fs.renameFileSync(source: first, destination: second);

      expect(fs.fileExistsSync(first), isFalse);
      expect(fs.readAsStringSync(second), 'contents');

      await fs.renameFile(source: second, destination: third);

      expect(fs.fileExistsSync(second), isFalse);
      expect(fs.readAsStringSync(third), 'contents');
    });

    test('renaming a missing file fails', () async {
      final String source = p.join(root, 'missing.th2');
      final String destination = p.join(root, 'destination.th2');

      expect(
        () => fs.renameFileSync(source: source, destination: destination),
        throwsA(isA<FileSystemException>()),
      );
      await expectLater(
        fs.renameFile(source: source, destination: destination),
        throwsA(isA<FileSystemException>()),
      );
    });

    test('deletes a file', () async {
      final String first = p.join(root, 'first.th2');
      final String second = p.join(root, 'second.th2');

      fs.writeAsStringSync(first, 'a');
      fs.writeAsStringSync(second, 'b');

      fs.deleteFileSync(first);
      await fs.deleteFile(second);

      expect(fs.fileExistsSync(first), isFalse);
      expect(fs.fileExistsSync(second), isFalse);
    });

    test('deleting a missing file fails', () async {
      final String path = p.join(root, 'missing.th2');

      expect(
        () => fs.deleteFileSync(path),
        throwsA(isA<FileSystemException>()),
      );
      await expectLater(
        fs.deleteFile(path),
        throwsA(isA<FileSystemException>()),
      );
    });

    test('creates a directory, and its parents if recursive', () async {
      final String single = p.join(root, 'single');
      final String nested = p.join(root, 'a', 'b', 'c');

      fs.createDirectorySync(single);
      fs.createDirectorySync(single);
      await fs.createDirectory(nested, recursive: true);

      expect(fs.directoryExistsSync(single), isTrue);
      expect(await fs.directoryExists(nested), isTrue);
      expect(fs.directoryExistsSync(p.join(root, 'a', 'b')), isTrue);
      expect(fs.typeSync(nested), MPFileSystemEntityType.directory);
      expect(fs.fileExistsSync(nested), isFalse);
    });

    test('creating a directory without its parent fails', () async {
      final String path = p.join(root, 'a', 'b');

      expect(
        () => fs.createDirectorySync(path),
        throwsA(isA<FileSystemException>()),
      );
      await expectLater(
        fs.createDirectory(path),
        throwsA(isA<FileSystemException>()),
      );
      expect(fs.directoryExistsSync(p.join(root, 'a')), isFalse);
    });

    test('creating a directory where a file is fails', () {
      final String path = p.join(root, 'a.th2');

      fs.writeAsStringSync(path, 'a');

      expect(
        () => fs.createDirectorySync(path),
        throwsA(isA<FileSystemException>()),
      );
      expect(
        () => fs.createDirectorySync(p.join(path, 'b'), recursive: true),
        throwsA(isA<FileSystemException>()),
      );
      expect(fs.readAsStringSync(path), 'a');
    });

    test('lists a directory, and its subdirectories if recursive', () async {
      fs.createDirectorySync(p.join(root, 'scraps', 'old'), recursive: true);
      fs.writeAsStringSync(p.join(root, 'cave.thconfig'), 'source cave.th');
      fs.writeAsStringSync(p.join(root, 'scraps', 'a.th2'), '');
      fs.writeAsStringSync(p.join(root, 'scraps', 'old', 'b.th2'), '');

      expect(_relativeEntries(fs.listDirectorySync(root), root), <String>[
        'cave.thconfig',
        'scraps/',
      ]);
      expect(_relativeEntries(await fs.listDirectory(root), root), <String>[
        'cave.thconfig',
        'scraps/',
      ]);
      expect(
        _relativeEntries(fs.listDirectorySync(root, recursive: true), root),
        <String>[
          'cave.thconfig',
          'scraps/',
          'scraps/a.th2',
          'scraps/old/',
          'scraps/old/b.th2',
        ],
      );
      expect(
        _relativeEntries(
          await fs.listDirectory(p.join(root, 'scraps'), recursive: true),
          root,
        ),
        <String>['scraps/a.th2', 'scraps/old/', 'scraps/old/b.th2'],
      );
    });

    test('the entries of a listing start with the listed path', () {
      fs.writeAsStringSync(p.join(root, 'a.th2'), '');

      final List<MPFileSystemEntry> entries = fs.listDirectorySync(root);

      expect(entries, <MPFileSystemEntry>[
        MPFileSystemEntry(
          path: p.join(root, 'a.th2'),
          type: MPFileSystemEntityType.file,
        ),
      ]);
    });

    test('listing a missing directory fails', () async {
      final String path = p.join(root, 'missing');

      expect(
        () => fs.listDirectorySync(path),
        throwsA(isA<FileSystemException>()),
      );
      await expectLater(
        fs.listDirectory(path),
        throwsA(isA<FileSystemException>()),
      );
    });

    test('deletes an empty directory, or a full one if recursive', () async {
      final String empty = p.join(root, 'empty');
      final String full = p.join(root, 'full');

      fs.createDirectorySync(empty);
      fs.createDirectorySync(p.join(full, 'inner'), recursive: true);
      fs.writeAsStringSync(p.join(full, 'inner', 'a.th2'), 'a');

      fs.deleteDirectorySync(empty);

      expect(fs.directoryExistsSync(empty), isFalse);
      expect(
        () => fs.deleteDirectorySync(full),
        throwsA(isA<FileSystemException>()),
      );
      expect(fs.fileExistsSync(p.join(full, 'inner', 'a.th2')), isTrue);

      await fs.deleteDirectory(full, recursive: true);

      expect(fs.directoryExistsSync(full), isFalse);
      expect(fs.fileExistsSync(p.join(full, 'inner', 'a.th2')), isFalse);
      expect(fs.listDirectorySync(root), isEmpty);
    });

    test('deleting a missing directory fails', () async {
      final String path = p.join(root, 'missing');

      expect(
        () => fs.deleteDirectorySync(path),
        throwsA(isA<FileSystemException>()),
      );
      await expectLater(
        fs.deleteDirectory(path),
        throwsA(isA<FileSystemException>()),
      );
    });

    test('a path that is not normalized names the same file', () {
      final String path = p.join(root, 'scraps', '..', 'a.th2');

      fs.createDirectorySync(p.join(root, 'scraps'));
      fs.writeAsStringSync(path, 'a');

      expect(fs.readAsStringSync(p.join(root, 'a.th2')), 'a');
      expect(fs.fileExistsSync(p.join(root, '.', 'a.th2')), isTrue);
    });
  });
}

void main() {
  _defineContract(
    name: 'MPLocalFileSystem',
    create: () {
      final Directory directory = Directory.systemTemp.createTempSync(
        'mapiah_t4133_',
      );

      return _Workspace(
        fileSystem: const MPLocalFileSystem(),
        root: directory.resolveSymbolicLinksSync(),
      );
    },
    delete: (_Workspace workspace) {
      THTestAux.deleteTempDirectory(Directory(workspace.root));
    },
  );

  _defineContract(
    name: 'MPMemoryFileSystem',
    create: () {
      final MPMemoryFileSystem fileSystem = MPMemoryFileSystem();
      final String root = p.join(Directory.systemTemp.path, 'mapiah_t4133');

      fileSystem.createDirectorySync(root, recursive: true);

      return _Workspace(fileSystem: fileSystem, root: root);
    },
    delete: (_Workspace workspace) {},
  );

  /// Creating a link needs a privilege on Windows.
  group('MPLocalFileSystem with links', skip: Platform.isWindows, () {
    const MPLocalFileSystem fs = MPLocalFileSystem();
    late Directory directory;
    late String root;

    setUp(() {
      directory = Directory.systemTemp.createTempSync('mapiah_t4133_links_');
      root = directory.resolveSymbolicLinksSync();
      fs.writeAsStringSync(p.join(root, 'a.th2'), 'a');
      fs.createDirectorySync(p.join(root, 'folder'));
      fs.writeAsStringSync(p.join(root, 'folder', 'b.th2'), 'b');
      Link(p.join(root, 'to_file')).createSync(p.join(root, 'a.th2'));
      Link(p.join(root, 'to_folder')).createSync(p.join(root, 'folder'));
      Link(p.join(root, 'broken')).createSync(p.join(root, 'missing'));
    });

    tearDown(() => THTestAux.deleteTempDirectory(directory));

    test('a link is what it points to, or other when not followed', () async {
      for (final (String name, MPFileSystemEntityType followed)
          in <(String, MPFileSystemEntityType)>[
            ('to_file', MPFileSystemEntityType.file),
            ('to_folder', MPFileSystemEntityType.directory),
            ('broken', MPFileSystemEntityType.notFound),
          ]) {
        final String path = p.join(root, name);

        expect(fs.typeSync(path), followed);
        expect(await fs.type(path), followed);
        expect(
          fs.typeSync(path, followLinks: false),
          MPFileSystemEntityType.other,
        );
        expect(
          await fs.type(path, followLinks: false),
          MPFileSystemEntityType.other,
        );
      }
    });

    test('a listing that does not follow links does not enter them', () async {
      const List<String> notFollowed = <String>[
        'a.th2',
        'broken',
        'folder/',
        'folder/b.th2',
        'to_file',
        'to_folder',
      ];

      expect(
        _relativeEntries(
          fs.listDirectorySync(root, recursive: true, followLinks: false),
          root,
        ),
        notFollowed,
      );
      expect(
        _relativeEntries(
          await fs.listDirectory(root, recursive: true, followLinks: false),
          root,
        ),
        notFollowed,
      );
      expect(
        _relativeEntries(fs.listDirectorySync(root, recursive: true), root),
        <String>[
          'a.th2',
          'broken',
          'folder/',
          'folder/b.th2',
          'to_file',
          'to_folder/',
          'to_folder/b.th2',
        ],
      );
    });

    test('creating a file over a broken link fails', () {
      expect(
        () => fs.createFileSync(p.join(root, 'broken')),
        throwsA(isA<PathExistsException>()),
      );
      expect(fs.fileExistsSync(p.join(root, 'missing')), isFalse);
    });
  });

  group('MPMemoryFileSystem', () {
    test('starts empty, with only the root directory', () {
      final MPMemoryFileSystem fs = MPMemoryFileSystem(
        context: p.Context(style: p.Style.posix, current: '/home/caver'),
      );

      expect(fs.directoryExistsSync('/'), isTrue);
      expect(fs.listDirectorySync('/'), isEmpty);
      expect(fs.directoryExistsSync('/home/caver'), isFalse);
      expect(
        () => fs.deleteDirectorySync('/'),
        throwsA(isA<FileSystemException>()),
      );
    });

    test('resolves relative paths against its current directory', () {
      final MPMemoryFileSystem fs = MPMemoryFileSystem(
        context: p.Context(style: p.Style.posix, current: '/home/caver'),
      );

      fs.createDirectorySync('/home/caver', recursive: true);
      fs.writeAsStringSync('cave.thconfig', 'source cave.th');

      expect(fs.readAsStringSync('/home/caver/cave.thconfig'), isNotEmpty);
      expect(fs.fileExistsSync('./cave.thconfig'), isTrue);
    });

    test('takes Windows paths with either separator', () {
      final MPMemoryFileSystem fs = MPMemoryFileSystem(
        context: p.Context(style: p.Style.windows, current: r'C:\caves'),
      );

      fs.createDirectorySync(r'C:\caves\grotte', recursive: true);
      fs.writeAsStringSync('C:/caves/grotte/a.th2', 'a');

      expect(fs.readAsStringSync(r'C:\caves\grotte\a.th2'), 'a');
      expect(fs.readAsStringSync(r'grotte\a.th2'), 'a');
      expect(fs.listDirectorySync(r'C:\caves').single.path, r'C:\caves\grotte');
      expect(fs.directoryExistsSync(r'D:\'), isTrue);
    });

    test('two instances share nothing', () {
      final MPMemoryFileSystem first = MPMemoryFileSystem();
      final MPMemoryFileSystem second = MPMemoryFileSystem();
      final String path = p.join(p.rootPrefix(p.current), 'a.th2');

      first.writeAsStringSync(path, 'a');

      expect(first.fileExistsSync(path), isTrue);
      expect(second.fileExistsSync(path), isFalse);
    });
  });

  group('The default file system', () {
    test('is the disk on a desktop system', () {
      expect(MPLocator().mpFileSystem, isA<MPLocalFileSystem>());
    });

    test('is an empty one in memory on the web', () {
      final MPFileSystem fs = web_default.mpDefaultFileSystem();

      expect(fs, isA<MPMemoryFileSystem>());
      expect((fs as MPMemoryFileSystem).context.style, p.Style.posix);
      expect(fs.listDirectorySync('/'), isEmpty);
      expect(fs.directoryExistsSync('/'), isTrue);
    });
  });
}
