// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_command_option_aux.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/commands/factories/mp_command_factory.dart';
import 'package:mapiah/src/commands/mp_command.dart';
import 'package:mapiah/src/commands/types/mp_command_description_type.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_element_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_option_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_selection_controller.dart';
import 'package:mapiah/src/controllers/types/mp_window_type.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/types/mp_pla_type_subtype.dart';
import 'package:mapiah/src/elements/types/th_point_type.dart';
import 'package:mapiah/src/elements/xvi/xvi_file.dart';
import 'package:mapiah/src/elements/xvi/xvi_station.dart';
import 'package:mapiah/src/selected/mp_selected_element.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/types/mp_button_type.dart';
import 'package:mobx/mobx.dart';

part 'th2_file_edit_user_interaction_controller.g.dart';

/// This controller is responsible for handling user interactions. Its methods
/// are called by the widgets that are responsible for user interactions. These
/// methods should create and execute MPCommands.
class TH2FileEditUserInteractionController = TH2FileEditUserInteractionControllerBase
    with _$TH2FileEditUserInteractionController;

abstract class TH2FileEditUserInteractionControllerBase with Store {
  bool get _isLineSegmentOptionTarget =>
      !_th2FileEditController.overlayWindowController.getIsOverlayWindowShown(
        MPWindowType.scrapOptions,
      ) &&
      _th2FileEditController.optionEditController.currentOptionElementsType ==
          MPOptionElementType.lineSegment;

  Iterable<MPSelectedElement> _optionTargetElements() {
    if (_th2FileEditController.overlayWindowController.getIsOverlayWindowShown(
      MPWindowType.scrapOptions,
    )) {
      final int scrapMPID =
          _th2FileEditController.optionEditController.optionsScrapMPID;
      return <MPSelectedElement>[
        MPSelectedScrap(originalScrap: _th2File.scrapByMPID(scrapMPID)),
      ];
    }
    final TH2FileEditSelectionController selection =
        _th2FileEditController.selectionController;
    return _isLineSegmentOptionTarget
        ? selection.selectedEndControlPoints.values
        : selection.mpSelectedElementsLogical.values;
  }

  @readonly
  TH2File _th2File;

  @readonly
  TH2FileEditController _th2FileEditController;

  TH2FileEditUserInteractionControllerBase(this._th2FileEditController)
    : _th2File = _th2FileEditController.th2File;

  Path _compassPath = Path();
  bool _therionStationPointNameCoordinateCacheIsDirty = true;

  /// Whether the stations of the cache are right but not sorted, nor in
  /// [_therionStationPointNameCoordinateSectorCache]: a command may move many
  /// stations, so it is only done when the cache is read.
  bool _therionStationPointNameCoordinateCacheNeedsSorting = false;
  int _therionStationSortsCount = 0;
  bool _xviStationPointNameCoordinateCacheIsDirty = true;
  List<MPStationPointNameCoordinateRecord>
  _therionStationPointNameCoordinateCache =
      <MPStationPointNameCoordinateRecord>[];
  List<MPStationPointNameCoordinateRecord> _xviStationPointNameCoordinateCache =
      <MPStationPointNameCoordinateRecord>[];
  Map<
    MPStationPointNameCoordinateSector,
    List<MPStationPointNameCoordinateRecord>
  >
  _therionStationPointNameCoordinateSectorCache =
      <
        MPStationPointNameCoordinateSector,
        List<MPStationPointNameCoordinateRecord>
      >{};
  Map<
    MPStationPointNameCoordinateSector,
    List<MPStationPointNameCoordinateRecord>
  >
  _xviStationPointNameCoordinateSectorCache =
      <
        MPStationPointNameCoordinateSector,
        List<MPStationPointNameCoordinateRecord>
      >{};

  void setCompassPath(Path path) {
    _compassPath = path;
  }

  Path get compassPath => _compassPath;

  List<MPStationPointNameCoordinateRecord>
  getStationPointNameCoordinateCache() {
    _updateTherionStationPointNameCoordinateCacheIfDirty();
    _updateXVIStationPointNameCoordinateCacheIfDirty();

    return List<MPStationPointNameCoordinateRecord>.unmodifiable(
      <MPStationPointNameCoordinateRecord>[
        ..._therionStationPointNameCoordinateCache,
        ..._xviStationPointNameCoordinateCache,
      ],
    );
  }

  List<MPStationPointNameCoordinateRecord>
  getStationPointNameCoordinateCacheUnderScreenPosition(Offset screenPosition) {
    _updateTherionStationPointNameCoordinateCacheIfDirty();
    _updateXVIStationPointNameCoordinateCacheIfDirty();

    return List<MPStationPointNameCoordinateRecord>.unmodifiable(
      _getStationPointNameCoordinateCacheUnderScreenPosition(
        screenPosition: screenPosition,
        includeTherion: true,
        includeXVI: true,
      ),
    );
  }

  List<MPStationPointNameCoordinateRecord>
  getTherionStationPointNameCoordinateCache() {
    _updateTherionStationPointNameCoordinateCacheIfDirty();

    return List<MPStationPointNameCoordinateRecord>.unmodifiable(
      _therionStationPointNameCoordinateCache,
    );
  }

  List<MPStationPointNameCoordinateRecord>
  getXVIStationPointNameCoordinateCache() {
    _updateXVIStationPointNameCoordinateCacheIfDirty();

    return List<MPStationPointNameCoordinateRecord>.unmodifiable(
      _xviStationPointNameCoordinateCache,
    );
  }

