// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/th_centreline_commands.dart';
import 'package:mapiah/src/elements/th_data/th_centreline.dart';
import 'package:mapiah/src/elements/th_station_index/th_centreline_content.dart';
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';

/// Reads what a centreline says about stations and location data: the
/// stations its data and commands name, and its `fix`, `cs` and `equate`
/// lines, each with its line number. Follows Therion's own reading
/// (`thdata.cxx`): `data` orders, interleaved data, `break`, `group` and
/// `endgroup`, and `station-names`. See
/// `docs/plans/2026-12-13-project-commands-equate-and-cs.md`, section 4.1.
class THCentrelineAux {
  const THCentrelineAux._();

  /// What [centreline] says, in the order of its lines.
  static THCentrelineContent read(THCentreline centreline) {
    final _THCentrelineReader reader = _THCentrelineReader();
    final int firstDataLineNumber = (centreline.firstDataLineNumber > 0)
        ? centreline.firstDataLineNumber
        : (centreline.lineNumber + 1);
    final List<String> lines = centreline.rawDataLines;
    int index = 0;

    reader.readHeader(centreline.headerOptions, centreline.lineNumber);

    while (index < lines.length) {
      final int startIndex = index;
      String line = lines[index];

      while (GrammarUtils.isContinuedLine(line) &&
          ((index + 1) < lines.length)) {
        index++;
        line = GrammarUtils.joinContinuedLine(line, lines[index]);
      }

      reader.readLine(line, firstDataLineNumber + startIndex);
      index++;
    }

    return reader.content();
  }
}

/// The kinds of data readings that matter here: the ones naming stations,
/// and the ones that end a data line early.
enum _THReading { station, from, to, newline, ignoreAll, other }

/// The settings `group` saves and `endgroup` restores.
class _THDataSettings {
  List<_THReading> order;

  /// The position in [order] of the next reading: past 0 between the lines
  /// of interleaved data.
  int current;

  String? cs;

  int? csLineNumber;

  _THDataSettings({
    required this.order,
    this.current = 0,
    this.cs,
    this.csLineNumber,
  });

  /// Therion's default: `data normal from to length compass clino`.
  factory _THDataSettings.initial() => _THDataSettings(
    order: <_THReading>[
      _THReading.from,
      _THReading.to,
      _THReading.other,
      _THReading.other,
      _THReading.other,
    ],
  );

  _THDataSettings copy() => _THDataSettings(
    order: order,
    current: current,
    cs: cs,
    csLineNumber: csLineNumber,
  );
}

/// The state of one centreline's reading.
class _THCentrelineReader {
  static const Set<String> _splayStations = <String>{'.', '-'};

  static const String _commentStart = 'comment';

  static const String _commentEnd = 'endcomment';

  static const String _csOption = '-cs';

  static const String _stationNamesOption = '-station-names';

  final List<THCentrelineStation> _stations = <THCentrelineStation>[];

  final Set<String> _stationNames = <String>{};

  final List<THCentrelineFix> _fixes = <THCentrelineFix>[];

  final List<THCentrelineCs> _csLines = <THCentrelineCs>[];

  final List<THCentrelineEquate> _equates = <THCentrelineEquate>[];

  final List<_THDataSettings> _groups = <_THDataSettings>[];

  final List<THCentrelineStationNames> _stationNamesSettings =
      <THCentrelineStationNames>[];

  int? _firstDataLineNumber;

  final List<THCentrelineNameOccurrence> _nameOccurrences =
      <THCentrelineNameOccurrence>[];

  /// The `mark` types, which may end a `mark` line's stations.
  static const Set<String> _markTypes = <String>{
    'fixed',
    'painted',
    'temporary',
    'natural',
  };

  /// What a data line writes for a station without a name.
  static const Set<String> _anonymousStations = <String>{'.', '-', '..', '...'};

  _THDataSettings _settings = _THDataSettings.initial();

  String _prefix = '';

  String _suffix = '';

  bool _isInComment = false;

