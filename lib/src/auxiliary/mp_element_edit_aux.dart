// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io' show File;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:mapiah/src/auxiliary/mp_directory_aux.dart';
import 'package:mapiah/src/auxiliary/mp_numeric_aux.dart';
import 'package:mapiah/src/auxiliary/mp_simplify_straight_to_bezier.dart';
import 'package:mapiah/src/auxiliary/mp_straight_line_simplification_aux.dart';
import 'package:mapiah/src/commands/mp_command.dart';
import 'package:mapiah/src/commands/types/mp_command_description_type.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/mixins/th_is_parent_mixin.dart';
import 'package:mapiah/src/elements/parts/th_position_part.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/types/mp_end_control_point_type.dart';

class MPElementEditAux {
  static THStraightLineSegment createStraightLineSegmentFromCanvasCoordinates({
    required Offset endPointCanvasCoordinates,
    required int lineMPID,
    required TH2FileEditController th2FileEditController,
  }) {
    final THStraightLineSegment lineSegment = THStraightLineSegment(
      parentMPID: lineMPID,
      endPoint: THPositionPart(
        coordinates: endPointCanvasCoordinates,
        decimalPositions: th2FileEditController.currentDecimalPositions,
      ),
    );

    return lineSegment;
  }

  static THStraightLineSegment createStraightLineSegmentFromScreenCoordinates({
    required Offset endPointScreenCoordinates,
    required int lineMPID,
    required TH2FileEditController th2FileEditController,
  }) {
    final Offset endPointCanvasCoordinates = th2FileEditController
        .offsetScreenToCanvas(endPointScreenCoordinates);

    return createStraightLineSegmentFromCanvasCoordinates(
      endPointCanvasCoordinates: endPointCanvasCoordinates,
      lineMPID: lineMPID,
      th2FileEditController: th2FileEditController,
    );
  }

  static THBezierCurveLineSegment
  getBezierCurveLineSegmentFromStraightLineSegment({
    required Offset start,
    required THStraightLineSegment straightLineSegment,
    int? decimalPositions,
  }) {
    final Offset end = straightLineSegment.endPoint.coordinates;
    final double dxThird = (end.dx - start.dx) / 3;
    final double dyThird = (end.dy - start.dy) / 3;
    final Offset controlPoint1 = Offset(start.dx + dxThird, start.dy + dyThird);
    final Offset controlPoint2 = Offset(
      controlPoint1.dx + dxThird,
      controlPoint1.dy + dyThird,
    );

    return THBezierCurveLineSegment.forCWJM(
      mpID: straightLineSegment.mpID,
      parentMPID: straightLineSegment.parentMPID,
      endPoint: straightLineSegment.endPoint,
      controlPoint1: THPositionPart(
        coordinates: controlPoint1,
        decimalPositions: decimalPositions,
      ),
      controlPoint2: THPositionPart(
        coordinates: controlPoint2,
        decimalPositions: decimalPositions,
      ),
      optionsMap: straightLineSegment.optionsMap,
      attrOptionsMap: straightLineSegment.attrOptionsMap,
      originalLineInTH2File: '',
    );
  }

  static bool isEndPoint(MPEndControlPointType type) {
    return ((type == MPEndControlPointType.endPointStraight) ||
        (type == MPEndControlPointType.endPointBezierCurve));
  }

  static bool isControlPoint(MPEndControlPointType type) {
    return ((type == MPEndControlPointType.controlPoint1) ||
        (type == MPEndControlPointType.controlPoint2));
  }

  static Offset? moveMirrorControlPoint(
    MPMoveControlPointSmoothInfo moveControlPointSmoothInfo,
    Offset point,
  ) {
    final Offset junction = moveControlPointSmoothInfo.junction!;
    final Offset newDirectionVector = point - junction;
    final double newDirectionVectorDistance = newDirectionVector.distance;

    if (newDirectionVectorDistance == 0) {
      return null;
    }

    final Offset newUnitDirection = Offset(
      newDirectionVector.dx / newDirectionVectorDistance,
      newDirectionVector.dy / newDirectionVectorDistance,
    );
    final double currentLength =
        moveControlPointSmoothInfo.adjacentControlPointLength!;
    final Offset newAdjacentControlPointPosition =
        junction - newUnitDirection * currentLength;

    return newAdjacentControlPointPosition;
  }

