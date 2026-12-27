// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/th_name_reference_walker.dart';
import 'package:mapiah/src/auxiliary/th_text_references_search.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_reference.dart';

/// Finds where `.th`, thconfig and `.th2` files name a given survey: its
/// `survey` and `endsurvey` lines and every reference whose survey path
/// passes through it. Not tied to any command, so _Rename survey…_ and
/// others can use it. See `docs/plans/2026-12-21-rename-survey.md`,
/// section 2.
///
/// A survey is given by its full path, nearest first (`['main', 'cave']`
/// for `main.cave`), with every survey around it, `-namespace off` ones
/// included, as Therion's full survey names have them. A written path is
/// read from where it is written, as Therion does (`thdatabase::get_survey`
/// appends the current survey's full name), so a reference written inside
/// the survey doesn't name it.
class THSurveyReferencesAux {
  const THSurveyReferencesAux._();

  /// Every place of the project's files that names the survey whose full
  /// path is [surveyFullPath]: the single source of a survey's references.
  static THNameReferences findAll({
    required List<String> surveyFullPath,
    required List<THNameReferenceFile> thFiles,
    required List<THNameReferenceFile> configFiles,
    required List<TH2NameReferenceFile> th2Files,
  }) => THNameReferences(
    th: <THNameReference>[
      ...find(surveyFullPath: surveyFullPath, files: thFiles),
      ...findInConfig(surveyFullPath: surveyFullPath, files: configFiles),
    ],
    th2: findInAllTH2(surveyFullPath: surveyFullPath, files: th2Files),
  );

  /// The options of the `.th2` [files] that name the survey
  /// [surveyFullPath].
  static List<TH2NameReference> findInAllTH2({
    required List<String> surveyFullPath,
    required List<TH2NameReferenceFile> files,
  }) => <TH2NameReference>[
    for (final TH2NameReferenceFile file in files)
      ...findInTH2(
        surveyFullPath: surveyFullPath,
        filePath: file.filePath,
        th2File: file.th2File,
        surveyPath: file.surveyPath,
      ),
  ];

  /// Finds what names the survey [surveyFullPath] in `.th` and thconfig
  /// files, with a function that can run in another isolate.
  static THTextReferencesFinder finderOf(List<String> surveyFullPath) =>
      ({
        required List<THNameReferenceFile> thFiles,
        required List<THNameReferenceFile> configFiles,
      }) => THTextReferencesFound(
        references: <THNameReference>[
          ...find(surveyFullPath: surveyFullPath, files: thFiles),
          ...findInConfig(surveyFullPath: surveyFullPath, files: configFiles),
        ],
      );

  /// The words of the `.th` [files] that name the survey [surveyFullPath],
  /// in the order of the files and, in each, of their lines and columns.
  static List<THNameReference> find({
    required List<String> surveyFullPath,
    required List<THNameReferenceFile> files,
  }) => THNameReferenceWalker.findInData(
    files,
    (THNameReferenceFile file) => _THSurveyWalker(file, surveyFullPath),
  );

  /// The `select` and `unselect` lines, and the rows of the `lookup` tables,
  /// of the thconfig [files] that name the survey [surveyFullPath]. Their
  /// objects are read from the top, with the whole path.
  static List<THNameReference> findInConfig({
    required List<String> surveyFullPath,
    required List<THNameReferenceFile> files,
  }) => THNameReferenceWalker.findInConfig(
    files,
    (THNameReferenceFile file) => _THSurveyWalker(file, surveyFullPath),
  );

  /// The options of [th2File], at [filePath] and input inside the surveys
  /// [surveyPath] (nearest first), that name the survey [surveyFullPath]:
  /// a section point's `-scrap`, a point's `-name` and `-from`, and a
  /// scrap's `-stations` and `-station-names`.
  static List<TH2NameReference> findInTH2({
    required List<String> surveyFullPath,
    required String filePath,
    required TH2File th2File,
    required List<String> surveyPath,
  }) {
    final List<TH2NameReference> references = <TH2NameReference>[];

    void check(
      THElement element,
      THCommandOptionType? type,
      String word, [
      int index = 0,
    ]) {
      final THNameComponent? component = _componentNaming(
        word: word,
        surveyPath: surveyPath,
        surveyFullPath: surveyFullPath,
        form: THNameWordForm.object,
      );

      if (component == null) {
        return;
      }

      references.add(
        TH2NameReference(
          filePath: filePath,
          elementMPID: element.mpID,
          optionType: type,
          elementType: element.elementType,
          word: word,
          start: component.offset,
          end: component.offset + component.id.length,
          index: index,
        ),
      );
    }

    THNameReferenceWalker.visitTH2(th2File, check);

    return references;
  }

  /// The survey id of [word], written inside the surveys [surveyPath]
  /// (nearest first), that is the survey [surveyFullPath], with where it
  /// starts in [word]; null when [word] doesn't name that survey, as when
  /// it is written inside it.
  static THNameComponent? _componentNaming({
    required String word,
    required List<String> surveyPath,
    required List<String> surveyFullPath,
    required THNameWordForm form,
  }) {
    if (surveyFullPath.isEmpty) {
      return null;
    }

    final List<THNameComponent> written = THNameReferenceWalker.componentsOf(
      word,
      form,
    );
    final List<String> path = <String>[
      for (final THNameComponent component in written) component.id,
      ...surveyPath,
    ];
    final int index = path.length - surveyFullPath.length;

    if ((index < 0) || (index >= written.length)) {
      return null;
    }

    for (int i = 0; i < surveyFullPath.length; i++) {
      if (path[index + i] != surveyFullPath[i]) {
        return null;
      }
    }

    return written[index];
  }
}

/// Collects the references to one survey.
class _THSurveyWalker extends THNameReferenceWalker {
  final List<String> surveyFullPath;

  _THSurveyWalker(THNameReferenceFile file, this.surveyFullPath)
    : super(filePath: file.filePath, content: file.content);

  @override
  bool isTheSurvey(List<String> fullPath) =>
      THNameReferenceWalker.samePath(fullPath, surveyFullPath);

  @override
  ({int start, int end})? matchOf({
    required String word,
    required List<String> surveyPath,
    required THNameWordForm form,
    required THNameReferenceKind kind,
    required THNameAffixes affixes,
  }) {
    final THNameComponent? component = THSurveyReferencesAux._componentNaming(
      word: word,
      surveyPath: surveyPath,
      surveyFullPath: surveyFullPath,
      form: form,
    );

    return (component == null)
        ? null
        : (
            start: component.offset,
            end: component.offset + component.id.length,
          );
  }
}