  String? getUniqueUnusedXVIStationNameUnderScreenPosition(
    Offset screenPosition,
  ) {
    _updateTherionStationPointNameCoordinateCacheIfDirty();
    _updateXVIStationPointNameCoordinateCacheIfDirty();

    final List<MPStationPointNameCoordinateRecord> xviStationsUnderCursor =
        _getStationPointNameCoordinateCacheUnderScreenPosition(
          screenPosition: screenPosition,
          includeTherion: false,
          includeXVI: true,
        );

    if (xviStationsUnderCursor.length != 1) {
      return null;
    }

    final String xviStationName = xviStationsUnderCursor.first.name;

    if (_hasTherionStationName(xviStationName)) {
      return null;
    }

    return xviStationName;
  }

  bool _hasTherionStationName(String stationName) {
    for (final MPStationPointNameCoordinateRecord therionStation
        in _therionStationPointNameCoordinateCache) {
      if (therionStation.name == stationName) {
        return true;
      }
    }

    for (final THPoint point in _th2File.getPoints()) {
      if (point.pointType != THPointType.station) {
        continue;
      }

      final String? therionStationName = MPCommandOptionAux.getName(point);

      if (therionStationName == stationName) {
        return true;
      }
    }

    return false;
  }

  void markStationPointNameCoordinateCacheDirty() {
    markTherionStationPointNameCoordinateCacheDirty();
    markXVIStationPointNameCoordinateCacheDirty();
  }

  void markTherionStationPointNameCoordinateCacheDirty() {
    _therionStationPointNameCoordinateCacheIsDirty = true;
  }

  void markXVIStationPointNameCoordinateCacheDirty() {
    _xviStationPointNameCoordinateCacheIsDirty = true;
  }

  void _updateTherionStationPointNameCoordinateCacheIfDirty() {
    if (_therionStationPointNameCoordinateCacheIsDirty) {
      _therionStationPointNameCoordinateCache =
          _getVisibleTherionStationPointRecords();
    } else if (!_therionStationPointNameCoordinateCacheNeedsSorting) {
      return;
    }

    _sortStationPointNameCoordinateRecordsByName(
      _therionStationPointNameCoordinateCache,
    );
    _therionStationPointNameCoordinateSectorCache =
        _createStationPointNameCoordinateSectorCache(
          _therionStationPointNameCoordinateCache,
        );
    _therionStationPointNameCoordinateCacheIsDirty = false;
    _therionStationPointNameCoordinateCacheNeedsSorting = false;
    _therionStationSortsCount++;
  }

  /// How many times the stations of the drawing were sorted.
  @visibleForTesting
  int get debugTherionStationSortsCount => _therionStationSortsCount;

  bool syncTherionStationCacheForElementChange({
    THElement? originalElement,
    THElement? modifiedElement,
  }) {
    if (_therionStationPointNameCoordinateCacheIsDirty) {
      return false;
    }

    if ((originalElement is! THPoint) && (modifiedElement is! THPoint)) {
      return false;
    }

    final int? originalMPID = (originalElement is THPoint)
        ? originalElement.mpID
        : null;
    final int? modifiedMPID = (modifiedElement is THPoint)
        ? modifiedElement.mpID
        : null;
    final int? targetMPID = modifiedMPID ?? originalMPID;

    if (targetMPID == null) {
      return false;
    }

    _therionStationPointNameCoordinateCache.removeWhere(
      (MPStationPointNameCoordinateRecord record) =>
          (record.source == mpStationSourceTherion) &&
          (record.elementMPID == targetMPID),
    );

    final THElement? candidateElement = modifiedElement ?? originalElement;
    final MPStationPointNameCoordinateRecord? newRecord =
        _createVisibleTherionStationRecord(candidateElement);

    if (newRecord != null) {
      _therionStationPointNameCoordinateCache.add(newRecord);
    }

    _therionStationPointNameCoordinateCacheNeedsSorting = true;

    return true;
  }

  void _updateXVIStationPointNameCoordinateCacheIfDirty() {
    if (!_xviStationPointNameCoordinateCacheIsDirty) {
      return;
    }

    final List<MPStationPointNameCoordinateRecord> xviStationRecords =
        _getVisibleXVIStationPointRecords();

    _sortStationPointNameCoordinateRecordsByName(xviStationRecords);

    _xviStationPointNameCoordinateCache = xviStationRecords;
    _xviStationPointNameCoordinateSectorCache =
        _createStationPointNameCoordinateSectorCache(xviStationRecords);
    _xviStationPointNameCoordinateCacheIsDirty = false;
  }

  List<MPStationPointNameCoordinateRecord>
  _getStationPointNameCoordinateCacheUnderScreenPosition({
    required Offset screenPosition,
    required bool includeTherion,
    required bool includeXVI,
  }) {
    final MPStationPointNameCoordinateSector mouseSector =
        _getStationPointNameCoordinateSector(screenPosition);
    final Offset canvasPosition = _th2FileEditController.offsetScreenToCanvas(
      screenPosition,
    );
    final double toleranceSquared =
        _th2FileEditController.selectionToleranceSquaredOnCanvas;
    final List<MPStationPointNameCoordinateRecord> stationRecords =
        <MPStationPointNameCoordinateRecord>[];

    for (final MPStationPointNameCoordinateSector sector
        in mouseSector.getSectorAndAdjacentSectors()) {
      if (includeTherion) {
        _addStationPointNameCoordinateRecordsUnderCursor(
          stationRecords: stationRecords,
          candidateStationRecords:
              _therionStationPointNameCoordinateSectorCache[sector] ??
              <MPStationPointNameCoordinateRecord>[],
          canvasPosition: canvasPosition,
          toleranceSquared: toleranceSquared,
        );
      }

      if (includeXVI) {
        _addStationPointNameCoordinateRecordsUnderCursor(
          stationRecords: stationRecords,
          candidateStationRecords:
              _xviStationPointNameCoordinateSectorCache[sector] ??
              <MPStationPointNameCoordinateRecord>[],
          canvasPosition: canvasPosition,
          toleranceSquared: toleranceSquared,
        );
      }
    }

    _sortStationPointNameCoordinateRecordsBySourceAndName(stationRecords);

    return stationRecords;
  }

