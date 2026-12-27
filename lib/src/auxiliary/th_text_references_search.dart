// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:isolate';

import 'package:collection/collection.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_reference.dart';
import 'package:mapiah/src/elements/th_station_index/th_object_with_id.dart';

/// What a [THTextReferencesSearch] finds in `.th` and thconfig files.
class THTextReferencesFound {
  /// The words that name the station, survey or scrap looked for.
  final List<THNameReference> references;

  /// The objects of the namespace of the scrap looked for, by ID; empty for
  /// a station or a survey.
  final Map<String, THObjectWithID> objectsByID;

  const THTextReferencesFound({
    this.references = const <THNameReference>[],
    this.objectsByID = const <String, THObjectWithID>{},
  });
}

/// Looks for what names a station, a survey or a scrap in `.th` and thconfig
/// files: it parses them all, which takes long in big ones.
typedef THTextReferencesFinder = THTextReferencesFound Function({
  required List<THNameReferenceFile> thFiles,
  required List<THNameReferenceFile> configFiles,
});

/// A search for the references of [target] in the current text of the
/// project's files. Its result doesn't depend on the new name, so a rename
/// dialog searches once, not once per letter typed.
class THTextReferencesSearch {
  static const ListEquality<String> _pathEquality = ListEquality<String>();

  /// What is looked for: equal for equal searches.
  final String target;

  final List<THNameReferenceFile> thFiles;

  final List<THNameReferenceFile> configFiles;

  final Future<THTextReferencesFound> found;

  THTextReferencesSearch({
    required this.target,
    required this.thFiles,
    required this.configFiles,
    required THTextReferencesFinder find,
  }) : found = _run(find, thFiles, configFiles);

  /// Whether this search looked for [target] in these same files, with the
  /// same text.
  bool answers({
    required String target,
    required List<THNameReferenceFile> thFiles,
    required List<THNameReferenceFile> configFiles,
  }) =>
      (target == this.target) &&
      _areSame(thFiles, this.thFiles) &&
      _areSame(configFiles, this.configFiles);

  static bool _areSame(
    List<THNameReferenceFile> a,
    List<THNameReferenceFile> b,
  ) {
    if (a.length != b.length) {
      return false;
    }

    for (int index = 0; index < a.length; index++) {
      if ((a[index].filePath != b[index].filePath) ||
          !_pathEquality.equals(a[index].surveyPath, b[index].surveyPath) ||
          (a[index].content != b[index].content)) {
        return false;
      }
    }

    return true;
  }

  /// Big files are searched in another isolate, so the interface doesn't
  /// freeze. Static, so the closure sent there holds only what it needs.
  static Future<THTextReferencesFound> _run(
    THTextReferencesFinder find,
    List<THNameReferenceFile> thFiles,
    List<THNameReferenceFile> configFiles,
  ) async {
    int length = 0;

    for (final THNameReferenceFile file in thFiles.followedBy(configFiles)) {
      length += file.content.length;
    }

    return (length < mpBackgroundReferencesSearchMinLength)
        ? find(thFiles: thFiles, configFiles: configFiles)
        : Isolate.run(
            () => find(thFiles: thFiles, configFiles: configFiles),
            debugName: 'References search',
          );
  }
}
