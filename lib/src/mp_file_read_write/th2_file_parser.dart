// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_command_option_aux.dart';
import 'package:mapiah/src/auxiliary/mp_element_edit_aux.dart';
import 'package:mapiah/src/auxiliary/mp_encoding_aux.dart';
import 'package:mapiah/src/auxiliary/mp_file_system.dart';
import 'package:mapiah/src/auxiliary/mp_sliced_work.dart';
import 'package:mapiah/src/auxiliary/th2_text_line_endings_aux.dart';
import 'package:mapiah/src/auxiliary/th_id_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_element_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/mixins/th_is_parent_mixin.dart';
import 'package:mapiah/src/elements/parts/th_double_part.dart';
import 'package:mapiah/src/elements/parts/th_length_unit_part.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/types/th_point_type.dart';
import 'package:mapiah/src/errors/th_options_list_wrong_length_error.dart';
import 'package:mapiah/src/exceptions/th_create_object_from_empty_list_exception.dart';
import 'package:mapiah/src/exceptions/th_create_object_from_null_value_exception.dart';
import 'package:mapiah/src/exceptions/th_custom_exception.dart';
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';
import 'package:mapiah/src/mp_file_read_write/th2_grammar.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_normalization.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_problem.dart';
import 'package:mapiah/src/mp_file_read_write/th2_parser_line_start.dart';
import 'package:meta/meta.dart';
import 'package:petitparser/debug.dart';
import 'package:petitparser/petitparser.dart';

class TH2FileParser {
  final TH2Grammar _grammar = TH2Grammar();

  late final Parser _areaContentParser;
  late final Parser _lineContentParser;
  late final Parser _multiLineCommentContentParser;
  late final Parser _scrapContentParser;
  late final Parser _th2FileFirstLineParser;
  late final Parser _th2FileParser;

  final List<Parser> _parentParsers = [];

  late Parser _rootParser;
  late Parser _currentParser;

  final List<MPParseableLine> _splittedContents = [];
  String _currentOriginalLine = '';
  String _currentParseableLine = '';
  late Result<dynamic> _parsedContents;
  late List<dynamic>? _commentContentToParse;
  late THIsParentMixin _currentParent;
  late int _currentParentMPID;
  late THElement _currentElement;
  late THHasOptionsMixin _currentHasOptions;
  THLineSegment? _lastLineSegment;
  late List<dynamic> _currentOptions;
  late List<dynamic> _currentSpec;
  bool _runTraceParser = false;
  String _xTherionContent = '';

  late TH2File _parsedTH2File;
  late TH2FileEditController _th2FileEditController;
  late TH2FileEditElementEditController _th2FileElementEditController;

  final List<String> _parseErrors = [];
  final List<TH2FileProblem> problems = <TH2FileProblem>[];
  final Set<int> _problemLines = <int>{};

  /// Line number, source line and whether the grammar rewrote the text, of
  /// every area border reference, keyed by the border MPID.
  final Map<int, (int, String, bool)> _borderSourceLines =
      <int, (int, String, bool)>{};
  int _currentLineNumber = 0;

  /// Whether the clean-up passes keep the junk lines (lines with fewer than two
  /// points, areas without a border and repeated line points) as source text
  /// instead of deleting them. [parse] reads it from the settings.
  bool _keepsJunkLines = false;

  /// The IDs of the lines [_takeOutOfModel] took out of the model.
  final Set<String> _shortLineTHIDs = <String>{};

  /// MPID of each element a clean-up pass took out of the model → MPID of the
  /// element that writes its text now.
  final Map<int, int> _textHolderByMPID = <int, int>{};

  /// MPID → 1-based line of the last start of each element, options included,
  /// and 1-based line → index in [_splittedContents]. Both are filled by
  /// [_indexSourceLines].
  final Map<int, int> _lastStartLineByMPID = <int, int>{};
  final Map<int, int> _splittedIndexByLine = <int, int>{};

  /// The 1-based source line of every element start and option line, in parse
  /// order, with the MPID of the element started or receiving the option.
  final List<TH2ParserLineStart> lineStarts = <TH2ParserLineStart>[];

  /// MPID → 1-based start line of each element, in file order. The elements
  /// [_keepAsSourceText] adds come last.
  final LinkedHashMap<int, int> elementStartLines = LinkedHashMap<int, int>();

  int _parsedLineCount = 0;

  int? _lineNumberInProgress;

  /// What the clean-up passes changed or removed, for the text mode markers.
  final List<TH2FileNormalization> normalizations = <TH2FileNormalization>[];

  /// Called by [parse] just before the clean-up passes.
  @visibleForTesting
  static void Function(TH2File file)? beforeCleanUpForTesting;

  final Set<int> _mpIDsToCleanOriginalLine = {};

  final RegExp _doubleQuoteRegex = RegExp(mpDoubleQuotePair);
  static final RegExp _encodingRegex = RegExp(
    r'^\s*encoding\s+([a-zA-Z0-9-]+)',
    caseSensitive: false,
  );
  final RegExp singleDateTimeRegex = RegExp(
    r'^(\d{4})(?:\.(\d{1,2})(?:\.(\d{1,2})(?:@(\d{1,2})(?::(\d{1,2})(?::(\d{1,2})(?:\.(\d{1,2}))?)?)?)?)?)?$',
  );
  final RegExp dateTimeRangeRegex = RegExp(
    r'^(\d{4})(?:\.(\d{1,2})(?:\.(\d{1,2})(?:@(\d{1,2})(?::(\d{1,2})(?::(\d{1,2})(?:\.(\d{1,2}))?)?)?)?)?)?(?:\s*-\s*(\d{4})(?:\.(\d{1,2})(?:\.(\d{1,2})(?:@(\d{1,2})(?::(\d{1,2})(?::(\d{1,2})(?:\.(\d{1,2}))?)?)?)?)?)?)?$',
  );
  final RegExp hyphenRegex = RegExp(r'^\s*-\s*$');
  final RegExp lenghtUnitRegex = RegExp(
    r'^(meters?|centimeters?|inch(?:es)?|feets?|yards?|m|cm|in|ft|yd)$',
    caseSensitive: false,
  );
  final RegExp fixNumberLengthUnitRegex = RegExp(
    r'^(?:fix\s*)?([+-]?)(' + GrammarUtils.unsignedNumberRegExpSource + r')(?:\s*(meters?|centimeters?|inch(?:es)?|feets?|yards?|m|cm|in|ft|yd))?$',
    caseSensitive: false,
  );
  final RegExp nanRegex = RegExp(r'^nan$', caseSensitive: false);
  final RegExp hyphenPointRegex = RegExp(r'^\s*[-.]\s*$');
  final RegExp twoNumbersWithOptionalUnitRegex = RegExp(
    r'^(' +
        GrammarUtils.unsignedNumberRegExpSource +
        r')\s+(' +
        GrammarUtils.unsignedNumberRegExpSource +
        r')(?:\s*(meters?|centimeters?|inch(?:es)?|feets?|yards?|m|cm|in|ft|yd))?$',
    caseSensitive: false,
  );
  final RegExp signedNumberPresumedUnitRegex = RegExp(
    r'^([+-]?)(' + GrammarUtils.unsignedNumberRegExpSource + r')(\?)?(?:\s*(meters?|centimeters?|inch(?:es)?|feets?|yards?|m|cm|in|ft|yd))?$',
    caseSensitive: false,
  );
  final RegExp signedNumberWithOptionalUnitRegex = RegExp(
    r'^([+-]?)(' + GrammarUtils.unsignedNumberRegExpSource + r')(?:\s*(meters?|centimeters?|inch(?:es)?|feets?|yards?|m|cm|in|ft|yd))?$',
    caseSensitive: false,
  );
  final RegExp minusNumberWithOptionalUnitRegex = RegExp(
    r'^(\-)(' + GrammarUtils.unsignedNumberRegExpSource + r')(?:\s*(meters?|centimeters?|inch(?:es)?|feets?|yards?|m|cm|in|ft|yd))?$',
    caseSensitive: false,
  );
  final RegExp plusMinusNumbersWithOptionalUnitRegex = RegExp(
    r'^(\+' +
        GrammarUtils.unsignedNumberRegExpSource +
        r')\s+(-' +
        GrammarUtils.unsignedNumberRegExpSource +
        r')(?:\s*(meters?|centimeters?|inch(?:es)?|feets?|yards?|m|cm|in|ft|yd))?$',
    caseSensitive: false,
  );

  TH2FileParser() {
    _areaContentParser = _grammar.buildFrom(_grammar.areaStart());
    _lineContentParser = _grammar.buildFrom(_grammar.lineStart());
    _multiLineCommentContentParser = _grammar.buildFrom(
      _grammar.multiLineCommentStart(),
    );
    _scrapContentParser = _grammar.buildFrom(_grammar.scrapStart());
    _th2FileFirstLineParser = _grammar.buildFrom(
      _grammar.th2FileFirstLineStart(),
    );
    _th2FileParser = _grammar.buildFrom(_grammar.th2FileStart());
  }

  /// The number of lines of the decoded text, or 0 when it couldn't be read.
  int get parsedLineCount => _parsedLineCount;

  /// The 1-based line being injected, or `null` outside injection. A throw
  /// during injection leaves the line being read; a throw in a clean-up pass
  /// leaves `null`.
  int? get lineNumberInProgress => _lineNumberInProgress;

  void _addNormalization({
    required TH2FileNormalizationKind kind,
    required int mpID,
    Set<int> removedMPIDs = const <int>{},
  }) {
    normalizations.add(
      TH2FileNormalization(
        kind: kind,
        line: elementStartLines[mpID] ?? 0,
        mpID: mpID,
        removedMPIDs: removedMPIDs,
      ),
    );
  }

  /// Removes [element] with all its descendants, and records it. The record is
  /// taken before the removal, which drops the descendants.
  void _removeWithNormalization(
    TH2FileNormalizationKind kind,
    THElement element,
  ) {
    _addNormalization(
      kind: kind,
      mpID: element.mpID,
      removedMPIDs: _mpIDsWithDescendants(element),
    );
    _parsedTH2File.removeElement(element);
  }

  /// The MPIDs of [element] and of all its descendants.
  Set<int> _mpIDsWithDescendants(THElement element) {
    final Set<int> mpIDs = <int>{element.mpID};

    if (element is THIsParentMixin) {
      for (final int childMPID in (element as THIsParentMixin).childrenMPIDs) {
        if (_parsedTH2File.hasElementByMPID(childMPID)) {
          mpIDs.addAll(
            _mpIDsWithDescendants(_parsedTH2File.elementByMPID(childMPID)),
          );
        }
      }
    }

    return mpIDs;
  }

  void _recordLineStart(int mpID) {
    lineStarts.add(TH2ParserLineStart(line: _currentLineNumber, mpID: mpID));
  }

  void _addElement({
    required THElement newElement,
    required THIsParentMixin parent,
    required int childPositionInParent,
  }) {
    elementStartLines[newElement.mpID] = _currentLineNumber;
    _recordLineStart(newElement.mpID);

    /// Every element the parser adds was just created.
    _th2FileElementEditController.executeAddElement(
      newElement: newElement,
      parent: parent,
      childPositionInParent: childPositionInParent,
      isNewChild: true,
    );
  }

  void _addChildParser(Parser newParser) {
    _parentParsers.add(_currentParser);
    _currentParser = newParser;
  }

  void _returnToParentParser() {
    if (kDebugMode) assert(_parentParsers.isNotEmpty);
    _currentParser = _parentParsers.removeLast();
  }

  void _resetParsersLineage() {
    _parentParsers.clear();
    _currentParser = _rootParser;
  }

  void _newRootParser(Parser newRootParser) {
    _rootParser = newRootParser;
  }

  /// Whether no command was read yet: the first one has its own grammar.
  bool _isFirstCommand = true;

  void _injectContents() {
    _isFirstCommand = true;

    for (final MPParseableLine line in _splittedContents) {
      _injectContentsLine(line);
    }

    _lineNumberInProgress = null;
  }

  /// [_injectContents] with pauses between lines.
  Future<void> _injectContentsInSlices(MPSlicedWork slicedWork) async {
    _isFirstCommand = true;

    for (final MPParseableLine line in _splittedContents) {
      _injectContentsLine(line);

      if (slicedWork.isPauseDue) {
        await slicedWork.pauseIfDue();
      }
    }

    _lineNumberInProgress = null;
  }

  void _injectContentsLine(MPParseableLine line) {
    _currentLineNumber = line.lineNumber;
    _lineNumberInProgress = _currentLineNumber;
    _currentOriginalLine = line.originalContent;
    _currentParseableLine = line.toParse;

    if (GrammarUtils.trimTherion(_currentParseableLine).isEmpty) {
      /// Blank lines before the file's first command are discarded, so the
      /// encoding line, when there is one, is always the file's first child.
      if (_parsedTH2File.childrenMPIDs.isNotEmpty) {
        _injectEmptyLine();
      }

      return;
    }
    if (_runTraceParser) {
      trace(_currentParser).parse(_currentParseableLine);
    }

    if (_isFirstCommand) {
      _parsedContents = _currentParser.parse(_currentParseableLine);
      _isFirstCommand = false;
      _resetParsersLineage();

      if (_parsedContents is Failure) {
        _handleFailedLine();
      } else {
        _injectParsedContents();
      }

      return;
    }

    _dispatchCurrentLine();
  }

  /// Parses the current line in the current context and injects it, applying
  /// the broken-file recovery rules when it does not parse.
  void _dispatchCurrentLine() {
    if (_closesOpenAreaImplicitly()) {
      _closeOpenLineOrAreaImplicitly();
    }

    _parsedContents = _currentParser.parse(_currentParseableLine);

    if (_parsedContents is Failure) {
      _handleFailedLine();

      return;
    }

    _injectParsedContents();
  }

  /// A structural keyword inside an area would parse as a border reference,
  /// so it is checked before the area grammar sees it.
  bool _closesOpenAreaImplicitly() {
    if (_currentParent is! THArea) {
      return false;
    }

    final String command = _commandName(_currentParseableLine);

    if ((command == 'endscrap') || (command == 'endline')) {
      return true;
    }

    return (command == 'scrap') &&
        (_th2FileParser.parse(_currentParseableLine) is Success);
  }

  /// Applies the recovery rules to a line that failed the current grammar.
  ///
  /// The problems themselves were already recorded by
  /// [_scanStructureProblems]; this only keeps the parser in sync with the
  /// file's real structure so later lines are not reported as a cascade.
  void _handleFailedLine() {
    final String command = _commandName(_currentParseableLine);
    final bool isInLineOrArea =
        (_currentParent is THLine) || (_currentParent is THArea);

    if (isInLineOrArea && _parsesInEnclosingContext()) {
      _closeOpenLineOrAreaImplicitly();
      _dispatchCurrentLine();

      return;
    }

    final Result<dynamic>? alternative = _parseInAlternativeContext(command);

    if (alternative != null) {
      _parsedContents = alternative;
      _injectParsedContents();

      return;
    }

    if (command == 'endscrap') {
      _addProblem(
        kind: TH2FileProblemKind.strayEndscrap,
        detail: 'Stray endscrap',
      );

      return;
    }

    if (_tryRelaxedOpenerRecovery(command)) {
      return;
    }

    _addError(
      'petitparser returned a "Failure"',
      '_injectContents()',
      'Line being parsed: "$_currentParseableLine" created from "$_currentOriginalLine": {$_parsedContents}',
    );
  }

