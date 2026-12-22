// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:ui' show TextRange;

/// The kind of Therion file a text editor completes words for.
/// `THTextEditorLanguage` doesn't tell `.th` from `thconfig` files, since
/// its tokenizer and folding don't need to.
enum THTextCompletionDialect { th2, thData, thConfig }

/// What a suggested word is, shown next to it.
enum THTextCompletionKind {
  keyword,
  option,
  value,
  pointType,
  lineType,
  areaType,
  id,
  pointId,
  firstLinePoint,
  lastLinePoint,
  lineMark,
  station,
  survey,
  map,
  scrap,
  layout,
  file,
  folder,
}

/// One suggested word.
class THTextCompletionItem {
  /// The word as the list shows it.
  final String label;

  /// The text inserted for it.
  final String insertText;

  final THTextCompletionKind kind;

  /// Whether inserting it also adds a space after it, since something
  /// follows it.
  final bool addsSpace;

  /// Whether the word after it has suggestions too, so the list can open
  /// again at once.
  final bool reopensCompletion;

  /// Items of a lower group come first among the items that match the same
  /// way, such as Therion files before other files.
  final int sortGroup;

  /// The `end…` that closes the block this word opens, added below it when
  /// it is inserted with block ends on; `null` for a word that opens none.
  final String? blockEnd;

  const THTextCompletionItem({
    required this.label,
    required this.kind,
    String? insertText,
    this.addsSpace = false,
    this.reopensCompletion = false,
    this.sortGroup = 0,
    this.blockEnd,
  }) : insertText = insertText ?? label;

  /// This item, opening the block [blockEnd] closes.
  THTextCompletionItem withBlockEnd(String blockEnd) {
    return THTextCompletionItem(
      label: label,
      kind: kind,
      insertText: insertText,
      addsSpace: addsSpace,
      reopensCompletion: reopensCompletion,
      sortGroup: sortGroup,
      blockEnd: blockEnd,
    );
  }

  @override
  String toString() => 'THTextCompletionItem($label, $kind)';
}

/// The suggestions at a caret: the word they replace and the suggested
/// words, the most likely first.
class THTextCompletionResult {
  /// From the start of the word to the caret.
  final TextRange replaceRange;

  final List<THTextCompletionItem> items;

  const THTextCompletionResult({
    required this.replaceRange,
    required this.items,
  });
}

/// A file or folder of a folder listing.
class THTextCompletionPathEntry {
  final String name;

  final bool isFolder;

  const THTextCompletionPathEntry({required this.name, required this.isFolder});
}

/// The IDs of the objects of a `.th2` file that names can point to.
class THTextCompletionTH2Ids {
  final List<String> scraps;

  /// Those of the points and lines that have one.
  final List<String> points;

  /// The marks of the lines that have an ID, by that ID.
  final Map<String, List<String>> lineMarks;

  const THTextCompletionTH2Ids({
    this.scraps = const <String>[],
    this.points = const <String>[],
    this.lineMarks = const <String, List<String>>{},
  });

  List<String> get lines => lineMarks.keys.toList();
}

/// The entries of [folder], as typed: relative to the edited file's folder,
/// `''` for that folder itself, otherwise ending with `/`. `null` while the
/// listing is not known yet.
typedef THTextCompletionFolderLister =
    List<THTextCompletionPathEntry>? Function(String folder);

/// The names of the project that can be suggested, such as stations,
/// surveys, maps and scraps.
///
/// Each list is built the first time it is read, so the names cost nothing
/// where none are suggested.
class THTextCompletionNames {
  final List<String> Function()? _fileNamespace;

  final List<String> Function()? _stations;

  final List<String> Function()? _surveys;

  final List<String> Function()? _maps;

  final List<String> Function()? _scraps;

  final List<String> Function()? _points;

  final Map<String, List<String>> Function()? _lineMarks;

  final List<String> Function()? _layouts;

  /// Lists the folders paths are completed in; `null` for none.
  final THTextCompletionFolderLister? listFolder;

  THTextCompletionNames({
    List<String> Function()? fileNamespace,
    List<String> Function()? stations,
    List<String> Function()? surveys,
    List<String> Function()? maps,
    List<String> Function()? scraps,
    List<String> Function()? points,
    Map<String, List<String>> Function()? lineMarks,
    List<String> Function()? layouts,
    this.listFolder,
  }) : _fileNamespace = fileNamespace,
       _stations = stations,
       _surveys = surveys,
       _maps = maps,
       _scraps = scraps,
       _points = points,
       _lineMarks = lineMarks,
       _layouts = layouts;

  static final THTextCompletionNames empty = THTextCompletionNames();

  /// The IDs of the surveys around the edited file in the project, nearest
  /// first, that make a namespace.
  late final List<String> fileNamespace =
      _fileNamespace?.call() ?? const <String>[];

  /// The stations, by their full names: `1@first.main`, or `1` outside any
  /// survey.
  late final List<String> stations = _stations?.call() ?? const <String>[];

  /// The surveys that make a namespace, by their full names: `first.main`.
  late final List<String> surveys = _surveys?.call() ?? const <String>[];

  /// The maps, by their full names: `m1@main`.
  late final List<String> maps = _maps?.call() ?? const <String>[];

  /// The scraps, by their full names: `s1@first.main`.
  late final List<String> scraps = _scraps?.call() ?? const <String>[];

  /// The points with an ID, by their full names: `p1@first.main`.
  late final List<String> points = _points?.call() ?? const <String>[];

  /// The marks of the lines with an ID, by the full names of the lines:
  /// `l1@first.main`.
  late final Map<String, List<String>> lineMarks =
      _lineMarks?.call() ?? const <String, List<String>>{};

  /// The lines with an ID, by their full names.
  late final List<String> lines = lineMarks.keys.toList();

  /// The layouts of the configuration files.
  late final List<String> layouts = _layouts?.call() ?? const <String>[];
}
