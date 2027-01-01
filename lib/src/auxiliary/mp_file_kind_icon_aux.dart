// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_open_file_aux.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:material_ui/material_ui.dart';

/// The icon of each kind of file, the same in the project tree and on the
/// file tabs.
class MPFileKindIconAux {
  MPFileKindIconAux._();

  static IconData iconFor(MPOpenFileKind kind) => switch (kind) {
    MPOpenFileKind.config => Icons.settings_suggest_outlined,
    MPOpenFileKind.data => Icons.description_outlined,
    MPOpenFileKind.th2 => Icons.draw_outlined,
  };

  /// The icon of the tab of [filename]. A new `.th2` file, not saved yet, has
  /// no extension.
  static IconData iconForTab(String filename) => iconFor(
    isTH2Tab(filename) ? MPOpenFileKind.th2 : MPOpenFileAux.kindOf(filename),
  );
}
