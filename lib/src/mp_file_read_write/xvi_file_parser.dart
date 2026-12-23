// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:mapiah/src/auxiliary/mp_file_system.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/elements/parts/th_length_unit_part.dart';
import 'package:mapiah/src/elements/parts/th_position_part.dart';
import 'package:mapiah/src/elements/xvi/xvi_file.dart';
import 'package:mapiah/src/elements/xvi/xvi_grid.dart';
import 'package:mapiah/src/elements/xvi/xvi_shot.dart';
import 'package:mapiah/src/elements/xvi/xvi_sketchline.dart';
import 'package:mapiah/src/elements/xvi/xvi_station.dart';
import 'package:material_ui/material_ui.dart';

/// Reads .xvi files.
///
/// An .xvi file is a list of `set <name> { ... }` blocks, whose contents are
/// whitespace separated numbers and words, some of them grouped in their own
/// `{ ... }` entries. It is read in a single pass over its characters, without
/// a grammar: big files have hundreds of thousands of numbers.
///
/// Blocks with an unknown name are skipped. Anything else that doesn't follow
/// the format stops the reading and is reported as an error.
class XVIFileParser {
  static const String _setKeyword = 'set';
  static const String _gridSizeBlockName = 'xvigrids';
  static const String _gridBlockName = 'xvigrid';
  static const String _stationsBlockName = 'xvistations';
  static const String _shotsBlockName = 'xvishots';
  static const String _sketchLinesBlockName = 'xvisketchlines';
  static const int _gridValuesCount = 8;
  static const int _shotValuesCount = 4;

  /// A shot whose passage has dimensions also has the four corners of its
  /// outline.
  static const int _outlinedShotValuesCount = 12;
  static const int _minimumSketchLineValuesCount = 2;

  static final int _openBrace = '{'.codeUnitAt(0);
  static final int _closeBrace = '}'.codeUnitAt(0);
  static final int _newline = '\n'.codeUnitAt(0);
  static final int _space = ' '.codeUnitAt(0);
  static final int _tab = '\t'.codeUnitAt(0);
  static final int _carriageReturn = '\r'.codeUnitAt(0);
  static final int _plus = '+'.codeUnitAt(0);
  static final int _minus = '-'.codeUnitAt(0);
  static final int _decimalPoint = '.'.codeUnitAt(0);
  static final int _digitZero = '0'.codeUnitAt(0);
  static final int _digitNine = '9'.codeUnitAt(0);
  static final int _lastASCIICode = '\u007f'.codeUnitAt(0);

  /// Whitespace characters outside ASCII, as in PetitParser's `whitespace()`.
  static final Set<int> _nonASCIIWhitespace =
      '\u0085          '
              '       　﻿'
          .codeUnits
          .toSet();

  static final RegExp _sketchLineColorRegExp = RegExp(
    r'^(?:#[0-9A-Fa-f]{6}|[A-Za-z]+)$',
  );
  static final RegExp _gridSizeRegExp = RegExp(
    r'^\s*([+-]?\d+(?:\.\d+)?)\s*([A-Za-z]+)\s*$',
  );

  final List<String> _errors = [];
  XVIFile _xviFile = XVIFile();
  String _contents = '';
  int _position = 0;

  /// Value of the number last read by [_readNumber].
  double _numberValue = 0.0;

  /// Digits after the decimal point of the number last read by [_readNumber].
  int _numberDecimalPositions = 0;

  /// Parses the file in a background isolate, so a big file doesn't freeze
  /// the UI. Only [fileName] and [fileBytes] go to the isolate; the result
  /// comes back without being copied. An unexpected error, such as a file
  /// that can't be read, is returned as a failed parse.
  ///
  /// Without [fileBytes], reads [fileName] from [fileSystem], which defaults
  /// to `MPLocator().mpFileSystem`, before the isolate starts: the isolate
  /// has its own copy of [MPLocator], with the default file system.
  static Future<(XVIFile?, bool, List<String>)> parseInBackground(
    String fileName, {
    Uint8List? fileBytes,
    MPFileSystem? fileSystem,
  }) async {
    Uint8List? bytes = fileBytes;

    if (bytes == null) {
      final MPFileSystem readFrom = fileSystem ?? MPLocator().mpFileSystem;

      try {
        if (!await readFrom.fileExists(fileName)) {
          return (null, false, <String>["File '$fileName' not found."]);
        }

        bytes = await readFrom.readAsBytes(fileName);
      } catch (e) {
        return (null, false, <String>["Error reading '$fileName': $e"]);
      }
    }

    final Uint8List isolateBytes = bytes;

    return Isolate.run(
      () => _parseCatchingErrors(fileName, isolateBytes),
      debugName: 'XVI parse',
    );
  }