  /// Whether the current line parses in the scrap or file context enclosing
  /// the open line or area.
  bool _parsesInEnclosingContext() {
    final String command = _commandName(_currentParseableLine);
    final bool isStructuralCommand = <String>{
      'point',
      'line',
      'area',
      'scrap',
      'endscrap',
    }.contains(command);

    if (!isStructuralCommand) {
      return false;
    }

    return (_scrapContentParser.parse(_currentParseableLine) is Success) ||
        (_th2FileParser.parse(_currentParseableLine) is Success) ||
        (_relaxedOpenerLine(command) != null);
  }

  /// Closes the open line or area without adding its `end*` element.
  void _closeOpenLineOrAreaImplicitly() {
    setCurrentParent(
      (_currentParent as THElement).parent(th2File: _parsedTH2File),
    );
    _returnToParentParser();
    _lastLineSegment = null;
  }

  /// Parses a point, line or area at file level, or a scrap inside a scrap,
  /// so their bodies are consumed without further errors.
  Result<dynamic>? _parseInAlternativeContext(String command) {
    final bool isPLA =
        (command == 'point') || (command == 'line') || (command == 'area');
    Parser? alternativeParser;

    if ((_currentParent is TH2File) && isPLA) {
      alternativeParser = _scrapContentParser;
    } else if ((_currentParent is THScrap) && (command == 'scrap')) {
      alternativeParser = _th2FileParser;
    }

    if (alternativeParser == null) {
      return null;
    }

    final Result<dynamic> result = alternativeParser.parse(
      _currentParseableLine,
    );

    return (result is Success) ? result : null;
  }

  /// Returns the `scrap`/`line`/`area` opener reduced to its keyword and first
  /// argument, or `null` when [command] is not an opener.
  String? _relaxedOpenerLine(String command) {
    if ((command != 'scrap') && (command != 'line') && (command != 'area')) {
      return null;
    }

    final List<String> tokens = _currentParseableLine.trim().split(
      RegExp(r'\s+'),
    );

    if (tokens.length < 2) {
      return null;
    }

    return '${tokens[0]} ${tokens[1]}';
  }

  /// Opens a `scrap`/`line`/`area` block whose opening line has an unknown
  /// option or an invalid option value, reporting one problem for it.
  bool _tryRelaxedOpenerRecovery(String command) {
    final String? relaxedLine = _relaxedOpenerLine(command);

    if (relaxedLine == null) {
      return false;
    }

    final Parser relaxedParser = (command == 'scrap')
        ? _th2FileParser
        : _scrapContentParser;
    final Result<dynamic> relaxedResult = relaxedParser.parse(relaxedLine);

    if (relaxedResult is Failure) {
      return false;
    }

    _addError(
      'unrecognized option or invalid option value',
      '_injectContents()',
      'Line being parsed: "$_currentParseableLine" created from "$_currentOriginalLine"',
    );
    _parsedContents = relaxedResult;
    _injectParsedContents();

    return true;
  }

  /// Injects the successfully parsed [_parsedContents] of the current line.
  void _injectParsedContents() {
    /// '_parsedContents' holds the complete result of the grammar parsing on
    /// 'line'.
    /// 'element' holds the the 'command' part of the parsed line, i.e., the
    /// content minus the eventual comment.
    final element = _parsedContents.value[0];

    if (element.isEmpty) {
      _addError(
        'element.isEmpty',
        '_injectContents()',
        'Line being parsed: "$_currentParseableLine" created from "$_currentOriginalLine"',
      );

      return;
    }

    _commentContentToParse =
        ((_parsedContents.value is List) &&
            ((_parsedContents.value as List).length > 1))
        ? _parsedContents.value[1]
        : null;

    final String elementType = (element[0] as String).toLowerCase();

    switch (elementType) {
      case 'area':
        _injectArea(element);
      case 'areaborderthid':
        _injectAreaBorderTHID(element);

        /// Borders inject same line comment by themselves.
        return;
      case 'areacommandlikeoption':
        _injectAreaCommandLikeOption(element);
      case 'beziercurvelinesegment':
        _injectBezierCurveLineSegment(element);

        /// Line data injects same line comment by themselves.
        return;
      case 'encoding':
        _injectEncoding(element);
      case 'endarea':
        _injectEndArea();
      case 'endmultilinecomment':
        _injectEndMultiLineComment();
      case 'endline':
        _injectEndLine();
      case 'endscrap':
        _injectEndScrap(element);
      case 'fulllinecomment':
        _commentContentToParse = element;
        _injectComment();

        /// Full line commments have no same line comments.
        return;
      case 'join':
        _injectJoin(element);
      case 'line':
        _injectLine(element);
      case 'linecommandlikeoption':
        _injectLineCommandLikeOption(element);

        /// Line data injects same line comment by themselves.
        return;
      case 'multilinecomment':
        _injectStartMultiLineComment();
      case 'multilinecommentline':
        _injectMultiLineCommentContent(element);

        /// Multiline commments have no same line comments.
        return;
      case 'point':
        _injectPoint(element);
      case 'scrap':
        _injectScrap(element);
      case 'straightlinesegment':
        _injectStraightLineSegment(element);

        /// Line data injects same line comment by themselves.
        return;
      case '##mapiah##':
        _injectMapiahSetting(element);
      case '##xtherion##':
        _injectXTherionSetting(element);
      default:
        _injectUnknown(element);
        return;
    }

    /// The second part of '_parsedContents' holds the comment, if any.
    _injectComment();
  }

  void _injectEmptyLine() {
    _currentElement = THEmptyLine(
      parentMPID: _currentParentMPID,
      originalLineInTH2File: _currentOriginalLine,
    );
    _addElement(
      newElement: _currentElement,
      parent: _currentParent,
      childPositionInParent: mpAddChildAtEndOfParentChildrenList,
    );
  }

  void _injectMultiLineCommentContent(List<dynamic> element) {
    _currentElement = THMultilineCommentContent(
      parentMPID: _currentParentMPID,
      content: element[1].toString(),
      originalLineInTH2File: _currentOriginalLine,
    );
    _addElement(
      newElement: _currentElement,
      parent: _currentParent,
      childPositionInParent: mpAddChildAtEndOfParentChildrenList,
    );
  }

  void _injectEndMultiLineComment() {
    _currentElement = THEndcomment(
      parentMPID: _currentParentMPID,
      originalLineInTH2File: _currentOriginalLine,
    );
    _addElement(
      newElement: _currentElement,
      parent: _currentParent,
      childPositionInParent: mpAddChildAtEndOfParentChildrenList,
    );
    setCurrentParent(
      (_currentParent as THElement).parent(th2File: _parsedTH2File),
    );
    _returnToParentParser();
  }

  void _injectStartMultiLineComment() {
    _currentElement = THMultiLineComment(
      parentMPID: _currentParentMPID,
      originalLineInTH2File: _currentOriginalLine,
    );
    _addElement(
      newElement: _currentElement,
      parent: _currentParent,
      childPositionInParent: mpAddChildAtEndOfParentChildrenList,
    );
    setCurrentParent(_currentElement as THIsParentMixin);
    _addChildParser(_multiLineCommentContentParser);
  }

  void _injectJoin(List<dynamic> element) {
    _currentElement = TH2Join(
      parentMPID: _currentParentMPID,
      arguments: element[1] as String,
      originalLineInTH2File: _currentOriginalLine,
    );
    _addElement(
      newElement: _currentElement,
      parent: _currentParent,
      childPositionInParent: mpAddChildAtEndOfParentChildrenList,
    );
  }

  void _injectEncoding(List<dynamic> element) {
    final int elementSize = element.length;

    if (kDebugMode) {
      assert(elementSize == 2);
      assert(element[1] is String);
    }

    _currentElement = THEncoding(
      parentMPID: _currentParentMPID,
      encoding: element[1],
      originalLineInTH2File: _currentOriginalLine,
    );
    _addElement(
      newElement: _currentElement,
      parent: _currentParent,
      childPositionInParent: mpAddChildAtEndOfParentChildrenList,
    );
  }

  void _injectXTherionSetting(List<dynamic> element) {
    final int elementSize = element.length;

    if (kDebugMode) {
      assert(elementSize == 2);
      assert(element[1] is List);
      assert(element[1].length == 2);
    }

    final String xTherionConfigID = element[1][0].toLowerCase();

    if (xTherionConfigID == mpXTherionImageInsertConfigID) {
      try {
        _injectXTherionImageInsertConfig(element);
      } catch (e) {
        _addError(
          'Malformed XTherion image insert setting: $e',
          '_injectXTherionSetting',
          'Line being parsed: "$_currentParseableLine" created from "$_currentOriginalLine"',
        );
      }

      return;
    }

    final THXTherionConfig newElement = THXTherionConfig(
      parentMPID: _currentParentMPID,
      name: xTherionConfigID,
      value: element[1][1],
      originalLineInTH2File: _currentOriginalLine,
    );

    _addElement(
      newElement: newElement,
      parent: _currentParent,
      childPositionInParent: mpAddChildAtEndOfParentChildrenList,
    );
  }

  void _injectMapiahSetting(List<dynamic> element) {
    final int elementSize = element.length;

    if (kDebugMode) {
      assert(elementSize == 2);
      assert(element[1] is List);
      assert(element[1].length == 2);
    }

    final String mapiahConfigID = element[1][0].toLowerCase();

    if (mapiahConfigID != mpMapiahImageInsertConfigID) {
      _injectUnknown(element);

      return;
    }

    _xTherionContent = element[1][1].toString().trim();

    if (_xTherionContent.isEmpty) {
      _addError(
        'Content is empty',
        '_injectMapiahSetting',
        'Line being parsed: "$_currentParseableLine" created from "$_currentOriginalLine"',
      );

      return;
    }

    final String metadata = _getElement();

    if (metadata.isEmpty) {
      _addError(
        'metadata is empty',
        '_injectMapiahSetting',
        'Line being parsed: "$_currentParseableLine" created from "$_currentOriginalLine"',
      );

      return;
    }

    late final MPImageInsertConfig newElement;

    try {
      newElement = MPImageInsertConfig.fromMetadataString(
        parentMPID: _currentParentMPID,
        metadata: metadata,
        originalLineInTH2File: _currentOriginalLine,
      );
    } catch (e) {
      _addError(
        'Failed to parse Mapiah image insert config: $e',
        '_injectMapiahSetting',
        'Line being parsed: "$_currentParseableLine" created from "$_currentOriginalLine"',
      );

      return;
    }

    _addElement(
      newElement: newElement,
      parent: _currentParent,
      childPositionInParent: mpAddChildAtEndOfParentChildrenList,
    );
  }

  String _getEnclosedContent(String openDelimiter, String closeDelimiter) {
    _xTherionContent = _xTherionContent.trim();
    if (!_xTherionContent.startsWith(openDelimiter)) {
      return '';
    }

    int closingIndex = -1;

    // If delimiters are the same (e.g., quotes)
    if (openDelimiter == closeDelimiter) {
      // Find the next occurrence of the delimiter
      for (int i = 1; i < _xTherionContent.length; i++) {
        if (_xTherionContent[i] == openDelimiter) {
          closingIndex = i;
          break;
        }
      }

      if (closingIndex != -1) {
        final String enclosedContent = _xTherionContent.substring(
          1,
          closingIndex,
        );

        _xTherionContent = _xTherionContent.substring(closingIndex + 1).trim();

        return enclosedContent;
      }

      return '';
    } else {
      // Standard nested delimiter handling
      int openCount = 0;

      for (int i = 0; i < _xTherionContent.length; i++) {
        if (_xTherionContent[i] == openDelimiter) {
          openCount++;
        } else if (_xTherionContent[i] == closeDelimiter) {
          openCount--;
          if (openCount == 0) {
            closingIndex = i;
            break;
          }
        }
      }

      if (closingIndex != -1) {
        final String enclosedContent = _xTherionContent.substring(
          1,
          closingIndex,
        );

        _xTherionContent = _xTherionContent.substring(closingIndex + 1).trim();

        return enclosedContent;
      }

      return '';
    }
  }

  String _getFirstElement(String delimiterRegexPattern) {
    final List<String> parts = _xTherionContent.split(
      RegExp(delimiterRegexPattern),
    );

    if (parts.isEmpty) {
      return '';
    }

    final String firstElement = parts[0].trim();

    if (firstElement.isEmpty) {
      return '';
    }

    _xTherionContent = _xTherionContent
        .substring(firstElement.length + 1)
        .trim();

    return firstElement;
  }

  String _getElement() {
    String element = _getEnclosedContent('{', '}');

    if (element.isEmpty) {
      element = _getEnclosedContent('[', ']');
      if (element.isEmpty) {
        element = _getEnclosedContent('"', '"');
        if (element.isEmpty) {
          element = _getFirstElement('\\s+');
        }
      }
    }

    return element;
  }

  void _injectXTherionImageInsertConfig(List<dynamic> element) {
    final int elementSize = element.length;

    if (kDebugMode) {
      assert(elementSize == 2);
      assert(element[1] is List);
      assert(element[1].length == 2);
    }

    _xTherionContent = element[1][1].toString().trim();

    if (_xTherionContent.isEmpty) {
      _addError(
        'Content is empty',
        '_injectXTherionImageInsertConfig',
        'Line being parsed: "$_currentParseableLine" created from "$_currentOriginalLine"',
      );
      return;
    }

    String xxContent = _getElement();

    if (xxContent.isEmpty) {
      _addError(
        'xxContent is empty',
        '_injectXTherionImageInsertConfig',
        'Line being parsed: "$_currentParseableLine" created from "$_currentOriginalLine"',
      );

      return;
    }

    String yyContent = _getElement();

    if (yyContent.isEmpty) {
      _addError(
        'yyContent is empty',
        '_injectXTherionImageInsertConfig',
        'Line being parsed: "$_currentParseableLine" created from "$_currentOriginalLine"',
      );

      return;
    }

    String filename = _getElement();

    if (filename.isEmpty) {
      _addError(
        'filename is empty',
        '_injectXTherionImageInsertConfig',
        'Line being parsed: "$_currentOriginalLine"',
      );

      return;
    }

    final int iidx = int.tryParse(_getFirstElement('\\s+')) ?? 0;

    String imgxContent = _getElement();

    List<String> splitData = xxContent.split(RegExp(r'\s+'));

    String vsb = '1';
    String igamma = '1.0';
    String xx = xxContent;

    if (splitData.length > 1) {
      xx = splitData[0];
      vsb = splitData[1];
      if (splitData.length > 2) {
        igamma = splitData[2];
      }
    }

    splitData = yyContent.split(RegExp(r'\s+'));

    String xviRoot = '';
    String yy = yyContent;

    if (splitData.length > 1) {
      yy = splitData[0];
      xviRoot = splitData[1];
    }

    splitData = imgxContent.split(RegExp(r'\s+'));

    String imgx = imgxContent;
    String xData = '';
    bool xImage = false;

    if (splitData.length > 1) {
      imgxContent = splitData[0];
      xImage = true;
      xData = splitData[1];
    }

    _currentElement = THXTherionImageInsertConfig.fromString(
      parentMPID: _currentParentMPID,
      filename: filename,
      xx: xx,
      vsb: vsb,
      igamma: igamma,
      yy: yy,
      xviRoot: xviRoot,
      iidx: iidx,
      imgx: imgx,
      xData: xData,
      xImage: xImage,
      originalLineInTH2File: _currentOriginalLine,
    );

    _addElement(
      newElement: _currentElement,
      parent: _currentParent,
      childPositionInParent: mpAddChildAtEndOfParentChildrenList,
    );
  }