  static Offset moveControlPointInLine(
    MPMoveControlPointSmoothInfo moveControlPointSmoothInfo,
    Offset point,
  ) {
    final Offset start = moveControlPointSmoothInfo.straightStart!;
    final Offset junction = moveControlPointSmoothInfo.junction!;
    final Offset line = moveControlPointSmoothInfo.straightLine!;
    final Offset toPoint = point - start;
    final double lineDx = line.dx;
    final double lineDy = line.dy;
    final double t =
        (toPoint.dx * lineDx + toPoint.dy * lineDy) /
        (lineDx * lineDx + lineDy * lineDy);
    final Offset newPosition = (t > 1.0) ? start + line * t : junction;

    return newPosition;
  }

  static List<THBezierCurveLineSegment> getSmoothedBezierLineSegments({
    required THBezierCurveLineSegment lineSegment,
    required THBezierCurveLineSegment nextLineSegment,
    required TH2File th2File,
  }) {
    final List<THBezierCurveLineSegment> smoothedSegments = [];
    final Offset junction = lineSegment.endPoint.coordinates;
    final MPAlignedBezierHandlesWeightedResult? result =
        alignAdjacentBezierHandlesWeighted(
          junction: junction,
          currentControlPoint2: lineSegment.controlPoint2.coordinates,
          nextControlPoint1: nextLineSegment.controlPoint1.coordinates,
        );

    // If unchanged (either length zero), return empty list of modified line
    // segments.
    if (result == null) {
      return smoothedSegments;
    }

    final THBezierCurveLineSegment newLineSegment = lineSegment.copyWith(
      controlPoint2: THPositionPart(
        coordinates: result.newCurrentControlPoint2,
      ),
      originalLineInTH2File: '',
    );
    final THBezierCurveLineSegment newNextLineSegment = nextLineSegment
        .copyWith(
          controlPoint1: THPositionPart(
            coordinates: result.newNextControlPoint1,
          ),
          originalLineInTH2File: '',
        );

    smoothedSegments.add(newLineSegment);
    smoothedSegments.add(newNextLineSegment);

    return smoothedSegments;
  }

  /// Separate helper: returns null if either handle length is zero (no change),
  /// otherwise a result with the re-aligned control points using
  /// length-weighted direction.
  static MPAlignedBezierHandlesWeightedResult?
  alignAdjacentBezierHandlesWeighted({
    required Offset junction,
    required Offset currentControlPoint2,
    required Offset nextControlPoint1,
    double epsilon = mpDoubleComparisonEpsilon,
  }) {
    final Offset vCurrentControlPoint2 =
        currentControlPoint2 -
        junction; // Outgoing from junction (left segment)
    final Offset vNextControlPoint1 =
        junction - nextControlPoint1; // Outgoing from junction (right segment)
    final double lenCurrentControlPoint2 = vCurrentControlPoint2.distance;
    final double lenNextControlPoint1 = vNextControlPoint1.distance;

    if (lenCurrentControlPoint2 == 0 || lenNextControlPoint1 == 0) {
      return null;
    }

    Offset dirVector =
        vCurrentControlPoint2 +
        vNextControlPoint1; // Weighted by length inherently.
    double dirLen = dirVector.distance;

    if (dirLen < epsilon) {
      dirVector = (lenCurrentControlPoint2 >= lenNextControlPoint1)
          ? vCurrentControlPoint2
          : vNextControlPoint1;
      dirLen = dirVector.distance;
    }

    final Offset dir = Offset(dirVector.dx / dirLen, dirVector.dy / dirLen);
    final Offset newC2 = junction + dir * lenCurrentControlPoint2;
    final Offset newC1 = junction - dir * lenNextControlPoint1;

    return MPAlignedBezierHandlesWeightedResult(
      newCurrentControlPoint2: newC2,
      newNextControlPoint1: newC1,
    );
  }

