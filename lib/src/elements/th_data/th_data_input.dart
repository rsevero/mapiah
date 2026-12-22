// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/elements/th_data/th_data_element.dart';

/// Represents an  directive in a .th file.
class THDataInput extends THDataElement {
  final String rawPath;

  /// The whitespace and comment after the command's arguments, as written,
  /// such as `  # main passage`, or empty. Kept so a line written anew from
  /// the element's fields keeps it.
  final String trailingComment;

  /// The whitespace before the command, as written, or null to let the
  /// writer indent a line it writes anew.
  final String? indentation;

  /// Path resolved with default .th extension if omitted.
  String get resolvedPath {
    final int lastSlash = rawPath.lastIndexOf('/');
    final String filename = lastSlash == -1
        ? rawPath
        : rawPath.substring(lastSlash + 1);
    if (filename.contains('.')) {
      return rawPath;
    }
    return '$rawPath.th';
  }

  THDataInput({
    required this.rawPath,
    this.trailingComment = '',
    this.indentation,
    super.lineNumber,
    super.originalLine,
    super.isModified,
  });
}