  static (XVIFile?, bool, List<String>) _parseCatchingErrors(
    String fileName,
    Uint8List? fileBytes,
  ) {
    try {
      return XVIFileParser().parse(fileName, fileBytes: fileBytes);
    } catch (e) {
      return (null, false, ["Error reading '$fileName': $e"]);
    }
  }

  /// Parses [fileBytes] or, without them, the file [fileName] read from
  /// [fileSystem], which defaults to `MPLocator().mpFileSystem`.
  (XVIFile?, bool, List<String>) parse(
    String fileName, {
    Uint8List? fileBytes,
    MPFileSystem? fileSystem,
  }) {
    final Uint8List bytes;

    _errors.clear();

    if (fileBytes == null) {
      final MPFileSystem readFrom = fileSystem ?? MPLocator().mpFileSystem;

      if (readFrom.fileExistsSync(fileName)) {
        bytes = readFrom.readAsBytesSync(fileName);
      } else {
        _errors.add("File '$fileName' not found.");

        return (null, false, _errors);
      }
    } else {
      bytes = fileBytes;
    }

    _xviFile = XVIFile(filename: fileName);

    try {
      _contents = utf8.decode(bytes);
    } on FormatException catch (e) {
      _errors.add("File '$fileName' isn't valid UTF-8 text: ${e.message}");

      return (null, false, _errors);
    }

    _position = 0;
    _readBlocks();
    _contents = '';

    return (_xviFile, _errors.isEmpty, _errors);
  }

  void _readBlocks() {
    while (true) {
      _skipWhitespace();

      if (_isAtEnd()) {
        return;
      }

      final String keyword = _readWord();

      if (keyword.toLowerCase() != _setKeyword) {
        _addError("Expected 'set', found '$keyword'");

        return;
      }

      _skipWhitespace();

      final String blockName = _readWord();

      if (blockName.isEmpty) {
        _addError("Expected a block name after 'set'");

        return;
      }

      if (!_readOpenBrace()) {
        return;
      }

      final bool isSuccessful = switch (blockName.toLowerCase()) {
        _gridSizeBlockName => _readGridSize(),
        _gridBlockName => _readGrid(),
        _stationsBlockName => _readStations(),
        _shotsBlockName => _readShots(),
        _sketchLinesBlockName => _readSketchLines(),
        _ => _skipBlock(),
      };

      if (!isSuccessful) {
        return;
      }
    }
  }

  /// `set XVIgrids {<length> <unit>}`
  bool _readGridSize() {
    final int closeBrace = _contents.indexOf('}', _position);

    if (closeBrace < 0) {
      _addError("Grid size block isn't closed with '}'");

      return false;
    }

    final String gridSizeText = _contents.substring(_position, closeBrace);
    final RegExpMatch? match = _gridSizeRegExp.firstMatch(gridSizeText);

    if (match == null) {
      _addError("Invalid grid size '${gridSizeText.trim()}'");

      return false;
    }

    final String unit = match.group(2)!;

    if (!THLengthUnitPart.isUnit(unit)) {
      _addError("Invalid grid size unit '$unit'");

      return false;
    }

    _xviFile.gridSizeLength = double.parse(match.group(1)!);
    _xviFile.gridSizeUnit = THLengthUnitPart.fromString(unitString: unit);
    _position = closeBrace + 1;

    return true;
  }

  /// `set XVIgrid {<8 numbers>}`
  bool _readGrid() {
    final List<String> gridValues = [];

    while (!_readCloseBraceIfNext()) {
      if (_isAtEnd()) {
        _addError("Grid block isn't closed with '}'");

        return false;
      }

      _skipWhitespace();

      final int start = _position;

      if (!_readNumber()) {
        return false;
      }

      gridValues.add(_contents.substring(start, _position));
    }

    if (gridValues.length != _gridValuesCount) {
      _addError(
        'Grid has ${gridValues.length} values instead of $_gridValuesCount',
      );

      return false;
    }

    _xviFile.grid = XVIGrid.fromStringList(gridValues);

    return true;
  }