  void _addStationPointNameCoordinateRecordsUnderCursor({
    required List<MPStationPointNameCoordinateRecord> stationRecords,
    required List<MPStationPointNameCoordinateRecord> candidateStationRecords,
    required Offset canvasPosition,
    required double toleranceSquared,
  }) {
    for (final MPStationPointNameCoordinateRecord station
        in candidateStationRecords) {
      final double distanceSquared =
          (station.coordinates - canvasPosition).distanceSquared;

      if (distanceSquared > toleranceSquared) {
        continue;
      }

      stationRecords.add(station);
    }
  }

  Map<
    MPStationPointNameCoordinateSector,
    List<MPStationPointNameCoordinateRecord>
  >
  _createStationPointNameCoordinateSectorCache(
    List<MPStationPointNameCoordinateRecord> stationRecords,
  ) {
    final Map<
      MPStationPointNameCoordinateSector,
      List<MPStationPointNameCoordinateRecord>
    >
    sectorCache =
        <
          MPStationPointNameCoordinateSector,
          List<MPStationPointNameCoordinateRecord>
        >{};

    for (final MPStationPointNameCoordinateRecord stationRecord
        in stationRecords) {
      final Offset screenPosition = _th2FileEditController.offsetCanvasToScreen(
        stationRecord.coordinates,
      );
      final MPStationPointNameCoordinateSector sector =
          _getStationPointNameCoordinateSector(screenPosition);

      sectorCache
          .putIfAbsent(sector, () => <MPStationPointNameCoordinateRecord>[])
          .add(stationRecord);
    }

    return sectorCache;
  }

  MPStationPointNameCoordinateSector _getStationPointNameCoordinateSector(
    Offset screenPosition,
  ) {
    final Rect screenBoundingBox = _th2FileEditController.screenBoundingBox;
    final double sectorWidth = mpLocator.mpSettingsController
        .getDoubleWithDefault(MPSettingID.TH2Edit_SelectionTolerance);
    final Offset sectorRelativePosition =
        screenPosition - screenBoundingBox.topLeft;
    final int column = (sectorRelativePosition.dx / sectorWidth).floor();
    final int row = (sectorRelativePosition.dy / sectorWidth).floor();

    return MPStationPointNameCoordinateSector(column: column, row: row);
  }

  void _sortStationPointNameCoordinateRecordsByName(
    List<MPStationPointNameCoordinateRecord> stationRecords,
  ) {
    stationRecords.sort((
      MPStationPointNameCoordinateRecord firstRecord,
      MPStationPointNameCoordinateRecord secondRecord,
    ) {
      return firstRecord.name.toLowerCase().compareTo(
        secondRecord.name.toLowerCase(),
      );
    });
  }

  void _sortStationPointNameCoordinateRecordsBySourceAndName(
    List<MPStationPointNameCoordinateRecord> stationRecords,
  ) {
    stationRecords.sort((
      MPStationPointNameCoordinateRecord firstRecord,
      MPStationPointNameCoordinateRecord secondRecord,
    ) {
      final int sourceComparison = firstRecord.source.compareTo(
        secondRecord.source,
      );

      if (sourceComparison != 0) {
        return sourceComparison;
      }

      return firstRecord.name.toLowerCase().compareTo(
        secondRecord.name.toLowerCase(),
      );
    });
  }

  @action
  void prepareSetOption({
    required THCommandOption? option,
    required THCommandOptionType optionType,
  }) {
    if (option == null) {
      _prepareUnsetOption(optionType);
    } else {
      _prepareSetOption(option);
    }

    _th2FileEditController.stateController.state.updateStatusBarMessage();
    _th2FileEditController.overlayWindowController.setShowOverlayWindow(
      MPWindowType.optionChoices,
      false,
    );
  }

  void _prepareSetOption(THCommandOption option) {
    final bool isMainModifierPressed = MPInteractionAux.isMainModifierPressed();
    final List<THElement> candidateElementsForNewOption = [];
    final bool isLineSegmentOption = _isLineSegmentOptionTarget;
    final Iterable<MPSelectedElement> selectedElements =
        _optionTargetElements();

    for (final MPSelectedElement selectedElement in selectedElements) {
      candidateElementsForNewOption.add(selectedElement.originalElementClone);
    }

    if (candidateElementsForNewOption.isEmpty) {
      if (_th2FileEditController.optionEditController.isDefaultOptionsMode) {
        final THElementType elementType = _th2FileEditController
            .optionEditController
            .defaultOptionsElementType;

        _th2FileEditController.defaultOptionsController.setDefault(
          elementType,
          option.copyWith(parentMPID: -1, originalLineInTH2File: ''),
        );
        _th2FileEditController.optionEditController
            .updateDefaultOptionsStateMap();
      }
    } else {
      final List<THElement> actualElementsForNewOption = [];

      option.setTH2File(_th2File);

      for (final THElement element in candidateElementsForNewOption) {
        element.setTH2File(_th2File);
        if ((element is THHasOptionsMixin) &&
            (isMainModifierPressed ||
                MPCommandOptionAux.elementTypeSupportsOptionType(
                  element,
                  option.type,
                )) &&
            (!element.hasOption(option.type) ||
                element.getOption(option.type) != option)) {
          actualElementsForNewOption.add(element);

          if (option is THSubtypeCommandOption) {
            _setLastPLATypeSubtypeFromElementAndSubtype(
              element: element,
              subtype: option.subtype,
            );
          }
        }
      }

      if (actualElementsForNewOption.isNotEmpty) {
        final MPCommand addOptionCommand =
            (option.type == THCommandOptionType.attr)
            ? MPCommandFactory.setAttrOptionOnElements(
                elements: actualElementsForNewOption,
                toOption: option as THAttrCommandOption,
                th2File: _th2FileEditController.th2File,
              )
            : MPCommandFactory.setOptionOnElements(
                elements: actualElementsForNewOption,
                toOption: option,
                th2File: _th2FileEditController.th2File,
              );

        _th2FileEditController.execute(addOptionCommand);

        if (isLineSegmentOption) {
          _th2FileEditController.optionEditController
              .updateElementOptionMapForLineSegments();
        } else {
          _th2FileEditController.optionEditController.updateOptionStateMap();
        }
      }
    }
  }

