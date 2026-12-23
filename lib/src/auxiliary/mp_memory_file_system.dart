// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io'
    show
        FileSystemException,
        OSError,
        PathExistsException,
        PathNotFoundException;
import 'dart:typed_data';

import 'package:mapiah/src/auxiliary/mp_file_system.dart';
import 'package:path/path.dart' as p;

/// A file of an [MPMemoryFileSystem].
class _MPMemoryFile {
  final Uint8List bytes;

  final DateTime modified;

  const _MPMemoryFile({required this.bytes, required this.modified});
}

/// An [MPFileSystem] that keeps its files and directories in memory, for
/// tests and for a web version of Mapiah. It starts with only the root
/// directory of [context], `/` on Linux, macOS and the web. It answers as
/// `MPLocalFileSystem` does, with the same exceptions, except that it
/// knows no links, that its paths are case-sensitive on every platform and
/// that it resolves `..` in a path without checking that the directory
/// before it exists.
///
/// It uses only the classes of `dart:io` that work on the web: the
/// exceptions.
class MPMemoryFileSystem extends MPFileSystem {
  /// The paths: relative ones are relative to its current directory.
  final p.Context context;

  final Map<String, _MPMemoryFile> _files = <String, _MPMemoryFile>{};

  /// The directories, with their modification time. The roots are not in
  /// it: they always exist.
  final Map<String, DateTime> _directories = <String, DateTime>{};

  MPMemoryFileSystem({p.Context? context}) : context = context ?? p.context;

  /// [path] made absolute and normalized: the key of its file or directory.
  String _keyOf(String path) {
    return context.normalize(context.absolute(path));
  }

  bool _isRoot(String key) => (context.rootPrefix(key) == key);

  bool _isDirectoryKey(String key) =>
      _isRoot(key) || _directories.containsKey(key);

  MPFileSystemEntityType _typeOfKey(String key) {
    if (_files.containsKey(key)) {
      return MPFileSystemEntityType.file;
    }

    if (_isDirectoryKey(key)) {
      return MPFileSystemEntityType.directory;
    }

    return MPFileSystemEntityType.notFound;
  }

  static PathNotFoundException _notFound(String operation, String path) {
    return PathNotFoundException(
      path,
      const OSError('No such file or directory', 2),
      operation,
    );
  }

  /// The file at [key], or a [PathNotFoundException] for [operation] on
  /// [path] when there is none.
  _MPMemoryFile _fileAt(String key, String path, String operation) {
    final _MPMemoryFile? file = _files[key];

    if (file != null) {
      return file;
    }

    if (_isDirectoryKey(key)) {
      throw FileSystemException('$operation: is a directory', path);
    }

    throw _notFound(operation, path);
  }

  /// Throws unless the directory that would hold [key] exists.
  void _checkParentDirectory(String key, String path, String operation) {
    final String parent = context.dirname(key);

    if (_isDirectoryKey(parent)) {
      return;
    }

    throw _notFound(operation, path);
  }

  /// The keys of the files and directories under the directory [key], or
  /// only those directly in it without [recursive].
  List<String> _keysUnder(String key, {required bool recursive}) {
    final List<String> keys = <String>[..._directories.keys, ..._files.keys];

    return keys.where((String candidate) {
      if (candidate == key) {
        return false;
      }

      if (recursive) {
        return context.isWithin(key, candidate);
      }

      return (context.dirname(candidate) == key);
    }).toList();
  }

  @override
  bool fileExistsSync(String path) => _files.containsKey(_keyOf(path));

  @override
  Future<bool> fileExists(String path) async => fileExistsSync(path);

  @override
  bool directoryExistsSync(String path) => _isDirectoryKey(_keyOf(path));

  @override
  Future<bool> directoryExists(String path) async => directoryExistsSync(path);

  @override
  MPFileSystemEntityType typeSync(String path, {bool followLinks = true}) =>
      _typeOfKey(_keyOf(path));

  @override
  Future<MPFileSystemEntityType> type(
    String path, {
    bool followLinks = true,
  }) async => typeSync(path, followLinks: followLinks);

  @override
  MPFileStat statSync(String path) {
    final String key = _keyOf(path);
    final _MPMemoryFile? file = _files[key];

    if (file != null) {
      return MPFileStat(
        type: MPFileSystemEntityType.file,
        size: file.bytes.length,
        modified: file.modified,
      );
    }

    if (!_isDirectoryKey(key)) {
      return MPFileStat.notFound;
    }

    return MPFileStat(
      type: MPFileSystemEntityType.directory,
      size: 0,
      modified: _directories[key] ?? MPFileStat.notFound.modified,
    );
  }

  @override
  Future<MPFileStat> stat(String path) async => statSync(path);

  @override
  Uint8List readAsBytesSync(String path) {
    final _MPMemoryFile file = _fileAt(_keyOf(path), path, 'Cannot open file');

    return Uint8List.fromList(file.bytes);
  }

  @override
  Future<Uint8List> readAsBytes(String path) async => readAsBytesSync(path);

  @override
  String readAsStringSync(String path, {Encoding encoding = utf8}) {
    final Uint8List bytes = readAsBytesSync(path);

    try {
      return encoding.decode(bytes);
    } on FormatException {
      throw FileSystemException(
        "Failed to decode data using encoding '${encoding.name}'",
        path,
      );
    }
  }

  @override
  Future<String> readAsString(String path, {Encoding encoding = utf8}) async =>
      readAsStringSync(path, encoding: encoding);

