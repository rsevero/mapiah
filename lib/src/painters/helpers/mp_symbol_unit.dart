// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'package:mapiah/main.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/parts/types/th_length_unit_type.dart';

/// Converts the Therion symbol unit from logical pixels to canvas units.
class MPSymbolUnit {
  final double canvasScale;
  final double devicePixelRatio;

  /// The active scrap's `-scale` option, in [scrapLengthUnitType] real-world
  /// units per drawing (`.th2` file coordinate) unit — Mapiah's own
  /// `TH2FileEditController.scrapLengthUnitsPerPoint`/`scrapLengthUnitType`
  /// (`1.0`/meter with no `-scale` option, matching Therion's own
  /// unscaled-coordinates default).
  final double scrapLengthUnitsPerPoint;
  final THLengthUnitType scrapLengthUnitType;

  /// Set only by [MPSymbolUnit.preview]: the fixed [canvasValue].
  final double? _fixedCanvasValue;

  /// Set only by [MPSymbolUnit.preview]: the fixed [oneMeterInLocalUnits].
  final double? _fixedOneMeterInLocalUnits;

  const MPSymbolUnit({
    required this.canvasScale,
    required this.devicePixelRatio,
    required this.scrapLengthUnitsPerPoint,
    required this.scrapLengthUnitType,
  }) : _fixedCanvasValue = null,
       _fixedOneMeterInLocalUnits = null,
       assert(canvasScale > 0),
       assert(devicePixelRatio > 0),
       assert(scrapLengthUnitsPerPoint > 0);

  /// A unit with fixed effective values, independent of the
  /// `TH2Edit_LineSymbolUnit` setting, canvas zoom and the active scrap, for
  /// the element-type previews of the element tree.
  ///
  /// Not for label drawing: [canvasScale] and [devicePixelRatio], which
  /// only `MPLabelPainter` reads, are placeholder values here.
  const MPSymbolUnit.preview({
    required double canvasValue,
    required double oneMeterInLocalUnits,
  }) : _fixedCanvasValue = canvasValue,
       _fixedOneMeterInLocalUnits = oneMeterInLocalUnits,
       canvasScale = 1.0,
       devicePixelRatio = 1.0,
       scrapLengthUnitsPerPoint = 1.0,
       scrapLengthUnitType = THLengthUnitType.meter,
       assert(canvasValue > 0),
       assert(oneMeterInLocalUnits > 0);

  /// The symbol unit of Therion's line symbols, in canvas coordinates: the
  /// `TH2Edit_LineSymbolUnit` setting at the canvas zoom. Points use
  /// [pointCanvasValue] and areas [areaCanvasValue].
  double get canvasValue {
    final double? fixedCanvasValue = _fixedCanvasValue;

    if (fixedCanvasValue != null) {
      return fixedCanvasValue;
    }

    final double symbolUnitOnScreen = mpLocator.mpSettingsController
        .getDoubleWithDefault(MPSettingID.TH2Edit_LineSymbolUnit);

    return symbolUnitOnScreen / (canvasScale * devicePixelRatio);
  }

  /// The symbol unit of Therion's point symbols and labels, in canvas
  /// coordinates: the `TH2Edit_PointSymbolUnit` setting at the canvas zoom.
  /// A [MPSymbolUnit.preview] unit uses its fixed [canvasValue] for points
  /// too.
  double get pointCanvasValue {
    final double? fixedCanvasValue = _fixedCanvasValue;

    if (fixedCanvasValue != null) {
      return fixedCanvasValue;
    }

    final double pointSymbolUnitOnScreen = mpLocator.mpSettingsController
        .getDoubleWithDefault(MPSettingID.TH2Edit_PointSymbolUnit);

    return pointSymbolUnitOnScreen / (canvasScale * devicePixelRatio);
  }

  /// The symbol unit of Therion's area patterns and area painters, in
  /// canvas coordinates: the `TH2Edit_AreaSymbolUnit` setting at the canvas
  /// zoom, smaller by default than [canvasValue]. A [MPSymbolUnit.preview]
  /// unit uses its fixed [canvasValue] for areas too.
  double get areaCanvasValue {
    final double? fixedCanvasValue = _fixedCanvasValue;

    if (fixedCanvasValue != null) {
      return fixedCanvasValue;
    }

    final double areaSymbolUnitOnScreen = mpLocator.mpSettingsController
        .getDoubleWithDefault(MPSettingID.TH2Edit_AreaSymbolUnit);

    return areaSymbolUnitOnScreen / (canvasScale * devicePixelRatio);
  }

  /// The drawing-coordinate length of one real-world meter at the active
  /// scrap's declared scale — `p_handrail_SKBB`'s `tmph` (`1/Scale*72/2.54`,
  /// its own comment reads "1 m height"), re-derived from Mapiah's
  /// `-scale`-option plumbing instead of Therion's `Scale`/paper-point
  /// globals. Independent of [canvasValue]: real Therion's symbol unit `u`
  /// is a fixed physical print size unrelated to a scrap's survey scale, so
  /// this and `u` intentionally live in different scales of "bigness".
  double get oneMeterInLocalUnits {
    final double? fixedOneMeterInLocalUnits = _fixedOneMeterInLocalUnits;

    if (fixedOneMeterInLocalUnits != null) {
      return fixedOneMeterInLocalUnits;
    }

    final double oneMeterInScrapUnits =
        (scrapLengthUnitType == THLengthUnitType.meter)
        ? 1.0
        : lengthConversionFactors[THLengthUnitType
              .meter]![scrapLengthUnitType]!;

    return oneMeterInScrapUnits / scrapLengthUnitsPerPoint;
  }
}