  /// `set XVIstations { {<x> <y> <name>} ... }`
  bool _readStations() {
    final List<XVIStation> stations = [];

    while (!_readCloseBraceIfNext()) {
      if (!_readOpenBrace() || !_readNumber()) {
        return false;
      }

      final double x = _numberValue;
      final int xDecimalPositions = _numberDecimalPositions;

      if (!_readNumber()) {
        return false;
      }

      final THPositionPart position = _positionPart(
        x,
        _numberValue,
        xDecimalPositions,
        _numberDecimalPositions,
      );

      _skipWhitespace();

      final String name = _readStationName();

      if (name.isEmpty) {
        _addError('Station without a name');

        return false;
      }

      if (!_readCloseBrace()) {
        return false;
      }

      stations.add(XVIStation(position: position, name: name));
    }

    _xviFile.stations = stations;

    return true;
  }

  /// `set XVIshots { {<start x> <start y> <end x> <end y>} ... }`
  ///
  /// Therion adds the corners of the passage's outline, `<x> <y>` four times,
  /// to the shots with left, right, up and down dimensions.
  bool _readShots() {
    final List<XVIShot> shots = [];
    final List<double> values = [];
    final List<int> decimalPositions = [];

    while (!_readCloseBraceIfNext()) {
      if (!_readOpenBrace() ||
          !_readNumbersUntilCloseBrace(values, decimalPositions)) {
        return false;
      }

      if ((values.length != _shotValuesCount) &&
          (values.length != _outlinedShotValuesCount)) {
        _addError(
          'Shot has ${values.length} values instead of $_shotValuesCount '
          'or $_outlinedShotValuesCount',
        );

        return false;
      }

      shots.add(
        XVIShot(
          start: _positionPart(
            values[0],
            values[1],
            decimalPositions[0],
            decimalPositions[1],
          ),
          end: _positionPart(
            values[2],
            values[3],
            decimalPositions[2],
            decimalPositions[3],
          ),
          outline: [
            for (int i = _shotValuesCount; i < values.length; i += 2)
              _positionPart(
                values[i],
                values[i + 1],
                decimalPositions[i],
                decimalPositions[i + 1],
              ),
          ],
        ),
      );
    }

    _xviFile.shots = shots;

    return true;
  }

  /// `set XVIsketchlines { {<color> <x> <y> [<x> <y> ...]} ... }`
  bool _readSketchLines() {
    final List<XVISketchLine> sketchLines = [];
    final List<double> values = [];
    final List<int> decimalPositions = [];

    while (!_readCloseBraceIfNext()) {
      if (!_readOpenBrace()) {
        return false;
      }

      _skipWhitespace();

      final String color = _readWord();

      if (!_sketchLineColorRegExp.hasMatch(color)) {
        _addError("Invalid sketch line color '$color'");

        return false;
      }

      if (!_readNumbersUntilCloseBrace(values, decimalPositions)) {
        return false;
      }

      final int valuesCount = values.length;

      if ((valuesCount < _minimumSketchLineValuesCount) || valuesCount.isOdd) {
        _addError(
          'Sketch line must have an even number of coordinates (minimum '
          '$_minimumSketchLineValuesCount), got $valuesCount',
        );

        return false;
      }

      final List<THPositionPart> points = [];

      for (int i = 2; i < valuesCount; i += 2) {
        points.add(
          _positionPart(
            values[i],
            values[i + 1],
            decimalPositions[i],
            decimalPositions[i + 1],
          ),
        );
      }

      sketchLines.add(
        XVISketchLine(
          color: color,
          start: _positionPart(
            values[0],
            values[1],
            decimalPositions[0],
            decimalPositions[1],
          ),
          points: points,
        ),
      );
    }

    _xviFile.sketchLines = sketchLines;

    return true;
  }

  /// Skips the contents of a block with an unknown name, including any nested
  /// `{ ... }` entries.
  bool _skipBlock() {
    final int length = _contents.length;
    int depth = 1;

    while (_position < length) {
      final int char = _contents.codeUnitAt(_position);

      _position++;

      if (char == _openBrace) {
        depth++;
      } else if (char == _closeBrace) {
        depth--;

        if (depth == 0) {
          return true;
        }
      }
    }

    _addError("Block isn't closed with '}'");

    return false;
  }