  void _injectPoint(List<dynamic> element) {
    final int elementSize = element.length;

    if (kDebugMode) {
      assert(elementSize >= 3);
    }

    _checkParsedListAsPoint(element[1]);

    if (kDebugMode) {
      assert(element[2] is List);
      assert(element[2].length == 2);
    }

    if (kDebugMode) {
      assert(element[2] is List);
      assert(element[2].length == 2);
      assert(element[2][0] is String);
    }

    try {
      final THPoint newPoint = THPoint.fromString(
        parentMPID: _currentParentMPID,
        pointDataList: element[1],
        pointTypeString: element[2][0],
        originalLineInTH2File: _currentOriginalLine,
      );
      _addElement(
        newElement: newPoint,
        parent: _currentParent,
        childPositionInParent: mpAddChildAtEndOfParentChildrenList,
      );

      _currentElement = newPoint;

      try {
        // Including subtype defined with type (type:subtype).
        if (element[2][1] != null) {
          MPElementEditAux.addOptionToElement(
            option: THSubtypeCommandOption(
              parentMPID: newPoint.mpID,
              subtype: element[2][1],
            ),
            element: newPoint,
          );
        }
      } catch (e, s) {
        _addError(
          "$e\n\nTrace:\n\n$s",
          '_injectLine',
          element[2][1].toString(),
        );
      }

      _optionFromElement(element[3], _pointRegularOptions);
    } catch (e, s) {
      _addError("$e\n\nTrace:\n\n$s", '_injectLine', element[2][1].toString());
    }
  }

  void _injectBezierCurveLineSegment(List<dynamic> element) {
    final int elementSize = element.length;
    if (kDebugMode) assert(elementSize == 2);

    final pointList = element[1];
    if (kDebugMode) {
      assert(pointList is List);
      assert(pointList.length == 3);
      assert(pointList[0][0] is String);
      assert(pointList[0][0] == 'controlpoint1');
      assert(pointList[0][1] is List);
      assert(pointList[0][1].length == 2);
      assert(pointList[1][0] is String);
      assert(pointList[1][0] == 'controlpoint2');
      assert(pointList[1][1] is List);
      assert(pointList[1][1].length == 2);
      assert(pointList[2][0] is String);
      assert(pointList[2][0] == 'endpoint');
      assert(pointList[2][1] is List);
      assert(pointList[2][1].length == 2);
    }

    final controlPoint1 = pointList[0][1];
    final controlPoint2 = pointList[1][1];
    final endPoint = pointList[2][1];

    _checkParsedListAsPoint(controlPoint1);
    _checkParsedListAsPoint(controlPoint2);
    _checkParsedListAsPoint(endPoint);

    final THBezierCurveLineSegment newBezierCurveLineSegment =
        THBezierCurveLineSegment.fromString(
          parentMPID: _currentParentMPID,
          controlPoint1: controlPoint1,
          controlPoint2: controlPoint2,
          endPoint: endPoint,
          originalLineInTH2File: _currentOriginalLine,
        );
    _addElement(
      newElement: newBezierCurveLineSegment,
      parent: _currentParent,
      childPositionInParent: mpAddChildAtEndOfParentChildrenList,
    );

    _lastLineSegment = newBezierCurveLineSegment;

    /// Same line comments should be inserted in the line segment itself and not
    /// in the line command that includes this line segment.
    _currentElement = newBezierCurveLineSegment;
    _injectComment();
    _currentElement =
        newBezierCurveLineSegment.parent(th2File: _parsedTH2File) as THElement;
  }

  void _injectAreaBorderTHID(List<dynamic> element) {
    final int elementSize = element.length;

    if (kDebugMode) {
      assert(elementSize == 2);
    }

    final String areaBorderID =
        (element[1] is List ? element[1][0] : element[1]) as String;
    final bool changedFromOriginalInFile =
        (element[1] is List) &&
            (element[1].length > 1) &&
            (element[1][1] is bool)
        ? element[1][1] as bool
        : false;
    final THAreaBorderTHID newElement = THAreaBorderTHID(
      parentMPID: _currentParentMPID,
      thID: areaBorderID,
      originalLineInTH2File: _currentOriginalLine,
    );

    /// `_areasCleanUp` reports references that name no line at this line.
    /// The grammar accepts free text (rewriting its spaces), so an unknown
    /// area option line such as "weirdareaopt 5" also arrives here.
    _borderSourceLines[newElement.mpID] = (
      _currentLineNumber,
      _currentOriginalLine,
      changedFromOriginalInFile &&
          !_currentParseableLine.trim().startsWith('"'),
    );

    if (changedFromOriginalInFile) {
      _addToMPIDsToCleanOriginalLine(newElement.mpID);
    }

    _addElement(
      newElement: newElement,
      parent: _currentParent,
      childPositionInParent: mpAddChildAtEndOfParentChildrenList,
    );

    /// A same line comment belongs to the border, not to the area.
    _currentElement = newElement;
    _injectComment();
    _currentElement = newElement.parent(th2File: _parsedTH2File) as THElement;
  }

  void _injectStraightLineSegment(List<dynamic> element) {
    final int elementSize = element.length;
    assert(elementSize == 2);

    final pointList = element[1];
    if (kDebugMode) {
      assert(pointList is List);
      assert(pointList.length == 2);
      assert(pointList[0] is String);
      assert(pointList[0] == 'endpoint');
      assert(pointList[1] is List);
      assert(pointList[1].length == 2);
    }

    final endPoint = pointList[1];

    _checkParsedListAsPoint(endPoint);

    final THStraightLineSegment newStraightLineSegment =
        THStraightLineSegment.fromString(
          parentMPID: _currentParentMPID,
          pointDataList: endPoint,
          originalLineInTH2File: _currentOriginalLine,
        );
    _addElement(
      newElement: newStraightLineSegment,
      parent: _currentParent,
      childPositionInParent: mpAddChildAtEndOfParentChildrenList,
    );

    _lastLineSegment = newStraightLineSegment;

    /// Same line comments should be inserted in the line segment itself and not
    /// in the line command that includes this line segment.
    _currentElement = newStraightLineSegment;
    _injectComment();
    _currentElement =
        newStraightLineSegment.parent(th2File: _parsedTH2File) as THElement;
  }

  void _injectScrap(List<dynamic> element) {
    final int elementSize = element.length;

    if (kDebugMode) {
      assert(elementSize >= 2);
    }

    final dynamic scrapIdSpec = element[1];
    final String scrapId = ((scrapIdSpec is List) && scrapIdSpec.isNotEmpty)
        ? scrapIdSpec[0]
        : scrapIdSpec;
    final bool changedFromOriginalInFile =
        (scrapIdSpec is List) &&
            (scrapIdSpec.length > 1) &&
            (scrapIdSpec[1] is bool)
        ? scrapIdSpec[1] as bool
        : false;

    final THScrap newScrap = THScrap(
      parentMPID: _currentParentMPID,
      thID: _availableScrapTHID(scrapId),
      originalLineInTH2File: _currentOriginalLine,
    );
    _addElement(
      newElement: newScrap,
      parent: _currentParent,
      childPositionInParent: mpAddChildAtEndOfParentChildrenList,
    );

    if (changedFromOriginalInFile) {
      _addToMPIDsToCleanOriginalLine(newScrap.mpID);
    }

    _currentElement = newScrap;
    setCurrentParent(newScrap);

    _optionFromElement(element[2], _scrapRegularOptions);
    _addChildParser(_scrapContentParser);
  }

  /// [thID], or a stand-in when another element of the file already has it: the
  /// repeated ID is reported and the rest of the file is still read. The
  /// stand-in has a space, so it is never the ID of another element.
  String _availableScrapTHID(String thID) {
    return _reportsRepeatedTHID(thID)
        ? _parsedTH2File.getNewTHID(prefix: '$thID ')
        : thID;
  }

  /// Reports [thID] and returns true when an element other than [mpID] already
  /// has it.
  bool _reportsRepeatedTHID(String thID, {int? mpID}) {
    final int? ownerMPID = _parsedTH2File.mpIDByTHID(thID);

    if ((ownerMPID == null) || (ownerMPID == mpID)) {
      return false;
    }

    _addProblem(
      kind: TH2FileProblemKind.repeatedID,
      detail: "Repeated ID: '$thID'",
    );

    return true;
  }

  void _injectEndScrap(List<dynamic> element) {
    _currentElement = THEndscrap(
      parentMPID: _currentParentMPID,
      scrapTHID: (element[1] as String?) ?? '',
      originalLineInTH2File: _currentOriginalLine,
    );
    _addElement(
      newElement: _currentElement,
      parent: _currentParent,
      childPositionInParent: mpAddChildAtEndOfParentChildrenList,
    );
    setCurrentParent(
      (_currentParent as THElement).parent(th2File: _parsedTH2File),
    );
    _returnToParentParser();
  }

  void _injectAreaCommandLikeOption(List<dynamic> element) {
    final int elementSize = element.length;

    if (kDebugMode) {
      assert(elementSize == 2);
      assert(element[1] is List);
      assert(element[1].length == 1);
      assert(element[1][0] is List);
    }

    /// An empty line in the area body replaces _currentElement, so the area
    /// being parsed is set again here: area options and the same line comment
    /// belong to it.
    _currentElement = _currentParent as THElement;
    _optionFromElement(element[1], _areaRegularOptions);
    _recordLineStart(_currentHasOptions.mpID);

    /// The original representation of the "area" line can't be used as it must
    /// now include this area option.
    _addToMPIDsToCleanOriginalLine(_currentParentMPID);
  }

  /// All line options (the ones that should be on the "line" line in the .th2
  /// file) can also appear as linepoint options (the ones that appear
  /// intermixed with line segments between the "line" and "endline" lines).
  /// Here we deal with them all, registering the line options that appeared as
  /// linepoint options in the line options list and keeping the linepoint
  /// options registered with the appropriate line segment.
  void _injectLineCommandLikeOption(List<dynamic> element) {
    final int elementSize = element.length;

    if (kDebugMode) {
      assert(elementSize == 2);
      assert(element[1] is List);
      assert(element[1].length == 1);
      assert(element[1][0] is List);
    }

    /// An empty line or a multiline comment in the line body replaces
    /// _currentElement, so the line being parsed is set again here: line
    /// options belong to it and line point options to _lastLineSegment.
    _currentElement = _currentParent as THElement;
    _optionFromElement(element[1], _lineSegmentRegularOptions);
    _recordLineStart(_currentHasOptions.mpID);

    /// Same line comments should be inserted in the line segment to which this
    /// line segment option is related if there is a linepoint before it and not
    /// in the line command that includes this line segment option. If there is
    /// no linepoint before it, include it in the line it belongs to.
    if (_lastLineSegment != null) {
      _currentElement = _lastLineSegment!;
    }
    _injectComment();
    if (_lastLineSegment != null) {
      _currentElement =
          _lastLineSegment!.parent(th2File: _parsedTH2File) as THElement;
    }

    /// Reverting the change made by _lineSegmentRegularOptions().
    _currentHasOptions = _currentElement as THHasOptionsMixin;
  }

  void _injectArea(List<dynamic> element) {
    final int elementSize = element.length;

    if (kDebugMode) {
      assert(elementSize >= 2);
      assert(element[1] is List);
      assert(element[1].length == 2);
      assert(element[1][0] is String);
    }

    try {
      final THArea newArea = THArea.fromString(
        parentMPID: _currentParentMPID,
        areaTypeString: element[1][0],
        originalLineInTH2File: _currentOriginalLine,
      );
      _addElement(
        newElement: newArea,
        parent: _currentParent,
        childPositionInParent: mpAddChildAtEndOfParentChildrenList,
      );

      _currentElement = newArea;
      setCurrentParent(newArea);

      try {
        // Including subtype defined with type (type:subtype).
        if ((element[1][1] != null) && (element[1][0] == 'u')) {
          MPElementEditAux.addOptionToElement(
            option: THSubtypeCommandOption(
              parentMPID: newArea.mpID,
              subtype: element[1][1],
            ),
            element: newArea,
          );
        }
      } catch (e, s) {
        _addError(
          "$e\n\nTrace:\n\n$s",
          '_injectArea',
          element[1][1].toString(),
        );
      }

      _optionFromElement(element[2], _areaRegularOptions);
      _addChildParser(_areaContentParser);
    } catch (e, s) {
      _addError("$e\n\nTrace:\n\n$s", '_injectArea', element[1][1].toString());
    }
  }

  void _injectLine(List<dynamic> element) {
    final int elementSize = element.length;

    if (kDebugMode) {
      assert(elementSize >= 2);
      assert(element[1] is List);
      assert(element[1].length == 2);
      assert(element[1][0] is String);
    }

    try {
      final THLine newLine = THLine.fromString(
        parentMPID: _currentParentMPID,
        lineTypeString: element[1][0],
        originalLineInTH2File: _currentOriginalLine,
      );
      _addElement(
        newElement: newLine,
        parent: _currentParent,
        childPositionInParent: mpAddChildAtEndOfParentChildrenList,
      );

      _currentElement = newLine;
      setCurrentParent(newLine);

      try {
        // Including subtype defined with type (type:subtype).
        if (element[1][1] != null) {
          MPElementEditAux.addOptionToElement(
            option: THSubtypeCommandOption(
              parentMPID: newLine.mpID,
              subtype: element[1][1],
            ),
            element: newLine,
          );
        }
      } catch (e, s) {
        _addError(
          "$e\n\nTrace:\n\n$s",
          '_injectLine',
          element[1][1].toString(),
        );
      }

      _optionFromElement(element[2], _lineRegularOptions);
      _addChildParser(_lineContentParser);
      _lastLineSegment = null;
    } catch (e, s) {
      _addError("$e\n\nTrace:\n\n$s", '_injectLine', element[1][1].toString());
    }
  }

  void _injectEndArea() {
    _currentElement = THEndarea(
      parentMPID: _currentParentMPID,
      originalLineInTH2File: _currentOriginalLine,
    );
    _addElement(
      newElement: _currentElement,
      parent: _currentParent,
      childPositionInParent: mpAddChildAtEndOfParentChildrenList,
    );
    setCurrentParent(
      (_currentParent as THElement).parent(th2File: _parsedTH2File),
    );
    _returnToParentParser();
  }

