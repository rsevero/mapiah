// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:path/path.dart' as p;

/// Changes what is kept by a file's path when the file gets another one in
/// the same folder. See `docs/plans/2026-12-27-rename-project-file.md`,
/// step 3.
class THFileMoveAux {
  const THFileMoveAux._();

  /// The rows with only a path after their type; the others have a line or
  /// an element after it.
  static const Set<String> _pathOnlyRowTypes = <String>{
    'file',
    'standalone',
    'unincluded',
  };

  /// The value of [map] for [oldPath], if any, goes to [newPath].
  static void moveKey<T>(Map<String, T> map, String oldPath, String newPath) {
    if (!map.containsKey(oldPath)) {
      return;
    }

    map[newPath] = map.remove(oldPath) as T;
  }

  /// [oldPath], if in [paths], is replaced by [newPath].
  static void movePath(Set<String> paths, String oldPath, String newPath) {
    if (paths.remove(oldPath)) {
      paths.add(newPath);
    }
  }

  /// The ID of the project tree's row [rowId] once the file [oldPath] is
  /// [newPath]: the same one, unless the row is the file's or of something
  /// in it.
  static String movedRowId(String rowId, String oldPath, String newPath) {
    final int typeEnd = rowId.indexOf(':');

    if (typeEnd < 0) {
      return rowId;
    }

    final String type = rowId.substring(0, typeEnd);
    final String rest = rowId.substring(typeEnd + 1);

    if (_pathOnlyRowTypes.contains(type)) {
      return (rest == oldPath) ? '$type:$newPath' : rowId;
    }

    return rest.startsWith('$oldPath:')
        ? '$type:$newPath${rest.substring(oldPath.length)}'
        : rowId;
  }

  /// [displayPath], the path of a file as shown, with the name of [newPath].
  static String movedDisplayPath(String displayPath, String newPath) {
    final String name = p.basename(displayPath);

    return displayPath.endsWith(name)
        ? displayPath.substring(0, displayPath.length - name.length) +
              p.basename(newPath)
        : displayPath;
  }
}