  static Offset? getControlPointAlignedToStraight({
    required Offset controlPoint,
    required Offset startStraightLineSegment,
    required Offset junction,
    required TH2File th2File,
  }) {
    final Offset straightLineVector = junction - startStraightLineSegment;
    final Offset controlPointVector = controlPoint - junction;
    final double straightLineDistance = straightLineVector.distance;
    final double controlPointDistance = controlPointVector.distance;

    if (straightLineDistance == 0 || controlPointDistance == 0) {
      return null;
    }

    final Offset straightLineDirection = Offset(
      straightLineVector.dx / straightLineDistance,
      straightLineVector.dy / straightLineDistance,
    );

    final Offset newControlPoint =
        junction + straightLineDirection * controlPointDistance;

    return newControlPoint;
  }

  /// Creates the line segment that closes the line made of [lineSegments], from
  /// its last line point to its first one, or returns null if they coincide or
  /// the line has less than two line points.
  ///
  /// The new line segment is straight if the first and the last line segments
  /// of the line are. Otherwise it is a Bézier curve, smooth only where it
  /// meets a Bézier curve: where it meets a straight line segment, its handle
  /// points to its other end, as a straight line segment would.
  static THLineSegment? createClosingLineSegment({
    required int lineMPID,
    required List<THLineSegment> lineSegments,
  }) {
    if (lineSegments.length < 2) {
      return null;
    }

    /// The first element of [lineSegments] is only the start of the line: the
    /// first line segment goes from it to the second one.
    final THPositionPart lineStart = lineSegments.first.endPoint;
    final THLineSegment firstLineSegment = lineSegments[1];
    final THLineSegment lastLineSegment = lineSegments.last;
    final Offset start = lineStart.coordinates;
    final Offset end = lastLineSegment.endPoint.coordinates;
    final Offset gap = start - end;

    if (gap.distanceSquared <= mpDoubleComparisonEpsilonSquared) {
      return null;
    }

    if ((firstLineSegment is THStraightLineSegment) &&
        (lastLineSegment is THStraightLineSegment)) {
      return THStraightLineSegment(
        parentMPID: lineMPID,
        endPoint: lineStart.copyWith(),
      );
    }

    final Offset lastLineSegmentStart =
        lineSegments[lineSegments.length - 2].endPoint.coordinates;
    final Offset endDirection = _firstDirection(
      from: end,
      towards: <Offset>[
        if (lastLineSegment is THBezierCurveLineSegment) ...<Offset>[
          lastLineSegment.controlPoint2.coordinates,
          lastLineSegment.controlPoint1.coordinates,
          lastLineSegmentStart,
        ],
      ],
      fallback: -gap,
    );
    final Offset startDirection = _firstDirection(
      from: start,
      towards: <Offset>[
        if (firstLineSegment is THBezierCurveLineSegment) ...<Offset>[
          firstLineSegment.controlPoint1.coordinates,
          firstLineSegment.controlPoint2.coordinates,
          firstLineSegment.endPoint.coordinates,
        ],
      ],
      fallback: gap,
    );
    final double handleLength =
        gap.distance * mpClosingBezierHandleLengthFactor;

    /// Both directions point away from the new line segment, so the handles go
    /// the other way.
    return THBezierCurveLineSegment(
      parentMPID: lineMPID,
      controlPoint1: THPositionPart(
        coordinates: end - (endDirection * handleLength),
      ),
      controlPoint2: THPositionPart(
        coordinates: start - (startDirection * handleLength),
      ),
      endPoint: lineStart.copyWith(),
    );
  }

  /// The unit vector from [from] to the first point of [towards] that doesn't
  /// coincide with it, or that of [fallback], which can't be zero, if all do.
  static Offset _firstDirection({
    required Offset from,
    required List<Offset> towards,
    required Offset fallback,
  }) {
    assert(fallback != Offset.zero);

    for (final Offset point in towards) {
      final Offset vector = point - from;

      if (vector.distanceSquared > mpDoubleComparisonEpsilonSquared) {
        return vector / vector.distance;
      }
    }

    return fallback / fallback.distance;
  }