  void _injectEndLine() {
    if (_currentParent is! THLine) {
      _addError(
        'endline without a line parent',
        '_injectEndLine',
        'Line being parsed: "$_currentParseableLine" created from "$_currentOriginalLine"',
      );
      setCurrentParent(
        (_currentParent as THElement).parent(th2File: _parsedTH2File),
      );

      return;
    }

    _currentElement = THEndline(
      parentMPID: _currentParentMPID,
      originalLineInTH2File: _currentOriginalLine,
    );
    _addElement(
      newElement: _currentElement,
      parent: _currentParent,
      childPositionInParent: mpAddChildAtEndOfParentChildrenList,
    );
    setCurrentParent(
      (_currentParent as THElement).parent(th2File: _parsedTH2File),
    );

    _returnToParentParser();
  }

  void _injectComment() {
    final List<dynamic>? element = _commentContentToParse;

    if (element == null) {
      return;
    }

    if (element.length != 2) {
      throw THCreateObjectFromListWithWrongLengthException('== 2', element);
    }

    if (element[0] is! String) {
      throw THCustomException(
        "Need string as comment type. Received '${element[0]}'.",
      );
    }

    if (element[1] is! String) {
      throw THCustomException(
        "Need string as comment content. Received '${element[1]}'.",
      );
    }

    if (element[1].indexOf('# ') == 0) {
      element[1] = element[1].substring(2);
    } else if (element[1].indexOf('#') == 0) {
      element[1] = element[1].substring(1);
    }

    switch (element[0]) {
      case 'fulllinecomment':
        final THElement newElement = THComment(
          parentMPID: _currentParentMPID,
          content: element[1],
          originalLineInTH2File: _currentOriginalLine,
        );
        _addElement(
          newElement: newElement,
          parent: _currentParent,
          childPositionInParent: mpAddChildAtEndOfParentChildrenList,
        );
      case 'samelinecomment':
        if ((_currentElement.sameLineComment == null) ||
            _currentElement.sameLineComment!.isEmpty) {
          _currentElement.sameLineComment = element[1];
        } else {
          _currentElement.sameLineComment =
              '${_currentElement.sameLineComment!} | ${element[1]}';
        }
      default:
        final THElement newElement = THUnrecognizedCommand(
          parentMPID: _currentParentMPID,
          value: element,
        );
        _addElement(
          newElement: newElement,
          parent: _currentParent,
          childPositionInParent: mpAddChildAtEndOfParentChildrenList,
        );
    }
  }

  void _optionFromElement(
    List<dynamic> element,
    Function(String) createRegularOption,
  ) {
    for (_currentOptions in element) {
      if (_currentOptions.length != 2) {
        throw THOptionsListWrongLengthError();
      }

      final String optionType = _currentOptions[0].toString().toLowerCase();

      // This "if null" is here to deal with command options that have optional
      // extra data, i.e, they might be defined alone. In these situations
      // _currentOptions[1] will be simply null. As we need a list in
      // _currentSpec we create a list with a null inside to represent the
      // null value we received from the parser.
      _currentSpec = _currentOptions[1] ?? [null];
      _currentHasOptions = _currentElement as THHasOptionsMixin;

      try {
        if (createRegularOption(optionType)) {
          continue;
        }

        final String errorMessage =
            "Unrecognized command option '$optionType'. This should never happen.";

        if (kDebugMode) {
          assert(false, errorMessage);
        }
        throw UnsupportedError(errorMessage);
      } catch (e, s) {
        _addError(
          "$e\n\nTrace:\n\n$s",
          '_optionFromElement',
          _currentOptions.toString(),
        );
      }
    }
  }

  void _optionParentAsTHLineSegment() {
    if (_lastLineSegment == null) {
      _addError(
        "Line segment option without a line segment.",
        '_optionParentAsTHLineSegment',
        _currentElement.toString(),
      );
      return;
    }

    /// Changing _currentHasOptions to the line segment that is the parent of
    /// of the linepoint option. This change will be reverted by
    /// _injectLineCommandLikeOption().
    _currentHasOptions = _lastLineSegment as THHasOptionsMixin;
  }

  void _optionParentAsCurrentElement() {
    _currentHasOptions = _currentElement as THHasOptionsMixin;
  }

  bool _areaRegularOptions(String optionType) {
    bool optionIdentified = true;

    switch (optionType) {
      case 'clip':
      case 'place':
      case 'visibility':
        _injectMultipleChoiceCommandOption(optionType);
      case 'attr':
        _injectAttrCommandOption();
      case 'context':
        _injectContextCommandOption();
      case 'endarea':
        _injectEndArea();
      case 'id':
        _injectIDCommandOption();
      case 'subtype':
        _injectSubtypeCommandOption();
      default:
        optionIdentified = false;
    }

    return optionIdentified;
  }

  bool _lineRegularOptions(String optionType) {
    bool optionIdentified = true;

    switch (optionType) {
      case 'anchors':
      case 'border':
      case 'clip':
      case 'close':
      case 'direction':
      case 'gradient':
      case 'head':
      case 'outline':
      case 'place':
      case 'rebelays':
      case 'reverse':
      case 'visibility':
        _injectMultipleChoiceCommandOption(optionType);
      case 'attr':
        _injectAttrCommandOption();
      case 'context':
        _injectContextCommandOption();
      case 'height':
        _injectHeightCommandOption();
      case 'id':
        _injectIDCommandOption();
      case 'scale':
        _injectLineScaleCommandOption();
      case 'subtype':
        _injectSubtypeCommandOption();
      case 'text':
        _injectTextCommandOption();
      default:
        optionIdentified = false;
    }

    return optionIdentified;
  }

  bool _lineSegmentRegularOptions(String optionType) {
    bool optionIdentified = true;

    switch (optionType) {
      case 'direction':
      case 'gradient':
        _injectMultipleChoiceWithPointChoiceCommandOption(optionType);
      case 'adjust':
      case 'smooth':
        _optionParentAsTHLineSegment();
        _injectMultipleChoiceCommandOption(optionType);
      case 'altitude':
        _injectAltitudeCommandOption();
      case 'l-size':
        _injectLSizeCommandOption();
      case 'mark':
        _injectMarkCommandOption();
      case 'orientation':
        _optionParentAsTHLineSegment();
        _injectOrientationCommandOption();
      case 'subtype':
        if ((_currentHasOptions as THLine)
                .getLineSegmentMPIDs(_parsedTH2File)
                .length <
            2) {
          _addToMPIDsToCleanOriginalLine(_currentHasOptions.mpID);
        } else {
          _optionParentAsTHLineSegment();
        }
        _injectSubtypeCommandOption();
      default:
        optionIdentified = false;
    }

    if (optionIdentified) {
      return true;
    }

    optionIdentified = _lineRegularOptions(optionType);

    /// If a regular line option has been identified in the [LINE DATA] area,
    /// the original representation this line had in the file can't be used as
    /// it must now include this just identified line option.
    if (optionIdentified) {
      _addToMPIDsToCleanOriginalLine(_currentParentMPID);
    }

    return optionIdentified;
  }

  bool _pointRegularOptions(String optionType) {
    bool optionIdentified = true;

    switch (optionType) {
      case 'align':
      case 'clip':
      case 'place':
      case 'visibility':
        _injectMultipleChoiceCommandOption(optionType);
      case 'attr':
        _injectAttrCommandOption();
      case 'context':
        _injectContextCommandOption();
      case 'dist':
        _injectDistCommandOption();
      case 'id':
        _injectIDCommandOption();
      case 'explored':
        _injectExploredCommandOption();
      case 'from':
        _injectFromCommandOption();
      case 'name':
      case 'station':
        _injectStationNameCommandOption();
      case 'orientation':
        _injectOrientationCommandOption();
      case 'scale':
        _injectPointScaleCommandOption();
      case 'scrap':
        _injectScrapCommandOption();

      case 'subtype':
        _injectSubtypeCommandOption();
      case 'text':
        _injectTextCommandOption();
      case 'value':
        _injectValueCommandOption();
      default:
        optionIdentified = false;
    }

    return optionIdentified;
  }

  bool _scrapRegularOptions(String optionType) {
    bool optionIdentified = true;

    switch (optionType) {
      case 'flip':
      case 'walls':
        _injectMultipleChoiceCommandOption(optionType);
      case 'attr':
        _injectAttrCommandOption();
      case 'author':
        _injectAuthorCommandOption();
      case 'copyright':
        _injectCopyrightCommandOption();
      case 'cs':
        _injectCSCommandOption();
      case 'projection':
        _injectProjectionCommandOption();
      case 'scale':
        _injectScrapScaleCommandOption();
      case 'sketch':
        _injectSketchCommandOption();
      case 'station-names':
        _injectStationNamesCommandOption();
      case 'stations':
        _injectStationsCommandOption();
      case 'title':
        _injectTitleCommandOption();
      default:
        optionIdentified = false;
    }

    return optionIdentified;
  }

  void setCurrentParent(THIsParentMixin parent) {
    _currentParent = parent;
    _currentParentMPID = parent.mpID;
  }

  void _injectMultipleChoiceWithPointChoiceCommandOption(String optionType) {
    if (_currentSpec.isEmpty) {
      throw THCustomException(
        "One parameter required to create a '$optionType' option for a '${_currentHasOptions.elementType}'",
      );
    }

    if (_currentSpec[0] is! String) {
      throw THCustomException(
        "One string parameter required to create a '$optionType' option for a '${_currentHasOptions.elementType}'",
      );
    }

    // The grammar accepts the value in any case, as `-direction BEGIN`, but
    // the options look their values up in lowercase.
    _currentSpec[0] = (_currentSpec[0] as String).toLowerCase();

    if (_currentSpec[0] == 'point') {
      _optionParentAsTHLineSegment();
    } else {
      _optionParentAsCurrentElement();
      _addToMPIDsToCleanOriginalLine(_currentHasOptions.mpID);
    }

    switch (optionType) {
      case 'direction':
        MPElementEditAux.addOptionToElement(
          option: THLinePointDirectionCommandOption.fromString(
            parentMPID: _currentHasOptions.mpID,
            choice: _currentSpec[0],
            originalLineInTH2File: _currentOriginalLine,
          ),
          element: _currentHasOptions,
        );
      case 'gradient':
        MPElementEditAux.addOptionToElement(
          option: THLinePointGradientCommandOption.fromString(
            parentMPID: _currentHasOptions.mpID,
            choice: _currentSpec[0],
            originalLineInTH2File: _currentOriginalLine,
          ),
          element: _currentHasOptions,
        );
      default:
        throw UnimplementedError();
    }
  }

  void _checkParsedListAsPoint(List<dynamic> list) {
    if (list.length != 2) {
      throw THCreateObjectFromListWithWrongLengthException(
        '== 2',
        _currentSpec[1],
      );
    }
  }

  void _injectMultipleChoiceCommandOption(String type) {
    if (_currentSpec.isEmpty) {
      throw THCustomException(
        "One parameter required to create a '$type' option for a '${_currentHasOptions.elementType}'",
      );
    }

    if (_currentSpec[0] is! String) {
      throw THCustomException(
        "One string parameter required to create a '$type' option for a '${_currentHasOptions.elementType}'",
      );
    }

    // The grammar accepts the value in any case, as `-align TOP`, but the
    // options look their values up in lowercase.
    _currentSpec[0] = (_currentSpec[0] as String).toLowerCase();

    switch (type) {
      case 'adjust':
        MPElementEditAux.addOptionToElement(
          option: THAdjustCommandOption.fromString(
            parentMPID: _currentHasOptions.mpID,
            choice: _currentSpec[0],
            originalLineInTH2File: _currentOriginalLine,
          ),
          element: _currentHasOptions,
        );
      case 'align':
        MPElementEditAux.addOptionToElement(
          option: THAlignCommandOption.fromString(
            parentMPID: _currentHasOptions.mpID,
            choice: _currentSpec[0],
            originalLineInTH2File: _currentOriginalLine,
          ),
          element: _currentHasOptions,
        );
      case 'anchors':
        MPElementEditAux.addOptionToElement(
          option: THAnchorsCommandOption.fromString(
            parentMPID: _currentHasOptions.mpID,
            choice: _currentSpec[0],
            originalLineInTH2File: _currentOriginalLine,
          ),
          element: _currentHasOptions,
        );
      case 'border':
        MPElementEditAux.addOptionToElement(
          option: THBorderCommandOption.fromString(
            parentMPID: _currentHasOptions.mpID,
            choice: _currentSpec[0],
            originalLineInTH2File: _currentOriginalLine,
          ),
          element: _currentHasOptions,
        );
      case 'clip':
        MPElementEditAux.addOptionToElement(
          option: THClipCommandOption.fromString(
            parentMPID: _currentHasOptions.mpID,
            choice: _currentSpec[0],
            originalLineInTH2File: _currentOriginalLine,
          ),
          element: _currentHasOptions,
        );
      case 'close':
        MPElementEditAux.addOptionToElement(
          option: THCloseCommandOption.fromString(
            parentMPID: _currentHasOptions.mpID,
            choice: _currentSpec[0],
            originalLineInTH2File: _currentOriginalLine,
          ),
          element: _currentHasOptions,
        );
      case 'direction':
        MPElementEditAux.addOptionToElement(
          option: THLineDirectionCommandOption.fromString(
            parentMPID: _currentHasOptions.mpID,
            choice: _currentSpec[0],
            originalLineInTH2File: _currentOriginalLine,
          ),
          element: _currentHasOptions,
        );
      case 'flip':
        MPElementEditAux.addOptionToElement(
          option: THFlipCommandOption.fromString(
            parentMPID: _currentHasOptions.mpID,
            choice: _currentSpec[0],
            originalLineInTH2File: _currentOriginalLine,
          ),
          element: _currentHasOptions,
        );
      case 'gradient':
        MPElementEditAux.addOptionToElement(
          option: THLineGradientCommandOption.fromString(
            parentMPID: _currentHasOptions.mpID,
            choice: _currentSpec[0],
            originalLineInTH2File: _currentOriginalLine,
          ),
          element: _currentHasOptions,
        );
      case 'head':
        MPElementEditAux.addOptionToElement(
          option: THHeadCommandOption.fromString(
            parentMPID: _currentHasOptions.mpID,
            choice: _currentSpec[0],
            originalLineInTH2File: _currentOriginalLine,
          ),
          element: _currentHasOptions,
        );
      case 'outline':
        MPElementEditAux.addOptionToElement(
          option: THOutlineCommandOption.fromString(
            parentMPID: _currentHasOptions.mpID,
            choice: _currentSpec[0],
            originalLineInTH2File: _currentOriginalLine,
          ),
          element: _currentHasOptions,
        );
      case 'place':
        MPElementEditAux.addOptionToElement(
          option: THPlaceCommandOption.fromString(
            parentMPID: _currentHasOptions.mpID,
            choice: _currentSpec[0],
            originalLineInTH2File: _currentOriginalLine,
          ),
          element: _currentHasOptions,
        );
      case 'rebelays':
        MPElementEditAux.addOptionToElement(
          option: THRebelaysCommandOption.fromString(
            parentMPID: _currentHasOptions.mpID,
            choice: _currentSpec[0],
            originalLineInTH2File: _currentOriginalLine,
          ),
          element: _currentHasOptions,
        );
      case 'reverse':
        MPElementEditAux.addOptionToElement(
          option: THReverseCommandOption.fromString(
            parentMPID: _currentHasOptions.mpID,
            choice: _currentSpec[0],
            originalLineInTH2File: _currentOriginalLine,
          ),
          element: _currentHasOptions,
        );
      case 'smooth':
        MPElementEditAux.addOptionToElement(
          option: THSmoothCommandOption.fromString(
            parentMPID: _currentHasOptions.mpID,
            choice: _currentSpec[0],
            originalLineInTH2File: _currentOriginalLine,
          ),
          element: _currentHasOptions,
        );
      case 'visibility':
        MPElementEditAux.addOptionToElement(
          option: THVisibilityCommandOption.fromString(
            parentMPID: _currentHasOptions.mpID,
            choice: _currentSpec[0],
            originalLineInTH2File: _currentOriginalLine,
          ),
          element: _currentHasOptions,
        );
      case 'walls':
        MPElementEditAux.addOptionToElement(
          option: THWallsCommandOption.fromString(
            parentMPID: _currentHasOptions.mpID,
            choice: _currentSpec[0],
            originalLineInTH2File: _currentOriginalLine,
          ),
          element: _currentHasOptions,
        );
      default:
        throw UnimplementedError();
    }
  }

