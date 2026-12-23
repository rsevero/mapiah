// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:mapiah/src/auxiliary/mp_file_system.dart';

/// The computer's disk, through `dart:io`: the [MPFileSystem] of Mapiah on
/// Linux, macOS and Windows. Each method does what its `dart:io`
/// counterpart does.
class MPLocalFileSystem extends MPFileSystem {
  const MPLocalFileSystem();

  /// The [MPFileSystemEntityType] of a `dart:io` [type].
  static MPFileSystemEntityType entityTypeOf(FileSystemEntityType type) {
    if (type == FileSystemEntityType.file) {
      return MPFileSystemEntityType.file;
    }

    if (type == FileSystemEntityType.directory) {
      return MPFileSystemEntityType.directory;
    }

    if (type == FileSystemEntityType.notFound) {
      return MPFileSystemEntityType.notFound;
    }

    return MPFileSystemEntityType.other;
  }

  /// The [MPFileStat] of a `dart:io` [stat].
  static MPFileStat _fileStatOf(FileStat stat) {
    final MPFileSystemEntityType type = entityTypeOf(stat.type);

    if (type == MPFileSystemEntityType.notFound) {
      return MPFileStat.notFound;
    }

    return MPFileStat(type: type, size: stat.size, modified: stat.modified);
  }

  /// The [MPFileSystemEntry] of a `dart:io` [entity] found by a listing. A
  /// [Link] there is a broken one, or any link when the listing doesn't
  /// follow them.
  static MPFileSystemEntry _entryOf(FileSystemEntity entity) {
    final MPFileSystemEntityType type = switch (entity) {
      File() => MPFileSystemEntityType.file,
      Directory() => MPFileSystemEntityType.directory,
      _ => MPFileSystemEntityType.other,
    };

    return MPFileSystemEntry(path: entity.path, type: type);
  }

  @override
  bool fileExistsSync(String path) => File(path).existsSync();

  @override
  Future<bool> fileExists(String path) => File(path).exists();

  @override
  bool directoryExistsSync(String path) => Directory(path).existsSync();

  @override
  Future<bool> directoryExists(String path) => Directory(path).exists();

  @override
  MPFileSystemEntityType typeSync(String path, {bool followLinks = true}) =>
      entityTypeOf(FileSystemEntity.typeSync(path, followLinks: followLinks));

  @override
  Future<MPFileSystemEntityType> type(
    String path, {
    bool followLinks = true,
  }) async =>
      entityTypeOf(await FileSystemEntity.type(path, followLinks: followLinks));

  @override
  MPFileStat statSync(String path) => _fileStatOf(FileStat.statSync(path));

  @override
  Future<MPFileStat> stat(String path) async =>
      _fileStatOf(await FileStat.stat(path));

  @override
  Uint8List readAsBytesSync(String path) => File(path).readAsBytesSync();

  @override
  Future<Uint8List> readAsBytes(String path) => File(path).readAsBytes();

  @override
  String readAsStringSync(String path, {Encoding encoding = utf8}) =>
      File(path).readAsStringSync(encoding: encoding);

  @override
  Future<String> readAsString(String path, {Encoding encoding = utf8}) =>
      File(path).readAsString(encoding: encoding);

  @override
  void createFileSync(String path) {
    File(path).createSync(exclusive: true);
  }

  @override
  Future<void> createFile(String path) async {
    await File(path).create(exclusive: true);
  }

  @override
  void writeAsBytesSync(String path, List<int> bytes, {bool flush = false}) {
    File(path).writeAsBytesSync(bytes, flush: flush);
  }

  @override
  Future<void> writeAsBytes(
    String path,
    List<int> bytes, {
    bool flush = false,
  }) async {
    await File(path).writeAsBytes(bytes, flush: flush);
  }

  @override
  void writeAsStringSync(
    String path,
    String contents, {
    Encoding encoding = utf8,
    bool flush = false,
  }) {
    File(path).writeAsStringSync(contents, encoding: encoding, flush: flush);
  }

  @override
  Future<void> writeAsString(
    String path,
    String contents, {
    Encoding encoding = utf8,
    bool flush = false,
  }) async {
    await File(path).writeAsString(contents, encoding: encoding, flush: flush);
  }

  @override
  void copyFileSync({required String source, required String destination}) {
    File(source).copySync(destination);
  }

  @override
  Future<void> copyFile({
    required String source,
    required String destination,
  }) async {
    await File(source).copy(destination);
  }

  @override
  void renameFileSync({required String source, required String destination}) {
    File(source).renameSync(destination);
  }

  @override
  Future<void> renameFile({
    required String source,
    required String destination,
  }) async {
    await File(source).rename(destination);
  }

  @override
  void deleteFileSync(String path) {
    File(path).deleteSync();
  }

  @override
  Future<void> deleteFile(String path) async {
    await File(path).delete();
  }

  @override
  void createDirectorySync(String path, {bool recursive = false}) {
    Directory(path).createSync(recursive: recursive);
  }

  @override
  Future<void> createDirectory(String path, {bool recursive = false}) async {
    await Directory(path).create(recursive: recursive);
  }

  @override
  void deleteDirectorySync(String path, {bool recursive = false}) {
    Directory(path).deleteSync(recursive: recursive);
  }

  @override
  Future<void> deleteDirectory(String path, {bool recursive = false}) async {
    await Directory(path).delete(recursive: recursive);
  }

  @override
  List<MPFileSystemEntry> listDirectorySync(
    String path, {
    bool recursive = false,
    bool followLinks = true,
  }) {
    return Directory(path)
        .listSync(recursive: recursive, followLinks: followLinks)
        .map(_entryOf)
        .toList();
  }

  @override
  Future<List<MPFileSystemEntry>> listDirectory(
    String path, {
    bool recursive = false,
    bool followLinks = true,
  }) async {
    final List<FileSystemEntity> entities = await Directory(path)
        .list(recursive: recursive, followLinks: followLinks)
        .toList();

    return entities.map(_entryOf).toList();
  }
}
