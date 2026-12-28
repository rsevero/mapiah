// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:mapiah/src/commands/mp_command.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/types/mp_end_control_point_type.dart';

/// Tells which elements a command, or a text edit, changes.
class MPCommandChangedElementsAux {
  static const String _elementsKey = 'elementByMPID';

  static const Set<String> _mpIDKeys = <String>{
    'childrenMPIDs',
    'mpID',
    'parentMPID',
  };

  static final Set<String> _selectableTypes = <String>{
    THElementType.area.name,
    THElementType.line.name,
    THElementType.point.name,
  };

  static final Set<String> _childTypes = <String>{
    THElementType.areaBorderTHID.name,
    THElementType.bezierCurveLineSegment.name,
    THElementType.straightLineSegment.name,
  };

  /// The MPIDs of the elements [command] changes, adds, moves or removes, with
  /// the line or area in place of its children. Empty lines don't count, nor
  /// do the order of the images or of the scraps and the file's encoding.
  static Set<int> changedElementMPIDs(
    MPCommand command, {
    required TH2File th2File,
  }) {
    final Set<int> mpIDs = <int>{};

    void addExisting(int mpID) {
      final THElement? element = th2File.tryElementByMPID(mpID);

      mpIDs.add(
        (element == null) ? mpID : _lineOrAreaOf(element, th2File: th2File),
      );
    }

    void addNew(THElement element) =>
        mpIDs.add(_lineOrAreaOf(element, th2File: th2File));

    switch (command) {
      case MPMultipleElementsCommand():
        for (final MPCommand subCommand in command.commandsList) {
          mpIDs.addAll(changedElementMPIDs(subCommand, th2File: th2File));
        }
      case MPAddAreaCommand():
        addNew(command.newArea);
      case MPAddAreaBorderTHIDCommand():
        addNew(command.newAreaBorderTHID);
      case MPAddElementCommand():
        addNew(command.newElement);
      case MPAddImageInsertConfigCommand():
        addNew(command.newImageInsertConfig);
      case MPAddLineCommand():
        addNew(command.newLine);
      case MPAddLineSegmentCommand():
        addNew(command.newLineSegment);
      case MPAddPointCommand():
        addNew(command.newPoint);
      case MPAddScrapCommand():
        addNew(command.newScrap);
      case MPEditAreaTypeCommand():
        addExisting(command.areaMPID);
      case MPEditLineSegmentCommand():
        addNew(command.newLineSegment);
      case MPEditLineTypeCommand():
        addExisting(command.lineMPID);
      case MPEditPointTypeCommand():
        addExisting(command.pointMPID);
      case MPEditScrapTHIDCommand():
        addExisting(command.scrapMPID);
      case MPMoveAreaCommand():
        addExisting(command.areaMPID);
      case MPMoveBezierLineSegmentCommand():
        addExisting(command.lineSegmentMPID);
      case MPMoveElementsCommand():
        for (final MPElementMove move in command.moves) {
          addExisting(move.elementMPID);
        }
      case MPMoveImageInsertConfigCommand():
        addExisting(command.imageMPID);
      case MPMoveLineCommand():
        addExisting(command.lineMPID);
      case MPMovePointCommand():
        addExisting(command.pointMPID);
      case MPMoveStraightLineSegmentCommand():
        addExisting(command.lineSegmentMPID);
      case MPRemoveAreaCommand():
        addExisting(command.areaMPID);
      case MPRemoveAreaBorderTHIDCommand():
        addExisting(command.areaBorderTHIDMPID);
      case MPRemoveAttrOptionFromElementCommand():
        addExisting(command.parentMPID);
      case MPRemoveElementCommand():
        addExisting(command.elementMPID);
      case MPRemoveImageInsertConfigCommand():
        addExisting(command.imageInsertConfigMPID);
      case MPRemoveLineCommand():
        addExisting(command.lineMPID);
      case MPRemoveLineSegmentCommand():
        addExisting(command.lineSegmentMPID);
      case MPRemoveOptionFromElementCommand():
        addExisting(command.parentMPID);
      case MPRemovePointCommand():
        addExisting(command.pointMPID);
      case MPRemoveScrapCommand():
        addExisting(command.scrapMPID);
      case MPReplaceLineSegmentsCommand():
        addExisting(command.lineMPID);
      case MPRotateImageInsertConfigCommand():
        addExisting(command.imageMPID);
      case MPScaleImageInsertConfigCommand():
        addExisting(command.imageMPID);
      case MPSetAttrOptionToElementCommand():
        addExisting(command.toOption.parentMPID);
      case MPSetOptionToElementCommand():
        addExisting(command.toOption.parentMPID);
      case MPReplaceTH2FileContentsCommand():
        mpIDs.addAll(
          changedByTextEdit(
            before: command.before.unpack(),
            after: command.after.unpack(),
          ),
        );
      default:
        break;
    }

    return mpIDs;
  }