  void _injectDistCommandOption() {
    if (_currentSpec.isEmpty) {
      throw THCustomException(
        "One parameter required to create a 'dist' option for a '${_currentHasOptions.elementType}'",
      );
    }

    switch (_currentSpec.length) {
      case 1:
        MPElementEditAux.addOptionToElement(
          option: THDistCommandOption.fromString(
            parentMPID: _currentHasOptions.mpID,
            distance: _currentSpec[0],
            originalLineInTH2File: _currentOriginalLine,
          ),
          element: _currentHasOptions,
        );
      case 2:
        MPElementEditAux.addOptionToElement(
          option: THDistCommandOption.fromString(
            parentMPID: _currentHasOptions.mpID,
            distance: _currentSpec[0],
            unit: _currentSpec[1],
            originalLineInTH2File: _currentOriginalLine,
          ),
          element: _currentHasOptions,
        );
      default:
        throw THCustomException(
          "Unsupported parameters for a 'point' 'dist' option: '${_currentSpec[0]}'.",
        );
    }
  }

  void _injectExploredCommandOption() {
    if (_currentSpec.isEmpty) {
      throw THCustomException(
        "One parameter required to create a 'explored' option for a '${_currentHasOptions.elementType}'",
      );
    }

    switch (_currentSpec.length) {
      case 1
          when hyphenPointRegex.hasMatch(_currentSpec[0]) ||
              nanRegex.hasMatch(_currentSpec[0]):
        MPElementEditAux.addOptionToElement(
          option: THExploredCommandOption.fromNan(
            parentMPID: _currentHasOptions.mpID,
            originalLineInTH2File: _currentOriginalLine,
          ),
          element: _currentHasOptions,
        );
      case 1:
        MPElementEditAux.addOptionToElement(
          option: THExploredCommandOption.fromString(
            parentMPID: _currentHasOptions.mpID,
            distance: _currentSpec[0],
            originalLineInTH2File: _currentOriginalLine,
          ),
          element: _currentHasOptions,
        );
      case 2:
        MPElementEditAux.addOptionToElement(
          option: THExploredCommandOption.fromString(
            parentMPID: _currentHasOptions.mpID,
            distance: _currentSpec[0],
            unit: _currentSpec[1],
            originalLineInTH2File: _currentOriginalLine,
          ),
          element: _currentHasOptions,
        );
      default:
        throw THCustomException(
          "Unsupported parameters for a 'point' 'explored' option: '${_currentSpec[0]}'.",
        );
    }
  }

  void _injectHeightCommandOption() {
    if (_currentSpec.isEmpty) {
      throw THCustomException(
        "One parameter required to create a 'height' option for a '${_currentHasOptions.elementType}'",
      );
    }

    MPElementEditAux.addOptionToElement(
      option: THLineHeightCommandOption.fromString(
        parentMPID: _currentHasOptions.mpID,
        height: _currentSpec[0],
        originalLineInTH2File: _currentOriginalLine,
      ),
      element: _currentHasOptions,
    );
  }

  void _injectContextCommandOption() {
    if (_currentSpec.length != 2) {
      throw THCustomException(
        "Two parameteres are required to create a 'context' option for a '${_currentHasOptions.elementType}'",
      );
    }

    MPElementEditAux.addOptionToElement(
      option: THContextCommandOption(
        parentMPID: _currentHasOptions.mpID,
        elementType: _currentSpec[0],
        symbolType: _currentSpec[1],
        originalLineInTH2File: _currentOriginalLine,
      ),
      element: _currentHasOptions,
    );
  }

  void _injectFromCommandOption() {
    if (_currentSpec.isEmpty) {
      throw THCustomException(
        "One parameter required to create a 'from' option for a '${_currentHasOptions.elementType}'",
      );
    }

    MPElementEditAux.addOptionToElement(
      option: THFromCommandOption(
        parentMPID: _currentHasOptions.mpID,
        station: _currentSpec[0],
        originalLineInTH2File: _currentOriginalLine,
      ),
      element: _currentHasOptions,
    );

    /// A reference the grammar had to normalize comes with `true`.
    if ((_currentSpec.length > 1) && (_currentSpec[1] == true)) {
      _addToMPIDsToCleanOriginalLine(_currentHasOptions.mpID);
    }
  }

  void _addToMPIDsToCleanOriginalLine(int mpID) {
    _mpIDsToCleanOriginalLine.add(mpID);
  }

  void _injectIDCommandOption() {
    if (_currentSpec.isEmpty) {
      throw THCustomException(
        "One parameter required to create a 'id' option for a '${_currentHasOptions.elementType}'",
      );
    }

    final String thID = (_currentSpec[0] is String)
        ? _currentSpec[0] as String
        : _currentSpec[0].toString();
    final bool changedFromOriginalInFile = _currentSpec.length > 1
        ? (_currentSpec[1] is bool
              ? _currentSpec[1] as bool
              : (_currentSpec[1].toString().toLowerCase() == 'true'))
        : false;

    if (changedFromOriginalInFile) {
      _addToMPIDsToCleanOriginalLine(_currentHasOptions.mpID);
    }

    if (_reportsRepeatedTHID(thID, mpID: _currentHasOptions.mpID)) {
      return;
    }

    /// Registers first: a second ID throws here, and then the element must not
    /// have the option, as removing it would look for an ID it hasn't.
    _th2FileElementEditController.registerElementWithTHID(
      _currentHasOptions,
      thID,
    );
    MPElementEditAux.addOptionToElement(
      option: THIDCommandOption(
        parentMPID: _currentHasOptions.mpID,
        thID: thID,
      ),
      element: _currentHasOptions,
    );
  }

  void _injectStationNameCommandOption() {
    if (_currentSpec.isEmpty) {
      throw THCustomException(
        "One parameter required to create a 'name' option for a '${_currentHasOptions.elementType}'",
      );
    }

    final String reference = (_currentSpec[0] is String)
        ? _currentSpec[0] as String
        : _currentSpec[0].toString();
    final bool changedFromOriginalInFile = _currentSpec.length > 1
        ? (_currentSpec[1] is bool
              ? _currentSpec[1] as bool
              : (_currentSpec[1].toString().toLowerCase() == 'true'))
        : false;

    MPElementEditAux.addOptionToElement(
      option: THStationNameCommandOption(
        parentMPID: _currentHasOptions.mpID,
        name: reference,
        originalLineInTH2File: _currentOriginalLine,
      ),
      element: _currentHasOptions,
    );

    if (changedFromOriginalInFile) {
      _addToMPIDsToCleanOriginalLine(_currentHasOptions.mpID);
    }
  }

  void _injectSketchCommandOption() {
    if (_currentSpec.isEmpty) {
      throw THCreateObjectFromListWithWrongLengthException(
        '== 2',
        _currentSpec,
      );
    }

    if (_currentSpec[0] == null) {
      throw THCreateObjectFromNullValueException('THSketchCommandOption (0)');
    }

    _checkParsedListAsPoint(_currentSpec[1]);

    final String filename = _parseTHString(_currentSpec[0]);

    final THSketchCommandOption newSketch = THSketchCommandOption.fromString(
      parentMPID: _currentHasOptions.mpID,
      filename: filename,
      pointList: _currentSpec[1],
      originalLineInTH2File: _currentOriginalLine,
    );
    final THSketchCommandOption? existingSketch = _currentHasOptions.getOption(
      THCommandOptionType.sketch,
    ) as THSketchCommandOption?;

    MPElementEditAux.addOptionToElement(
      option: existingSketch == null
          ? newSketch
          : existingSketch.copyWith(
              sketches: [...existingSketch.sketches, ...newSketch.sketches],
            ),
      element: _currentHasOptions,
    );
  }

  void _injectStationNamesCommandOption() {
    if (_currentSpec.length != 2) {
      throw THCreateObjectFromListWithWrongLengthException(
        '== 2',
        _currentSpec,
      );
    }

    MPElementEditAux.addOptionToElement(
      option: THStationNamesCommandOption(
        parentMPID: _currentHasOptions.mpID,
        prefix: _currentSpec[0],
        suffix: _currentSpec[1],
        originalLineInTH2File: _currentOriginalLine,
      ),
      element: _currentHasOptions,
    );
  }

  void _injectStationsCommandOption() {
    if (_currentSpec.length != 1) {
      throw THCreateObjectFromListWithWrongLengthException(
        '== 1',
        _currentSpec,
      );
    }

    final String stationsSpec = _currentSpec[0].toString().trim();

    if (stationsSpec.isEmpty) {
      throw THCreateObjectFromListWithWrongLengthException('> 0', _currentSpec);
    }

    final List<String> stations = stationsSpec
        .split(RegExp(r'\s+'))
        .map((String station) => station.trim())
        .where((String station) => station.isNotEmpty)
        .toList();

    if (stations.isEmpty) {
      throw THCreateObjectFromListWithWrongLengthException('> 0', stations);
    }

    MPElementEditAux.addOptionToElement(
      option: THStationsCommandOption(
        parentMPID: _currentHasOptions.mpID,
        stations: stations,
        originalLineInTH2File: _currentOriginalLine,
      ),
      element: _currentHasOptions,
    );
  }

  void _injectLSizeCommandOption() {
    if (_currentSpec.length != 1) {
      throw THCreateObjectFromListWithWrongLengthException(
        '== 2',
        _currentSpec,
      );
    }

    _optionParentAsTHLineSegment();
    MPElementEditAux.addOptionToElement(
      option: THLSizeCommandOption.fromString(
        parentMPID: _currentHasOptions.mpID,
        number: _currentSpec[0],
        originalLineInTH2File: _currentOriginalLine,
      ),
      element: _currentHasOptions,
    );
  }

  void _injectMarkCommandOption() {
    if (_currentSpec.length != 1) {
      throw THCreateObjectFromListWithWrongLengthException(
        '== 2',
        _currentSpec,
      );
    }

    _optionParentAsTHLineSegment();
    MPElementEditAux.addOptionToElement(
      option: THMarkCommandOption(
        parentMPID: _currentHasOptions.mpID,
        mark: _currentSpec[0],
        originalLineInTH2File: _currentOriginalLine,
      ),
      element: _currentHasOptions,
    );
  }

  void _injectAuthorCommandOption() {
    if (_currentSpec.length != 2) {
      throw THCreateObjectFromListWithWrongLengthException(
        '== 2',
        _currentSpec,
      );
    }

    MPElementEditAux.addOptionToElement(
      option: THAuthorCommandOption.fromString(
        parentMPID: _currentHasOptions.mpID,
        datetime: _currentSpec[0],
        person: _currentSpec[1],
        originalLineInTH2File: _currentOriginalLine,
      ),
      element: _currentHasOptions,
    );
  }

  void _injectSubtypeCommandOption() {
    if (_currentSpec.length != 1) {
      throw THCreateObjectFromListWithWrongLengthException(
        '== 1',
        _currentSpec,
      );
    }

    final THSubtypeCommandOption newOption = THSubtypeCommandOption(
      parentMPID: _currentHasOptions.mpID,
      subtype: _currentSpec[0],
      originalLineInTH2File: _currentOriginalLine,
    );

    MPElementEditAux.addOptionToElement(
      option: newOption,
      element: _currentHasOptions,
    );
  }

  void _injectPointScaleCommandOption() {
    if (_currentSpec.length != 2) {
      throw THCreateObjectFromListWithWrongLengthException(
        '== 2',
        _currentSpec,
      );
    }

    switch (_currentSpec[0]) {
      case 'numeric':
        MPElementEditAux.addOptionToElement(
          option: THPLScaleCommandOption.sizeAsNumberFromString(
            parentMPID: _currentHasOptions.mpID,
            numericScaleSize: _currentSpec[1],
            originalLineInTH2File: _currentOriginalLine,
          ),
          element: _currentHasOptions,
        );
      case 'multiplechoice':
        MPElementEditAux.addOptionToElement(
          option: THPLScaleCommandOption.sizeAsNamed(
            parentMPID: _currentHasOptions.mpID,
            textScaleSize: _currentSpec[1],
            originalLineInTH2File: _currentOriginalLine,
          ),
          element: _currentHasOptions,
        );
      default:
        throw THCustomException(
          "Unknown point scale mode '${_currentSpec[0]}'",
        );
    }
  }

  void _injectLineScaleCommandOption() {
    if (_currentSpec.length != 2) {
      throw THCreateObjectFromListWithWrongLengthException(
        '== 2',
        _currentSpec,
      );
    }

    switch (_currentSpec[0]) {
      case 'numeric':
        MPElementEditAux.addOptionToElement(
          option: THPLScaleCommandOption.sizeAsNumberFromString(
            parentMPID: _currentHasOptions.mpID,
            numericScaleSize: _currentSpec[1],
            originalLineInTH2File: _currentOriginalLine,
          ),
          element: _currentHasOptions,
        );
      case 'multiplechoice':
        MPElementEditAux.addOptionToElement(
          option: THPLScaleCommandOption.sizeAsNamed(
            parentMPID: _currentHasOptions.mpID,
            textScaleSize: _currentSpec[1],
            originalLineInTH2File: _currentOriginalLine,
          ),
          element: _currentHasOptions,
        );
      default:
        throw THCustomException(
          "Unknown point scale mode '${_currentSpec[0]}'",
        );
    }
  }

  void _injectScrapCommandOption() {
    if (_currentSpec.isEmpty) {
      throw THCustomException(
        "One parameter required to create a 'scrap' option for a '${_currentHasOptions.elementType}'",
      );
    }

    MPElementEditAux.addOptionToElement(
      option: THScrapCommandOption(
        parentMPID: _currentHasOptions.mpID,
        reference: _currentSpec[0],
        originalLineInTH2File: _currentOriginalLine,
      ),
      element: _currentHasOptions,
    );
  }

  void _injectOrientationCommandOption() {
    if (_currentSpec.length != 1) {
      throw THCreateObjectFromListWithWrongLengthException(
        '== 1',
        _currentSpec,
      );
    }

    MPElementEditAux.addOptionToElement(
      option: THOrientationCommandOption.fromString(
        parentMPID: _currentHasOptions.mpID,
        azimuth: _currentSpec[0],
        originalLineInTH2File: _currentOriginalLine,
      ),
      element: _currentHasOptions,
    );
  }

