// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:collection';
import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_directory_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/mixins/mp_bounding_box_mixin.dart';
import 'package:mapiah/src/elements/mixins/mp_thfile_reference_mixin.dart';
import 'package:mapiah/src/elements/mixins/th_calculate_children_bounding_box_mixin.dart';
import 'package:mapiah/src/elements/mixins/th_is_parent_mixin.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_has_id.dart';
import 'package:mapiah/src/exceptions/th_custom_exception.dart';
import 'package:mapiah/src/exceptions/th_no_element_by_mapiah_id_exception.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobx/mobx.dart';

/// TH2File represents the complete contents of a .th or .th2 file.
///
/// It should be defined in the same file as THElement so it can access
/// THElement parameterless private constructor.
class TH2File
    with
        MPTH2FileReferenceMixin,
        MPBoundingBoxMixin,
        THCalculateChildrenBoundingBoxMixin,
        THIsParentMixin {
  /// This is the internal, Mapiah-only IDs used to identify each element only
  /// during this run. This value is never saved anywhere.
  ///
  /// Not to be confused with the thID, which is the ID used by Therion, the
  /// ones mentioned in Therion Book.
  final LinkedHashMap<int, THElement> _elementByMPID =
      LinkedHashMap<int, THElement>();
  String filename = '';
  Uint8List? fileBytes;

  /// Observable, so that the save state follows it.
  final Observable<bool> _isNewFile = Observable<bool>(
    false,
    name: 'TH2File.isNewFile',
  );

  bool get isNewFile => _isNewFile.value;

  set isNewFile(bool value) {
    runInAction(() => _isNewFile.value = value);
  }

  String encoding = mpDefaultEncoding;
  String lineEnding = MPDirectoryAux.getDefaultLineEnding();

  late final int _mpID;

  /// Here are registered all items with a Therion ID (thID), the one mentioned
  /// in Therion Book. These thIDs should be unique inside a survey. As Mapiah
  /// doesn´t deals with surveys yet, it will guarantee that thIDs are unique
  /// inside a TH2File for now.
  ///
  /// Not to be confused with Mapiah IDs, which are internal and unique only
  /// during a run.
  final LinkedHashMap<String, int> _mpIDByTHID = LinkedHashMap<String, int>();
  final LinkedHashMap<int, String> _thIDByMPID = LinkedHashMap<int, String>();

  /// The [THUnrecognizedCommand] whose text defines each thID that no element
  /// has. Null when it has to be collected again.
  Map<String, THUnrecognizedCommand>? _keptTextByTHID;

  final Set<int> _areasMPIDs = {};
  final Set<int> _linesMPIDs = {};
  final Set<int> _pointsMPIDs = {};
  List<int>? _scrapMPIDs;
  List<int>? _imageMPIDs;
  List<int>? _xtherionSettingMPIDs;

  Map<int, int>? _areaMPIDByLineMPID;
  Map<String, int>? _areaMPIDByLineTHID;

  TH2File.forCWJM({
    required this.filename,
    required this.encoding,
    required this.lineEnding,
    required int mpID,
    required LinkedHashMap<int, THElement> elementByMPID,
    required List<int> childrenMPIDs,
  }) : _mpID = mpID {
    _elementByMPID.addAll(elementByMPID);
    this.childrenMPIDs.addAll(childrenMPIDs);
    _initializeSupportMaps();
  }

  TH2File() {
    _mpID = mpLocator.mpGeneralController.nextMPIDForTH2Files();
  }

  /// An empty file with the given MPID, for a detached parse that must share
  /// the MPID of the file it describes.
  TH2File.withMPID(int mpID) : _mpID = mpID;

  void _initializeSupportMaps() {
    final Iterable<THElement> elements = _elementByMPID.values;

    for (final THElement element in elements) {
      _updateSupportMaps(element);
    }
  }

  String toJson() {
    return jsonEncode(toMap());
  }

  Map<String, dynamic> toMap() {
    return {
      'filename': filename,
      'encoding': encoding,
      'lineEnding': lineEnding,
      'mpID': _mpID,
      'childrenMPIDs': childrenMPIDs.toList(),
      'elementByMPID': _elementByMPID.map(
        (key, value) => MapEntry(key, value.toMap()),
      ),
    };
  }

  factory TH2File.fromMap(Map<String, dynamic> map) {
    return TH2File.forCWJM(
      filename: map['filename'],
      encoding: map['encoding'],
      lineEnding: map['lineEnding'],
      mpID: map['mpID'],
      elementByMPID: LinkedHashMap<int, THElement>.from(
        map['elementByMPID'].map(
          (key, value) => MapEntry(key, THElement.fromMap(value)),
        ),
      ),
      childrenMPIDs: List<int>.from(map['childrenMPIDs']),
    );
  }

  factory TH2File.fromJson(String jsonString) {
    return TH2File.fromMap(jsonDecode(jsonString));
  }

  TH2File copyWith({
    String? filename,
    bool makeFilenameNull = false,
    String? encoding,
    bool makeEncodingNull = false,
    String? lineEnding,
    int? mpID,
    LinkedHashMap<int, THElement>? elementByMPID,
    List<int>? childrenMPIDs,
  }) {
    // Elements:
    // - If a map is provided, use it as-is (caller controls ownership).
    // - If not provided, deep-clone elements from this TH2File to avoid
    //   sharing mutable instances between the original and the copy.
    final LinkedHashMap<int, THElement> effectiveElements =
        elementByMPID ??
        LinkedHashMap.fromEntries(
          _elementByMPID.entries.map(
            (MapEntry<int, THElement> e) =>
                MapEntry<int, THElement>(e.key, e.value.copyWith()),
          ),
        );

    return TH2File.forCWJM(
      filename: makeFilenameNull ? '' : (filename ?? this.filename),
      encoding: makeEncodingNull ? '' : (encoding ?? this.encoding),
      lineEnding: lineEnding ?? this.lineEnding,
      mpID: mpID ?? _mpID,
      elementByMPID: effectiveElements,
      childrenMPIDs: childrenMPIDs ?? this.childrenMPIDs.toList(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! TH2File) return false;

    final Function deepEq = const DeepCollectionEquality().equals;
    final Function unorderedEq =
        const DeepCollectionEquality.unordered().equals;

    return mpID == other.mpID &&
        filename == other.filename &&
        encoding == other.encoding &&
        deepEq(other.childrenMPIDs, childrenMPIDs) &&
        unorderedEq(other._elementByMPID, _elementByMPID);
  }

  @override
  int get hashCode {
    final Map<int, THElement> orderedElementsByMPID = Map.fromEntries(
      _elementByMPID.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );

    return Object.hash(
      filename,
      encoding,
      _mpID,
      const DeepCollectionEquality().hash(orderedElementsByMPID),
      const DeepCollectionEquality().hash(childrenMPIDs),
    );
  }

  Map<int, THElement> get elements {
    return _elementByMPID;
  }

  int countElements() {
    return _elementByMPID.length;
  }

  String thidByElement(THElement element) {
    return thidByMPID(element.mpID);
  }

  String thidByMPID(int mpID) {
    if (!_thIDByMPID.containsKey(mpID)) {
      throw THCustomException(
        "Element with mpID '$mpID' has no registered thID.",
      );
    }

    return _thIDByMPID[mpID]!;
  }

  void unregisterElementTHIDByElement(THElement element) {
    final int mpID = element.mpID;

    unregisterElementTHIDByMPID(mpID);
  }

  void unregisterElementTHIDByMPID(int mpID) {
    if (!_thIDByMPID.containsKey(mpID)) {
      throw THCustomException(
        "Element with MPID '$mpID' has no registered thID.",
      );
    }

    final String thID = _thIDByMPID[mpID]!;

    if (!_mpIDByTHID.containsKey(thID)) {
      throw THCustomException(
        "thID '$thID' gotten from element with Mapiah ID '$mpID' is not registered.",
      );
    }

    _thIDByMPID.remove(mpID);
    _mpIDByTHID.remove(thID);
  }

  void unregisterElementTHIDByTHID(String thID) {
    if (!_mpIDByTHID.containsKey(thID)) {
      throw THCustomException("thID '$thID' is not registered.");
    }

    unregisterElementTHIDByMPID(_mpIDByTHID[thID]!);
  }

  @override
  Rect calculateBoundingBox(TH2FileEditController th2FileEditController) {
    return calculateChildrenBoundingBox(th2FileEditController, childrenMPIDs);
  }

  /// Updates the thID of a given element of the TH2File.
  /// @param element The element to have its thID updated.
  /// @param newTHID The new thID to be set.
  /// @throws THCustomException If the element has no registered thID.
  void updateTHID(THElement element, String newTHID) {
    final int mpID = element.mpID;

    if (!_thIDByMPID.containsKey(mpID)) {
      throw THCustomException("Element '$element' had no registered thID.");
    }

    final String oldTHID = _thIDByMPID[mpID]!;

    if (_mpIDByTHID.containsKey(newTHID)) {
      throw THCustomException("Duplicate element with thID '$newTHID'.");
    }

    _mpIDByTHID.remove(oldTHID);
    _mpIDByTHID[newTHID] = mpID;

    _thIDByMPID[mpID] = newTHID;
  }

  void registerMPIDWithTHID(int mpID, String thID) {
    if (_mpIDByTHID.containsKey(thID) && (_mpIDByTHID[thID] != mpID)) {
      throw THCustomException(
        "At TH2File.registerMPIDWithTHID: duplicate thID: '$thID'.",
      );
    }

    _mpIDByTHID[thID] = mpID;
    _thIDByMPID[mpID] = thID;
  }

  void registerElementWithTHID(THElement element, String thID) {
    final int mpID = element.mpID;

    if (_mpIDByTHID.containsKey(thID)) {
      if (_mpIDByTHID[thID] == mpID) {
        return;
      } else {
        throw THCustomException(
          "At TH2File.registerElementWithTHID: duplicate thID: '$thID'.",
        );
      }
    }

    if (_thIDByMPID.containsKey(mpID)) {
      throw THCustomException("'${element.elementType}' already included.");
    }

    _mpIDByTHID[thID] = mpID;
    _thIDByMPID[mpID] = thID;
  }

  bool hasElementByTHID(String thID) {
    return _mpIDByTHID.containsKey(thID);
  }

  /// Whether a new element can't have [thID]: an element has it, or a text the
  /// file keeps without an element ([THUnrecognizedCommand.thIDs]) defines it.
  bool isTHIDTaken(String thID) {
    return hasElementByTHID(thID) || (keptTextByTHID(thID) != null);
  }

  /// The kept text that defines [thID], or null.
  THUnrecognizedCommand? keptTextByTHID(String thID) {
    _keptTextByTHID ??= <String, THUnrecognizedCommand>{
      for (final THElement element in _elementByMPID.values)
        if (element is THUnrecognizedCommand)
          for (final String keptTHID in element.thIDs) keptTHID: element,
    };

    return _keptTextByTHID![thID];
  }

  bool hasTHIDByElement(THElement element) {
    return _thIDByMPID.containsKey(element.mpID);
  }

  THElement elementByTHID(String thID) {
    if (!hasElementByTHID(thID)) {
      throw THCustomException("No element with thID '$thID' found.");
    }

    return elementByMPID(_mpIDByTHID[thID]!);
  }

  int? mpIDByTHID(String thID) {
    return hasElementByTHID(thID) ? _mpIDByTHID[thID]! : null;
  }

  void substituteElement(THElement newElement) {
    final int mpID = newElement.mpID;
    final THElement oldElement = elementByMPID(mpID);

    _elementByMPID[mpID] = newElement;
    _keptTextByTHID = null;

    if ((newElement is THHasTHID) ||
        ((newElement is THHasOptionsMixin) &&
            (newElement.hasOption(THCommandOptionType.id)))) {
      final bool newElementIsHasTHID = (newElement is THHasTHID);
      final String? oldTHID;

      if (oldElement is THHasTHID) {
        oldTHID = (oldElement as THHasTHID).thID;
      } else {
        final THCommandOption? idOption = (oldElement as THHasOptionsMixin)
            .getOption(THCommandOptionType.id);

        oldTHID = (idOption == null)
            ? null
            : (idOption as THIDCommandOption).thID;
      }

      final String newTHID = newElementIsHasTHID
          ? (newElement as THHasTHID).thID
          : ((newElement as THHasOptionsMixin).getOption(
                      THCommandOptionType.id,
                    )!
                    as THIDCommandOption)
                .thID;

      if ((oldTHID != null) && _mpIDByTHID.containsKey(oldTHID)) {
        _mpIDByTHID.remove(oldTHID);
      }
      if (_mpIDByTHID.containsKey(newTHID)) {
        throw THCustomException(
          "Duplicate thID in _elementByTHID: '$newTHID'.",
        );
      }

      _mpIDByTHID[newTHID] = mpID;
      _thIDByMPID[mpID] = newTHID;
    }

    newElement.setTH2File(this);

    if (newElement is MPBoundingBoxMixin) {
      (newElement as MPBoundingBoxMixin).clearBoundingBox();
    } else {
      clearBoundingBox();
    }
  }

  bool hasOption(THElement element, THCommandOptionType optionType) {
    return (element is THHasOptionsMixin)
        ? element.hasOption(optionType)
        : false;
  }

  void addElement(THElement element) {
    _elementByMPID[element.mpID] = element;
    element.setTH2File(this);

    _updateSupportMaps(element);
    clearBoundingBox();
  }

  void _updateSupportMaps(THElement element) {
    if (element is THHasTHID) {
      registerElementWithTHID(element, (element as THHasTHID).thID);
    } else if (hasOption(element, THCommandOptionType.id)) {
      registerElementWithTHID(
        element,
        ((element as THHasOptionsMixin).getOption(THCommandOptionType.id)!
                as THIDCommandOption)
            .thID,
      );
    }

    switch (element) {
      case THPoint _:
        _pointsMPIDs.add(element.mpID);
        element.clearBoundingBox();
      case THLine _:
        _linesMPIDs.add(element.mpID);
        element.clearBoundingBox();
      case THLineSegment _:
        element.clearBoundingBox();
      case THArea _:
        _areasMPIDs.add(element.mpID);
      case THAreaBorderTHID _:
        _clearAreaXLineInfo(element);
      case THScrap _:
        _scrapMPIDs = null;
      case THUnrecognizedCommand _:
        _keptTextByTHID = null;
      case THXTherionConfig _:
        _xtherionSettingMPIDs = null;
      case MPRuntimeImageInsertConfigMixin _:
        _imageMPIDs = null;
        if (element is THXTherionImageInsertConfig) {
          _xtherionSettingMPIDs = null;
        }
    }
  }

  void _clearAreaXLineInfo(THElement element) {
    late final THArea area;

    switch (element) {
      case THAreaBorderTHID _:
        area = areaByMPID(element.parentMPID);
      case THArea _:
        area = element;
      default:
        throw THCustomException(
          "Element is not a THArea or THAreaBorderTHID in TH2File._clearAreaXLineInfo.",
        );
    }

    area.clearAreaXLineInfo();
    _areaMPIDByLineMPID = null;
    _areaMPIDByLineTHID = null;
  }

  void removeElementByTHID(String thID) {
    final THElement element = elementByTHID(thID);

    removeElement(element);
  }

  void removeElementByMPID(int mpID) {
    final THElement element = elementByMPID(mpID);

    removeElement(element);
  }

  void removeElement(THElement element) {
    if (element is THIsParentMixin) {
      final List<int> childrenMPIDsCopy = (element as THIsParentMixin)
          .childrenMPIDs
          .toList();

      for (final int childMPID in childrenMPIDsCopy) {
        removeElement(elementByMPID(childMPID));
      }
    }

    if ((element is THHasTHID) || hasOption(element, THCommandOptionType.id)) {
      unregisterElementTHIDByElement(element);
    }

    final int elementMPID = element.mpID;

    switch (element) {
      case THArea _:
        _clearAreaXLineInfo(element);
        _areasMPIDs.remove(elementMPID);
      case THAreaBorderTHID _:
        _clearAreaXLineInfo(element);
      case THLine _:
        _linesMPIDs.remove(elementMPID);
        element.clearBoundingBox();
      case THLineSegment _:
        element.clearBoundingBox();
      case THPoint _:
        _pointsMPIDs.remove(elementMPID);
        element.clearBoundingBox();
      case THScrap _:
        if ((_scrapMPIDs != null) && _scrapMPIDs!.contains(elementMPID)) {
          _scrapMPIDs!.remove(elementMPID);
        } else {
          _scrapMPIDs = null;
        }
      case THUnrecognizedCommand _:
        _keptTextByTHID = null;
      case THXTherionConfig _:
        if ((_xtherionSettingMPIDs != null) &&
            _xtherionSettingMPIDs!.contains(elementMPID)) {
          _xtherionSettingMPIDs!.remove(elementMPID);
        } else {
          _xtherionSettingMPIDs = null;
        }
      case MPRuntimeImageInsertConfigMixin _:
        if ((_imageMPIDs != null) && _imageMPIDs!.contains(elementMPID)) {
          _imageMPIDs!.remove(elementMPID);
        } else {
          _imageMPIDs = null;
        }
        if (element is THXTherionImageInsertConfig) {
          if ((_xtherionSettingMPIDs != null) &&
              _xtherionSettingMPIDs!.contains(elementMPID)) {
            _xtherionSettingMPIDs!.remove(elementMPID);
          } else {
            _xtherionSettingMPIDs = null;
          }
        }
    }

    final THIsParentMixin parent = element.parent(th2File: this);

    parent.removeElementFromParent(element);
    _elementByMPID.remove(elementMPID);
    clearBoundingBox();
  }

  bool hasElementByMPID(int mpID) {
    if (mpID == 0) {
      return true;
    }

    return _elementByMPID.containsKey(mpID);
  }

  THElement elementByMPID(int mpID) {
    if (!_elementByMPID.containsKey(mpID)) {
      throw THNoElementByMPIDException(filename, mpID);
    }

    return _elementByMPID[mpID]!;
  }

  THElement? tryElementByMPID(int mpID) {
    return _elementByMPID[mpID];
  }

  THHasOptionsMixin hasOptionByMPID(int mpID) {
    if (!_elementByMPID.containsKey(mpID)) {
      throw THNoElementByMPIDException(filename, mpID);
    }

    final THElement element = _elementByMPID[mpID]!;

    if (element is! THHasOptionsMixin) {
      throw THCustomException(
        "Element with MPID '$mpID' is not a THHasOptionsMixin in TH2File.hasOptionByMPID.",
      );
    }

    return element;
  }

  THIsParentMixin parentByMPID(int mpID) {
    if (!_elementByMPID.containsKey(mpID)) {
      throw THNoElementByMPIDException(filename, mpID);
    }

    final THElement element = _elementByMPID[mpID]!;

    if (element is! THIsParentMixin) {
      throw THCustomException(
        "Element with MPID '$mpID' is not a parent in TH2File.parentByMPID.",
      );
    }

    return (element as THIsParentMixin);
  }

  THPoint pointByMPID(int mpID) {
    if (!_elementByMPID.containsKey(mpID)) {
      throw THNoElementByMPIDException(filename, mpID);
    }

    final THElement element = _elementByMPID[mpID]!;

    if (element is! THPoint) {
      throw THCustomException(
        "Element with MPID '$mpID' is not a point in TH2File.pointByMPID.",
      );
    }

    return element;
  }

  THLine lineByMPID(int mpID) {
    if (!_elementByMPID.containsKey(mpID)) {
      throw THNoElementByMPIDException(filename, mpID);
    }

    final THElement element = _elementByMPID[mpID]!;

    if (element is! THLine) {
      throw THCustomException(
        "Element with MPID '$mpID' is not a line in TH2File.lineByMPID.",
      );
    }

    return element;
  }

  MPRuntimeImageInsertConfigMixin imageByMPID(int mpID) {
    if (!_elementByMPID.containsKey(mpID)) {
      throw THNoElementByMPIDException(filename, mpID);
    }

    final THElement element = _elementByMPID[mpID]!;

    if (element is! MPRuntimeImageInsertConfigMixin) {
      throw THCustomException(
        "Element with MPID '$mpID' is not an image in TH2File.imageByMPID.",
      );
    }

    return element;
  }

  THArea areaByMPID(int mpID) {
    if (!_elementByMPID.containsKey(mpID)) {
      throw THNoElementByMPIDException(filename, mpID);
    }

    final THElement element = _elementByMPID[mpID]!;

    if (element is! THArea) {
      throw THCustomException(
        "Element with MPID '$mpID' is not an area in TH2File.areaByMPID.",
      );
    }

    return element;
  }

  THAreaBorderTHID areaBorderTHIDByMPID(int mpID) {
    if (!_elementByMPID.containsKey(mpID)) {
      throw THNoElementByMPIDException(filename, mpID);
    }

    final THElement element = _elementByMPID[mpID]!;

    if (element is! THAreaBorderTHID) {
      throw THCustomException(
        "Element with MPID '$mpID' is not an area border in TH2File.areaBorderByMPID.",
      );
    }

    return element;
  }

  THEmptyLine emptyLineByMPID(int mpID) {
    if (!_elementByMPID.containsKey(mpID)) {
      throw THNoElementByMPIDException(filename, mpID);
    }

    final THElement element = _elementByMPID[mpID]!;

    if (element is! THEmptyLine) {
      throw THCustomException(
        "Element with MPID '$mpID' is not an empty line in TH2File.emptyLineByMPID.",
      );
    }

    return element;
  }

  THScrap scrapByMPID(int mpID) {
    if (!_elementByMPID.containsKey(mpID)) {
      throw THNoElementByMPIDException(filename, mpID);
    }

    final THElement element = _elementByMPID[mpID]!;

    if (element is! THScrap) {
      throw THCustomException(
        "Element with MPID '$mpID' is not a scrap in TH2File.scrapByMPID.",
      );
    }

    return element;
  }

  THLineSegment lineSegmentByMPID(int mpID) {
    if (!_elementByMPID.containsKey(mpID)) {
      throw THNoElementByMPIDException(filename, mpID);
    }

    final THElement element = _elementByMPID[mpID]!;

    if (element is! THLineSegment) {
      throw THCustomException(
        "Element with MPID '$mpID' is not a line segment in TH2File.lineSegmentByMPID.",
      );
    }

    return element;
  }

  THBezierCurveLineSegment bezierCurveLineSegmentByMPID(int mpID) {
    if (!_elementByMPID.containsKey(mpID)) {
      throw THNoElementByMPIDException(filename, mpID);
    }

    final THElement element = _elementByMPID[mpID]!;

    if (element is! THBezierCurveLineSegment) {
      throw THCustomException(
        "Element with MPID '$mpID' is not a bezier curve line segment in TH2File.bezierCurveLineSegmentByMPID.",
      );
    }

    return element;
  }

  THStraightLineSegment straightLineSegmentByMPID(int mpID) {
    if (!_elementByMPID.containsKey(mpID)) {
      throw THNoElementByMPIDException(filename, mpID);
    }

    final THElement element = _elementByMPID[mpID]!;

    if (element is! THStraightLineSegment) {
      throw THCustomException(
        "Element with MPID '$mpID' is not a straight line segment in TH2File.straightLineSegmentByMPID.",
      );
    }

    return element;
  }

  THXTherionConfig xtherionConfigByMPID(int mpID) {
    if (!_elementByMPID.containsKey(mpID)) {
      throw THNoElementByMPIDException(filename, mpID);
    }

    final THElement element = _elementByMPID[mpID]!;

    if (element is! THXTherionConfig) {
      throw THCustomException(
        "Element with MPID '$mpID' is not an THXTherionConfig in TH2File.xtherionConfigByMPID.",
      );
    }

    return element;
  }

  THXTherionImageInsertConfig xtherionImageInsertConfigByMPID(int mpID) {
    if (!_elementByMPID.containsKey(mpID)) {
      throw THNoElementByMPIDException(filename, mpID);
    }

    final THElement element = _elementByMPID[mpID]!;

    if (element is! THXTherionImageInsertConfig) {
      throw THCustomException(
        "Element with MPID '$mpID' is not an THXTherionImageInsertConfig in TH2File.xtherionImageInsertConfigByMPID.",
      );
    }

    return element;
  }

  THElement elementByPosition(int position) {
    return _elementByMPID.values.elementAt(position);
  }

  void clear() {
    _elementByMPID.clear();
    childrenMPIDs.clear();
    _mpIDByTHID.clear();
    _thIDByMPID.clear();
    _areasMPIDs.clear();
    _linesMPIDs.clear();
    _pointsMPIDs.clear();
    _keptTextByTHID = null;
    _scrapMPIDs = null;
    _imageMPIDs = null;
    _xtherionSettingMPIDs = null;
    _areaMPIDByLineMPID = null;
    _areaMPIDByLineTHID = null;
    filename = '';
    encoding = mpDefaultEncoding;
    clearBoundingBox();
  }

  /// Replaces every element of this file with the elements of [source], a
  /// fresh file whose elements belong to no file yet. Keeps [filename],
  /// [fileBytes], [mpID], [isNewFile] and [lineEnding]: the line ending is
  /// set at load and never changed by a content replacement.
  void replaceContentsFrom(TH2File source) {
    assert(
      _allElementsAndOptionsPointAt(source, null),
      'TH2File.replaceContentsFrom: a source element or option already '
      'belongs to a file.',
    );
    assert(
      source.lineEnding == lineEnding,
      'TH2File.replaceContentsFrom: the source has a different line ending.',
    );

    _elementByMPID.clear();
    childrenMPIDs.clear();
    _mpIDByTHID.clear();
    _thIDByMPID.clear();
    _areasMPIDs.clear();
    _linesMPIDs.clear();
    _pointsMPIDs.clear();
    _keptTextByTHID = null;
    _scrapMPIDs = null;
    _imageMPIDs = null;
    _xtherionSettingMPIDs = null;
    _areaMPIDByLineMPID = null;
    _areaMPIDByLineTHID = null;
    invalidateDrawableChildrenCache();

    encoding = source.encoding;

    _elementByMPID.addAll(source._elementByMPID);
    childrenMPIDs.addAll(source.childrenMPIDs);

    for (final THElement element in _elementByMPID.values) {
      element.setTH2File(this);
      _updateSupportMaps(element);
    }

    clearBoundingBox();

    assert(
      _allElementsAndOptionsPointAt(this, this),
      'TH2File.replaceContentsFrom: an element or option does not point at '
      'the file.',
    );
  }

  /// Whether every element and option of [file] has [th2File] as its file,
  /// by identity.
  static bool _allElementsAndOptionsPointAt(TH2File file, TH2File? th2File) {
    for (final THElement element in file._elementByMPID.values) {
      if (!identical(element.th2File, th2File)) {
        return false;
      }

      if (element is THHasOptionsMixin) {
        for (final THCommandOption option in element.optionsMap.values) {
          if (!identical(option.th2File, th2File)) {
            return false;
          }
        }

        for (final THCommandOption option in element.attrOptionsMap.values) {
          if (!identical(option.th2File, th2File)) {
            return false;
          }
        }
      }
    }

    return true;
  }

  bool isSameClass(Object object) {
    return object is TH2File;
  }

  THElementType getElementTypeByMPID(int mpID) {
    return elementByMPID(mpID).elementType;
  }

  /// Returns a set of all area MPIDs in the TH2File.
  /// There might be more than one scrap where the areas will be, so this method
  /// does not indicate the order of the areas, thus, we return a Set.
  Set<int> get areasMPIDs {
    return _areasMPIDs;
  }

  /// Returns a set of all line MPIDs in the TH2File.
  /// There might be more than one scrap where the lines will be, so this method
  /// does not indicate the order of the lines, thus, we return a Set.
  Set<int> get linesMPIDs {
    return _linesMPIDs;
  }

  /// Returns a set of all point MPIDs in the TH2File.
  /// There might be more than one scrap where the points will be, so this
  /// method does not indicate the order of the points, thus, we return a Set.
  Set<int> get pointsMPIDs {
    return _pointsMPIDs;
  }

  /// Returns a list of all scrap MPIDs in the TH2File.
  /// Scraps are all children of the TH2File itself, so the order of the scraps
  /// is the same as the order of the childrenMPIDs of the TH2File, thus we
  /// return a List.
  List<int> get scrapMPIDs {
    _scrapMPIDs ??= childrenMPIDs
        .where((int mpID) => elementByMPID(mpID) is THScrap)
        .toList();

    return _scrapMPIDs!;
  }

  /// Returns a list of all image MPIDs in the TH2File.
  /// Images are all children of the TH2File itself, so the order of the images
  /// is the same as the order of the childrenMPIDs of the TH2File, thus we
  /// return a List.
  List<int> get imageMPIDs {
    _imageMPIDs ??= childrenMPIDs
        .where(
          (int mpID) => elementByMPID(mpID) is MPRuntimeImageInsertConfigMixin,
        )
        .toList();

    return _imageMPIDs!;
  }

  void reorderScrapMPIDs({required int oldIndex, required int newIndex}) {
    final List<int> reorderedScrapMPIDs = scrapMPIDs.toList();

    if (reorderedScrapMPIDs.length <= 1) {
      return;
    }

    if ((oldIndex < 0) || (oldIndex >= reorderedScrapMPIDs.length)) {
      throw THCustomException(
        "Invalid old scrap index '$oldIndex' in TH2File.reorderScrapMPIDs.",
      );
    }

    if ((newIndex < 0) || (newIndex >= reorderedScrapMPIDs.length)) {
      throw THCustomException(
        "Invalid new scrap index '$newIndex' in TH2File.reorderScrapMPIDs.",
      );
    }

    if (oldIndex == newIndex) {
      return;
    }

    final int movedScrapMPID = reorderedScrapMPIDs.removeAt(oldIndex);

    reorderedScrapMPIDs.insert(newIndex, movedScrapMPID);

    final List<int> reorderedChildrenMPIDs = <int>[];
    int reorderedScrapIndex = 0;

    for (final int childMPID in childrenMPIDs) {
      final THElement childElement = elementByMPID(childMPID);

      if (childElement is THScrap) {
        reorderedChildrenMPIDs.add(reorderedScrapMPIDs[reorderedScrapIndex]);
        reorderedScrapIndex++;
      } else {
        reorderedChildrenMPIDs.add(childMPID);
      }
    }

    childrenMPIDs
      ..clear()
      ..addAll(reorderedChildrenMPIDs);

    _scrapMPIDs = null;
  }

  void reorderImageMPIDs({required int oldIndex, required int newIndex}) {
    final List<int> reorderedImageMPIDs = imageMPIDs.toList();

    if (reorderedImageMPIDs.length <= 1) {
      return;
    }

    if ((oldIndex < 0) || (oldIndex >= reorderedImageMPIDs.length)) {
      throw THCustomException(
        "Invalid old image index '$oldIndex' in TH2File.reorderImageMPIDs.",
      );
    }

    if ((newIndex < 0) || (newIndex >= reorderedImageMPIDs.length)) {
      throw THCustomException(
        "Invalid new image index '$newIndex' in TH2File.reorderImageMPIDs.",
      );
    }

    if (oldIndex == newIndex) {
      return;
    }

    final int movedImageMPID = reorderedImageMPIDs.removeAt(oldIndex);

    reorderedImageMPIDs.insert(newIndex, movedImageMPID);

    final List<int> reorderedChildrenMPIDs = <int>[];
    int reorderedImageIndex = 0;

    for (final int childMPID in childrenMPIDs) {
      final THElement childElement = elementByMPID(childMPID);

      if (childElement is MPRuntimeImageInsertConfigMixin) {
        reorderedChildrenMPIDs.add(reorderedImageMPIDs[reorderedImageIndex]);
        reorderedImageIndex++;
      } else {
        reorderedChildrenMPIDs.add(childMPID);
      }
    }

    childrenMPIDs
      ..clear()
      ..addAll(reorderedChildrenMPIDs);

    _imageMPIDs = null;
    _xtherionSettingMPIDs = null;
  }

  /// Returns a list of all xtherion setting MPIDs in the TH2File.
  /// XTherion settings are all children of the TH2File itself, so the order of
  /// the settings is the same as the order of the childrenMPIDs of the TH2File,
  /// thus we return a List.
  List<int> get xtherionSettingMPIDs {
    _xtherionSettingMPIDs ??= childrenMPIDs.where((int mpID) {
      final THElement element = elementByMPID(mpID);

      return ((element is THXTherionConfig) ||
          (element is THXTherionImageInsertConfig));
    }).toList();

    return _xtherionSettingMPIDs!;
  }

  Iterable<THScrap> getScraps() {
    return scrapMPIDs.map((int mpID) => scrapByMPID(mpID));
  }

  Iterable<THArea> getAreas() {
    return areasMPIDs.map((int mpID) => areaByMPID(mpID));
  }

  Iterable<THLine> getLines() {
    return linesMPIDs.map((int mpID) => lineByMPID(mpID));
  }

  Iterable<THPoint> getPoints() {
    return pointsMPIDs.map((int mpID) => pointByMPID(mpID));
  }

  Iterable<MPRuntimeImageInsertConfigMixin> getImages() {
    return imageMPIDs.map((int mpID) => imageByMPID(mpID));
  }

  Iterable<THXTherionConfig> getXTherionSettings() {
    return xtherionSettingMPIDs.map((int mpID) => xtherionConfigByMPID(mpID));
  }

  void _updateAreaXLineInfo() {
    _areaMPIDByLineMPID = <int, int>{};
    _areaMPIDByLineTHID = <String, int>{};

    for (final int areaMPID in _areasMPIDs) {
      final THArea area = areaByMPID(areaMPID);
      final List<int> lineMPIDs = area.getLineMPIDs(this);
      final Set<String> lineTHIDs = area.getLineTHIDs(this);

      for (final int lineMPID in lineMPIDs) {
        _areaMPIDByLineMPID![lineMPID] = areaMPID;
      }
      for (final String lineTHID in lineTHIDs) {
        _areaMPIDByLineTHID![lineTHID] = areaMPID;
      }
    }
  }

  int? getAreaMPIDByLineMPID(int lineMPID) {
    if (_areaMPIDByLineMPID == null) {
      _updateAreaXLineInfo();
    }

    return _areaMPIDByLineMPID!.containsKey(lineMPID)
        ? _areaMPIDByLineMPID![lineMPID]
        : null;
  }

  int? getAreaMPIDByLineTHID(String lineTHID) {
    if (_areaMPIDByLineTHID == null) {
      _updateAreaXLineInfo();
    }

    return _areaMPIDByLineTHID!.containsKey(lineTHID)
        ? _areaMPIDByLineTHID![lineTHID]
        : null;
  }

  /// Returns every area that references [lineMPID].  The legacy support map
  /// intentionally stores only one area and is therefore not suitable here.
  List<int> getAreaMPIDsByLineMPID(int lineMPID) {
    final List<int> result = <int>[];
    for (final int areaMPID in _areasMPIDs) {
      final THArea area = areaByMPID(areaMPID);
      if (area.getLineMPIDs(this).contains(lineMPID)) {
        result.add(areaMPID);
      }
    }
    return result;
  }

  /// Moves one already-registered top-level element without touching THID
  /// registration or any descendant. Validation belongs to the hierarchy
  /// auxiliary; this method only enforces registry/list invariants.
  void moveElementToParent({
    required int elementMPID,
    required int newParentMPID,
    required int positionInNewParent,
  }) {
    final THElement element = elementByMPID(elementMPID);
    final THIsParentMixin oldParent = element.parent(th2File: this);
    final THIsParentMixin newParent = newParentMPID == mpID
        ? this
        : parentByMPID(newParentMPID);
    if (!oldParent.childrenMPIDs.remove(elementMPID)) {
      throw THCustomException('Element $elementMPID is not in its parent.');
    }
    if (positionInNewParent < 0 ||
        positionInNewParent > newParent.childrenMPIDs.length) {
      throw THCustomException(
        'Invalid insertion position $positionInNewParent.',
      );
    }
    if (oldParent.mpID != newParent.mpID) {
      substituteElement(
        element.copyWith(
          parentMPID: newParent is TH2File ? -1 : newParent.mpID,
        ),
      );
    }
    newParent.childrenMPIDs.insert(positionInNewParent, elementMPID);
    oldParent.invalidateDrawableChildrenCache();
    newParent.invalidateDrawableChildrenCache();
    if (oldParent is MPBoundingBoxMixin) {
      (oldParent as MPBoundingBoxMixin).clearBoundingBox();
    }
    if (newParent is MPBoundingBoxMixin) {
      (newParent as MPBoundingBoxMixin).clearBoundingBox();
    }
    if (oldParent is THScrap) oldParent.invalidateElementTypeCaches();
    if (newParent is THScrap) newParent.invalidateElementTypeCaches();
    if (oldParent is TH2File || newParent is TH2File) _scrapMPIDs = null;
  }

  String getNewTHID({THElement? element, String prefix = ''}) {
    if ((prefix == '') && (element != null)) {
      prefix = element.elementType.name;
    }

    int counter = 1;
    String newTHID = '$prefix$counter';

    while (isTHIDTaken(newTHID)) {
      counter++;
      newTHID = '$prefix$counter';
    }

    return newTHID;
  }

  @override
  int get mpID => _mpID;

  @override
  TH2File get th2File => this;

  @override
  void setTH2File(TH2File th2File) {
    /// Nothing to do here, as TH2File is the top-level element.
  }
}