  /// The MPIDs of the points and lines that [command] moves, scales or
  /// rotates, also of the border lines of its areas, or null when it does
  /// anything else: then it may change how other elements are drawn too.
  static Set<int>? movedPointAndLineMPIDs(
    MPCommand command, {
    required TH2File th2File,
  }) {
    switch (command) {
      case MPMultipleElementsCommand():
        final Set<int> mpIDs = <int>{};

        for (final MPCommand subCommand in command.commandsList) {
          final Set<int>? moved = movedPointAndLineMPIDs(
            subCommand,
            th2File: th2File,
          );

          if (moved == null) {
            return null;
          }

          mpIDs.addAll(moved);
        }

        return mpIDs;
      case MPMoveAreaCommand():
        return th2File
            .areaByMPID(command.areaMPID)
            .getLineMPIDs(th2File)
            .toSet();
      case MPMoveLineCommand():
        return <int>{command.lineMPID};
      case MPMovePointCommand():
        return <int>{command.pointMPID};
      default:
        return null;
    }
  }

  /// The MPIDs of the points, lines and areas of [after] that a text edit
  /// changed or added. [before] and [after] are `TH2File.toMap()` maps that
  /// share the maps of their equal elements, or the ends of a
  /// `TH2FileContentsPatch`.
  ///
  /// Reading a text can give new MPIDs to elements that didn't change, such as
  /// the equal first and last points of a closed line, so what is compared is
  /// their contents, without the MPIDs.
  static Set<int> changedByTextEdit({
    required Map<String, dynamic> before,
    required Map<String, dynamic> after,
  }) {
    final Map<int, Map<String, dynamic>> changedBefore = _differentElements(
      before,
      other: after,
    );
    final Map<int, Map<String, dynamic>> changedAfter = _differentElements(
      after,
      other: before,
    );
    final Map<String, int> contentsBefore = <String, int>{};

    for (final Map<String, dynamic> element in changedBefore.values) {
      if (_selectableTypes.contains(element['elementType'])) {
        contentsBefore.update(
          _contentsOf(element, changedElements: changedBefore),
          (int count) => count + 1,
          ifAbsent: () => 1,
        );
      }
    }

    final Set<int> mpIDs = <int>{};

    for (final MapEntry<int, Map<String, dynamic>> entry
        in changedAfter.entries) {
      final Map<String, dynamic> element = entry.value;
      final Object? type = element['elementType'];

      if (_selectableTypes.contains(type)) {
        final String contents = _contentsOf(
          element,
          changedElements: changedAfter,
        );
        final int count = contentsBefore[contents] ?? 0;

        if (count > 0) {
          contentsBefore[contents] = count - 1;
        } else {
          mpIDs.add(entry.key);
        }
      } else if (_childTypes.contains(type)) {
        final int parentMPID = element['parentMPID'] as int;

        /// A changed parent is compared with its children, above.
        if (!changedAfter.containsKey(parentMPID)) {
          mpIDs.add(parentMPID);
        }
      }
    }

    return mpIDs;
  }

  static Map<int, Map<String, dynamic>> _differentElements(
    Map<String, dynamic> contents, {
    required Map<String, dynamic> other,
  }) {
    final Map<dynamic, dynamic> otherElements =
        other[_elementsKey] as Map<dynamic, dynamic>;

    return <int, Map<String, dynamic>>{
      for (final MapEntry<dynamic, dynamic> entry
          in (contents[_elementsKey] as Map<dynamic, dynamic>).entries)
        if (!identical(entry.value, otherElements[entry.key]))
          entry.key as int: entry.value as Map<String, dynamic>,
    };
  }

  /// What [element] and its children hold, without their MPIDs. A child not in
  /// [changedElements] is the same before and after: its MPID is enough.
  static String _contentsOf(
    Map<String, dynamic> element, {
    required Map<int, Map<String, dynamic>> changedElements,
  }) {
    final List<dynamic> childrenMPIDs =
        (element['childrenMPIDs'] as List<dynamic>?) ?? const <dynamic>[];

    return jsonEncode(<Object?>[
      _withoutMPIDs(element),
      for (final dynamic childMPID in childrenMPIDs)
        changedElements.containsKey(childMPID)
            ? _withoutMPIDs(changedElements[childMPID])
            : childMPID,
    ]);
  }