  static Future<ui.Image> getRasterImageFrameInfo(
    TH2FileEditController th2FileEditController,
    String imageFilename,
  ) {
    final String resolvedPath = MPDirectoryAux.getResolvedPath(
      th2FileEditController.th2File.filename,
      imageFilename,
    );

    final File file = File(resolvedPath);

    if (file.existsSync()) {
      final Uint8List bytes = file.readAsBytesSync();

      return ui
          .instantiateImageCodec(bytes)
          .then((ui.Codec codec) => codec.getNextFrame())
          .then((ui.FrameInfo frame) => frame.image);
    } else {
      return rootBundle
          .load('assets/images/image_not_found.png')
          .then(
            (ByteData assetData) =>
                ui.instantiateImageCodec(assetData.buffer.asUint8List()),
          )
          .then((ui.Codec codec) => codec.getNextFrame())
          .then((ui.FrameInfo frame) => frame.image);
    }
  }

  /// Normalizes a string to be a valid THID (matching /^[a-zA-Z0-9_][a-zA-Z0-9_\-]*$/).
  /// - Removes invalid leading characters.
  /// - Replaces invalid characters with '_'.
  static String normalizeToTHID(String input) {
    if (input.isEmpty) return '';

    // Remove invalid leading characters
    String normalized = input.replaceFirst(RegExp(r'^[^a-zA-Z0-9_]+'), '');

    // Replace invalid characters in the rest of the string with '_'
    normalized = normalized.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');

    return normalized;
  }

  /// Returns the next station name derived from [referenceStationName].
  ///
  /// The station name is split into a unique part and an optional survey
  /// suffix after `@`. The last incrementable token in the unique part is
  /// incremented, preserving the survey suffix when present.
  static String createNextStationName(String referenceStationName) {
    if (referenceStationName.isEmpty) {
      return '0';
    }

    final List<String> stationNameParts = referenceStationName.split('@');
    final String uniquePart = stationNameParts.first;
    final String surveyPart = stationNameParts.skip(1).join('@');

    if (uniquePart.isEmpty) {
      if (surveyPart.isEmpty) {
        return '1';
      }

      return '1@$surveyPart';
    }

    final _MPIncrementablePart? lastIncrementablePart =
        _getLastIncrementablePart(uniquePart);
    final String incrementedUniquePart = (lastIncrementablePart == null)
        ? '${uniquePart}1'
        : _replaceIncrementablePart(
            uniquePart: uniquePart,
            incrementablePart: lastIncrementablePart,
          );

    if (surveyPart.isEmpty) {
      return incrementedUniquePart;
    }

    return '$incrementedUniquePart@$surveyPart';
  }

  /// Returns the last incrementable token found in [uniquePart].
  ///
  /// If the unique part ends with letters or digits, the trailing token of the
  /// same kind is used. Otherwise, there is no explicit incrementable token.
  static _MPIncrementablePart? _getLastIncrementablePart(String uniquePart) {
    assert(uniquePart.isNotEmpty);

    final String lastChar = uniquePart[uniquePart.length - 1];
    final _MPIncrementablePartType? trailingType = _getIncrementablePartType(
      lastChar,
    );

    if (trailingType == null) {
      return null;
    }

    return _getTrailingIncrementablePart(uniquePart, trailingType);
  }

  /// Returns the trailing incrementable token of [type] from [uniquePart].
  static _MPIncrementablePart _getTrailingIncrementablePart(
    String uniquePart,
    _MPIncrementablePartType type,
  ) {
    assert(uniquePart.isNotEmpty);

    int start = uniquePart.length - 1;

    while ((start > 0) &&
        (_getIncrementablePartType(uniquePart[start - 1]) == type)) {
      start--;
    }

    final String value = uniquePart.substring(start);

    return _MPIncrementablePart(start: start, value: value);
  }

  /// Replaces [incrementablePart] in [uniquePart] with its incremented value.
  static String _replaceIncrementablePart({
    required String uniquePart,
    required _MPIncrementablePart incrementablePart,
  }) {
    final String incrementedValue = _incrementIncrementablePart(
      incrementablePart.value,
    );

    final String prefix = uniquePart.substring(0, incrementablePart.start);
    final int incrementablePartEnd =
        incrementablePart.start + incrementablePart.value.length;
    final String suffix = uniquePart.substring(incrementablePartEnd);

    return '$prefix$incrementedValue$suffix';
  }