  /// Reads numbers until the `}` that closes the current entry, which is also
  /// read. [values] and [decimalPositions] are cleared first.
  bool _readNumbersUntilCloseBrace(
    List<double> values,
    List<int> decimalPositions,
  ) {
    values.clear();
    decimalPositions.clear();

    while (!_readCloseBraceIfNext()) {
      if (_isAtEnd()) {
        _addError("Entry isn't closed with '}'");

        return false;
      }

      if (!_readNumber()) {
        return false;
      }

      values.add(_numberValue);
      decimalPositions.add(_numberDecimalPositions);
    }

    return true;
  }

  /// Reads a number written as `[+-]digits[.digits]` and followed by
  /// whitespace, a brace or the end of the file into [_numberValue] and
  /// [_numberDecimalPositions].
  bool _readNumber() {
    _skipWhitespace();

    final int start = _position;
    final int length = _contents.length;

    if ((_position < length) &&
        ((_contents.codeUnitAt(_position) == _plus) ||
            (_contents.codeUnitAt(_position) == _minus))) {
      _position++;
    }

    final int integerStart = _position;

    _skipDigits();

    bool isValid = _position > integerStart;
    int decimalPositions = 0;

    if (isValid &&
        (_position < length) &&
        (_contents.codeUnitAt(_position) == _decimalPoint)) {
      _position++;

      final int fractionStart = _position;

      _skipDigits();
      decimalPositions = _position - fractionStart;
      isValid = decimalPositions > 0;
    }

    if (!isValid || !_isAtDelimiter()) {
      _position = start;
      _addError("Invalid number '${_readWord()}'");

      return false;
    }

    _numberValue = double.parse(_contents.substring(start, _position));
    _numberDecimalPositions = decimalPositions;

    return true;
  }

  void _skipDigits() {
    final int length = _contents.length;

    while (_position < length) {
      final int char = _contents.codeUnitAt(_position);

      if ((char < _digitZero) || (char > _digitNine)) {
        return;
      }

      _position++;
    }
  }

  /// Reads up to the next whitespace or brace.
  String _readWord() {
    final int start = _position;

    while (!_isAtDelimiter()) {
      _position++;
    }

    return _contents.substring(start, _position);
  }

  /// Reads up to the next whitespace or `}`: station names can have any other
  /// character.
  String _readStationName() {
    final int start = _position;
    final int length = _contents.length;

    while (_position < length) {
      final int char = _contents.codeUnitAt(_position);

      if ((char == _closeBrace) || _isWhitespace(char)) {
        break;
      }

      _position++;
    }

    return _contents.substring(start, _position);
  }

  bool _readOpenBrace() {
    _skipWhitespace();

    if (!_isAtEnd() && (_contents.codeUnitAt(_position) == _openBrace)) {
      _position++;

      return true;
    }

    _addError("Expected '{', found '${_readWord()}'");

    return false;
  }

  bool _readCloseBrace() {
    if (_readCloseBraceIfNext()) {
      return true;
    }

    _addError("Expected '}', found '${_readWord()}'");

    return false;
  }

  /// Skips whitespace and reads a `}` if it is the next character.
  bool _readCloseBraceIfNext() {
    _skipWhitespace();

    if (!_isAtEnd() && (_contents.codeUnitAt(_position) == _closeBrace)) {
      _position++;

      return true;
    }

    return false;
  }

  void _skipWhitespace() {
    final int length = _contents.length;

    while ((_position < length) &&
        _isWhitespace(_contents.codeUnitAt(_position))) {
      _position++;
    }
  }

  bool _isAtEnd() => _position >= _contents.length;

  bool _isAtDelimiter() {
    if (_isAtEnd()) {
      return true;
    }

    final int char = _contents.codeUnitAt(_position);

    return (char == _openBrace) || (char == _closeBrace) || _isWhitespace(char);
  }

  bool _isWhitespace(int char) {
    if (char <= _lastASCIICode) {
      return (char == _space) || ((char >= _tab) && (char <= _carriageReturn));
    }

    return _nonASCIIWhitespace.contains(char);
  }

  THPositionPart _positionPart(
    double x,
    double y,
    int xDecimalPositions,
    int yDecimalPositions,
  ) {
    return THPositionPart(
      coordinates: Offset(x, y),
      decimalPositions: max(xDecimalPositions, yDecimalPositions),
    );
  }

  /// Adds [errorMessage] to the errors, with the line of the current position.
  void _addError(String errorMessage) {
    final int end = min(_position, _contents.length);
    int line = 1;

    for (int i = 0; i < end; i++) {
      if (_contents.codeUnitAt(i) == _newline) {
        line++;
      }
    }

    _errors.add("'$errorMessage' at line $line.");
  }
}
