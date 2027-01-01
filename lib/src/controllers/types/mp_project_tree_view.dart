// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

/// How the project tree shows the project's files. The names are stored in
/// the settings: don't change them.
enum MPProjectTreeView {
  /// Each file under the one that reads it.
  projectStructure,

  /// Each file in its folder on disk.
  folder,
}