  /// Increments an incrementable [value].
  static String _incrementIncrementablePart(String value) {
    assert(value.isNotEmpty);

    final _MPIncrementablePartType type = _getIncrementablePartType(value[0])!;

    switch (type) {
      case _MPIncrementablePartType.uppercase:
        return _incrementAlphabeticPart(
          value,
          baseCodeUnit: 65,
          maxCodeUnit: 90,
        );
      case _MPIncrementablePartType.lowercase:
        return _incrementAlphabeticPart(
          value,
          baseCodeUnit: 97,
          maxCodeUnit: 122,
        );
      case _MPIncrementablePartType.digits:
        return _incrementNumericPart(value);
    }
  }

  /// Increments the last alphabetic character of [value].
  ///
  /// When the last character reaches the maximum letter, the value grows by
  /// appending the base letter instead of carrying to the left.
  static String _incrementAlphabeticPart(
    String value, {
    required int baseCodeUnit,
    required int maxCodeUnit,
  }) {
    assert(value.isNotEmpty);

    final List<int> codeUnits = value.codeUnits.toList();
    final int lastIndex = codeUnits.length - 1;

    if (codeUnits[lastIndex] < maxCodeUnit) {
      codeUnits[lastIndex]++;

      return String.fromCharCodes(codeUnits);
    }

    return String.fromCharCodes(<int>[...codeUnits, baseCodeUnit]);
  }

  /// Increments a numeric [value] while preserving zero padding.
  static String _incrementNumericPart(String value) {
    assert(value.isNotEmpty);

    final BigInt incrementedValue = BigInt.parse(value) + BigInt.one;
    final String incrementedText = incrementedValue.toString();

    if (incrementedText.length >= value.length) {
      return incrementedText;
    }

    return incrementedText.padLeft(value.length, '0');
  }

  /// Returns the incrementable token type for [character], or null otherwise.
  static _MPIncrementablePartType? _getIncrementablePartType(String character) {
    assert(character.length == 1);

    final int codeUnit = character.codeUnitAt(0);

    if ((codeUnit >= 65) && (codeUnit <= 90)) {
      return _MPIncrementablePartType.uppercase;
    }

    if ((codeUnit >= 97) && (codeUnit <= 122)) {
      return _MPIncrementablePartType.lowercase;
    }

    if ((codeUnit >= 48) && (codeUnit <= 57)) {
      return _MPIncrementablePartType.digits;
    }

    return null;
  }

  /// Returns true if [input] matches extended keyword rules (th_is_extkeyword):
  /// - First char: letters A-Z/a-z, digits 0-9, underscore `_`, hyphen `-`, slash `/`.
  /// - Additionally (only after the first character): single quote `'`, dot `.`, plus `+`,
  ///   asterisk `*`, comma `,` are allowed.
  static bool isExtKeyword(String input) {
    if (input.isEmpty) return false;

    // Regex explanation:
    // ^[A-Za-z0-9_\/-]                       -> first char allowed set
    // [A-Za-z0-9_\/\-\'.\+\*,]*$         -> subsequent chars allow extra symbols
    final RegExp re = RegExp(r"^[A-Za-z0-9_\/-][A-Za-z0-9_\/'\-.\+\*,]*$");

    return re.hasMatch(input);
  }

  /// Returns true if [input] matches keyword rules (th_is_keyword):
  /// - Letters A-Z/a-z, digits 0-9, underscore `_`, hyphen `-` (but not starting with `-`).
  static bool isKeyword(String input) {
    if (input.isEmpty) return false;

    // ^[A-Za-z0-9_][A-Za-z0-9_\-]*$ ensures it doesn't start with '-' but allows '-' later
    final RegExp re = RegExp(r'^[A-Za-z0-9_][A-Za-z0-9_\-]*$');

    return re.hasMatch(input);
  }

  static List<int> getEmptyLinesAfter({
    required TH2File th2File,
    required THIsParentMixin parent,
    required int positionInParent,
  }) {
    final List<int> emptyLinesAfter = [];
    final List<int> siblingsMPIDs = parent.childrenMPIDs;

    for (int i = positionInParent + 1; i < siblingsMPIDs.length; i++) {
      final int siblingMPID = siblingsMPIDs[i];
      final THElementType siblingElementType = th2File.getElementTypeByMPID(
        siblingMPID,
      );

      if (siblingElementType == THElementType.emptyLine) {
        emptyLinesAfter.add(siblingMPID);
      } else {
        break;
      }
    }

    return emptyLinesAfter;
  }

