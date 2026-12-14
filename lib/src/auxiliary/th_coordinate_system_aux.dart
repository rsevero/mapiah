// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/th_project_text_edit_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/th_station_index/th_coordinate_systems_plan.dart';
import 'package:mapiah/src/elements/th_station_index/th_line_edit.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';

/// Reads the project file at a canonical path as it is now, pending edits
/// included; null when it isn't a project text file.
typedef THProjectContentReader = String? Function(String filePath);

/// The coordinate systems Therion knows, and the `cs` line edits of the
/// _Coordinate systems_ dialog. See
/// `docs/plans/2026-12-13-project-commands-equate-and-cs.md`, decisions 6
/// and 7. The systems are those of Therion's `thcsdata.tcl` and
/// `thcs_parse` (`thcs.cxx`); the ones it can't output are those without
/// its `output` flag, as `thconfig.cxx` refuses them for the output `cs`.
class THCoordinateSystemAux {
  const THCoordinateSystemAux._();

  static const String _local = 'local';

  static const String _csKeyword = 'cs';

  static const String _encodingKeyword = 'encoding';

  static const String _commentStart = '#';

  /// Systems with a fixed name, as the suggestions write them.
  static const List<String> _fixedNames = <String>[
    _local,
    'lat-long',
    'long-lat',
    'S-MERC',
    'EUR79Z30',
    'JTSK',
    'JTSK03',
    'iJTSK',
    'iJTSK03',
    'ETRS',
  ];

  /// Upper-case names Therion can't write its output in: those without the
  /// `output` flag in `thcsdata.tcl`, and `local`, which `thconfig.cxx`
  /// can't look up.
  static const Set<String> _notForOutput = <String>{
    'LOCAL',
    'LAT-LONG',
    'LONG-LAT',
    'ETRS',
    'JTSK',
    'JTSK03',
  };

  /// The first letters of OSGB squares (`thcsdata.tcl`, `osgb1`).
  static const String _osgbFirstLetters = 'HNOST';

  /// The second letters of OSGB squares: A to Z without I.
  static const String _osgbSecondLetters = 'ABCDEFGHJKLMNOPQRSTUVWXYZ';

  static final RegExp _utm = RegExp(r'^UTM(\d{1,2})([NS]?)$');

  static final RegExp _etrsZone = RegExp(r'^ETRS(\d{2})$');

  static final RegExp _osgb = RegExp(
    '^OSGB:[$_osgbFirstLetters][$_osgbSecondLetters]\$',
  );

  static final RegExp _code = RegExp(r'^(EPSG|ESRI):\d+$');

  /// A `cs <system>` line: its start, up to the system, and the system.
  static final RegExp _csLine = RegExp(
    r'^(\s*cs\s+)(\S+)',
    caseSensitive: false,
  );

  /// The `-cs <system>` option of a `centreline` line, with the spaces
  /// before it, and the system.
  static final RegExp _csOption = RegExp(
    r'(\s+-cs\s+)(\S+)',
    caseSensitive: false,
  );

  static final RegExp _indentation = RegExp(r'^\s*');

  static List<String>? _allNames;

  /// Every system the suggestions offer, in the order they are listed.
  static List<String> get _names => _allNames ??= <String>[
    ..._fixedNames,
    for (
      int zone = mpCoordinateSystemEtrsMinZone;
      zone <= mpCoordinateSystemEtrsMaxZone;
      zone++
    )
      'ETRS$zone',
    for (int zone = 1; zone <= mpCoordinateSystemUtmMaxZone; zone++)
      'UTM${zone}N',
    for (int zone = 1; zone <= mpCoordinateSystemUtmMaxZone; zone++)
      'UTM${zone}S',
    for (final String first in _osgbFirstLetters.split(''))
      for (final String second in _osgbSecondLetters.split(''))
        'OSGB:$first$second',
    'EPSG:',
    'ESRI:',
  ];

  /// True for no system: null or blank.
  static bool isNone(String? system) =>
      (system == null) || system.trim().isEmpty;

  /// True for no input system: none, or `local`, case ignored.
  static bool isLocal(String? system) =>
      isNone(system) || (system!.trim().toLowerCase() == _local);

  /// Why [system] can't be written, or null when it can: as an input `cs`,
  /// or the output one with [isOutput]. Case is ignored, as Therion does.
  static THCoordinateSystemProblem? problemOf(
    String system, {
    required bool isOutput,
  }) {
    final String upper = system.trim().toUpperCase();

    if (!_isKnown(upper)) {
      return THCoordinateSystemProblem.unknown;
    }

    if (isOutput && _notForOutput.contains(upper)) {
      return THCoordinateSystemProblem.notForOutput;
    }

    return null;
  }

