// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/elements/th_station_index/th_name_reference.dart';

/// A line of a `.th` or thconfig file to rewrite: [oldLine] becomes
/// [newLine], the line after every edit on it.
class THNameRenameTextEdit {
  final THNameReference reference;

  final String oldLine;

  final String newLine;

  const THNameRenameTextEdit({
    required this.reference,
    required this.oldLine,
    required this.newLine,
  });
}

/// An option of a `.th2` file to rewrite with [newWord].
class TH2NameRenameEdit {
  final TH2NameReference reference;

  final String newWord;

  const TH2NameRenameEdit({required this.reference, required this.newWord});
}
