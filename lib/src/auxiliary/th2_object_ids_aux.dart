// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:mapiah/src/auxiliary/mp_command_option_aux.dart';
import 'package:mapiah/src/auxiliary/th_text_completion_aux.dart';
import 'package:mapiah/src/controllers/th_project_new_file_aux.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';

/// Reads the IDs autocomplete suggests from a `.th2` file: those of its
/// scraps, points and lines.
abstract final class TH2ObjectIdsAux {
  static const String _idOption = '-id';

  static const String _pointCommand = 'point';

  /// A `point` or `line` line, with the lines a `\` continues it on.
  static final RegExp _objectLineRegExp = RegExp(
    r'^[ \t]*(point|line)[ \t]((?:[^\r\n]*\\\r?\n)*[^\r\n]*)',
    multiLine: true,
  );

  static final RegExp _continuationRegExp = RegExp(r'\\\r?\n');

  /// The IDs in the file at [path], without blocking; none when it can't be
  /// read as UTF-8.
  static Future<THTextCompletionTH2Ids> read(String path) async {
    try {
      return inContent(await File(path).readAsString());
    } on FileSystemException {
      // An unreadable drawing has no IDs.
    } on FormatException {
      // Neither has one in another encoding than UTF-8.
    }

    return const THTextCompletionTH2Ids();
  }

  /// The IDs in the `.th2` [content].
  static THTextCompletionTH2Ids inContent(String content) {
    final List<String> points = <String>[];
    final List<String> lines = <String>[];

    for (final RegExpMatch match in _objectLineRegExp.allMatches(content)) {
      final String options = match.group(2)!;

      if (!options.contains(_idOption)) {
        continue;
      }

      final List<String> words = THTextCompletionAux.lineWords(
        options.replaceAll(_continuationRegExp, ' '),
      );
      final int option = words.indexOf(_idOption);

      if ((option != -1) && (option + 1 < words.length)) {
        ((match.group(1) == _pointCommand) ? points : lines).add(
          words[option + 1],
        );
      }
    }

    return THTextCompletionTH2Ids(
      scraps: THProjectNewFileAux.scrapIDsInContent(content).toList(),
      points: points,
      lines: lines,
    );
  }

  /// The IDs in the loaded [th2File], unsaved changes included.
  static THTextCompletionTH2Ids inFile(TH2File th2File) {
    final List<String> scraps = <String>[];
    final List<String> points = <String>[];
    final List<String> lines = <String>[];

    for (final int scrapMPID in th2File.scrapMPIDs) {
      final THScrap scrap = th2File.scrapByMPID(scrapMPID);

      scraps.add(scrap.thID);

      for (final int childMPID in scrap.childrenMPIDs) {
        final THElement element = th2File.elementByMPID(childMPID);
        final String? id = MPCommandOptionAux.getID(element);

        if (id == null) {
          continue;
        }

        if (element is THPoint) {
          points.add(id);
        } else if (element is THLine) {
          lines.add(id);
        }
      }
    }

    return THTextCompletionTH2Ids(scraps: scraps, points: points, lines: lines);
  }
}
