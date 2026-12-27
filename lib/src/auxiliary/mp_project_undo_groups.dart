// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

/// The canonical paths of a file before and after a project command renamed
/// it on disk.
typedef MPFileRename = ({String oldPath, String newPath});

/// The project commands that can change several files.
enum MPProjectUndoGroupType {
  coordinateSystems,
  editJoin,
  join,
  renameFile,
  renameScrap,
  renameStation,
  renameSurvey,
  replaceAll,
}

/// One run of a project command that changed several files, or renamed one,
/// to undo or redo it in all of them.
class MPProjectUndoGroup {
  /// The `groupID` of its step in each file's undo history.
  final int id;

  final MPProjectUndoGroupType type;

  /// The canonical paths of the files it changed.
  final Set<String> filePaths;

  /// The file it renamed, if any. [filePaths] then has the files that read
  /// it, none or one also being possible.
  final MPFileRename? fileRename;

  /// Whether it was undone in all its files, and not redone since.
  bool isUndone;

  MPProjectUndoGroup({
    required this.id,
    required this.type,
    required Set<String> filePaths,
    this.fileRename,
    this.isUndone = false,
  }) : filePaths = Set<String>.unmodifiable(filePaths);
}

/// The project commands that can still be undone or redone in all their
/// files. The steps themselves are only in the undo history of each file. See
/// `docs/plans/2026-12-26-project-undo.md`.
class MPProjectUndoGroups {
  /// By id, the oldest first.
  final Map<int, MPProjectUndoGroup> _groups = <int, MPProjectUndoGroup>{};

  List<MPProjectUndoGroup> get all =>
      List<MPProjectUndoGroup>.unmodifiable(_groups.values);

  MPProjectUndoGroup? byID(int? id) => _groups[id];

  /// The next command to undo, or to [redo], in all its files: the last one
  /// done, or the last one undone. Null when there is none.
  MPProjectUndoGroup? next({required bool redo}) {
    final Iterable<MPProjectUndoGroup> groups = _groups.values.where(
      (MPProjectUndoGroup group) => group.isUndone == redo,
    );

    return redo ? groups.firstOrNull : groups.lastOrNull;
  }

  /// Adds the command just done. As a new change does in any undo history, it
  /// drops the ones undone before it.
  void add(MPProjectUndoGroup group) {
    _groups
      ..removeWhere((_, MPProjectUndoGroup other) => other.isUndone)
      ..[group.id] = group;
  }

  /// From now on, the steps of the group [id] are ordinary ones.
  void split(int id) {
    _groups.remove(id);
  }

  void clear() {
    _groups.clear();
  }

  /// The undo history of the file [oldPath] went to [newPath], in a _Save
  /// as_. The old file stays, so its rename can't be undone anymore.
  void renameFile(String oldPath, String newPath) {
    _groups.removeWhere(
      (_, MPProjectUndoGroup group) => _currentPathOf(group) == oldPath,
    );
    moveFile(oldPath, newPath);
  }

  /// The file [oldPath] is now [newPath].
  void moveFile(String oldPath, String newPath) {
    String moved(String path) => (path == oldPath) ? newPath : path;

    for (final MPProjectUndoGroup group in all) {
      final MPFileRename? rename = group.fileRename;

      if (!group.filePaths.contains(oldPath) &&
          (_currentPathOf(group) != oldPath)) {
        continue;
      }

      _groups[group.id] = MPProjectUndoGroup(
        id: group.id,
        type: group.type,
        filePaths: group.filePaths.map(moved).toSet(),
        fileRename: (rename == null)
            ? null
            : group.isUndone
            ? (oldPath: moved(rename.oldPath), newPath: rename.newPath)
            : (oldPath: rename.oldPath, newPath: moved(rename.newPath)),
        isUndone: group.isUndone,
      );
    }
  }

  /// The path the file [group] renamed has now; null when it renamed none.
  static String? _currentPathOf(MPProjectUndoGroup group) =>
      group.isUndone ? group.fileRename?.oldPath : group.fileRename?.newPath;
}