  static Object? _withoutMPIDs(Object? value) => switch (value) {
    Map<dynamic, dynamic>() => <String, Object?>{
      for (final MapEntry<dynamic, dynamic> entry in value.entries)
        if (!_mpIDKeys.contains(entry.key))
          entry.key.toString(): _withoutMPIDs(entry.value),
    },
    List<dynamic>() => value.map<Object?>(_withoutMPIDs).toList(),
    _ => value,
  };

  /// The elements of [mpIDs] that are in the drawing and can be selected:
  /// points, lines, areas and scraps, with the line or area in place of its
  /// children.
  static List<THElement> selectableElements(
    Iterable<int> mpIDs, {
    required TH2File th2File,
  }) {
    final Map<int, THElement> elements = <int, THElement>{};

    for (final int mpID in mpIDs) {
      final THElement? changed = th2File.tryElementByMPID(mpID);

      if (changed == null) {
        continue;
      }

      final THElement element = th2File.elementByMPID(
        _lineOrAreaOf(changed, th2File: th2File),
      );

      switch (element) {
        case THPoint():
        case THLine():
        case THArea():
        case THScrap():
          elements[element.mpID] = element;
      }
    }

    return elements.values.toList();
  }

  /// The end and control points to select after a line changed from the line
  /// segments [before] to the ones [after], by the MPID of their line segments:
  /// the end points that were moved or brought back or, when there are none,
  /// those of the line segments whose type or options changed. When only
  /// control points were moved, one of them, as only one can be selected: the
  /// one in [selected], if any. Empty when no point changed.
  static Map<int, MPEndControlPointType> changedLinePoints({
    required List<THLineSegment> before,
    required List<THLineSegment> after,
    required Map<int, MPEndControlPointType> selected,
  }) {
    final Map<int, THLineSegment> beforeByMPID = <int, THLineSegment>{
      for (final THLineSegment lineSegment in before)
        lineSegment.mpID: lineSegment,
    };
    final Map<int, MPEndControlPointType> moved =
        <int, MPEndControlPointType>{};
    final Map<int, MPEndControlPointType> edited =
        <int, MPEndControlPointType>{};
    final List<MapEntry<int, MPEndControlPointType>> controlPoints =
        <MapEntry<int, MPEndControlPointType>>[];

    for (final THLineSegment lineSegment in after) {
      final int mpID = lineSegment.mpID;
      final THLineSegment? old = beforeByMPID.remove(mpID);
      final MPEndControlPointType endPointType =
          (lineSegment is THBezierCurveLineSegment)
          ? MPEndControlPointType.endPointBezierCurve
          : MPEndControlPointType.endPointStraight;

      if ((old == null) ||
          (old.endPoint.coordinates != lineSegment.endPoint.coordinates)) {
        moved[mpID] = endPointType;
      } else if ((old.elementType != lineSegment.elementType) ||
          !_haveSameOptions(old, lineSegment)) {
        edited[mpID] = endPointType;
      } else if ((old is THBezierCurveLineSegment) &&
          (lineSegment is THBezierCurveLineSegment)) {
        if (old.controlPoint1.coordinates !=
            lineSegment.controlPoint1.coordinates) {
          controlPoints.add(
            MapEntry<int, MPEndControlPointType>(
              mpID,
              MPEndControlPointType.controlPoint1,
            ),
          );
        }
        if (old.controlPoint2.coordinates !=
            lineSegment.controlPoint2.coordinates) {
          controlPoints.add(
            MapEntry<int, MPEndControlPointType>(
              mpID,
              MPEndControlPointType.controlPoint2,
            ),
          );
        }
      }
    }

    if (moved.isNotEmpty) {
      return moved;
    }

    /// Taking a point out also changes the line segment after it, whose own
    /// points weren't the ones changed.
    if (beforeByMPID.isNotEmpty) {
      return const <int, MPEndControlPointType>{};
    }

    if (edited.isNotEmpty || controlPoints.isEmpty) {
      return edited;
    }

    final MapEntry<int, MPEndControlPointType> controlPoint = controlPoints
        .firstWhere(
          (MapEntry<int, MPEndControlPointType> point) =>
              selected[point.key] == point.value,
          orElse: () => controlPoints.first,
        );

    return <int, MPEndControlPointType>{controlPoint.key: controlPoint.value};
  }

  static bool _haveSameOptions(THLineSegment a, THLineSegment b) {
    const DeepCollectionEquality equality = DeepCollectionEquality();

    return equality.equals(a.optionsMap, b.optionsMap) &&
        equality.equals(a.attrOptionsMap, b.attrOptionsMap);
  }

  static int _lineOrAreaOf(THElement element, {required TH2File th2File}) {
    final THElement? parent = th2File.tryElementByMPID(element.parentMPID);

    return ((parent is THLine) || (parent is THArea))
        ? parent!.mpID
        : element.mpID;
  }
}
