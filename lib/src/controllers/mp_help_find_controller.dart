// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_help_find_aux.dart';
import 'package:mapiah/src/controllers/mp_find_controller.dart';

/// The find state of a help page, which searches the text as displayed,
/// without its Markdown marks.
class MPHelpFindController extends MPFindController {
  final MPHelpPageText pageText;

  MPHelpFindController(this.pageText);

  @override
  String get content => pageText.text;

  /// The block of the page the active match is in, or null without one.
  int? get activeMatchBlock {
    final int? index = activeMatchIndex;

    return (index == null) ? null : pageText.blockAt(findMatches[index].start);
  }
}
