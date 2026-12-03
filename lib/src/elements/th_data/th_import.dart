// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/elements/th_data/th_data_element.dart';

/// Represents an  directive in a .th file.
class THImport extends THDataElement {
  final String filePath;

  final List<String> rawOptions = <String>[];

  final Map<String, dynamic> parsedOptions = <String, dynamic>{};

  /// The whitespace and comment after the command's arguments, as written,
  /// such as `  # main passage`, or empty. Kept so a line written anew from
  /// the element's fields keeps it.
  final String trailingComment;

  /// The whitespace before the command, as written, or null to let the
  /// writer indent a line it writes anew.
  final String? indentation;

  THImport({
    required this.filePath,
    List<String>? rawOptions,
    Map<String, dynamic>? parsedOptions,
    this.trailingComment = '',
    this.indentation,
    super.lineNumber,
    super.originalLine,
    super.isModified,
  }) {
    if (rawOptions != null) {
      this.rawOptions.addAll(rawOptions);
    }
    if (parsedOptions != null) {
      this.parsedOptions.addAll(parsedOptions);
    }
  }
}