  static bool _isKnown(String upper) {
    if (_fixedNames.any((String name) => name.toUpperCase() == upper) ||
        _osgb.hasMatch(upper) ||
        _code.hasMatch(upper)) {
      return true;
    }

    final RegExpMatch? utm = _utm.firstMatch(upper);

    if (utm != null) {
      final int zone = int.parse(utm.group(1)!);

      return (zone >= 1) && (zone <= mpCoordinateSystemUtmMaxZone);
    }

    final RegExpMatch? etrs = _etrsZone.firstMatch(upper);

    if (etrs != null) {
      final int zone = int.parse(etrs.group(1)!);

      return (zone >= mpCoordinateSystemEtrsMinZone) &&
          (zone <= mpCoordinateSystemEtrsMaxZone);
    }

    return false;
  }

  /// The systems whose name contains [query], case ignored, those that
  /// start with it first, at most [mpCoordinateSystemMaxSuggestions]; only
  /// those Therion can output with [isOutput]. Empty for a blank query.
  static List<String> suggestions(String query, {required bool isOutput}) {
    final String text = query.trim().toLowerCase();

    if (text.isEmpty) {
      return const <String>[];
    }

    final List<String> candidates = _names
        .where(
          (String name) =>
              !isOutput || !_notForOutput.contains(name.toUpperCase()),
        )
        .where((String name) => name.toLowerCase().contains(text))
        .toList();

    return <String>[
      ...candidates.where((String name) => name.toLowerCase().startsWith(text)),
      ...candidates.where(
        (String name) => !name.toLowerCase().startsWith(text),
      ),
    ].take(mpCoordinateSystemMaxSuggestions).toList();
  }

  /// The edits of [content], the file of [group]'s centreline, that make
  /// [system] the `cs` of the group's `fix` lines (decision 7): a new
  /// `cs` line before the first `fix`, the `cs` line or `-cs` option in
  /// effect edited in place, or removed for no system or `local`. Empty
  /// when nothing changes; null when [content] no longer has the lines the
  /// index found.
  static List<THLineEdit>? inputCsEdits({
    required THFixedStationGroup group,
    required String? system,
    required String content,
  }) {
    final String? wanted = isLocal(system) ? null : system!.trim();
    final String? current = group.cs;

    if (current == null) {
      return (wanted == null)
          ? const <THLineEdit>[]
          : _addInputCs(group, wanted, content);
    }

    if (wanted == current) {
      return const <THLineEdit>[];
    }

    final int csLineNumber = group.csLineNumber!;
    final String? line = THProjectTextEditAux.lineAt(content, csLineNumber);

    if (line == null) {
      return null;
    }

    final bool isOption = csLineNumber == group.centreline.lineNumber;
    final RegExpMatch? match = (isOption ? _csOption : _csLine).firstMatch(
      line,
    );

    if ((match == null) || !_sameSystem(match.group(2)!, current)) {
      return null;
    }

    if (wanted == null) {
      return isOption
          ? <THLineEdit>[
              THLineEdit.replace(
                csLineNumber,
                line.replaceRange(match.start, match.end, ''),
              ),
            ]
          : <THLineEdit>[THLineEdit.remove(csLineNumber)];
    }

    return <THLineEdit>[
      THLineEdit.replace(
        csLineNumber,
        line.replaceRange(match.start, match.end, '${match.group(1)}$wanted'),
      ),
    ];
  }

  /// A `cs` line with [system] before [group]'s first `fix`, at its
  /// indentation; null when that line is no longer a `fix`.
  static List<THLineEdit>? _addInputCs(
    THFixedStationGroup group,
    String system,
    String content,
  ) {
    final int fixLineNumber = group.firstFixLineNumber;
    final String? line = THProjectTextEditAux.lineAt(content, fixLineNumber);

    if ((line == null) || (GrammarUtils.lineWords(line).firstOrNull != 'fix')) {
      return null;
    }

    return <THLineEdit>[
      THLineEdit.insert(
        fixLineNumber,
        '${_indentationOf(line)}$_csKeyword $system',
      ),
    ];
  }