  static String getFilenameFromPath(String path) {
    // Handles both '/' and '\' as separators
    return path.split(RegExp(r'[\\/]+')).last;
  }

  static void addOptionToElement({
    required THCommandOption option,
    required THHasOptionsMixin element,
    TH2File? th2File,
  }) {
    final bool elementUpdated = element.addUpdateOption(option);

    if (elementUpdated && (th2File != null)) {
      th2File.substituteElement(element);
    }
  }

  static MPCommand getReplaceLineSegmentsCommand({
    required THLine originalLine,
    required TH2File th2File,
    required List<THLineSegment> newLineSegmentsList,
    MPCommandDescriptionType descriptionType =
        MPCommandDescriptionType.replaceLineSegments,
  }) {
    final List<({THLineSegment lineSegment, int lineSegmentPosition})>
    originalLineSegments = originalLine.getLineSegmentsChildPositionList(
      th2File,
    );
    final List<({THLineSegment lineSegment, int lineSegmentPosition})>
    newLineSegments = convertTHLineSegmentListToLineSegmentWithPositionList(
      newLineSegmentsList,
    );
    final MPCommand replaceCommand = MPReplaceLineSegmentsCommand(
      lineMPID: originalLine.mpID,
      originalLineSegments: originalLineSegments,
      newLineSegments: newLineSegments,
      descriptionType: descriptionType,
    );

    return replaceCommand;
  }

  static List<({THLineSegment lineSegment, int lineSegmentPosition})>
  convertTHLineSegmentListToLineSegmentWithPositionList(
    List<THLineSegment> lineSegmentsList,
  ) {
    final List<({THLineSegment lineSegment, int lineSegmentPosition})>
    lineSegmentsWithPosition = lineSegmentsList
        .map<({THLineSegment lineSegment, int lineSegmentPosition})>(
          (s) => (
            lineSegment: s,
            lineSegmentPosition: mpAddChildAtEndMinusOneOfParentChildrenList,
          ),
        )
        .toList();

    return lineSegmentsWithPosition;
  }

  static MPCommand?
  getSimplifyCommandForStraightLineSegmentsConvertedToBezierCurves({
    required TH2File th2File,
    required THLine originalLine,
    required List<THLineSegment> originalLineSegmentsList,
    required double accuracy,
    required int decimalPositions,
  }) {
    final List<THLineSegment> bezierLineSegments =
        mpConvertTHStraightToTHBezierLineSegments(
          originalStraightLineSegmentsList: originalLineSegmentsList,
          accuracy: accuracy,
          decimalPositions: decimalPositions,
        );
    final List<({THLineSegment lineSegment, int lineSegmentPosition})>
    newLineSegments =
        MPElementEditAux.convertTHLineSegmentListToLineSegmentWithPositionList(
          bezierLineSegments,
        );
    final List<({THLineSegment lineSegment, int lineSegmentPosition})>
    originalLineSegments = originalLine.getLineSegmentsChildPositionList(
      th2File,
    );
    final MPCommand simplifyCommand = MPReplaceLineSegmentsCommand(
      lineMPID: originalLine.mpID,
      originalLineSegments: originalLineSegments,
      newLineSegments: newLineSegments,
    );

    return simplifyCommand;
  }