  @override
  void createFileSync(String path) {
    final String key = _keyOf(path);

    if (_typeOfKey(key) != MPFileSystemEntityType.notFound) {
      throw PathExistsException(
        path,
        const OSError('File exists', 17),
        'Cannot create file',
      );
    }

    _checkParentDirectory(key, path, 'Cannot create file');
    _files[key] = _MPMemoryFile(bytes: Uint8List(0), modified: DateTime.now());
  }

  @override
  Future<void> createFile(String path) async {
    createFileSync(path);
  }

  @override
  void writeAsBytesSync(String path, List<int> bytes, {bool flush = false}) {
    final String key = _keyOf(path);

    if (_isDirectoryKey(key)) {
      throw FileSystemException('Cannot open file: is a directory', path);
    }

    _checkParentDirectory(key, path, 'Cannot open file');
    _files[key] = _MPMemoryFile(
      bytes: Uint8List.fromList(bytes),
      modified: DateTime.now(),
    );
  }

  @override
  Future<void> writeAsBytes(
    String path,
    List<int> bytes, {
    bool flush = false,
  }) async {
    writeAsBytesSync(path, bytes, flush: flush);
  }

  @override
  void writeAsStringSync(
    String path,
    String contents, {
    Encoding encoding = utf8,
    bool flush = false,
  }) {
    writeAsBytesSync(path, encoding.encode(contents), flush: flush);
  }

  @override
  Future<void> writeAsString(
    String path,
    String contents, {
    Encoding encoding = utf8,
    bool flush = false,
  }) async {
    writeAsStringSync(path, contents, encoding: encoding, flush: flush);
  }

  @override
  void copyFileSync({required String source, required String destination}) {
    final _MPMemoryFile file = _fileAt(
      _keyOf(source),
      source,
      'Cannot copy file',
    );

    writeAsBytesSync(destination, file.bytes);
  }

  @override
  Future<void> copyFile({
    required String source,
    required String destination,
  }) async {
    copyFileSync(source: source, destination: destination);
  }

  @override
  void renameFileSync({required String source, required String destination}) {
    final String sourceKey = _keyOf(source);
    final String destinationKey = _keyOf(destination);
    final _MPMemoryFile file = _fileAt(sourceKey, source, 'Cannot rename file');

    if (_isDirectoryKey(destinationKey)) {
      throw FileSystemException(
        'Cannot rename file: destination is a directory',
        destination,
      );
    }

    _checkParentDirectory(destinationKey, destination, 'Cannot rename file');
    _files.remove(sourceKey);
    _files[destinationKey] = file;
  }

  @override
  Future<void> renameFile({
    required String source,
    required String destination,
  }) async {
    renameFileSync(source: source, destination: destination);
  }

  @override
  void deleteFileSync(String path) {
    final String key = _keyOf(path);

    _fileAt(key, path, 'Cannot delete file');
    _files.remove(key);
  }

  @override
  Future<void> deleteFile(String path) async {
    deleteFileSync(path);
  }

  /// The directories from the root down to [key] that don't exist yet,
  /// the farthest from the root last.
  List<String> _missingDirectories(String key) {
    final List<String> missing = <String>[];
    final int maxDepth = context.split(key).length;
    String current = key;

    for (int depth = 0; depth < maxDepth; depth++) {
      if (_isDirectoryKey(current)) {
        break;
      }

      missing.insert(0, current);
      current = context.dirname(current);
    }

    return missing;
  }

  @override
  void createDirectorySync(String path, {bool recursive = false}) {
    final String key = _keyOf(path);
    final List<String> missing = _missingDirectories(key);

    if (missing.isEmpty) {
      return;
    }

    if (!recursive && (missing.length > 1)) {
      throw _notFound('Creation failed', path);
    }

    for (final String directory in missing) {
      if (_files.containsKey(directory)) {
        throw FileSystemException('Creation failed: is a file', path);
      }
    }

    final DateTime now = DateTime.now();

    for (final String directory in missing) {
      _directories[directory] = now;
    }
  }

  @override
  Future<void> createDirectory(String path, {bool recursive = false}) async {
    createDirectorySync(path, recursive: recursive);
  }

  @override
  void deleteDirectorySync(String path, {bool recursive = false}) {
    final String key = _keyOf(path);

    if (!_directories.containsKey(key)) {
      if (_files.containsKey(key) || _isRoot(key)) {
        throw FileSystemException('Deletion failed', path);
      }

      throw _notFound('Deletion failed', path);
    }

    final List<String> under = _keysUnder(key, recursive: true);

    if (!recursive && under.isNotEmpty) {
      throw FileSystemException('Deletion failed: directory not empty', path);
    }

    for (final String entry in under) {
      _files.remove(entry);
      _directories.remove(entry);
    }

    _directories.remove(key);
  }

  @override
  Future<void> deleteDirectory(String path, {bool recursive = false}) async {
    deleteDirectorySync(path, recursive: recursive);
  }

  @override
  List<MPFileSystemEntry> listDirectorySync(
    String path, {
    bool recursive = false,
    bool followLinks = true,
  }) {
    final String key = _keyOf(path);

    if (!_isDirectoryKey(key)) {
      throw _notFound('Directory listing failed', path);
    }

    final List<String> keys = _keysUnder(key, recursive: recursive);

    return keys
        .map(
          (String entry) => MPFileSystemEntry(
            path: context.join(path, context.relative(entry, from: key)),
            type: _typeOfKey(entry),
          ),
        )
        .toList();
  }

  @override
  Future<List<MPFileSystemEntry>> listDirectory(
    String path, {
    bool recursive = false,
    bool followLinks = true,
  }) async =>
      listDirectorySync(path, recursive: recursive, followLinks: followLinks);
}