  List<MPStationPointNameCoordinateRecord>
  _getVisibleTherionStationPointRecords() {
    final List<MPStationPointNameCoordinateRecord> stationRecords =
        <MPStationPointNameCoordinateRecord>[];

    for (final THScrap scrap in _th2File.getScraps()) {
      if (!_th2FileEditController.hideElementController.isScrapVisible(
        scrap.mpID,
      )) {
        continue;
      }

      for (final int elementMPID in scrap.childrenMPIDs) {
        if (!_th2FileEditController.hideElementController.isElementVisible(
          elementMPID,
        )) {
          continue;
        }

        final THElement element = _th2File.elementByMPID(elementMPID);

        if (element is! THPoint) {
          continue;
        }

        if (element.pointType != THPointType.station) {
          continue;
        }

        final String? stationName = MPCommandOptionAux.getName(element);

        if ((stationName == null) || stationName.isEmpty) {
          continue;
        }

        if (!_isCanvasPointVisible(element.position.coordinates)) {
          continue;
        }

        stationRecords.add(
          MPStationPointNameCoordinateRecord(
            source: mpStationSourceTherion,
            name: stationName,
            coordinates: element.position.coordinates,
            elementMPID: element.mpID,
          ),
        );
      }
    }

    return stationRecords;
  }

  List<MPStationPointNameCoordinateRecord> _getVisibleXVIStationPointRecords() {
    if (!_th2FileEditController.showImages) {
      return <MPStationPointNameCoordinateRecord>[];
    }

    final List<MPStationPointNameCoordinateRecord> stationRecords =
        <MPStationPointNameCoordinateRecord>[];

    for (final MPRuntimeImageInsertConfigMixin image in _th2File.getImages()) {
      final MPRuntimeImageInsertConfigMixin renderedImage =
          _th2FileEditController.stateController
              .getImageOperationRenderedImageForImage(image.mpID) ??
          image;

      if (!renderedImage.isVisible) {
        continue;
      }

      final MPRuntimeXVIImageInsertConfigMixin? xviImage =
          renderedImage.asXVIImage;

      if (xviImage == null) {
        continue;
      }

      stationRecords.addAll(_getVisibleXVIImageStationPointRecords(xviImage));
    }

    return stationRecords;
  }

  List<MPStationPointNameCoordinateRecord>
  _getVisibleXVIImageStationPointRecords(
    MPRuntimeXVIImageInsertConfigMixin xviImage,
  ) {
    final XVIFile? xviFile = xviImage.getXVIFile(_th2FileEditController);

    if (xviFile == null) {
      return <MPStationPointNameCoordinateRecord>[];
    }

    final Offset imageGridOffset = Offset(
      xviImage.xviRootedXX,
      xviImage.xviRootedYY,
    );
    final Offset imageOffset =
        imageGridOffset - Offset(xviFile.grid.gx.value, xviFile.grid.gy.value);
    final List<MPStationPointNameCoordinateRecord> stationRecords =
        <MPStationPointNameCoordinateRecord>[];

    for (final XVIStation station in xviFile.stations) {
      if (station.name.isEmpty) {
        continue;
      }

      final Offset stationCoordinates = xviImage
          .transformWorldPointFromBaseWorldPoint(
            station.position.coordinates + imageOffset,
          );

      if (!_isCanvasPointVisible(stationCoordinates)) {
        continue;
      }

      stationRecords.add(
        MPStationPointNameCoordinateRecord(
          source: mpStationSourceXVI,
          name: station.name,
          coordinates: stationCoordinates,
        ),
      );
    }

    return stationRecords;
  }

  bool _isCanvasPointVisible(Offset canvasPoint) {
    final Offset screenPoint = _th2FileEditController.offsetCanvasToScreen(
      canvasPoint,
    );
    final Rect screenBoundingBox = _th2FileEditController.screenBoundingBox;

    return (screenPoint.dx >= screenBoundingBox.left) &&
        (screenPoint.dx <= screenBoundingBox.right) &&
        (screenPoint.dy >= screenBoundingBox.top) &&
        (screenPoint.dy <= screenBoundingBox.bottom);
  }

  MPStationPointNameCoordinateRecord? _createVisibleTherionStationRecord(
    THElement? element,
  ) {
    if (element is! THPoint) {
      return null;
    }

    if (element.pointType != THPointType.station) {
      return null;
    }

    final String? stationName = MPCommandOptionAux.getName(element);

    if ((stationName == null) || stationName.isEmpty) {
      return null;
    }

    if (!_th2FileEditController.hideElementController.isElementVisible(
      element.mpID,
    )) {
      return null;
    }

    if (!_th2FileEditController.hideElementController.isScrapVisible(
      element.parentMPID,
    )) {
      return null;
    }

    if (!_isCanvasPointVisible(element.position.coordinates)) {
      return null;
    }

    return MPStationPointNameCoordinateRecord(
      source: mpStationSourceTherion,
      name: stationName,
      coordinates: element.position.coordinates,
      elementMPID: element.mpID,
    );
  }

