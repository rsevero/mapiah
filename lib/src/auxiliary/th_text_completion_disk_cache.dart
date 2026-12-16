// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:mapiah/src/auxiliary/th_text_completion_types.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th_project_new_file_aux.dart';
import 'package:path/path.dart' as p;

/// What autocomplete reads from disk, such as a folder's entries, read
/// without blocking and kept for a few seconds. See
/// `docs/plans/2026-12-13-text-editor-autocomplete.md`, phase 4.
///
/// [value] answers at once with what it has, and starts a read when that
/// is missing or old; [onLoaded] tells when the read value arrives, so the
/// list can be shown again.
class THTextCompletionDiskCache<T> {
  final Future<T> Function(String key) _load;

  /// Called with the key of each value read, unless disposed.
  final void Function(String key)? onLoaded;

  final DateTime Function() _now;

  /// How long a value read is kept before it is read again.
  final Duration maximumAge;

  final Map<String, ({T value, DateTime loadedAt})> _values =
      <String, ({T value, DateTime loadedAt})>{};

  final Map<String, Future<void>> _pending = <String, Future<void>>{};

  bool _isDisposed = false;

  THTextCompletionDiskCache({
    required Future<T> Function(String key) load,
    this.onLoaded,
    DateTime Function()? now,
    this.maximumAge = const Duration(seconds: mpTextCompletionDiskCacheSeconds),
  }) : _load = load,
       _now = now ?? DateTime.now;

  /// The entries of folders, by their absolute paths, at most
  /// [maximumEntries] of each; none for a folder that can't be read.
  static THTextCompletionDiskCache<List<THTextCompletionPathEntry>> folders({
    void Function(String folder)? onLoaded,
    DateTime Function()? now,
    int maximumEntries = mpTextCompletionFolderMaximumEntries,
  }) {
    return THTextCompletionDiskCache<List<THTextCompletionPathEntry>>(
      load: (String folder) => _listFolder(folder, maximumEntries),
      onLoaded: onLoaded,
      now: now,
    );
  }

  /// The scrap IDs of `.th2` files, by their absolute paths; none for a
  /// file that can't be read.
  static THTextCompletionDiskCache<List<String>> th2ScrapIds({
    void Function(String path)? onLoaded,
    DateTime Function()? now,
  }) {
    return THTextCompletionDiskCache<List<String>>(
      load: (String path) async =>
          (await THProjectNewFileAux.scrapIDsInAsync(path)).toList(),
      onLoaded: onLoaded,
      now: now,
    );
  }

  /// The value of [key], or `null` before it was first read. Starts a read
  /// when there is none or it is older than [maximumAge].
  T? value(String key) {
    final ({T value, DateTime loadedAt})? cached = _values[key];
    final bool isFresh =
        (cached != null) && (_now().difference(cached.loadedAt) < maximumAge);

    if (!isFresh && !_isDisposed && !_pending.containsKey(key)) {
      _pending[key] = _read(key);
    }

    return cached?.value;
  }

  /// Completes when the read of [key] that is going on, if any, ends.
  Future<void> whenLoaded(String key) {
    return _pending[key] ?? Future<void>.value();
  }

  /// No more reads nor [onLoaded] calls.
  void dispose() {
    _isDisposed = true;
  }

  Future<void> _read(String key) async {
    final T loaded = await _load(key);

    _pending.remove(key);

    if (_isDisposed) {
      return;
    }

    _values[key] = (value: loaded, loadedAt: _now());
    onLoaded?.call(key);
  }

  static Future<List<THTextCompletionPathEntry>> _listFolder(
    String folder,
    int maximumEntries,
  ) async {
    final List<THTextCompletionPathEntry> entries =
        <THTextCompletionPathEntry>[];

    try {
      await for (final FileSystemEntity entity in Directory(folder).list()) {
        entries.add(
          THTextCompletionPathEntry(
            name: p.basename(entity.path),
            isFolder: entity is Directory,
          ),
        );

        if (entries.length >= maximumEntries) {
          break;
        }
      }
    } on FileSystemException {
      // A folder that can't be read has nothing to offer.
    }

    return entries;
  }
}