  THCentrelineContent content() => THCentrelineContent(
    stations: _stations,
    fixes: _fixes,
    csLines: _csLines,
    equates: _equates,
    stationNames: _stationNamesSettings,
    firstDataLineNumber: _firstDataLineNumber,
    nameOccurrences: _nameOccurrences,
  );

  /// Reads the `-station-names` and `-cs` options of the `centreline` line,
  /// [headerOptions], at [lineNumber].
  void readHeader(String headerOptions, int lineNumber) {
    final List<String> words = GrammarUtils.splitArguments(headerOptions);
    int index = 0;

    while (index < words.length) {
      final String option = words[index].toLowerCase();
      final int valuesLeft = words.length - index - 1;

      if ((option == _stationNamesOption) && (valuesLeft >= 2)) {
        _setStationNames(words[index + 1], words[index + 2], lineNumber);
        index += 3;
      } else if ((option == _csOption) && (valuesLeft >= 1)) {
        _setCs(words[index + 1], lineNumber);
        index += 2;
      } else {
        index++;
      }
    }
  }

  /// Reads one line of the centreline's body, continued lines joined, that
  /// starts at [lineNumber].
  void readLine(String line, int lineNumber) {
    final List<String> words = GrammarUtils.lineWords(line);

    if (words.isEmpty) {
      return;
    }

    final String keyword = words.first.toLowerCase();

    if (_isInComment) {
      _isInComment = (keyword != _commentEnd);
    } else if (keyword == _commentStart) {
      _isInComment = true;
    } else if (thCentrelineCommands.contains(keyword)) {
      if (keyword == 'data') {
        _firstDataLineNumber ??= lineNumber;
      }

      _readCommand(keyword, words, lineNumber);
    } else {
      _firstDataLineNumber ??= lineNumber;
      _readData(words, lineNumber);
    }
  }

  /// Reads the command [keyword] of the line [words] at [lineNumber]: the
  /// ones that name stations or change how data and names are read.
  void _readCommand(String keyword, List<String> words, int lineNumber) {
    final List<String> arguments = words.sublist(1);

    _addCommandOccurrences(keyword, arguments, lineNumber);

    switch (keyword) {
      case 'data':
        _setDataOrder(arguments);
      case 'break':
        _settings.current = 0;
      case 'group':
        _groups.add(_settings);
        _settings = _settings.copy();
      case 'endgroup':
        if (_groups.isNotEmpty) {
          _settings = _groups.removeLast();
        }
      case 'cs':
        if (arguments.isNotEmpty) {
          _setCs(arguments.first, lineNumber);
        }
      case 'station-names':
        if (arguments.length >= 2) {
          _setStationNames(arguments[0], arguments[1], lineNumber);
        }
      case 'station':
        if (arguments.isNotEmpty) {
          _addStation(arguments.first, lineNumber);
        }
      case 'fix':
        if (arguments.isNotEmpty) {
          _addFix(arguments.first, lineNumber);
        }
      case 'equate':
        _equates.add(
          THCentrelineEquate(
            stations: arguments.map(_stationName).toList(),
            lineNumber: lineNumber,
          ),
        );
    }
  }

  /// Reads a data line, [words], at [lineNumber], as Therion's
  /// `thdata::insert_data_leg` does: each word is the next reading of the
  /// data order; a `newline` reading ends the line and the next line goes
  /// on from there; otherwise the next line starts the order again.
  void _readData(List<String> words, int lineNumber) {
    final List<_THReading> order = _settings.order;
    int wordIndex = 0;
    bool continuesOnNextLine = false;

    while (_settings.current < order.length) {
      final _THReading reading = order[_settings.current];

      if (reading == _THReading.newline) {
        _settings.current++;
        continuesOnNextLine = true;
        break;
      }

      if ((reading == _THReading.ignoreAll) || (wordIndex >= words.length)) {
        break;
      }

      if (reading != _THReading.other) {
        _addStation(words[wordIndex], lineNumber);
        _addOccurrence(
          words[wordIndex],
          lineNumber,
          wordIndex,
          THStationNameKind.data,
        );
      }

      wordIndex++;
      _settings.current++;
    }

    if (!continuesOnNextLine) {
      _settings.current = 0;
    }
  }