  void _setLastPLATypeSubtypeFromElementAndSubtype({
    required THElement element,
    required String subtype,
  }) {
    if (element is! THHasPLATypeMixin) {
      return;
    }

    final TH2FileEditElementEditController elementEditController =
        _th2FileEditController.elementEditController;

    switch (element) {
      case THPoint point:
        elementEditController.setUsedPointType(
          pointType: point.pointType.name,
          pointSubtype: subtype,
        );
      case THLine line:
        elementEditController.setUsedLineType(
          lineType: line.lineType.name,
          lineSubtype: subtype,
        );
      case THArea area:
        elementEditController.setUsedAreaType(
          areaType: area.areaType.name,
          areaSubtype: subtype,
        );
    }
  }

  void prepareUnsetAttrOption({required String attrName}) {
    final List<THElement> candidateElementsForNewOption = [];
    final bool isLineSegmentOption = _isLineSegmentOptionTarget;
    final Iterable<MPSelectedElement> selectedElements =
        _optionTargetElements();

    for (final MPSelectedElement selectedElement in selectedElements) {
      candidateElementsForNewOption.add(selectedElement.originalElementClone);
    }

    if (candidateElementsForNewOption.isEmpty) {
      return;
    } else {
      final List<int> parentMPIDs = [];

      for (final element in candidateElementsForNewOption) {
        if ((element is THHasOptionsMixin) && element.hasAttrOption(attrName)) {
          parentMPIDs.add(element.mpID);
        }
      }

      if (parentMPIDs.isNotEmpty) {
        final MPCommand removeOptionCommand =
            MPCommandFactory.removeAttrOptionFromElements(
              attrName: attrName,
              parentMPIDs: parentMPIDs,
              th2File: _th2FileEditController.th2File,
            );

        _th2FileEditController.execute(removeOptionCommand);

        if (isLineSegmentOption) {
          _th2FileEditController.optionEditController
              .updateElementOptionMapForLineSegments();
        } else {
          _th2FileEditController.optionEditController.updateOptionStateMap();
        }
      }
    }
  }

  void _prepareUnsetOption(THCommandOptionType optionType) {
    final List<THElement> candidateElementsForNewOption = [];
    final bool isLineSegmentOption = _isLineSegmentOptionTarget;
    final Iterable<MPSelectedElement> selectedElements =
        _optionTargetElements();

    for (final MPSelectedElement selectedElement in selectedElements) {
      candidateElementsForNewOption.add(selectedElement.originalElementClone);
    }

    if (candidateElementsForNewOption.isEmpty) {
      if (_th2FileEditController.optionEditController.isDefaultOptionsMode) {
        final THElementType elementType = _th2FileEditController
            .optionEditController
            .defaultOptionsElementType;

        _th2FileEditController.defaultOptionsController.removeDefault(
          elementType,
          optionType,
        );
        _th2FileEditController.optionEditController
            .updateDefaultOptionsStateMap();
      }
    } else {
      final List<int> parentMPIDs = [];

      for (final element in candidateElementsForNewOption) {
        if ((element is THHasOptionsMixin) && element.hasOption(optionType)) {
          parentMPIDs.add(element.mpID);

          if (optionType is THSubtypeCommandOption) {
            _setLastPLATypeSubtypeFromElementAndSubtype(
              element: element,
              subtype: '',
            );
          }
        }
      }

      if (parentMPIDs.isNotEmpty) {
        final MPCommand removeOptionCommand =
            MPCommandFactory.removeOptionFromElements(
              optionType: optionType,
              parentMPIDs: parentMPIDs,
              th2File: _th2FileEditController.th2File,
            );

        _th2FileEditController.execute(removeOptionCommand);

        if (isLineSegmentOption) {
          _th2FileEditController.optionEditController
              .updateElementOptionMapForLineSegments();
        } else {
          _th2FileEditController.optionEditController.updateOptionStateMap();
        }
      }
    }
  }

  @action
  void prepareSetMultipleOptionChoice({
    required THCommandOptionType optionType,
    required String choice,
  }) {
    if (!THCommandOption.isMultipleChoiceOptions(optionType)) {
      return;
    }

    if (choice == mpUnsetOptionID) {
      _prepareUnsetMultipleOptionChoice(optionType);
    } else {
      _prepareSetMultipleOptionChoice(optionType, choice);
    }

    _th2FileEditController.overlayWindowController.setShowOverlayWindow(
      MPWindowType.optionChoices,
      false,
    );
    _th2FileEditController.elementEditController
        .updateControllersAfterElementEditPartial();
    _th2FileEditController.triggerSelectedElementsRedraw();
    _th2FileEditController.triggerEditLineRedraw();
  }