  void _injectCopyrightCommandOption() {
    if (_currentSpec.length != 2) {
      throw THCreateObjectFromListWithWrongLengthException(
        '== 2',
        _currentSpec,
      );
    }

    final String message = _parseTHString(_currentSpec[1]);

    MPElementEditAux.addOptionToElement(
      option: THCopyrightCommandOption.fromString(
        parentMPID: _currentHasOptions.mpID,
        datetime: _currentSpec[0],
        message: message,
        originalLineInTH2File: _currentOriginalLine,
      ),
      element: _currentHasOptions,
    );
  }

  void _injectCSCommandOption() {
    if (_currentSpec[0] == null) {
      throw THCreateObjectFromNullValueException('THCSCommandOption');
    }

    MPElementEditAux.addOptionToElement(
      option: THCSCommandOption.fromString(
        parentMPID: _currentHasOptions.mpID,
        csString: _currentSpec[0],
        forOutputOnly: false,
        originalLineInTH2File: _currentOriginalLine,
      ),
      element: _currentHasOptions,
    );
  }

  void _injectAttrCommandOption() {
    if (_currentSpec.length != 2) {
      throw THCreateObjectFromListWithWrongLengthException(
        '== 2',
        _currentSpec,
      );
    }

    final String name = _parseTHString(_currentSpec[0]);
    final String value = _parseTHString(_currentSpec[1]);

    MPElementEditAux.addOptionToElement(
      option: THAttrCommandOption(
        parentMPID: _currentHasOptions.mpID,
        attrName: name,
        attrValue: value,
        originalLineInTH2File: _currentOriginalLine,
      ),
      element: _currentHasOptions,
    );
  }

  void _injectTitleCommandOption() {
    if (_currentSpec.length != 1) {
      throw THCreateObjectFromListWithWrongLengthException(
        '== 1',
        _currentSpec,
      );
    }

    final String stringContent = _parseTHString(_currentSpec[0]);

    MPElementEditAux.addOptionToElement(
      option: THTitleCommandOption(
        parentMPID: _currentHasOptions.mpID,
        titleText: stringContent,
        originalLineInTH2File: _currentOriginalLine,
      ),
      element: _currentHasOptions,
    );
  }

  void _injectTextCommandOption() {
    if (_currentSpec.length != 1) {
      throw THCreateObjectFromListWithWrongLengthException(
        '== 1',
        _currentSpec,
      );
    }

    final String stringContent = _parseTHString(_currentSpec[0]);

    MPElementEditAux.addOptionToElement(
      option: THTextCommandOption(
        parentMPID: _currentHasOptions.mpID,
        textContent: stringContent,
        originalLineInTH2File: _currentOriginalLine,
      ),
      element: _currentHasOptions,
    );
  }

  void _injectValueCommandOption() {
    if (_currentSpec.length != 1) {
      throw THCreateObjectFromListWithWrongLengthException(
        '!= 1',
        _currentSpec,
      );
    }

    final THPointType pointType = (_currentHasOptions as THPoint).pointType;

    switch (pointType) {
      case THPointType.altitude:
        _injectAltitudeValueCommandOption();
      case THPointType.date:
        _injectDateValueCommandOption();
      case THPointType.dimensions:
        _injectDimensionsValueCommandOption();
      case THPointType.height:
        _injectHeightValueCommandOption();
      case THPointType.passageHeight:
        _injectPassageHeightValueCommandOption();
      default:
        throw THCustomException(
          "Unsupported point type '$pointType' for option 'value'.",
        );
    }
  }

  void _injectAltitudeCommandOption() {
    String specs = _currentSpec[0].toString().trim();

    _optionParentAsTHLineSegment();
    if (hyphenPointRegex.hasMatch(specs) || nanRegex.hasMatch(specs)) {
      MPElementEditAux.addOptionToElement(
        option: THAltitudeCommandOption.fromNan(
          parentMPID: _currentHasOptions.mpID,
          originalLineInTH2File: _currentOriginalLine,
        ),
        element: _currentHasOptions,
      );
    } else if (fixNumberLengthUnitRegex.hasMatch(specs)) {
      final bool isFix = specs.trim().toLowerCase().startsWith('fix');

      if (isFix) {
        specs = specs.substring(3).trim();
      }

      final RegExpMatch match = fixNumberLengthUnitRegex.firstMatch(specs)!;
      final String number = "${match.group(1)!}${match.group(2)!}";

      MPElementEditAux.addOptionToElement(
        option: THAltitudeCommandOption.fromString(
          parentMPID: _currentHasOptions.mpID,
          height: number,
          isFix: isFix,
          unit: match.group(3),
          originalLineInTH2File: _currentOriginalLine,
        ),
        element: _currentHasOptions,
      );
    }
  }

  void _injectAltitudeValueCommandOption() {
    String specs = _currentSpec[0].toString().trim();

    if (hyphenPointRegex.hasMatch(specs) || nanRegex.hasMatch(specs)) {
      MPElementEditAux.addOptionToElement(
        option: THAltitudeValueCommandOption.fromNan(
          parentMPID: _currentHasOptions.mpID,
          originalLineInTH2File: _currentOriginalLine,
        ),
        element: _currentHasOptions,
      );
    } else if (fixNumberLengthUnitRegex.hasMatch(specs)) {
      final bool isFix = specs.trim().toLowerCase().startsWith('fix');

      if (isFix) {
        specs = specs.substring(3).trim();
      }

      final RegExpMatch match = fixNumberLengthUnitRegex.firstMatch(specs)!;
      final String height = "${match.group(1)!}${match.group(2)!}";

      MPElementEditAux.addOptionToElement(
        option: THAltitudeValueCommandOption.fromString(
          parentMPID: _currentHasOptions.mpID,
          height: height,
          isFix: isFix,
          unit: match.group(3),
          originalLineInTH2File: _currentOriginalLine,
        ),
        element: _currentHasOptions,
      );
    } else {
      throw THCustomException(
        "Unsuported parse specs '$specs' in '_injectAltitudeValueCommandOption'.",
      );
    }
  }

  void _injectDateValueCommandOption() {
    final List<RegExp> dateValueRegexes = [
      hyphenRegex,
      singleDateTimeRegex,
      dateTimeRangeRegex,
    ];
    final String specs = _currentSpec[0].toString().trim();

    for (final RegExp regex in dateValueRegexes) {
      if (regex.hasMatch(specs)) {
        MPElementEditAux.addOptionToElement(
          option: THDateValueCommandOption.fromString(
            parentMPID: _currentHasOptions.mpID,
            datetime: specs,
            originalLineInTH2File: _currentOriginalLine,
          ),
          element: _currentHasOptions,
        );
        return;
      }
    }

    throw THCustomException(
      "Unsuported value '$specs' in '_injectDateValueCommandOption'.",
    );
  }

  void _injectDimensionsValueCommandOption() {
    final String specs = _currentSpec[0].toString().trim();

    if (twoNumbersWithOptionalUnitRegex.hasMatch(specs)) {
      final RegExpMatch match = twoNumbersWithOptionalUnitRegex.firstMatch(
        specs,
      )!;

      MPElementEditAux.addOptionToElement(
        option: THDimensionsValueCommandOption.fromString(
          parentMPID: _currentHasOptions.mpID,
          above: match.group(1)!,
          below: match.group(2)!,
          unit: match.group(3),
          originalLineInTH2File: _currentOriginalLine,
        ),
        element: _currentHasOptions,
      );
    } else {
      throw THCustomException(
        "Unsuported parse specs '$specs' in '_injectDimensionsValueCommandOption'.",
      );
    }
  }

  void _injectHeightValueCommandOption() {
    final String specs = _currentSpec[0].toString().trim();

    if (signedNumberPresumedUnitRegex.hasMatch(specs)) {
      final RegExpMatch match = signedNumberPresumedUnitRegex.firstMatch(
        specs,
      )!;
      final String number = "${match.group(1)!}${match.group(2)!}";

      MPElementEditAux.addOptionToElement(
        option: THPointHeightValueCommandOption.fromString(
          parentMPID: _currentHasOptions.mpID,
          height: number,
          isPresumed: match.group(3) != null,
          unit: match.group(4),
          originalLineInTH2File: _currentOriginalLine,
        ),
        element: _currentHasOptions,
      );
    } else if (specs == thPointHeightValuePresumedPlus) {
      MPElementEditAux.addOptionToElement(
        option: THPointHeightValueCommandOption.fromString(
          parentMPID: _currentHasOptions.mpID,
          height: thPointHeightValuePresumedPlus,
          isPresumed: false,
          unit: null,
          originalLineInTH2File: _currentOriginalLine,
        ),
        element: _currentHasOptions,
      );
    } else if (specs == thPointHeightValuePresumedMinus) {
      MPElementEditAux.addOptionToElement(
        option: THPointHeightValueCommandOption.fromString(
          parentMPID: _currentHasOptions.mpID,
          height: thPointHeightValuePresumedMinus,
          isPresumed: false,
          unit: null,
          originalLineInTH2File: _currentOriginalLine,
        ),
        element: _currentHasOptions,
      );
    } else {
      throw THCustomException(
        "Unsuported parse specs '$specs' in '_injectHeightValueCommandOption'.",
      );
    }
  }

  void _injectPassageHeightValueCommandOption() {
    final String specs = _currentSpec[0].toString().trim();

    if (minusNumberWithOptionalUnitRegex.hasMatch(specs)) {
      final RegExpMatch match = minusNumberWithOptionalUnitRegex.firstMatch(
        specs,
      )!;
      final String number = "${match.group(1)!}${match.group(2)!}";

      MPElementEditAux.addOptionToElement(
        option: THPassageHeightValueCommandOption.fromString(
          parentMPID: _currentHasOptions.mpID,
          plusNumber: '',
          minusNumber: number,
          unit: match.group(3),
          originalLineInTH2File: _currentOriginalLine,
        ),
        element: _currentHasOptions,
      );
    } else if (signedNumberWithOptionalUnitRegex.hasMatch(specs)) {
      final RegExpMatch match = signedNumberWithOptionalUnitRegex.firstMatch(
        specs,
      )!;
      final String number = "${match.group(1)!}${match.group(2)!}";

      MPElementEditAux.addOptionToElement(
        option: THPassageHeightValueCommandOption.fromString(
          parentMPID: _currentHasOptions.mpID,
          plusNumber: number,
          minusNumber: '',
          unit: match.group(3),
          originalLineInTH2File: _currentOriginalLine,
        ),
        element: _currentHasOptions,
      );
    } else if (plusMinusNumbersWithOptionalUnitRegex.hasMatch(specs)) {
      final RegExpMatch match = plusMinusNumbersWithOptionalUnitRegex
          .firstMatch(specs)!;
      MPElementEditAux.addOptionToElement(
        option: THPassageHeightValueCommandOption.fromString(
          parentMPID: _currentHasOptions.mpID,
          plusNumber: match.group(1)!,
          minusNumber: match.group(2)!,
          unit: match.group(3),
          originalLineInTH2File: _currentOriginalLine,
        ),
        element: _currentHasOptions,
      );
    } else {
      throw THCustomException(
        "Unsupported parse specs '$specs' in '_injectPassageHeightValueCommandOption'.",
      );
    }
  }

  String _parseTHString(String stringToParse) {
    final String parsed = stringToParse.replaceAll(
      _doubleQuoteRegex,
      mpDoubleQuote,
    );

    return parsed;
  }

  // ignore: unused_element
  void _injectUnrecognizedCommandOption() {
    throw THCustomException(
      "Creating THUnrecognizedCommandOption!!. Parameters available:\n\n'${_currentSpec.toString()}'\n\n",
    );
    // THUnrecognizedCommandOption(_currentHasOptions, aSpec.toString());
  }

  void _addError(String errorMessage, String location, String localInfo) {
    final String completeErrorMessage =
        "'$errorMessage' at '$location' with '$localInfo' local info.";

    _parseErrors.add(completeErrorMessage);
    if (!_problemLines.contains(_currentLineNumber)) {
      problems.add(
        TH2FileProblem(
          kind: TH2FileProblemKind.parseError,
          lineNumber: _currentLineNumber,
          sourceLine: _currentOriginalLine,
          detail: errorMessage,
        ),
      );
    }
  }

  /// Built once: building it for every line was a measurable part of the
  /// load of a big file.
  static final RegExp _commandNameRegExp = RegExp(
    '^${GrammarUtils.whitespaceRegExpClass}*'
    '(${GrammarUtils.nonWhitespaceRegExpClass}+)',
  );

  String _commandName(String line) {
    final RegExpMatch? match = _commandNameRegExp.firstMatch(line);
    return match?.group(1)?.toLowerCase() ?? '';
  }

  void _addProblem({required TH2FileProblemKind kind, required String detail}) {
    if (_problemLines.add(_currentLineNumber)) {
      problems.add(
        TH2FileProblem(
          kind: kind,
          lineNumber: _currentLineNumber,
          sourceLine: _currentOriginalLine,
          detail: detail,
        ),
      );
    }
  }

  void _scanStructureProblems() {
    final List<(String, int)> stack = <(String, int)>[];
    bool inMultilineComment = false;
    for (final MPParseableLine line in _splittedContents) {
      final String command = _commandName(line.toParse);
      if (command.isEmpty || command.startsWith('#')) continue;
      if (inMultilineComment) {
        if (command == 'endcomment') inMultilineComment = false;
        continue;
      }
      if (command == 'comment') {
        inMultilineComment = true;
        continue;
      }
      _currentLineNumber = line.lineNumber;
      _currentOriginalLine = line.originalContent;
      final String current = command;
      while (stack.isNotEmpty &&
          ((stack.last.$1 == 'line') || (stack.last.$1 == 'area')) &&
          <String>{
            'point',
            'line',
            'area',
            'scrap',
            'endscrap',
          }.contains(current)) {
        final String open = stack.removeLast().$1;
        _addProblem(
          kind: open == 'line'
              ? TH2FileProblemKind.missingEndline
              : TH2FileProblemKind.missingEndarea,
          detail: 'Missing end$open',
        );
      }
      if (current == 'scrap') {
        if (stack.isNotEmpty && stack.last.$1 == 'scrap') {
          _addProblem(
            kind: TH2FileProblemKind.scrapInsideScrap,
            detail: 'Scrap inside scrap',
          );
        }
        stack.add(('scrap', line.lineNumber));
      } else if (current == 'endscrap') {
        if (stack.isEmpty || stack.last.$1 != 'scrap') {
          _addProblem(
            kind: TH2FileProblemKind.strayEndscrap,
            detail: 'Stray endscrap',
          );
        } else {
          stack.removeLast();
        }
      } else if ((current == 'line') || (current == 'area')) {
        if (stack.isEmpty || stack.last.$1 != 'scrap') {
          _addProblem(
            kind: TH2FileProblemKind.plaOutsideScrap,
            detail: '$current outside scrap',
          );
        }
        stack.add((current, line.lineNumber));
      } else if (current == 'point') {
        if (stack.isEmpty || stack.last.$1 != 'scrap') {
          _addProblem(
            kind: TH2FileProblemKind.plaOutsideScrap,
            detail: 'point outside scrap',
          );
        }
      } else if (current == 'endline' || current == 'endarea') {
        if (stack.isNotEmpty && stack.last.$1 == current.substring(3)) {
          stack.removeLast();
        }
      }
    }
    for (final (String kind, int line) in stack.reversed) {
      final TH2FileProblemKind problemKind = switch (kind) {
        'line' => TH2FileProblemKind.missingEndline,
        'area' => TH2FileProblemKind.missingEndarea,
        _ => TH2FileProblemKind.missingEndscrap,
      };
      if (_problemLines.add(line)) {
        problems.add(
          TH2FileProblem(
            kind: problemKind,
            lineNumber: line,
            sourceLine: _splittedContents
                .firstWhere((item) => item.lineNumber == line)
                .originalContent,
            detail: 'Missing end$kind',
          ),
        );
      }
    }
  }