  /// The edits of [content], the configuration file, that make [system]
  /// Therion's output `cs` (decision 7): the top-level `cs` line [current]
  /// edited in place, keeping its indentation and comment, or commented out
  /// for no system; without one, a new line after `encoding`, or first.
  /// Empty when nothing changes; null when [content] no longer has the
  /// line.
  static List<THLineEdit>? outputCsEdits({
    required THLocationCs? current,
    required String? system,
    required String content,
  }) {
    final String? wanted = isNone(system) ? null : system!.trim();

    if (current == null) {
      return (wanted == null)
          ? const <THLineEdit>[]
          : <THLineEdit>[
              THLineEdit.insert(
                _outputCsLineNumber(content),
                '$_csKeyword $wanted',
              ),
            ];
    }

    if (wanted == current.system) {
      return const <THLineEdit>[];
    }

    final String? line = THProjectTextEditAux.lineAt(
      content,
      current.lineNumber,
    );
    final RegExpMatch? match = (line == null) ? null : _csLine.firstMatch(line);

    if ((line == null) ||
        (match == null) ||
        !_sameSystem(match.group(2)!, current.system)) {
      return null;
    }

    if (wanted == null) {
      final String indentation = _indentationOf(line);

      return <THLineEdit>[
        THLineEdit.replace(
          current.lineNumber,
          '$indentation$_commentStart ${line.substring(indentation.length)}',
        ),
      ];
    }

    return <THLineEdit>[
      THLineEdit.replace(
        current.lineNumber,
        line.replaceRange(match.start, match.end, '${match.group(1)}$wanted'),
      ),
    ];
  }

  /// Where a new output `cs` line goes: right after the `encoding` line
  /// when it is the first command, else as the first line.
  static int _outputCsLineNumber(String content) {
    final int count = THProjectTextEditAux.lineCount(content);

    for (int lineNumber = 1; lineNumber <= count; lineNumber++) {
      final String line = THProjectTextEditAux.lineAt(
        content,
        lineNumber,
      )!.trim();

      if (line.isEmpty || line.startsWith(_commentStart)) {
        continue;
      }

      return (GrammarUtils.lineWords(line).firstOrNull == _encodingKeyword)
          ? lineNumber + 1
          : 1;
    }

    return 1;
  }

  /// Every file change of the dialog's values: [outputCs] for the output
  /// `cs` (null leaves it alone), written in [rootConfigPath] when the
  /// project has no top-level `cs` yet, and [inputCs], each group's new
  /// system. Files are read with [contentOf]. Null when a file can't be
  /// read or no longer has the lines [index] found.
  static THCoordinateSystemsPlan? plan({
    required THStationIndex index,
    required String? outputCs,
    required String rootConfigPath,
    required Map<THFixedStationGroup, String?> inputCs,
    required THProjectContentReader contentOf,
  }) {
    final Map<String, List<THLineEdit>> editsByFile =
        <String, List<THLineEdit>>{};

    for (final MapEntry<THFixedStationGroup, String?> entry
        in inputCs.entries) {
      final String filePath = entry.key.fixedStations.first.filePath;
      final String? content = contentOf(filePath);
      final List<THLineEdit>? edits = (content == null)
          ? null
          : inputCsEdits(
              group: entry.key,
              system: entry.value,
              content: content,
            );

      if (edits == null) {
        return null;
      }

      if (edits.isNotEmpty) {
        editsByFile.putIfAbsent(filePath, () => <THLineEdit>[]).addAll(edits);
      }
    }

    if (outputCs != null) {
      final THLocationCs? current = index.outputCsLines.lastOrNull;
      final String filePath = current?.filePath ?? rootConfigPath;
      final String? content = contentOf(filePath);
      final List<THLineEdit>? edits = (content == null)
          ? null
          : outputCsEdits(current: current, system: outputCs, content: content);

      if (edits == null) {
        return null;
      }

      if (edits.isNotEmpty) {
        editsByFile.putIfAbsent(filePath, () => <THLineEdit>[]).addAll(edits);
      }
    }

    return THCoordinateSystemsPlan(
      newContents: <String, String>{
        for (final MapEntry<String, List<THLineEdit>> entry
            in editsByFile.entries)
          entry.key: THProjectTextEditAux.applyLineEdits(
            contentOf(entry.key)!,
            entry.value,
          ),
      },
      changedLineCount: editsByFile.values.fold(
        0,
        (int sum, List<THLineEdit> edits) => sum + edits.length,
      ),
    );
  }

  static bool _sameSystem(String written, String system) =>
      GrammarUtils.argumentValue(written).toLowerCase() == system.toLowerCase();

  static String _indentationOf(String line) =>
      _indentation.firstMatch(line)!.group(0)!;
}