  void _prepareSetMultipleOptionChoice(
    THCommandOptionType optionType,
    String choice,
  ) {
    final bool isMainModifierPressed = MPInteractionAux.isMainModifierPressed();
    final bool isLineSegmentOption = _isLineSegmentOptionTarget;
    final Iterable<MPSelectedElement> selectedElements =
        _optionTargetElements();

    List<MPCommand> addOptionCommands = [];

    if (selectedElements.isEmpty) {
      if (_th2FileEditController.optionEditController.isDefaultOptionsMode) {
        final THElementType elementType = _th2FileEditController
            .optionEditController
            .defaultOptionsElementType;
        final THCommandOption option = THCommandOption.byType(
          parentMPID: -1,
          type: optionType,
          value: choice,
        );

        _th2FileEditController.defaultOptionsController.setDefault(
          elementType,
          option.copyWith(originalLineInTH2File: ''),
        );
        _th2FileEditController.optionEditController
            .updateDefaultOptionsStateMap();
      }
    } else {
      final List<THElement> elements = [];

      for (final MPSelectedElement mpSelectedElement in selectedElements) {
        final THElement element = mpSelectedElement.originalElementClone;

        element.setTH2File(_th2File);

        if ((element is THHasOptionsMixin) &&
            (isMainModifierPressed ||
                MPCommandOptionAux.elementTypeSupportsOptionType(
                  element,
                  optionType,
                )) &&
            (!element.hasOption(optionType) ||
                ((element.getOption(optionType)!
                            as THMultipleChoiceCommandOption)
                        .choice
                        .name !=
                    choice))) {
          elements.add(element);

          /// If the user is turning on the smooth option for some segments,
          /// they should be smoothed.
          if ((optionType == THCommandOptionType.smooth) &&
              (choice == 'on') &&
              (element is THLineSegment)) {
            final MPCommand? smoothCommand = _th2FileEditController
                .elementEditController
                .getSmoothLineSegmentsCommand(element);

            if (smoothCommand != null) {
              addOptionCommands.add(smoothCommand);
            }
          }

          /// If the user is turning on the close option of some lines, the ones
          /// whose extremities don't coincide get a line segment joining them.
          if ((optionType == THCommandOptionType.close) &&
              (choice == THOptionChoicesOnOffAutoType.on.name) &&
              (element is THLine)) {
            final MPCommand? closeLineCommand = _th2FileEditController
                .elementEditController
                .getCloseLineCommand(element);

            if (closeLineCommand != null) {
              addOptionCommands.add(closeLineCommand);
            }
          }
        }
      }

      if (elements.isNotEmpty) {
        addOptionCommands.insert(
          0,
          MPCommandFactory.setOptionOnElements(
            elements: elements,
            toOption: THCommandOption.byType(
              /// This parentMPID will be replaced in the command factory.
              parentMPID: _th2File.mpID,
              type: optionType,
              value: choice,
            ),
            th2File: _th2File,
          ),
        );
      }

      if (addOptionCommands.isNotEmpty) {
        final MPCommand addOptionFinalCommand = (addOptionCommands.length == 1)
            ? addOptionCommands.first
            : MPMultipleElementsCommand.forCWJM(
                commandsList: addOptionCommands,
                completionType:
                    MPMultipleElementsCommandCompletionType.optionsEdited,
                descriptionType: elements.length == 1
                    ? MPCommandDescriptionType.setOptionToElement
                    : MPCommandDescriptionType.setOptionToElements,
              );

        _th2FileEditController.execute(addOptionFinalCommand);

        if (isLineSegmentOption) {
          _th2FileEditController.optionEditController
              .updateElementOptionMapForLineSegments();
        } else {
          _th2FileEditController.optionEditController.updateOptionStateMap();
        }
      }
    }
  }

  void _prepareUnsetMultipleOptionChoice(THCommandOptionType optionType) {
    final bool isLineSegmentOption = _isLineSegmentOptionTarget;
    final Iterable<MPSelectedElement> selectedElements =
        _optionTargetElements();

    if (selectedElements.isEmpty) {
      if (_th2FileEditController.optionEditController.isDefaultOptionsMode) {
        final THElementType elementType = _th2FileEditController
            .optionEditController
            .defaultOptionsElementType;

        _th2FileEditController.defaultOptionsController.removeDefault(
          elementType,
          optionType,
        );
        _th2FileEditController.optionEditController
            .updateDefaultOptionsStateMap();
      }
    } else {
      final List<int> parentMPIDs = [];

      for (final mpSelectedElement in selectedElements) {
        final THElement element = mpSelectedElement.originalElementClone;

        if ((element is THHasOptionsMixin) && element.hasOption(optionType)) {
          parentMPIDs.add(element.mpID);
        }
      }

      if (parentMPIDs.isNotEmpty) {
        final MPCommand removeOptionCommand =
            MPCommandFactory.removeOptionFromElements(
              optionType: optionType,
              parentMPIDs: parentMPIDs,
              th2File: _th2FileEditController.th2File,
            );

        _th2FileEditController.execute(removeOptionCommand);

        if (isLineSegmentOption) {
          _th2FileEditController.optionEditController
              .updateElementOptionMapForLineSegments();
        } else {
          _th2FileEditController.optionEditController.updateOptionStateMap();
        }
      }
    }
  }

  @action
  void prepareSetLineSegmentType({
    required MPSelectedLineSegmentType selectedLineSegmentType,
  }) {
    if ((selectedLineSegmentType == MPSelectedLineSegmentType.mixed) ||
        (selectedLineSegmentType == MPSelectedLineSegmentType.none)) {
      return;
    }

    final TH2File th2File = _th2FileEditController.th2File;
    final TH2FileEditSelectionController selectionController =
        _th2FileEditController.selectionController;
    final Iterable<MPSelectedEndControlPoint> selectedEndControlPoints =
        selectionController.selectedEndControlPoints.values;

    if (selectedEndControlPoints.isEmpty) {
      return;
    }

    final THLine thLine = th2File.lineByMPID(
      selectedEndControlPoints.first.originalElementClone.parentMPID,
    );
    final Map<int, int> lineSegmentsPositionsByMPID = thLine
        .getLineSegmentPositionsByLineSegmentMPID(th2File);
    final List<THLineSegment> willChangeLineSegments = [];
    final THElementType elementType =
        selectedLineSegmentType ==
            MPSelectedLineSegmentType.bezierCurveLineSegment
        ? THElementType.bezierCurveLineSegment
        : THElementType.straightLineSegment;

    for (final MPSelectedEndControlPoint selectedEndControlPoint
        in selectedEndControlPoints) {
      final int lineSegmentMPID = selectedEndControlPoint.mpID;

      if (!lineSegmentsPositionsByMPID.containsKey(lineSegmentMPID) ||
          (lineSegmentsPositionsByMPID[lineSegmentMPID]! == 0)) {
        continue;
      }

      final THLineSegment lineSegment = th2File.lineSegmentByMPID(
        lineSegmentMPID,
      );

      if ((lineSegment.elementType == elementType) ||
          willChangeLineSegments.contains(lineSegment)) {
        continue;
      }

      willChangeLineSegments.add(lineSegment);
    }

    if (willChangeLineSegments.isEmpty) {
      return;
    }

    final MPCommand setLineSegmentsTypeCommand =
        MPCommandFactory.setLineSegmentsType(
          selectedLineSegmentType: selectedLineSegmentType,
          th2File: th2File,
          originalLineSegments: willChangeLineSegments,
        );

    _th2FileEditController.execute(setLineSegmentsTypeCommand);
    selectionController.setSelectedEndPointsByMPID(
      willChangeLineSegments.map((e) => e.mpID),
    );
    selectionController.updateSelectableEndAndControlPoints();
    _th2FileEditController.triggerEditLineRedraw();
    _th2FileEditController.triggerOptionsListRedraw();
  }

