// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/elements/th_config/th_config_element.dart';

/// Represents a `source <file-path>` or multi-line `source ... endsource` directive in a thconfig file.
class THConfigSource extends THConfigElement {
  final String filePath;

  final bool isMultiLine;

  final List<String> inlineCommands = <String>[];

  /// The whitespace and comment after the command's arguments, as written,
  /// such as `  # main passage`, or empty. Kept so a line written anew from
  /// the element's fields keeps it.
  final String trailingComment;

  /// The whitespace before the command, as written, or null to let the
  /// writer indent a line it writes anew.
  final String? indentation;

  THConfigSource({
    this.filePath = '',
    this.isMultiLine = false,
    List<String>? inlineCommands,
    this.trailingComment = '',
    this.indentation,
    super.lineNumber,
    super.originalLine,
    super.isModified,
  }) {
    if (inlineCommands != null) {
      this.inlineCommands.addAll(inlineCommands);
    }
  }
}
