// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

/// The project commands that can change several files.
enum MPProjectUndoGroupType {
  coordinateSystems,
  editJoin,
  join,
  renameScrap,
  renameStation,
  renameSurvey,
  replaceAll,
}

/// One run of a project command that changed several files, to undo or redo
/// it in all of them.
class MPProjectUndoGroup {
  /// The `groupID` of its step in each file's undo history.
  final int id;

  final MPProjectUndoGroupType type;

  /// The canonical paths of the files it changed.
  final Set<String> filePaths;

  /// Whether it was undone in all its files, and not redone since.
  bool isUndone;

  MPProjectUndoGroup({
    required this.id,
    required this.type,
    required Set<String> filePaths,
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

  /// The undo history of the file [oldPath] went to [newPath].
  void renameFile(String oldPath, String newPath) {
    for (final MPProjectUndoGroup group in all) {
      if (group.filePaths.contains(oldPath)) {
        _groups[group.id] = MPProjectUndoGroup(
          id: group.id,
          type: group.type,
          filePaths: <String>{
            for (final String path in group.filePaths)
              (path == oldPath) ? newPath : path,
          },
          isUndone: group.isUndone,
        );
      }
    }
  }
}