  void prepareConvertLineSegmentsType({
    required MPSelectedLineSegmentType selectedLineSegmentType,
  }) {
    if ((selectedLineSegmentType == MPSelectedLineSegmentType.mixed) ||
        (selectedLineSegmentType == MPSelectedLineSegmentType.none)) {
      return;
    }

    if (_th2FileEditController.isInEditSingleLineState) {
      prepareSetLineSegmentType(
        selectedLineSegmentType: selectedLineSegmentType,
      );

      return;
    }

    prepareSetSelectedLinesLineSegmentType(
      selectedLineSegmentType: selectedLineSegmentType,
    );
  }

  void prepareSetSelectedLinesLineSegmentType({
    required MPSelectedLineSegmentType selectedLineSegmentType,
  }) {
    if ((selectedLineSegmentType == MPSelectedLineSegmentType.mixed) ||
        (selectedLineSegmentType == MPSelectedLineSegmentType.none)) {
      return;
    }

    final THElementType targetElementType =
        selectedLineSegmentType ==
            MPSelectedLineSegmentType.bezierCurveLineSegment
        ? THElementType.bezierCurveLineSegment
        : THElementType.straightLineSegment;
    final List<MPCommand> conversionCommands = [];
    final Iterable<MPSelectedElement> selectedElements = _th2FileEditController
        .selectionController
        .mpSelectedElementsLogical
        .values;

    for (final MPSelectedElement selectedElement in selectedElements) {
      if (selectedElement is! MPSelectedLine) {
        continue;
      }

      final THLine line = _th2File.lineByMPID(selectedElement.mpID);
      final List<THLineSegment> lineSegments = line.getLineSegments(_th2File);
      final List<THLineSegment> lineSegmentsToConvert = [];

      for (final THLineSegment lineSegment in lineSegments.skip(1)) {
        if (lineSegment.elementType == targetElementType) {
          continue;
        }

        lineSegmentsToConvert.add(lineSegment);
      }

      if (lineSegmentsToConvert.isEmpty) {
        continue;
      }

      conversionCommands.add(
        MPCommandFactory.setLineSegmentsType(
          selectedLineSegmentType: selectedLineSegmentType,
          th2File: _th2File,
          originalLineSegments: lineSegmentsToConvert,
        ),
      );
    }

    if (conversionCommands.isEmpty) {
      return;
    }

    final MPCommand conversionCommand =
        MPCommandFactory.multipleCommandsFromList(
          commandsList: conversionCommands,
          descriptionType: MPCommandDescriptionType.editLineSegmentsType,
          completionType:
              MPMultipleElementsCommandCompletionType.lineSegmentsEdited,
        );

    _th2FileEditController.execute(conversionCommand);
    _th2FileEditController.triggerSelectedElementsRedraw();
    _th2FileEditController.triggerOptionsListRedraw();
  }