  void _injectScrapScaleCommandOption() {
    if (_currentSpec.isEmpty) {
      throw THCreateObjectFromListWithWrongLengthException('> 0', _currentSpec);
    }

    final List<THDoublePart> values = [];
    THLengthUnitPart unit = THLengthUnitPart.fromString(
      unitString: thDefaultLengthUnitAsString,
    );

    for (final value in _currentSpec) {
      if (value == null) {
        continue;
      }

      final double? newDouble = double.tryParse(value);

      if (newDouble == null) {
        if (values.isEmpty) {
          throw THCustomException(
            "Can´t create THScaleCommandOption object without any value.",
          );
        }
        unit = THLengthUnitPart.fromString(unitString: value);
      } else {
        values.add(THDoublePart.fromString(valueString: value));
      }
    }

    MPElementEditAux.addOptionToElement(
      option: THScrapScaleCommandOption(
        parentMPID: _currentHasOptions.mpID,
        numericSpecifications: values,
        unitPart: unit,
        originalLineInTH2File: _currentOriginalLine,
      ),
      element: _currentHasOptions,
    );
  }

  void _injectProjectionCommandOption() {
    if (_currentSpec.isEmpty) {
      throw THCreateObjectFromListWithWrongLengthException('> 0', _currentSpec);
    }

    if (_currentSpec[0] == null) {
      throw THCreateObjectFromNullValueException('THProjectionCommandOption');
    }

    Map<String, dynamic> projectionExtraMap = <String, dynamic>{};

    if (_currentSpec[1] is Map) {
      final map = _currentSpec[1] as Map;

      if (map.isNotEmpty) {
        projectionExtraMap = _currentSpec[1] as Map<String, dynamic>;
      }
    }

    final String index = projectionExtraMap.containsKey('index')
        ? projectionExtraMap['index'] as String
        : '';
    final String? elevationAngle = projectionExtraMap.containsKey('angle')
        ? projectionExtraMap['angle'] as String
        : null;
    final String? elevationAngleUnit =
        projectionExtraMap.containsKey('angle_unit')
        ? projectionExtraMap['angle_unit'] as String
        : null;

    MPElementEditAux.addOptionToElement(
      option: THProjectionCommandOption.fromString(
        parentMPID: _currentHasOptions.mpID,
        projectionType: _currentSpec[0],
        index: index,
        elevationAngle: elevationAngle,
        elevationUnit: elevationAngleUnit,
        originalLineInTH2File: _currentOriginalLine,
      ),
      element: _currentHasOptions,
    );
  }

  void _injectUnknown(List<dynamic> element) {
    final THElement newElement = THUnrecognizedCommand(
      parentMPID: _currentParentMPID,
      value: element,
      originalLineInTH2File: _currentOriginalLine,
    );

    _addElement(
      newElement: newElement,
      parent: _currentParent,
      childPositionInParent: mpAddChildAtEndOfParentChildrenList,
    );
  }

  /// Decodes [fileContentRaw] with [encoding] and strips its NULs, as a
  /// load does.
  ///
  /// Throws [TH2SourceDecodingException] when the bytes aren't valid in
  /// [encoding].
  @useResult
  static String _decodeFile(Uint8List fileContentRaw, String encoding) {
    final String fileContentDecoded;

    try {
      fileContentDecoded = MPEncodingAux.decode(fileContentRaw, encoding);
    } on FormatException catch (error) {
      throw TH2SourceDecodingException(
        encoding: encoding,
        isKnownEncoding: MPEncodingAux.encodingByTherionName(encoding) != null,
        cause: error,
      );
    }

    return _stripNul(fileContentDecoded);
  }

  /// The text a load of [bytes] parses: decoded with the encoding its
  /// `encoding` line names, NULs stripped.
  ///
  /// Throws [TH2SourceDecodingException] when the bytes aren't valid in that
  /// encoding.
  @useResult
  static String decodeSourceBytes(Uint8List bytes) {
    return _decodeFile(bytes, detectEncodingFromBytes(bytes).encoding);
  }

  /// Strips NUL characters. They have no legitimate use in a .th2 file and
  /// have been observed embedded in files written by other tools (e.g. from
  /// a mis-decoded UTF-16 source), where every real character ends up
  /// preceded by a stray NUL byte. They break editing of the resulting string
  /// values in the UI, so they are discarded here rather than carried all the
  /// way into the parsed model.
  @useResult
  static String _stripNul(String contents) {
    return contents.replaceAll('\u0000', '');
  }

  /// The encoding named by the file's `encoding` line, or [mpDefaultEncoding]
  /// when there is none, and the line ending of the first line that is not
  /// blank, whatever that line is (`null` when no line break ends it).
  ///
  /// Blank bytes before the encoding line are skipped, as the parser discards
  /// them, and don't count toward the encoding line's length. A byte ≥ 0x80
  /// is an ordinary character that is never a delimiter.
  @useResult
  static ({String encoding, String? lineEnding}) detectEncodingFromBytes(
    Uint8List bytes,
  ) {
    final StringBuffer line = StringBuffer();
    int charsRead = 0;
    int i = 0;

    while ((i < bytes.length) && _isLeadingBlankByte(bytes[i])) {
      i++;
    }

    final int start = i;
    final int lineFeed = bytes.indexOf(mpLineFeedByte, start);
    final String? lineEnding = (lineFeed < 0)
        ? null
        : (((lineFeed > start) && (bytes[lineFeed - 1] == mpCarriageReturnByte))
              ? mpWindowsLineBreak
              : mpUnixLineBreak);

    for (; (i < bytes.length) && (charsRead < mpthMaxEncodingLength); i++) {
      charsRead++;

      final String char = String.fromCharCode(bytes[i]);

      if (_isEncodingDelimiter(char)) {
        break;
      }

      line.write(char);
    }

    return (
      encoding: _encodingFromLine(line.toString()),
      lineEnding: lineEnding,
    );
  }

  /// [detectEncodingFromBytes] on characters: the window is counted in
  /// characters instead of bytes.
  @useResult
  static ({String encoding, String? lineEnding}) detectEncodingFromText(
    String text,
  ) {
    final StringBuffer line = StringBuffer();
    int charsRead = 0;
    int i = 0;

    while ((i < text.length) && _isLeadingBlankByte(text.codeUnitAt(i))) {
      i++;
    }

    final int start = i;
    final int lineFeed = text.indexOf(mpUnixLineBreak, start);
    final String? lineEnding = (lineFeed < 0)
        ? null
        : (((lineFeed > start) &&
                  (text.codeUnitAt(lineFeed - 1) == mpCarriageReturnByte))
              ? mpWindowsLineBreak
              : mpUnixLineBreak);

    for (; (i < text.length) && (charsRead < mpthMaxEncodingLength); i++) {
      charsRead++;

      final String char = text[i];

      if (_isEncodingDelimiter(char)) {
        break;
      }

      line.write(char);
    }

    return (
      encoding: _encodingFromLine(line.toString()),
      lineEnding: lineEnding,
    );
  }

  @useResult
  static String _encodingFromLine(String line) {
    final RegExpMatch? encoding = _encodingRegex.firstMatch(line);

    return (encoding == null) ? mpDefaultEncoding : encoding[1]!.toUpperCase();
  }

  /// Not annotated with @useResult: since Dart 3.14 the analyzer reports
  /// unused_result for a @useResult call used as an operand of && or ||,
  /// which is how this is used.
  static bool _isLeadingBlankByte(int byte) {
    return (byte == mpSpaceByte) ||
        (byte == mpTabByte) ||
        (byte == mpCarriageReturnByte) ||
        (byte == mpLineFeedByte);
  }

  /// Whether [char] ends the encoding window. The carriage return of a Windows
  /// line break stays in the window, where it is a blank after the encoding.
  @useResult
  static bool _isEncodingDelimiter(String char) {
    return (char == mpCommentChar) || (char == mpUnixLineBreak);
  }

  @useResult
  ///
  /// With [contents], parses that text instead of reading and decoding bytes
  /// ([fileBytes] must then be `null`): the encoding comes from the text's
  /// `encoding` line, and the file's line ending is left as it is.
  ///
  /// With [targetController], parses into that controller instead of getting
  /// one from [MPGeneralController]; [forceNewController] is then ignored.
  ///
  /// Without [fileBytes] and [contents], reads [filename] from [fileSystem],
  /// which defaults to `mpLocator.mpFileSystem`.
  ///
  /// With [slicedWork], [contents] is read with pauses between its lines.
  Future<(TH2File, bool, List<String>)> parse(
    String filename, {
    Uint8List? fileBytes,
    String? contents,
    TH2FileEditController? targetController,
    Parser? alternateStartParser,
    bool trace = false,
    bool forceNewController = true,
    MPFileSystem? fileSystem,
    MPSlicedWork? slicedWork,
  }) async {
    assert(
      (contents == null) || (fileBytes == null),
      'TH2FileParser.parse: give either fileBytes or contents, not both.',
    );
    assert(
      (targetController == null) || forceNewController,
      'TH2FileParser.parse: forceNewController is ignored with a '
      'targetController.',
    );

    if (alternateStartParser == null) {
      _newRootParser(_th2FileFirstLineParser);
      _resetParsersLineage();
      _newRootParser(_th2FileParser);
    } else {
      _newRootParser(alternateStartParser);
      _resetParsersLineage();
    }
    _runTraceParser = trace;

    _th2FileEditController =
        targetController ??
        mpLocator.mpGeneralController.getTH2FileEditController(
          filename: filename,
          forceNewController: forceNewController,
        );
    _th2FileElementEditController =
        _th2FileEditController.elementEditController;
    _parsedTH2File = _th2FileEditController.th2File;
    setCurrentParent(_parsedTH2File);
    _parseErrors.clear();
    problems.clear();
    _problemLines.clear();
    _borderSourceLines.clear();
    lineStarts.clear();
    elementStartLines.clear();
    normalizations.clear();
    _keepsJunkLines = mpLocator.mpSettingsController.getBoolWithDefault(
      MPSettingID.TH2Edit_KeepJunkLines,
    );
    _shortLineTHIDs.clear();
    _textHolderByMPID.clear();
    _parsedLineCount = 0;
    _lineNumberInProgress = null;

    try {
      if (contents != null) {
        _parsedTH2File.encoding = detectEncodingFromText(contents).encoding;
        contents = _stripNul(contents);
      } else {
        if (fileBytes == null) {
          final MPFileSystem readFrom = fileSystem ?? mpLocator.mpFileSystem;

          assert(
            await readFrom.fileExists(filename),
            'The file to parse does not exist: $filename',
          );

          fileBytes = await readFrom.readAsBytes(filename);
        }

        final ({String encoding, String? lineEnding}) detected =
            detectEncodingFromBytes(fileBytes);

        _parsedTH2File.encoding = detected.encoding;
        if (detected.lineEnding != null) {
          _parsedTH2File.lineEnding = detected.lineEnding!;
        }

        contents = _decodeFile(fileBytes, _parsedTH2File.encoding);

        fileBytes = null;
      }

      _parsedLineCount = TH2TextLineEndingsAux.lineStartOffsets(contents)
          .length;

      _splitContents(contents);
    } catch (e) {
      mpLocator.mpLog.e('Failed to read file', error: e);
      _addError('Failed to read file: $e', 'pre injectContents()', '');
    }

    _scanStructureProblems();

    /// Without pauses nothing is awaited, so the file is ready at once.
    if (slicedWork == null) {
      _injectContents();
    } else {
      await _injectContentsInSlices(slicedWork);
    }

    beforeCleanUpForTesting?.call(_parsedTH2File);
    _cleanOriginalLinesInFile();
    _indexSourceLines();
    _linesCleanUp(_parsedTH2File);
    _areasCleanUp(_parsedTH2File);
    _moveLineStartsToTextHolders();

    if (_hasUnreportedOpenMultilineCommand()) {
      _addError(
        'Multiline commmands left open at end of file',
        'parse',
        'Unclosed multiline command: "${_currentParent.toString()}"',
      );
    }

    problems.sort(
      (TH2FileProblem a, TH2FileProblem b) =>
          a.lineNumber.compareTo(b.lineNumber),
    );

    return (
      _th2FileElementEditController.th2File,
      _parseErrors.isEmpty && problems.isEmpty,
      _parseErrors,
    );
  }

  /// Returns the index and length of the next line break starting at `start`.
  /// Uses a single pass via `indexOf` and avoids re-scanning from the beginning
  /// of the string, which is much faster for large files.
  (int index, int length) _findLineBreak(String content, [int start = 0]) {
    final int unixPos = content.indexOf(mpUnixLineBreak, start);

    if (unixPos == -1) {
      return (-1, 0);
    }

    // Detect CRLF by checking if the char right before '\n' is '\r'.
    if ((unixPos > start) && (content.codeUnitAt(unixPos - 1) == 13)) {
      return (unixPos - 1, 2);
    }

    return (unixPos, 1);
  }

  void _cleanOriginalLinesInFile() {
    for (final int mpID in _mpIDsToCleanOriginalLine) {
      if (!_parsedTH2File.hasElementByMPID(mpID)) {
        continue;
      }

      final THElement element = _parsedTH2File.elementByMPID(mpID);
      final THElement elementWithoutOriginalLine = element.copyWith(
        originalLineInTH2File: '',
      );
      _parsedTH2File.substituteElement(elementWithoutOriginalLine);
      _addNormalization(
        kind: TH2FileNormalizationKind.rewrittenLine,
        mpID: mpID,
      );
    }
    _mpIDsToCleanOriginalLine.clear();
  }

  /// Whether a multiline command is still open at end of file and was not
  /// already reported by [_scanStructureProblems], which reports unclosed
  /// scraps, lines and areas itself.
  bool _hasUnreportedOpenMultilineCommand() {
    if (identical(_currentParent, _parsedTH2File)) {
      return false;
    }

    THIsParentMixin parent = _currentParent;

    for (int depth = 0; depth < mpMaxParseNestingDepth; depth++) {
      if (parent is THMultiLineComment) {
        return true;
      }

      if (parent is! THElement) {
        break;
      }

      parent = (parent as THElement).parent(th2File: _parsedTH2File);
    }

    return problems.isEmpty;
  }

