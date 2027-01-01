// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:typed_data';

/// What a path names in an [MPFileSystem].
enum MPFileSystemEntityType {
  /// A file.
  file,

  /// A directory.
  directory,

  /// Something that exists but is neither a file nor a directory, such as
  /// a broken link, a pipe or a socket, or a link that is not followed.
  other,

  /// Nothing.
  notFound,
}

/// The type, size and modification time of a path in an [MPFileSystem].
class MPFileStat {
  final MPFileSystemEntityType type;

  /// The size in bytes, -1 when nothing exists at the path.
  final int size;

  /// The last modification time, the Unix epoch when nothing exists at the
  /// path.
  final DateTime modified;

  const MPFileStat({
    required this.type,
    required this.size,
    required this.modified,
  });

  /// What [MPFileSystem.stat] answers for a path where nothing exists, as
  /// `dart:io`'s `FileStat` does.
  static final MPFileStat notFound = MPFileStat(
    type: MPFileSystemEntityType.notFound,
    size: -1,
    modified: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
  );
}

/// One entry of a directory listing: its path and what it is.
class MPFileSystemEntry {
  final String path;

  final MPFileSystemEntityType type;

  const MPFileSystemEntry({required this.path, required this.type});

  @override
  bool operator ==(Object other) =>
      (other is MPFileSystemEntry) &&
      (other.path == path) &&
      (other.type == type);

  @override
  int get hashCode => Object.hash(path, type);

  @override
  String toString() => 'MPFileSystemEntry($path, ${type.name})';
}

/// The files and directories Mapiah reads and writes. Use it instead of
/// `dart:io`'s `File` and `Directory`, which don't work on the web.
///
/// `MPLocalFileSystem` uses the computer's disk through `dart:io`, on Linux,
/// macOS and Windows. `MPMemoryFileSystem` keeps everything in memory, for
/// tests and for a web version of Mapiah. `MPLocator.mpFileSystem` holds the
/// one Mapiah uses; parsers and controllers take an optional file system
/// that defaults to it.
///
/// It offers only what Mapiah uses, with the names and the behavior of
/// `dart:io`: each operation has a synchronous and an asynchronous version.
/// A file system that is not on the computer, such as a server's, answers
/// the synchronous ones from what it already holds in memory.
///
/// Paths are those of `package:path`'s current context. A failure throws
/// `dart:io`'s `FileSystemException`, or one of its subclasses such as
/// `PathNotFoundException`, as `dart:io` does.
abstract class MPFileSystem {
  const MPFileSystem();

  /// Whether [path] is a file.
  bool fileExistsSync(String path);

  /// Whether [path] is a file.
  Future<bool> fileExists(String path);

  /// Whether [path] is a directory.
  bool directoryExistsSync(String path);

  /// Whether [path] is a directory.
  Future<bool> directoryExists(String path);

  /// What [path] is. A link is what it points to, or with [followLinks]
  /// false [MPFileSystemEntityType.other], broken or not.
  MPFileSystemEntityType typeSync(String path, {bool followLinks = true});

  /// What [path] is. A link is what it points to, or with [followLinks]
  /// false [MPFileSystemEntityType.other], broken or not.
  Future<MPFileSystemEntityType> type(String path, {bool followLinks = true});

  /// The type, size and modification time of [path].
  MPFileStat statSync(String path);

  /// The type, size and modification time of [path].
  Future<MPFileStat> stat(String path);

  /// The contents of the file at [path].
  Uint8List readAsBytesSync(String path);

  /// The contents of the file at [path].
  Future<Uint8List> readAsBytes(String path);

  /// The contents of the file at [path], decoded with [encoding].
  String readAsStringSync(String path, {Encoding encoding = utf8});

  /// The contents of the file at [path], decoded with [encoding].
  Future<String> readAsString(String path, {Encoding encoding = utf8});

  /// Creates an empty file at [path]. Its directory must exist. Never
  /// replaces anything: throws `dart:io`'s `PathExistsException` when
  /// something is already there, a broken link included.
  void createFileSync(String path);

  /// Creates an empty file at [path]. Its directory must exist. Never
  /// replaces anything: throws `dart:io`'s `PathExistsException` when
  /// something is already there, a broken link included.
  Future<void> createFile(String path);

  /// Replaces the contents of the file at [path] with [bytes], creating the
  /// file if needed. Its directory must exist. With [flush], the bytes are
  /// on the storage before it returns.
  void writeAsBytesSync(String path, List<int> bytes, {bool flush = false});

  /// Replaces the contents of the file at [path] with [bytes], creating the
  /// file if needed. Its directory must exist. With [flush], the bytes are
  /// on the storage before it completes.
  Future<void> writeAsBytes(String path, List<int> bytes, {bool flush = false});

  /// Replaces the contents of the file at [path] with [contents], encoded
  /// with [encoding]. See [writeAsBytesSync].
  void writeAsStringSync(
    String path,
    String contents, {
    Encoding encoding = utf8,
    bool flush = false,
  });

  /// Replaces the contents of the file at [path] with [contents], encoded
  /// with [encoding]. See [writeAsBytes].
  Future<void> writeAsString(
    String path,
    String contents, {
    Encoding encoding = utf8,
    bool flush = false,
  });

  /// Copies the file at [source] to [destination], replacing the file
  /// already there.
  void copyFileSync({required String source, required String destination});

  /// Copies the file at [source] to [destination], replacing the file
  /// already there.
  Future<void> copyFile({required String source, required String destination});

  /// Moves the file at [source] to [destination], replacing the file
  /// already there.
  void renameFileSync({required String source, required String destination});

  /// Moves the file at [source] to [destination], replacing the file
  /// already there.
  Future<void> renameFile({
    required String source,
    required String destination,
  });

  /// Deletes the file at [path].
  void deleteFileSync(String path);

  /// Deletes the file at [path].
  Future<void> deleteFile(String path);

  /// Creates the directory at [path], and with [recursive] its missing
  /// parents. Does nothing if the directory exists.
  void createDirectorySync(String path, {bool recursive = false});

  /// Creates the directory at [path], and with [recursive] its missing
  /// parents. Does nothing if the directory exists.
  Future<void> createDirectory(String path, {bool recursive = false});

  /// Deletes the directory at [path]. Without [recursive], it must be
  /// empty.
  void deleteDirectorySync(String path, {bool recursive = false});

  /// Deletes the directory at [path]. Without [recursive], it must be
  /// empty.
  Future<void> deleteDirectory(String path, {bool recursive = false});

  /// The files and directories in the directory at [path], and with
  /// [recursive] in its subdirectories too, in no particular order. A link
  /// is listed as what it points to, or with [followLinks] false as
  /// [MPFileSystemEntityType.other], and then not entered.
  List<MPFileSystemEntry> listDirectorySync(
    String path, {
    bool recursive = false,
    bool followLinks = true,
  });

  /// The files and directories in the directory at [path], and with
  /// [recursive] in its subdirectories too, in no particular order. A link
  /// is listed as what it points to, or with [followLinks] false as
  /// [MPFileSystemEntityType.other], and then not entered.
  Future<List<MPFileSystemEntry>> listDirectory(
    String path, {
    bool recursive = false,
    bool followLinks = true,
  });
}