  @action
  void prepareSetPLAType({
    required THElementType elementType,
    required String newPLAType,
  }) {
    final Iterable<MPSelectedElement> mpSelectedElements =
        _th2FileEditController
            .selectionController
            .mpSelectedElementsLogical
            .values;
    final TH2FileEditElementEditController elementEditController =
        _th2FileEditController.elementEditController;
    final MPPLAType pla = switch (elementType) {
      THElementType.area => MPPLAType.area,
      THElementType.line => MPPLAType.line,
      THElementType.point => MPPLAType.point,
      _ => throw Exception(
        'Unsupported element type $elementType in TH2FileEditUserInteractionController.prepareSetPLAType().',
      ),
    };
    final MPPLATypeSubtype typeSubtype = MPCommandOptionAux.getPLATypeSubtype(
      pla: pla,
      typeSubtypeID: newPLAType,
    );

    MPCommand setPLATypeCommand;
    List<int> mpIDs = [];

    switch (elementType) {
      case THElementType.area:
        for (final MPSelectedElement mpSelectedElement in mpSelectedElements) {
          final THElement originalElementClone =
              mpSelectedElement.originalElementClone;

          if ((originalElementClone is! THArea) ||
              MPCommandOptionAux.isSamePLATypeSubtype(
                element: originalElementClone,
                plaTypeSubtype: newPLAType,
              )) {
            continue;
          }
          mpIDs.add(originalElementClone.mpID);
          elementEditController.setUsedAreaType(
            areaType: typeSubtype.type,
            areaSubtype: typeSubtype.subtype,
          );
        }

        if (mpIDs.isEmpty) {
          return;
        }

        setPLATypeCommand = MPCommandFactory.editAreasTypeSubtype(
          areaMPIDs: mpIDs,
          newAreaTypeSubtype: newPLAType,
          th2File: _th2File,
        );

      case THElementType.line:
        for (final MPSelectedElement mpSelectedElement in mpSelectedElements) {
          final THElement originalElementClone =
              mpSelectedElement.originalElementClone;

          if ((originalElementClone is! THLine) ||
              MPCommandOptionAux.isSamePLATypeSubtype(
                element: originalElementClone,
                plaTypeSubtype: newPLAType,
              )) {
            continue;
          }
          mpIDs.add(originalElementClone.mpID);
          elementEditController.setUsedLineType(
            lineType: typeSubtype.type,
            lineSubtype: typeSubtype.subtype,
          );
        }

        if (mpIDs.isEmpty) {
          return;
        }

        setPLATypeCommand = MPCommandFactory.editLinesTypeSubtype(
          lineMPIDs: mpIDs,
          newLineTypeSubtype: newPLAType,
          th2File: _th2File,
        );
      case THElementType.point:
        for (final MPSelectedElement mpSelectedElement in mpSelectedElements) {
          final THElement originalElementClone =
              mpSelectedElement.originalElementClone;

          if ((originalElementClone is! THPoint) ||
              MPCommandOptionAux.isSamePLATypeSubtype(
                element: originalElementClone,
                plaTypeSubtype: newPLAType,
              )) {
            continue;
          }
          mpIDs.add(originalElementClone.mpID);
          elementEditController.setUsedPointType(
            pointType: typeSubtype.type,
            pointSubtype: typeSubtype.subtype,
          );
        }

        if (mpIDs.isEmpty) {
          return;
        }

        setPLATypeCommand = MPCommandFactory.editPointsTypeSubtype(
          pointMPIDs: mpIDs,
          newPointTypeSubtype: newPLAType,
          th2File: _th2File,
        );

        final bool willSetStationNames =
            THPointType.fromString(typeSubtype.type) == THPointType.station;

        _th2FileEditController.execute(setPLATypeCommand);

        if (willSetStationNames) {
          final List<THStationNameCommandOption> stationNameOptions =
              elementEditController.getNextStationNameOptions(
                parentMPIDs: mpIDs,
              );
          final List<MPCommand> setStationNameCommands = [];

          for (final THStationNameCommandOption stationNameOption
              in stationNameOptions) {
            setStationNameCommands.add(
              MPSetOptionToElementCommand(toOption: stationNameOption),
            );
          }

          if (setStationNameCommands.isNotEmpty) {
            final MPCommand setStationNamesCommand =
                MPCommandFactory.multipleCommandsFromList(
                  commandsList: setStationNameCommands,
                  descriptionType: MPCommandDescriptionType.setOptionToElements,
                  completionType:
                      MPMultipleElementsCommandCompletionType.optionsEdited,
                );

            _th2FileEditController.execute(setStationNamesCommand);
          }
        }

        _th2FileEditController.optionEditController.updateOptionStateMap();
        _th2FileEditController.triggerSelectedElementsRedraw();

        return;
      default:
        return;
    }

    _th2FileEditController.execute(setPLATypeCommand);
    _th2FileEditController.optionEditController.updateOptionStateMap();
    _th2FileEditController.triggerSelectedElementsRedraw();
  }

  @action
  void prepareRemoveAreaBorderTHID(int areaBorderTHIDMPID) {
    final THAreaBorderTHID areaBorderTHID = _th2File.areaBorderTHIDByMPID(
      areaBorderTHIDMPID,
    );
    final int areaMPID = areaBorderTHID.parentMPID;
    final THArea area = _th2File.areaByMPID(areaMPID);
    final MPCommand removeAreaBorderTHIDCommand =
        (area.getAreaBorderTHIDMPIDs(_th2File).length == 1)
        ? MPCommandFactory.removeAreaFromExisting(
            existingAreaMPID: areaMPID,
            th2File: _th2File,
          )
        : MPCommandFactory.removeAreaBorderTHIDFromExisting(
            existingAreaBorderTHIDMPID: areaBorderTHIDMPID,
            th2File: _th2File,
          );

    _th2FileEditController.execute(removeAreaBorderTHIDCommand);
    _th2FileEditController.triggerAllElementsRedraw();
    _th2FileEditController.triggerOptionsListRedraw();
  }

  @action
  void prepareAddAreaBorderTHID() {
    _th2FileEditController.stateController.onButtonPressed(
      MPButtonType.addLineToArea,
    );
  }
}

class MPStationPointNameCoordinateRecord {
  final String source;
  final String name;
  final Offset coordinates;
  final int? elementMPID;

  const MPStationPointNameCoordinateRecord({
    required this.source,
    required this.name,
    required this.coordinates,
    this.elementMPID,
  });
}

class MPStationPointNameCoordinateSector {
  final int column;
  final int row;

  const MPStationPointNameCoordinateSector({
    required this.column,
    required this.row,
  });

  List<MPStationPointNameCoordinateSector> getSectorAndAdjacentSectors() {
    final List<MPStationPointNameCoordinateSector> sectors =
        <MPStationPointNameCoordinateSector>[];

    for (
      int currentColumn = column - 1;
      currentColumn <= column + 1;
      currentColumn++
    ) {
      for (int currentRow = row - 1; currentRow <= row + 1; currentRow++) {
        sectors.add(
          MPStationPointNameCoordinateSector(
            column: currentColumn,
            row: currentRow,
          ),
        );
      }
    }

    return sectors;
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        ((other is MPStationPointNameCoordinateSector) &&
            (other.column == column) &&
            (other.row == row));
  }

  @override
  int get hashCode => Object.hash(column, row);
}