  /// Sets the data order from the arguments of a `data` line: its style,
  /// then its readings.
  void _setDataOrder(List<String> arguments) {
    if (arguments.isEmpty) {
      return;
    }

    _settings.order = arguments.skip(1).map(_reading).toList();
    _settings.current = 0;
  }

  static _THReading _reading(String word) => switch (word.toLowerCase()) {
    'station' => _THReading.station,
    'from' => _THReading.from,
    'to' => _THReading.to,
    'newline' => _THReading.newline,
    'ignoreall' => _THReading.ignoreAll,
    _ => _THReading.other,
  };

  void _setCs(String word, int lineNumber) {
    final String system = GrammarUtils.argumentValue(word);

    _settings.cs = system;
    _settings.csLineNumber = lineNumber;
    _csLines.add(THCentrelineCs(system: system, lineNumber: lineNumber));
  }

  void _setStationNames(String prefixWord, String suffixWord, int lineNumber) {
    _prefix = GrammarUtils.argumentValue(prefixWord);
    _suffix = GrammarUtils.argumentValue(suffixWord);
    _stationNamesSettings.add(
      THCentrelineStationNames(
        prefix: _prefix,
        suffix: _suffix,
        lineNumber: lineNumber,
      ),
    );
  }

  /// The station [word] names, with the `station-names` prefix and suffix,
  /// as Therion's `thparse_objectname` makes it.
  String _stationName(String word) =>
      '$_prefix${GrammarUtils.argumentValue(word)}$_suffix';

  void _addFix(String word, int lineNumber) {
    _fixes.add(
      THCentrelineFix(
        station: _stationName(word),
        lineNumber: lineNumber,
        cs: _settings.cs,
        csLineNumber: _settings.csLineNumber,
      ),
    );
    _addStation(word, lineNumber);
  }

  /// Records the station names of the command [keyword]'s [arguments]: the
  /// first of `fix` and `station`, all of `equate`, those after the spec
  /// of `extend`, and those before the type of `mark`.
  void _addCommandOccurrences(
    String keyword,
    List<String> arguments,
    int lineNumber,
  ) {
    final (THStationNameKind, int, int)? range = switch (keyword) {
      'fix' => (THStationNameKind.fix, 0, (arguments.isEmpty ? 0 : 1)),
      'station' => (THStationNameKind.station, 0, (arguments.isEmpty ? 0 : 1)),
      'equate' => (THStationNameKind.equate, 0, arguments.length),
      'extend' => (THStationNameKind.extend, 1, arguments.length),
      'mark' => (
        THStationNameKind.mark,
        0,
        (arguments.isNotEmpty &&
                _markTypes.contains(arguments.last.toLowerCase()))
            ? (arguments.length - 1)
            : arguments.length,
      ),
      _ => null,
    };

    if (range == null) {
      return;
    }

    for (int index = range.$2; index < range.$3; index++) {
      _addOccurrence(arguments[index], lineNumber, index + 1, range.$1);
    }
  }

  void _addOccurrence(
    String word,
    int lineNumber,
    int wordIndex,
    THStationNameKind kind,
  ) {
    if (_anonymousStations.contains(GrammarUtils.argumentValue(word))) {
      return;
    }

    _nameOccurrences.add(
      THCentrelineNameOccurrence(
        name: _stationName(word),
        word: word,
        lineNumber: lineNumber,
        wordIndex: wordIndex,
        prefix: _prefix,
        suffix: _suffix,
        kind: kind,
      ),
    );
  }

  /// Adds the station [word] names at [lineNumber], unless it is a splay
  /// end, a station of another survey or one already added.
  void _addStation(String word, int lineNumber) {
    final String value = GrammarUtils.argumentValue(word);

    if (_splayStations.contains(value)) {
      return;
    }

    final String name = _stationName(word);

    if (name.contains('@') || !_stationNames.add(name)) {
      return;
    }

    _stations.add(THCentrelineStation(name: name, lineNumber: lineNumber));
  }
}