  void _indexSourceLines() {
    _lastStartLineByMPID.clear();
    _splittedIndexByLine.clear();

    for (final TH2ParserLineStart lineStart in lineStarts) {
      _lastStartLineByMPID[lineStart.mpID] = lineStart.line;
    }

    for (int index = 0; index < _splittedContents.length; index++) {
      _splittedIndexByLine[_splittedContents[index].lineNumber] = index;
    }
  }

  /// The source text from the first line of [element] to the last line of its
  /// last descendant, with all that is between them.
  String _sourceTextOf(THElement element, Set<int> mpIDsWithDescendants) {
    final int firstLine = elementStartLines[element.mpID]!;
    int lastLine = firstLine;

    for (final int mpID in mpIDsWithDescendants) {
      lastLine = math.max(
        lastLine,
        _lastStartLineByMPID[mpID] ?? elementStartLines[mpID]!,
      );
    }

    return _splittedContents
        .sublist(
          _splittedIndexByLine[firstLine]!,
          _splittedIndexByLine[lastLine]! + 1,
        )
        .map((MPParseableLine line) => line.originalContent)
        .join();
  }

  /// Takes [element], which the model can't hold, out of it: keeps its text or
  /// deletes it, as the setting says. [removalKind] is what the deletion is
  /// recorded as.
  void _takeOutOfModel(
    THElement element, {
    required TH2FileNormalizationKind removalKind,
  }) {
    if (_keepsJunkLines) {
      _keepAsSourceText(element);
    } else {
      _removeWithNormalization(removalKind, element);
    }
  }

  /// Replaces [element], which the model can't hold, by its source text, at
  /// the same place, so saving the file doesn't lose it.
  void _keepAsSourceText(THElement element) {
    final Set<int> replacedMPIDs = _mpIDsWithDescendants(element);
    final THIsParentMixin parent = element.parent(th2File: _parsedTH2File);
    final int position = parent.getChildPosition(element);
    final String? thID = (element is THHasOptionsMixin)
        ? MPCommandOptionAux.getID(element)
        : null;
    final THUnrecognizedCommand keptText = THUnrecognizedCommand(
      parentMPID: element.parentMPID,
      value: <dynamic>[element.elementType.name],
      thIDs: <String>[?thID],
      keptElementType: element.elementType,
      originalLineInTH2File: _sourceTextOf(element, replacedMPIDs),
    );

    _parsedTH2File.removeElement(element);
    _th2FileElementEditController.executeAddElement(
      newElement: keptText,
      parent: parent,
      childPositionInParent: position,
      isNewChild: true,
    );
    elementStartLines[keptText.mpID] = elementStartLines[element.mpID]!;

    for (final int mpID in replacedMPIDs) {
      _textHolderByMPID[mpID] = keptText.mpID;
    }
  }

  /// Makes the line starts of the elements the clean-up passes took out of
  /// the model name the element that writes their text now.
  void _moveLineStartsToTextHolders() {
    if (_textHolderByMPID.isEmpty) {
      return;
    }

    for (int index = 0; index < lineStarts.length; index++) {
      final TH2ParserLineStart lineStart = lineStarts[index];
      int mpID = lineStart.mpID;

      /// A holder can have been replaced too, as a border reference in an area
      /// left without a border.
      for (int step = 0; step < _textHolderByMPID.length; step++) {
        final int? holderMPID = _textHolderByMPID[mpID];

        if (holderMPID == null) {
          break;
        }

        mpID = holderMPID;
      }

      if (mpID != lineStart.mpID) {
        lineStarts[index] = TH2ParserLineStart(
          line: lineStart.line,
          mpID: mpID,
        );
      }
    }
  }

  void _linesCleanUp(THIsParentMixin parent) {
    final List<int> childrenMPIDs = parent.childrenMPIDs.toList();

    for (final int childMPID in childrenMPIDs) {
      final THElement child = _parsedTH2File.elementByMPID(childMPID);

      if (child is THLine) {
        _lineCleanUp(child);
      } else if (child is THScrap) {
        _linesCleanUp(child);
      }
    }
  }

  /// Joins the repeated points of [line] to the points they repeat, or deletes
  /// them, as the setting says. Takes the whole line out of the model when
  /// fewer than two points would be left.
  void _lineCleanUp(THLine line) {
    final List<({int duplicateMPID, int keptMPID})> duplicates =
        _duplicateLinePoints(line);
    final int pointCount = line.getLineSegmentMPIDs(_parsedTH2File).length;

    if (!_keepsJunkLines) {
      for (final ({int duplicateMPID, int keptMPID}) pair in duplicates) {
        _removeWithNormalization(
          TH2FileNormalizationKind.removedDuplicateLinePoint,
          _parsedTH2File.lineSegmentByMPID(pair.duplicateMPID),
        );
      }
    }

    if ((pointCount - duplicates.length) < mpMinimumLinePoints) {
      final String? thID = MPCommandOptionAux.getID(line);

      if (thID != null) {
        _shortLineTHIDs.add(thID);
      }

      _takeOutOfModel(
        line,
        removalKind: TH2FileNormalizationKind.removedShortLine,
      );

      return;
    }

    if (!_keepsJunkLines) {
      return;
    }

    for (final ({int duplicateMPID, int keptMPID}) pair in duplicates) {
      _joinDuplicateLinePoint(line, pair.keptMPID, pair.duplicateMPID);
    }
  }

  /// Takes the point [duplicateMPID] out of [line], leaving its text to the
  /// equal point [keptMPID], which writes both until it is changed.
  ///
  /// Does nothing, so [line] is drawn with both points, when the kept point
  /// couldn't write the two texts in the order they have in the file.
  void _joinDuplicateLinePoint(THLine line, int keptMPID, int duplicateMPID) {
    final THLineSegment kept = _parsedTH2File.lineSegmentByMPID(keptMPID);
    final THLineSegment duplicate = _parsedTH2File.lineSegmentByMPID(
      duplicateMPID,
    );
    final int distance =
        line.getChildPosition(duplicate) - line.getChildPosition(kept);
    final bool isDuplicateFirst = distance < 0;

    /// The options of the kept point are written after its text.
    final bool keepsOrder =
        (distance.abs() == 1) && (isDuplicateFirst || _hasNoOptions(kept));

    if (!keepsOrder ||
        kept.originalLineInTH2File.isEmpty ||
        duplicate.originalLineInTH2File.isEmpty) {
      return;
    }

    final String text = isDuplicateFirst
        ? '${duplicate.originalLineInTH2File}${kept.originalLineInTH2File}'
        : '${kept.originalLineInTH2File}${duplicate.originalLineInTH2File}';

    _parsedTH2File.removeElement(duplicate);
    _parsedTH2File.substituteElement(
      kept.copyWith(originalLineInTH2File: text),
    );
    line.resetLineSegmentsLists();
    _textHolderByMPID[duplicateMPID] = keptMPID;
  }

  /// The points of [line] that repeat the point beside them, each with the
  /// point it repeats. Of two equal points, the one without options is the
  /// duplicate; when both have options, neither is.
  List<({int duplicateMPID, int keptMPID})> _duplicateLinePoints(THLine line) {
    final List<({int duplicateMPID, int keptMPID})> duplicates =
        <({int duplicateMPID, int keptMPID})>[];
    THLineSegment? previous;

    for (final THLineSegment current in line.getLineSegments(_parsedTH2File)) {
      if ((previous == null) || !_isSameLinePoint(previous, current)) {
        previous = current;
      } else if (_hasNoOptions(current)) {
        duplicates.add((duplicateMPID: current.mpID, keptMPID: previous.mpID));
      } else if (_hasNoOptions(previous)) {
        duplicates.add((duplicateMPID: previous.mpID, keptMPID: current.mpID));
        previous = current;
      }
    }

    return duplicates;
  }

  static bool _hasNoOptions(THHasOptionsMixin element) =>
      element.optionsMap.isEmpty && element.attrOptionsMap.isEmpty;

  static bool _isSameLinePoint(THLineSegment first, THLineSegment second) {
    if ((first.elementType != second.elementType) ||
        (first.endPoint.coordinates != second.endPoint.coordinates)) {
      return false;
    }

    if ((first is THBezierCurveLineSegment) &&
        (second is THBezierCurveLineSegment)) {
      return (first.controlPoint1.coordinates ==
              second.controlPoint1.coordinates) &&
          (first.controlPoint2.coordinates == second.controlPoint2.coordinates);
    }

    return true;
  }

  /// Reports a border reference that names no line of the file. A rewritten
  /// multi-word text is an unknown area option line rather than a reference.
  void _reportUnresolvedBorder(
    THAreaBorderTHID border, {
    required bool isMissing,
  }) {
    final (int, String, bool)? origin = _borderSourceLines[border.mpID];

    if (origin == null) {
      return;
    }

    _currentLineNumber = origin.$1;
    _currentOriginalLine = origin.$2;

    if (isMissing && origin.$3) {
      _addError(
        'unrecognized area option or invalid border reference',
        '_areasCleanUp',
        'Line: "${origin.$2}"',
      );

      return;
    }

    _addProblem(
      kind: TH2FileProblemKind.invalidBorderReference,
      detail: isMissing
          ? 'Area border line not found: ${border.thID}'
          : 'Area border reference is not a line: ${border.thID}',
    );
  }

  /// Makes a border reference name its line's stored id, so every later
  /// lookup can compare them directly. Tried in order:
  ///
  /// * the reference already is the id of a line;
  /// * a Therion `name@survey` reference: Therion only accepts a border line
  ///   of the area's own scrap, so inside one file it can only mean the line
  ///   `name`. The original text is kept for writing;
  /// * the reference spells the invalid id of a line that Mapiah rewrote into
  ///   a valid ext_keyword (for example `-id b@1`, stored as `b_1`). The
  ///   reference is rewritten the same way, also when the file is written.
  void _resolveBorderReference(THAreaBorderTHID border) {
    final String reference = border.thID;

    if (_isLineTHID(reference)) {
      return;
    }

    final String objectName = THIDAux.objectNamePart(reference);

    if ((objectName != reference) && _isLineTHID(objectName)) {
      _parsedTH2File.substituteElement(border.copyWith(thID: objectName));

      return;
    }

    final String repairedReference = THIDAux.toExtKeyword(reference);

    if ((repairedReference != reference) && _isLineTHID(repairedReference)) {
      _parsedTH2File.substituteElement(
        border.copyWith(thID: repairedReference, originalLineInTH2File: ''),
      );
      _addNormalization(
        kind: TH2FileNormalizationKind.rewrittenLine,
        mpID: border.mpID,
      );
    }
  }

  bool _isLineTHID(String thID) {
    return _parsedTH2File.hasElementByTHID(thID) &&
        (_parsedTH2File.elementByTHID(thID) is THLine);
  }

  /// Whether [reference] names, in any of the ways [_resolveBorderReference]
  /// accepts, a line with fewer than two points.
  bool _isShortLineReference(String reference) {
    return _shortLineTHIDs.contains(reference) ||
        _shortLineTHIDs.contains(THIDAux.objectNamePart(reference)) ||
        _shortLineTHIDs.contains(THIDAux.toExtKeyword(reference));
  }

  void _areasCleanUp(THIsParentMixin parent) {
    final List<int> childrenMPIDs = parent.childrenMPIDs.toList();

    for (final int chidlMPID in childrenMPIDs) {
      final THElement child = _parsedTH2File.elementByMPID(chidlMPID);

      if (child is THArea) {
        final List<int> childrenMPIDs = child.childrenMPIDs.toList();

        for (final int childMPID in childrenMPIDs) {
          final THElement border = _parsedTH2File.elementByMPID(childMPID);

          if (border is! THAreaBorderTHID) {
            continue;
          }

          _resolveBorderReference(border);

          final THAreaBorderTHID resolvedBorder =
              _parsedTH2File.elementByMPID(border.mpID) as THAreaBorderTHID;

          if (!_parsedTH2File.hasElementByTHID(resolvedBorder.thID)) {
            if (_isShortLineReference(resolvedBorder.thID)) {
              _takeOutOfModel(
                resolvedBorder,
                removalKind: TH2FileNormalizationKind.removedBorderOfShortLine,
              );

              continue;
            }

            _reportUnresolvedBorder(resolvedBorder, isMissing: true);
            _parsedTH2File.removeElement(resolvedBorder);

            continue;
          }

          final THElement line = _parsedTH2File.elementByTHID(
            resolvedBorder.thID,
          );

          if (line is! THLine) {
            _reportUnresolvedBorder(resolvedBorder, isMissing: false);
            _parsedTH2File.removeElement(resolvedBorder);
          }
        }

        child.clearAreaXLineInfo();

        if (child.getAreaBorderTHIDMPIDs(_parsedTH2File).isEmpty) {
          _takeOutOfModel(
            child,
            removalKind: TH2FileNormalizationKind.removedEmptyArea,
          );
        }
      } else if (child is THScrap) {
        _areasCleanUp(child);
      }
    }
  }

  /// Splits [contents] into logical lines as Therion's `thinput::read_line`
  /// does: a physical line whose last non-whitespace character is a backslash
  /// continues on the next physical line. The backslash and the trailing
  /// whitespace are dropped and the next line is appended with no separator.
  /// Nothing else continues a line: comments, double quotes and square
  /// brackets are handled by the grammar inside one logical line.
  void _splitContents(String contents) {
    _splittedContents.clear();

    int offset = 0;
    int lineNumber = 1;

    while (offset < contents.length) {
      String toParse = '';
      String original = '';

      while (offset < contents.length) {
        final (int lineBreakIndex, int lineBreakLength) = _findLineBreak(
          contents,
          offset,
        );
        final int lineEnd = (lineBreakIndex == -1)
            ? contents.length
            : lineBreakIndex;
        final int nextOffset = (lineBreakIndex == -1)
            ? contents.length
            : lineBreakIndex + lineBreakLength;
        final String physicalLine = GrammarUtils.trimRightTherion(
          contents.substring(offset, lineEnd),
        );

        original += contents.substring(offset, nextOffset);
        offset = nextOffset;

        if (physicalLine.endsWith('\\')) {
          toParse += physicalLine.substring(0, physicalLine.length - 1);

          continue;
        }

        toParse += physicalLine;

        break;
      }

      _splittedContents.add(
        MPParseableLine(
          toParse: toParse,
          originalContent: original,
          lineNumber: lineNumber,
        ),
      );
      lineNumber += '\n'.allMatches(original).length;
    }
  }
}

/// The bytes of a TH2 file aren't valid in the encoding it declares.
class TH2SourceDecodingException implements Exception {
  /// The detected Therion encoding name.
  final String encoding;

  /// Whether Mapiah knows [encoding]. When it doesn't, the bytes were decoded
  /// as UTF-8.
  final bool isKnownEncoding;

  /// The decoder's exception.
  final FormatException cause;

  const TH2SourceDecodingException({
    required this.encoding,
    required this.isKnownEncoding,
    required this.cause,
  });

  @override
  String toString() =>
      'TH2SourceDecodingException: not valid $encoding text'
      '${isKnownEncoding ? '' : ' (unknown encoding, decoded as UTF-8)'}: '
      '$cause';
}

class MPParseableLine {
  final String toParse;
  final String originalContent;
  final int lineNumber;

  MPParseableLine({
    required this.toParse,
    required this.originalContent,
    this.lineNumber = 1,
  });
}