  static List<THLineSegment>
  mpSimplifyBezierCurveLineSegmentsToStraightLineSegments({
    required TH2File th2File,
    required THLine originalLine,
    required List<THLineSegment> originalLineSegmentsList,
    required double convertToStraightRefTolerance,
    required double accuracy,
    required int decimalPositions,
  }) {
    if (originalLineSegmentsList.length <= 1) {
      return originalLineSegmentsList;
    }

    // Strategy:
    // 1) Ensure first segment is a straight "move-to" point (defines start).
    // 2) For each following segment:
    //    - If straight: keep it.
    //    - If Bézier: flatten adaptively using de Casteljau with a large
    //      flatness tolerance eps = accuracy * 10, and emit straight segments
    //      approximating the curve.

    final double tolerance =
        convertToStraightRefTolerance * mpConvertBezierToStraightFactor;
    final double toleranceSquared = tolerance * tolerance;
    final List<THLineSegment> straightSegments = <THLineSegment>[];

    // 1) First segment defines the starting point; ensure it's straight.
    final THLineSegment firstSeg = originalLineSegmentsList.first;

    straightSegments.add(
      firstSeg is THStraightLineSegment
          ? firstSeg
          : THStraightLineSegment(
              parentMPID: firstSeg.parentMPID,
              endPoint: firstSeg.endPoint,
              optionsMap: firstSeg.optionsMap,
              attrOptionsMap: firstSeg.attrOptionsMap,
            ),
    );

    Offset start = firstSeg.endPoint.coordinates;

    // 2) Convert remaining segments.
    for (final THLineSegment seg in originalLineSegmentsList.skip(1)) {
      if (seg is THStraightLineSegment) {
        straightSegments.add(seg);
        start = seg.endPoint.coordinates;
      } else if (seg is THBezierCurveLineSegment) {
        final Offset p0 = start;
        final Offset p1 = seg.controlPoint1.coordinates;
        final Offset p2 = seg.controlPoint2.coordinates;
        final Offset p3 = seg.endPoint.coordinates;
        final List<Offset> endPoints = MPNumericAux.flattenCubic(
          p0,
          p1,
          p2,
          p3,
          toleranceSquared,
        );
        endPoints.removeLast();
        for (final Offset endPoint in endPoints) {
          straightSegments.add(
            THStraightLineSegment(
              parentMPID: seg.parentMPID,
              endPoint: THPositionPart(
                coordinates: endPoint,
                decimalPositions: decimalPositions,
              ),
            ),
          );
        }
        straightSegments.add(
          THStraightLineSegment(
            parentMPID: seg.parentMPID,
            endPoint: seg.endPoint,
            optionsMap: seg.optionsMap,
            attrOptionsMap: seg.attrOptionsMap,
          ),
        );
        start = p3;
      } else {
        throw Exception(
          'Unsupported line segment type for simplification to straight lines at MPEditElementAux.flattenCubic().',
        );
      }
    }

    final List<THLineSegment> simplifiedLineSegments =
        MPStraightLineSimplificationAux.raumerDouglasPeuckerIterative(
          originalStraightLineSegments: straightSegments,
          accuracy: accuracy,
        );

    return simplifiedLineSegments;
  }
}

class MPAlignedBezierHandlesWeightedResult {
  final Offset newCurrentControlPoint2;
  final Offset newNextControlPoint1;

  const MPAlignedBezierHandlesWeightedResult({
    required this.newCurrentControlPoint2,
    required this.newNextControlPoint1,
  });
}

enum _MPIncrementablePartType { uppercase, lowercase, digits }

/// Stores one incrementable token slice extracted from a station unique part.
class _MPIncrementablePart {
  /// Zero-based index where the incrementable token starts in the original
  /// unique-part string.
  final int start;

  /// The incrementable token text extracted from `substring(start, end)`.
  final String value;

  const _MPIncrementablePart({required this.start, required this.value});
}

class MPMoveControlPointSmoothInfo {
  final bool shouldSmooth;
  final bool? isAdjacentStraight;
  final THBezierCurveLineSegment? adjacentLineSegment;
  final THBezierCurveLineSegment lineSegment;
  final MPEndControlPointType controlPointType;
  final Offset? straightLine;
  final Offset? straightStart;
  final Offset? junction;
  final double? adjacentControlPointLength;

  MPMoveControlPointSmoothInfo({
    required this.shouldSmooth,
    this.isAdjacentStraight,
    this.adjacentLineSegment,
    required this.lineSegment,
    required this.controlPointType,
    this.straightLine,
    this.straightStart,
    this.junction,
    this.adjacentControlPointLength,
  }) {
    if (shouldSmooth) {
      assert(isAdjacentStraight != null);
      assert(junction != null);
      if (isAdjacentStraight!) {
        assert(straightLine != null);
        assert(straightStart != null);
      } else {
        assert(adjacentLineSegment != null);
        assert(adjacentControlPointLength != null);
      }
    }
  }
}

class MPSingleTypeLineSegmentList {
  final THElementType type;
  final List<THLineSegment> lineSegments;

  MPSingleTypeLineSegmentList({required this.type, required this.lineSegments});
}
