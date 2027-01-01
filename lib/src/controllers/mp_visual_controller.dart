// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_command_option_aux.dart';
import 'package:mapiah/src/auxiliary/mp_label_text_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/constants/mp_paints.dart';
import 'package:mapiah/src/constants/tk_color_map.dart';
import 'package:mapiah/src/controllers/auxiliary/mp_label_data.dart';
import 'package:mapiah/src/controllers/auxiliary/mp_label_paint.dart';
import 'package:mapiah/src/painters/types/th_label_size.dart';
import 'package:mapiah/src/controllers/auxiliary/th_line_paint.dart';
import 'package:mapiah/src/controllers/auxiliary/th_point_paint.dart';
import 'package:mapiah/src/controllers/auxiliary/th_scrap_paint.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_th2_edit_visualization_method.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/types/th_area_type.dart';
import 'package:mapiah/src/elements/types/th_line_type.dart';
import 'package:mapiah/src/elements/types/th_point_type.dart';
import 'package:mapiah/src/painters/helpers/mp_line_decorator.dart';
import 'package:mapiah/src/painters/helpers/mp_pattern_cache.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_unit.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_area_pattern_definition.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_area_pattern_registry.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_line_registry.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_symbol_registry.dart';
import 'package:mapiah/src/painters/types/mp_line_paint_type.dart';
import 'package:mapiah/src/painters/types/mp_point_shape_type.dart';
import 'package:mapiah/src/painters/types/mp_therion_symbol_set.dart';
import 'package:mapiah/src/painters/types/mp_therion_point_symbol.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobx/mobx.dart';

part 'mp_visual_controller.g.dart';

class MPVisualController = MPVisualControllerBase with _$MPVisualController;

abstract class MPVisualControllerBase with Store {
  final MPPatternCache patternCache = MPPatternCache();

  @readonly
  TH2File _th2File;

  @readonly
  TH2FileEditController _th2FileEditController;

  MPVisualControllerBase(TH2FileEditController th2FileEditController)
    : _th2FileEditController = th2FileEditController,
      _th2File = th2FileEditController.th2File;

  static final Map<THPointType, THPointPaint> pointTypePaints = {
    THPointType.altar: THPointPaint(
      type: MPPointShapeType.arrow,
      border: THPaint.thPaint10,
      fill: THPaint.thPaint1010,
    ),
    THPointType.altitude: THPointPaint(
      type: MPPointShapeType.invertedT,
      border: THPaint.thPaint7,
    ),
    THPointType.anastomosis: THPointPaint(
      type: MPPointShapeType.asterisk,
      border: THPaint.thPaint1,
    ),
    THPointType.anchor: THPointPaint(
      type: MPPointShapeType.asterisk,
      border: THPaint.thPaint10,
    ),
    THPointType.aragonite: THPointPaint(
      type: MPPointShapeType.arrow,
      border: THPaint.thPaint12,
      fill: THPaint.thPaint1012,
    ),
    THPointType.archeoExcavation: THPointPaint(
      type: MPPointShapeType.asterisk,
      border: THPaint.thPaint16,
    ),
    THPointType.archeoMaterial: THPointPaint(
      type: MPPointShapeType.circle,
      border: THPaint.thPaint16,
      fill: THPaint.thPaint1016,
    ),
    THPointType.audio: THPointPaint(
      type: MPPointShapeType.circle,
      border: THPaint.thPaint0,
      fill: THPaint.thPaint1000,
    ),
    THPointType.bat: THPointPaint(
      type: MPPointShapeType.x,
      border: THPaint.thPaint8,
    ),
    THPointType.bedrock: THPointPaint(
      type: MPPointShapeType.circle,
      border: THPaint.thPaint1,
      fill: THPaint.thPaint1001,
    ),
    THPointType.blocks: THPointPaint(
      type: MPPointShapeType.horizontalDiamond,
      border: THPaint.thPaint1,
      fill: THPaint.thPaint1001,
    ),
    THPointType.bones: THPointPaint(
      type: MPPointShapeType.horizontalDiamond,
      border: THPaint.thPaint8,
      fill: THPaint.thPaint1008,
    ),
    THPointType.borehole: THPointPaint(
      type: MPPointShapeType.circle,
      border: THPaint.thPaint7,
      fill: THPaint.thPaint1007,
    ),
    THPointType.breakdownChoke: THPointPaint(
      type: MPPointShapeType.invertedT,
      border: THPaint.thPaint1,
    ),
    THPointType.bridge: THPointPaint(
      type: MPPointShapeType.circle,
      border: THPaint.thPaint10,
      fill: THPaint.thPaint1010,
    ),
    THPointType.camp: THPointPaint(
      type: MPPointShapeType.horizontalDiamond,
      border: THPaint.thPaint10,
      fill: THPaint.thPaint1010,
    ),
    THPointType.cavePearl: THPointPaint(
      type: MPPointShapeType.plus,
      border: THPaint.thPaint12,
    ),
    THPointType.clay: THPointPaint(
      type: MPPointShapeType.invertedTriangle,
      border: THPaint.thPaint1,
      fill: THPaint.thPaint1001,
    ),
    THPointType.clayChoke: THPointPaint(
      type: MPPointShapeType.plus,
      border: THPaint.thPaint1,
    ),
    THPointType.clayTree: THPointPaint(
      type: MPPointShapeType.x,
      border: THPaint.thPaint5,
    ),
    THPointType.continuation: THPointPaint(
      type: MPPointShapeType.verticalDiamond,
      border: THPaint.thPaint0,
      fill: THPaint.thPaint1000,
    ),
    THPointType.crystal: THPointPaint(
      type: MPPointShapeType.star,
      border: THPaint.thPaint12,
      fill: THPaint.thPaint1012,
    ),
    THPointType.curtain: THPointPaint(
      type: MPPointShapeType.verticalDiamond,
      border: THPaint.thPaint5,
      fill: THPaint.thPaint1005,
    ),
    THPointType.curtains: THPointPaint(
      type: MPPointShapeType.triangle,
      border: THPaint.thPaint5,
      fill: THPaint.thPaint1005,
    ),
    THPointType.danger: THPointPaint(
      type: MPPointShapeType.x,
      border: THPaint.thPaint0,
    ),
    THPointType.date: THPointPaint(
      type: MPPointShapeType.plus,
      border: THPaint.thPaint7,
    ),
    THPointType.debris: THPointPaint(
      type: MPPointShapeType.square,
      border: THPaint.thPaint1,
      fill: THPaint.thPaint1001,
    ),
    THPointType.dig: THPointPaint(
      type: MPPointShapeType.invertedT,
      border: THPaint.thPaint16,
    ),
    THPointType.dimensions: THPointPaint(
      type: MPPointShapeType.verticalDiamond,
      border: THPaint.thPaint7,
      fill: THPaint.thPaint1007,
    ),
    THPointType.discPillar: THPointPaint(
      type: MPPointShapeType.invertedT,
      border: THPaint.thPaint11,
    ),
    THPointType.discPillars: THPointPaint(
      type: MPPointShapeType.t,
      border: THPaint.thPaint11,
    ),
    THPointType.discStalactite: THPointPaint(
      type: MPPointShapeType.verticalDiamond,
      border: THPaint.thPaint13,
      fill: THPaint.thPaint1013,
    ),
    THPointType.discStalagmite: THPointPaint(
      type: MPPointShapeType.horizontalDiamond,
      border: THPaint.thPaint13,
      fill: THPaint.thPaint1013,
    ),
    THPointType.disk: THPointPaint(
      type: MPPointShapeType.circle,
      border: THPaint.thPaint12,
      fill: THPaint.thPaint1012,
    ),
    THPointType.electricLight: THPointPaint(
      type: MPPointShapeType.invertedT,
      border: THPaint.thPaint10,
    ),
    THPointType.entrance: THPointPaint(
      type: MPPointShapeType.arrow,
      border: THPaint.thPaint2,
      fill: THPaint.thPaint1002,
    ),
    THPointType.extra: THPointPaint(
      type: MPPointShapeType.plus,
      border: THPaint.thPaint0,
    ),
    THPointType.exVoto: THPointPaint(
      type: MPPointShapeType.invertedTriangle,
      border: THPaint.thPaint10,
      fill: THPaint.thPaint1010,
    ),
    THPointType.fixedLadder: THPointPaint(
      type: MPPointShapeType.plus,
      border: THPaint.thPaint10,
    ),
    THPointType.flowstone: THPointPaint(
      type: MPPointShapeType.verticalDiamond,
      border: THPaint.thPaint12,
      fill: THPaint.thPaint1012,
    ),
    THPointType.flute: THPointPaint(
      type: MPPointShapeType.invertedT,
      border: THPaint.thPaint12,
    ),
    THPointType.gate: THPointPaint(
      type: MPPointShapeType.square,
      border: THPaint.thPaint10,
      fill: THPaint.thPaint1010,
    ),
    THPointType.gradient: THPointPaint(
      type: MPPointShapeType.star,
      border: THPaint.thPaint1,
      fill: THPaint.thPaint1001,
    ),
    THPointType.guano: THPointPaint(
      type: MPPointShapeType.star,
      border: THPaint.thPaint8,
      fill: THPaint.thPaint1008,
    ),
    THPointType.gypsum: THPointPaint(
      type: MPPointShapeType.x,
      border: THPaint.thPaint12,
    ),
    THPointType.gypsumFlower: THPointPaint(
      type: MPPointShapeType.asterisk,
      border: THPaint.thPaint12,
    ),
    THPointType.handrail: THPointPaint(
      type: MPPointShapeType.star,
      border: THPaint.thPaint10,
      fill: THPaint.thPaint1010,
    ),
    THPointType.height: THPointPaint(
      type: MPPointShapeType.t,
      border: THPaint.thPaint7,
    ),
    THPointType.helictite: THPointPaint(
      type: MPPointShapeType.star,
      border: THPaint.thPaint5,
      fill: THPaint.thPaint1005,
    ),
    THPointType.humanBones: THPointPaint(
      type: MPPointShapeType.verticalDiamond,
      border: THPaint.thPaint8,
      fill: THPaint.thPaint1008,
    ),
    THPointType.ice: THPointPaint(
      type: MPPointShapeType.star,
      border: THPaint.thPaint6,
      fill: THPaint.thPaint1006,
    ),
    THPointType.icePillar: THPointPaint(
      type: MPPointShapeType.verticalDiamond,
      border: THPaint.thPaint6,
      fill: THPaint.thPaint1006,
    ),
    THPointType.iceStalactite: THPointPaint(
      type: MPPointShapeType.t,
      border: THPaint.thPaint6,
    ),
    THPointType.iceStalagmite: THPointPaint(
      type: MPPointShapeType.invertedT,
      border: THPaint.thPaint6,
    ),
    THPointType.karren: THPointPaint(
      type: MPPointShapeType.t,
      border: THPaint.thPaint1,
    ),
    THPointType.label: THPointPaint(
      type: MPPointShapeType.horizontalDiamond,
      border: THPaint.thPaint0,
      fill: THPaint.thPaint1000,
    ),
    THPointType.lowEnd: THPointPaint(
      type: MPPointShapeType.horizontalDiamond,
      border: THPaint.thPaint2,
      fill: THPaint.thPaint1002,
    ),
    THPointType.mapConnection: THPointPaint(
      type: MPPointShapeType.invertedT,
      border: THPaint.thPaint0,
    ),
    THPointType.masonry: THPointPaint(
      type: MPPointShapeType.t,
      border: THPaint.thPaint10,
    ),
    THPointType.moonmilk: THPointPaint(
      type: MPPointShapeType.triangle,
      border: THPaint.thPaint12,
      fill: THPaint.thPaint1012,
    ),
    THPointType.mud: THPointPaint(
      type: MPPointShapeType.verticalDiamond,
      border: THPaint.thPaint1,
      fill: THPaint.thPaint1001,
    ),
    THPointType.mudcrack: THPointPaint(
      type: MPPointShapeType.verticalDiamond,
      border: THPaint.thPaint1,
      fill: THPaint.thPaint1001,
    ),
    THPointType.nameplate: THPointPaint(
      type: MPPointShapeType.triangle,
      border: THPaint.thPaint10,
      fill: THPaint.thPaint1010,
    ),
    THPointType.narrowEnd: THPointPaint(
      type: MPPointShapeType.verticalDiamond,
      border: THPaint.thPaint2,
      fill: THPaint.thPaint1002,
    ),
    THPointType.noEquipment: THPointPaint(
      type: MPPointShapeType.invertedTriangle,
      border: THPaint.thPaint0,
      fill: THPaint.thPaint1000,
    ),
    THPointType.noWheelchair: THPointPaint(
      type: MPPointShapeType.square,
      border: THPaint.thPaint0,
      fill: THPaint.thPaint1000,
    ),
    THPointType.paleoMaterial: THPointPaint(
      type: MPPointShapeType.horizontalDiamond,
      border: THPaint.thPaint16,
      fill: THPaint.thPaint1016,
    ),
    THPointType.passageHeight: THPointPaint(
      type: MPPointShapeType.invertedTriangle,
      border: THPaint.thPaint7,
      fill: THPaint.thPaint1007,
    ),
    THPointType.pebbles: THPointPaint(
      type: MPPointShapeType.x,
      border: THPaint.thPaint1,
    ),
    THPointType.pendant: THPointPaint(
      type: MPPointShapeType.triangle,
      border: THPaint.thPaint1,
      fill: THPaint.thPaint1001,
    ),
    THPointType.photo: THPointPaint(
      type: MPPointShapeType.arrow,
      border: THPaint.thPaint0,
      fill: THPaint.thPaint1000,
    ),
    THPointType.pillar: THPointPaint(
      type: MPPointShapeType.verticalDiamond,
      border: THPaint.thPaint11,
      fill: THPaint.thPaint1011,
    ),
    THPointType.pillars: THPointPaint(
      type: MPPointShapeType.square,
      border: THPaint.thPaint11,
      fill: THPaint.thPaint1011,
    ),
    THPointType.pillarWithCurtains: THPointPaint(
      type: MPPointShapeType.horizontalDiamond,
      border: THPaint.thPaint11,
    ),
    THPointType.pillarsWithCurtains: THPointPaint(
      type: MPPointShapeType.horizontalDiamond,
      border: THPaint.thPaint11,
      fill: THPaint.thPaint1011,
    ),
    THPointType.popcorn: THPointPaint(
      type: MPPointShapeType.square,
      border: THPaint.thPaint12,
      fill: THPaint.thPaint1012,
    ),
    THPointType.raft: THPointPaint(
      type: MPPointShapeType.invertedT,
      border: THPaint.thPaint5,
    ),
    THPointType.raftCone: THPointPaint(
      type: MPPointShapeType.t,
      border: THPaint.thPaint5,
    ),
    THPointType.remark: THPointPaint(
      type: MPPointShapeType.asterisk,
      border: THPaint.thPaint0,
    ),
    THPointType.rimstoneDam: THPointPaint(
      type: MPPointShapeType.horizontalDiamond,
      border: THPaint.thPaint12,
      fill: THPaint.thPaint1012,
    ),
    THPointType.root: THPointPaint(
      type: MPPointShapeType.invertedT,
      border: THPaint.thPaint8,
    ),
    THPointType.rope: THPointPaint(
      type: MPPointShapeType.verticalDiamond,
      border: THPaint.thPaint10,
      fill: THPaint.thPaint1010,
    ),
    THPointType.ropeLadder: THPointPaint(
      type: MPPointShapeType.x,
      border: THPaint.thPaint10,
    ),
    THPointType.sand: THPointPaint(
      type: MPPointShapeType.triangle,
      border: THPaint.thPaint1,
      fill: THPaint.thPaint1001,
    ),
    THPointType.scallop: THPointPaint(
      type: MPPointShapeType.star,
      border: THPaint.thPaint1,
      fill: THPaint.thPaint1001,
    ),
    THPointType.section: THPointPaint(
      type: MPPointShapeType.star,
      border: THPaint.thPaint0,
      fill: THPaint.thPaint1000,
    ),
    THPointType.seedGermination: THPointPaint(
      type: MPPointShapeType.t,
      border: THPaint.thPaint8,
    ),
    THPointType.sink: THPointPaint(
      type: MPPointShapeType.x,
      border: THPaint.thPaint3,
    ),
    THPointType.snow: THPointPaint(
      type: MPPointShapeType.asterisk,
      border: THPaint.thPaint6,
    ),
    THPointType.sodaStraw: THPointPaint(
      type: MPPointShapeType.plus,
      border: THPaint.thPaint5,
    ),
    THPointType.spring: THPointPaint(
      type: MPPointShapeType.plus,
      border: THPaint.thPaint3,
    ),
    THPointType.stalactite: THPointPaint(
      type: MPPointShapeType.t,
      border: THPaint.thPaint13,
    ),
    THPointType.stalactites: THPointPaint(
      type: MPPointShapeType.triangle,
      border: THPaint.thPaint13,
      fill: THPaint.thPaint1013,
    ),
    THPointType.stalactiteStalagmite: THPointPaint(
      type: MPPointShapeType.square,
      border: THPaint.thPaint13,
      fill: THPaint.thPaint1013,
    ),
    THPointType.stalagmite: THPointPaint(
      type: MPPointShapeType.invertedT,
      border: THPaint.thPaint13,
    ),
    THPointType.stalagmites: THPointPaint(
      type: MPPointShapeType.invertedTriangle,
      border: THPaint.thPaint13,
      fill: THPaint.thPaint1013,
    ),
    THPointType.stationName: THPointPaint(
      type: MPPointShapeType.triangle,
      border: THPaint.thPaint0,
      fill: THPaint.thPaint1000,
    ),
    THPointType.steps: THPointPaint(
      type: MPPointShapeType.arrow,
      border: THPaint.thPaint10,
      fill: THPaint.thPaint1010,
    ),
    THPointType.traverse: THPointPaint(
      type: MPPointShapeType.arrow,
      border: THPaint.thPaint1,
      fill: THPaint.thPaint1001,
    ),
    THPointType.treeTrunk: THPointPaint(
      type: MPPointShapeType.plus,
      border: THPaint.thPaint8,
    ),
    THPointType.u: THPointPaint(
      type: MPPointShapeType.x,
      border: THPaint.thPaint15,
    ),
    THPointType.vegetableDebris: THPointPaint(
      type: MPPointShapeType.square,
      border: THPaint.thPaint8,
      fill: THPaint.thPaint1008,
    ),
    THPointType.viaFerrata: THPointPaint(
      type: MPPointShapeType.circle,
      border: THPaint.thPaint10,
      fill: THPaint.thPaint1010,
    ),
    THPointType.volcano: THPointPaint(
      type: MPPointShapeType.asterisk,
      border: THPaint.thPaint5,
    ),
    THPointType.walkway: THPointPaint(
      type: MPPointShapeType.horizontalDiamond,
      border: THPaint.thPaint10,
      fill: THPaint.thPaint1010,
    ),
    THPointType.wallCalcite: THPointPaint(
      type: MPPointShapeType.t,
      border: THPaint.thPaint12,
    ),
    THPointType.water: THPointPaint(
      type: MPPointShapeType.star,
      border: THPaint.thPaint3,
      fill: THPaint.thPaint1003,
    ),
    THPointType.waterDrip: THPointPaint(
      type: MPPointShapeType.invertedT,
      border: THPaint.thPaint3,
    ),
    THPointType.wheelchair: THPointPaint(
      type: MPPointShapeType.invertedTriangle,
      border: THPaint.thPaint0,
      fill: THPaint.thPaint1000,
    ),
  };

  static final Map<String, THPointPaint> waterFlowPointSubtypesPaints = {
    mpNoSubtypeID: THPointPaint(
      type: MPPointShapeType.arrow,
      border: THPaint.thPaint14,
    ),
    'intermittent': THPointPaint(
      type: MPPointShapeType.invertedT,
      border: THPaint.thPaint14,
    ),
    'paleo': THPointPaint(
      type: MPPointShapeType.triangle,
      border: THPaint.thPaint14,
      fill: THPaint.thPaint1014,
    ),
    'permanent': THPointPaint(
      type: MPPointShapeType.arrow,
      border: THPaint.thPaint14,
    ),
  };

  static final Map<String, THPointPaint> stationSubtypesPaints = {
    mpNoSubtypeID: THPointPaint(
      type: MPPointShapeType.triangle,
      border: THPaint.thPaint4,
    ),
    'fixed': THPointPaint(
      type: MPPointShapeType.triangleWithCenterCircle,
      border: THPaint.thPaint4,
    ),
    'natural': THPointPaint(
      type: MPPointShapeType.invertedTriangle,
      border: THPaint.thPaint4,
    ),
    'painted': THPointPaint(
      type: MPPointShapeType.triangle,
      fill: THPaint.thPaint4,
    ),
    'temporary': THPointPaint(
      type: MPPointShapeType.triangle,
      border: THPaint.thPaint4,
    ),
  };

  static final Map<String, THPointPaint> airDraughtSubtypesPaints = {
    mpNoSubtypeID: THPointPaint(
      type: MPPointShapeType.arrow,
      border: THPaint.thPaint9,
    ),
    'summer': THPointPaint(
      type: MPPointShapeType.arrow,
      border: THPaint.thPaint9,
      fill: THPaint.thPaint1,
    ),
    'undefined': THPointPaint(
      type: MPPointShapeType.arrow,
      border: THPaint.thPaint9,
    ),
    'winter': THPointPaint(
      type: MPPointShapeType.arrow,
      border: THPaint.thPaint9,
      fill: THPaint.thPaint5,
    ),
  };

  static final Map<THLineType, THLinePaint> lineTypePaints = {
    THLineType.abyssEntrance: THLinePaint(
      primaryPaint: THPaint.thPaint13,
      type: MPLinePaintType.longDot,
    ),
    THLineType.arrow: THLinePaint(
      primaryPaint: THPaint.thPaint9,
      type: MPLinePaintType.dot,
    ),
    THLineType.ceilingMeander: THLinePaint(
      primaryPaint: THPaint.thPaint5,
      type: MPLinePaintType.shortMediumShort,
    ),
    THLineType.ceilingStep: THLinePaint(
      primaryPaint: THPaint.thPaint5,
      type: MPLinePaintType.shortDot,
    ),
    THLineType.chimney: THLinePaint(
      primaryPaint: THPaint.thPaint13,
      type: MPLinePaintType.medium2Dots,
    ),
    THLineType.contour: THLinePaint(
      primaryPaint: THPaint.thPaint6,
      type: MPLinePaintType.dot,
    ),
    THLineType.dripline: THLinePaint(
      primaryPaint: THPaint.thPaint6,
      type: MPLinePaintType.mediumDot,
    ),
    THLineType.fault: THLinePaint(
      primaryPaint: THPaint.thPaint12,
      type: MPLinePaintType.dot,
    ),
    THLineType.fixedLadder: THLinePaint(
      primaryPaint: THPaint.thPaint2,
      type: MPLinePaintType.dot,
    ),
    THLineType.floorMeander: THLinePaint(
      primaryPaint: THPaint.thPaint5,
      type: MPLinePaintType.medium2Dots,
    ),
    THLineType.floorStep: THLinePaint(
      primaryPaint: THPaint.thPaint5,
      type: MPLinePaintType.long3Dots,
    ),
    THLineType.flowstone: THLinePaint(
      primaryPaint: THPaint.thPaint10,
      type: MPLinePaintType.shortMediumShort,
    ),
    THLineType.gradient: THLinePaint(
      primaryPaint: THPaint.thPaint12,
      type: MPLinePaintType.long,
    ),
    THLineType.handrail: THLinePaint(
      primaryPaint: THPaint.thPaint2,
      type: MPLinePaintType.long,
    ),
    THLineType.joint: THLinePaint(
      primaryPaint: THPaint.thPaint12,
      type: MPLinePaintType.mediumDot,
    ),
    THLineType.label: THLinePaint(
      primaryPaint: THPaint.thPaint9,
      type: MPLinePaintType.long,
    ),
    THLineType.lowCeiling: THLinePaint(
      primaryPaint: THPaint.thPaint13,
      type: MPLinePaintType.short3Dots,
    ),
    THLineType.mapConnection: THLinePaint(
      primaryPaint: THPaint.thPaint9,
      type: MPLinePaintType.short2Dots,
    ),
    THLineType.moonmilk: THLinePaint(
      primaryPaint: THPaint.thPaint10,
      type: MPLinePaintType.long3Dots,
    ),
    THLineType.overhang: THLinePaint(
      primaryPaint: THPaint.thPaint10,
      type: MPLinePaintType.medium2Dots,
    ),
    THLineType.pit: THLinePaint(
      primaryPaint: THPaint.thPaint13,
      type: MPLinePaintType.shortLongShort,
    ),
    THLineType.pitch: THLinePaint(
      primaryPaint: THPaint.thPaint12,
      type: MPLinePaintType.short2Dots,
    ),
    THLineType.pitChimney: THLinePaint(
      primaryPaint: THPaint.thPaint13,
      type: MPLinePaintType.medium,
    ),
    THLineType.rimstoneDam: THLinePaint(
      primaryPaint: THPaint.thPaint7,
      type: MPLinePaintType.long,
    ),
    THLineType.rimstonePool: THLinePaint(
      primaryPaint: THPaint.thPaint7,
      type: MPLinePaintType.short3Dots,
    ),
    THLineType.rockBorder: THLinePaint(
      primaryPaint: THPaint.thPaint8,
      type: MPLinePaintType.continuous,
    ),
    THLineType.rockEdge: THLinePaint(
      primaryPaint: THPaint.thPaint8,
      type: MPLinePaintType.medium,
    ),
    THLineType.rope: THLinePaint(
      primaryPaint: THPaint.thPaint2,
      type: MPLinePaintType.continuous,
    ),
    THLineType.ropeLadder: THLinePaint(
      primaryPaint: THPaint.thPaint2,
      type: MPLinePaintType.short,
    ),
    THLineType.section: THLinePaint(
      primaryPaint: THPaint.thPaint9,
      type: MPLinePaintType.mediumDot,
    ),
    THLineType.slope: THLinePaint(
      primaryPaint: THPaint.thPaint12,
      type: MPLinePaintType.continuous,
    ),
    THLineType.steps: THLinePaint(
      primaryPaint: THPaint.thPaint2,
      type: MPLinePaintType.long3Dots,
    ),
    THLineType.u: THLinePaint(
      primaryPaint: THPaint.thPaint15,
      type: MPLinePaintType.continuous,
    ),
    THLineType.viaFerrata: THLinePaint(
      primaryPaint: THPaint.thPaint2,
      type: MPLinePaintType.medium2Dots,
    ),
    THLineType.walkway: THLinePaint(
      primaryPaint: THPaint.thPaint2,
      type: MPLinePaintType.medium,
    ),
  };

  static final Map<String, THLinePaint> borderSubtypesPaints = {
    mpNoSubtypeID: THLinePaint(
      primaryPaint: THPaint.thPaint4,
      type: MPLinePaintType.continuous,
    ),
    'invisible': THLinePaint(
      primaryPaint: THPaint.thPaint4,
      type: MPLinePaintType.dot,
    ),
    'presumed': THLinePaint(
      primaryPaint: THPaint.thPaint4,
      type: MPLinePaintType.long,
    ),
    'temporary': THLinePaint(
      primaryPaint: THPaint.thPaint4,
      type: MPLinePaintType.medium2Dots,
    ),
    'visible': THLinePaint(
      primaryPaint: THPaint.thPaint4,
      type: MPLinePaintType.continuous,
    ),
  };

  static final Map<String, THLinePaint> surveySubtypesPaints = {
    mpNoSubtypeID: THLinePaint(
      primaryPaint: THPaint.thPaint14,
      type: MPLinePaintType.continuous,
    ),
    'cave': THLinePaint(
      primaryPaint: THPaint.thPaint14,
      type: MPLinePaintType.continuous,
    ),
    'surface': THLinePaint(
      primaryPaint: THPaint.thPaint14,
      type: MPLinePaintType.dot,
    ),
  };

  static final Map<String, THLinePaint> wallSubtypesPaints = {
    mpNoSubtypeID: THLinePaint(
      primaryPaint: THPaint.thPaint0,
      type: MPLinePaintType.continuous,
    ),
    'bedrock': THLinePaint(
      primaryPaint: THPaint.thPaint0,
      type: MPLinePaintType.continuous,
    ),
    'blocks': THLinePaint(
      primaryPaint: THPaint.thPaint0,
      type: MPLinePaintType.dot,
    ),
    'clay': THLinePaint(
      primaryPaint: THPaint.thPaint0,
      type: MPLinePaintType.long,
    ),
    'debris': THLinePaint(
      primaryPaint: THPaint.thPaint0,
      type: MPLinePaintType.long2Dots,
    ),
    'flowstone': THLinePaint(
      primaryPaint: THPaint.thPaint0,
      type: MPLinePaintType.long3Dots,
    ),
    'ice': THLinePaint(
      primaryPaint: THPaint.thPaint0,
      type: MPLinePaintType.longDot,
    ),
    'invisible': THLinePaint(
      primaryPaint: THPaint.thPaint0,
      type: MPLinePaintType.mediumLongMedium,
    ),
    'moonmilk': THLinePaint(
      primaryPaint: THPaint.thPaint0,
      type: MPLinePaintType.shortLongShort,
    ),
    'overlying': THLinePaint(
      primaryPaint: THPaint.thPaint0,
      type: MPLinePaintType.medium,
    ),
    'pebbles': THLinePaint(
      primaryPaint: THPaint.thPaint0,
      type: MPLinePaintType.medium2Dots,
    ),
    'pit': THLinePaint(
      primaryPaint: THPaint.thPaint0,
      type: MPLinePaintType.medium3Dots,
    ),
    'presumed': THLinePaint(
      primaryPaint: THPaint.thPaint0,
      type: MPLinePaintType.mediumEven,
    ),
    'sand': THLinePaint(
      primaryPaint: THPaint.thPaint0,
      type: MPLinePaintType.shortDot,
    ),
    'underlying': THLinePaint(
      primaryPaint: THPaint.thPaint0,
      type: MPLinePaintType.short,
    ),
    'unsurveyed': THLinePaint(
      primaryPaint: THPaint.thPaint0,
      type: MPLinePaintType.short2Dots,
    ),
  };

  static final Map<String, THLinePaint> waterFlowLineSubtypesPaints = {
    mpNoSubtypeID: THLinePaint(
      primaryPaint: THPaint.thPaint3,
      type: MPLinePaintType.continuous,
    ),
    'conjectural': THLinePaint(
      primaryPaint: THPaint.thPaint3,
      type: MPLinePaintType.longDot,
    ),
    'intermittent': THLinePaint(
      primaryPaint: THPaint.thPaint3,
      type: MPLinePaintType.medium2Dots,
    ),
    'permanent': THLinePaint(
      primaryPaint: THPaint.thPaint3,
      type: MPLinePaintType.continuous,
    ),
  };

  static final Map<bool, THLinePaint> lineDirectionTickPaints = {
    true: THLinePaint(
      primaryPaint: THPaint.thPaint16,
      type: MPLinePaintType.continuous,
    ),
    false: THLinePaint(
      primaryPaint: THPaint.thPaint4,
      type: MPLinePaintType.continuous,
    ),
  };

  static final Map<THAreaType, THLinePaint> areaTypePaints = {
    THAreaType.bedrock: THLinePaint(
      primaryPaint: THPaint.thPaint0,
      fillPaint: THPaint.thPaint3000,
      type: MPLinePaintType.continuous,
    ),
    THAreaType.blocks: THLinePaint(
      primaryPaint: THPaint.thPaint12,
      fillPaint: THPaint.thPaint3012,
      type: MPLinePaintType.continuous,
    ),
    THAreaType.clay: THLinePaint(
      primaryPaint: THPaint.thPaint10,
      fillPaint: THPaint.thPaint3010,
      type: MPLinePaintType.continuous,
    ),
    THAreaType.debris: THLinePaint(
      primaryPaint: THPaint.thPaint12,
      fillPaint: THPaint.thPaint3010,
      type: MPLinePaintType.continuous,
    ),
    THAreaType.flowstone: THLinePaint(
      primaryPaint: THPaint.thPaint6,
      fillPaint: THPaint.thPaint3006,
      type: MPLinePaintType.continuous,
    ),
    THAreaType.ice: THLinePaint(
      primaryPaint: THPaint.thPaint9,
      fillPaint: THPaint.thPaint3009,
      type: MPLinePaintType.continuous,
    ),
    THAreaType.moonmilk: THLinePaint(
      primaryPaint: THPaint.thPaint6,
      fillPaint: THPaint.thPaint3005,
      type: MPLinePaintType.continuous,
    ),
    THAreaType.mudcrack: THLinePaint(
      primaryPaint: THPaint.thPaint10,
      fillPaint: THPaint.thPaint3002,
      type: MPLinePaintType.continuous,
    ),
    THAreaType.pebbles: THLinePaint(
      primaryPaint: THPaint.thPaint5,
      fillPaint: THPaint.thPaint3005,
      type: MPLinePaintType.continuous,
    ),
    THAreaType.pillar: THLinePaint(
      primaryPaint: THPaint.thPaint1,
      fillPaint: THPaint.thPaint3001,
      type: MPLinePaintType.continuous,
    ),
    THAreaType.pillarWithCurtains: THLinePaint(
      primaryPaint: THPaint.thPaint2,
      fillPaint: THPaint.thPaint3002,
      type: MPLinePaintType.continuous,
    ),
    THAreaType.pillars: THLinePaint(
      primaryPaint: THPaint.thPaint1,
      fillPaint: THPaint.thPaint3002,
      type: MPLinePaintType.continuous,
    ),
    THAreaType.pillarsWithCurtains: THLinePaint(
      primaryPaint: THPaint.thPaint2,
      fillPaint: THPaint.thPaint3001,
      type: MPLinePaintType.continuous,
    ),
    THAreaType.sand: THLinePaint(
      primaryPaint: THPaint.thPaint13,
      fillPaint: THPaint.thPaint3013,
      type: MPLinePaintType.continuous,
    ),
    THAreaType.snow: THLinePaint(
      primaryPaint: THPaint.thPaint7,
      fillPaint: THPaint.thPaint3007,
      type: MPLinePaintType.continuous,
    ),
    THAreaType.stalactite: THLinePaint(
      primaryPaint: THPaint.thPaint4,
      fillPaint: THPaint.thPaint3008,
      type: MPLinePaintType.continuous,
    ),
    THAreaType.stalactiteStalagmite: THLinePaint(
      primaryPaint: THPaint.thPaint4,
      fillPaint: THPaint.thPaint3004,
      type: MPLinePaintType.continuous,
    ),
    THAreaType.stalagmite: THLinePaint(
      primaryPaint: THPaint.thPaint4,
      fillPaint: THPaint.thPaint3003,
      type: MPLinePaintType.continuous,
    ),
    THAreaType.sump: THLinePaint(
      primaryPaint: THPaint.thPaint14,
      fillPaint: THPaint.thPaint3014,
      type: MPLinePaintType.continuous,
    ),
    THAreaType.u: THLinePaint(
      primaryPaint: THPaint.thPaint15,
      fillPaint: THPaint.thPaint3015,
      type: MPLinePaintType.continuous,
    ),
    THAreaType.water: THLinePaint(
      primaryPaint: THPaint.thPaint3,
      fillPaint: THPaint.thPaint3003,
      type: MPLinePaintType.continuous,
    ),
  };

  static final Map<THProjectionModeType, THScrapPaint>
  scrapProjectionModePaints = {
    THProjectionModeType.elevation: THScrapPaint(
      border: THPaint.thPaint6,
      fill: THPaint.thPaint3006,
      backgroundFill: Paint.from(THPaint.thPaint3006)
        ..color = THPaint.thPaint3006.color.withAlpha(
          mpScrapBackgroundFillTransparency,
        ),
    ),
    THProjectionModeType.extended: THScrapPaint(
      border: THPaint.thPaint4,
      fill: THPaint.thPaint3004,
      backgroundFill: Paint.from(THPaint.thPaint3004)
        ..color = THPaint.thPaint3004.color.withAlpha(
          mpScrapBackgroundFillTransparency,
        ),
    ),
    THProjectionModeType.none: THScrapPaint(
      border: THPaint.thPaint3,
      fill: THPaint.thPaint3003,
      backgroundFill: Paint.from(THPaint.thPaint3003)
        ..color = THPaint.thPaint3003.color.withAlpha(
          mpScrapBackgroundFillTransparency,
        ),
    ),
    THProjectionModeType.plan: THScrapPaint(
      border: THPaint.thPaint15,
      fill: THPaint.thPaint3015,
      backgroundFill: Paint.from(THPaint.thPaint3015)
        ..color = THPaint.thPaint3015.color.withAlpha(
          mpScrapBackgroundFillTransparency,
        ),
    ),
  };

  Paint getControlLinePaint() {
    return Paint.from(THPaint.thPaintBlackBorder)
      ..strokeWidth = _th2FileEditController.controlLineThicknessOnCanvas;
  }

  /// The color selected elements are drawn in.
  Color get selectionColor => THPaint.thPaint1.color;

  THPointPaint getSelectedPointPaint(THPoint point) {
    THPointPaint pointPaint = getDefaultPointPaint(point).copyWith(
      radius: _th2FileEditController.pointRadiusOnCanvas,
      selectionColor: selectionColor,
    );

    if (pointPaint.border != null) {
      pointPaint = pointPaint.copyWith(
        border: Paint.from(THPaint.thPaint1)
          ..strokeWidth = _th2FileEditController.lineThicknessOnCanvas,
      );
    }
    if (pointPaint.fill != null) {
      pointPaint = pointPaint.copyWith(fill: THPaint.thPaint1001);
    }
    return pointPaint;
  }

  THScrapPaint getScrapPaint(THScrap scrap) {
    final THProjectionModeType scrapProjectionMode =
        MPCommandOptionAux.getScrapProjectionMode(scrap);
    final THScrapPaint scrapPaint =
        scrapProjectionModePaints[scrapProjectionMode] ??
        THScrapPaint(
          border: THPaint.thPaint0,
          fill: THPaint.thPaint3000,
          backgroundFill: Paint.from(THPaint.thPaint3000)
            ..color = THPaint.thPaint3000.color.withAlpha(
              mpScrapBackgroundFillTransparency,
            ),
        );

    return scrapPaint;
  }

  /// The explicit Therion symbol-set override to draw for the currently
  /// selected [MPTH2EditVisualizationMethod], or null for
  /// [MPTH2EditVisualizationMethod.therionDefault] ("no `symbol-set`
  /// override" — `thTrans.mp`'s own default applies). Must not be read
  /// when the method is [MPTH2EditVisualizationMethod.mapiahPlaceholder]:
  /// callers are expected to gate on that placeholder check first, as
  /// every rendering entry point below does.
  MPTherionSymbolSet? get _selectedTherionSymbolSet {
    final MPTH2EditVisualizationMethod method =
        mpLocator.mpSettingsController.tH2EditVisualizationMethod;

    return switch (method) {
      MPTH2EditVisualizationMethod.mapiahPlaceholder => throw StateError(
        'Placeholder has no Therion symbol set',
      ),
      MPTH2EditVisualizationMethod.therionDefault => null,
      MPTH2EditVisualizationMethod.therionUIS => MPTherionSymbolSet.uis,
      MPTH2EditVisualizationMethod.therionAUT => MPTherionSymbolSet.aut,
      MPTH2EditVisualizationMethod.therionSBE => MPTherionSymbolSet.sbe,
      MPTH2EditVisualizationMethod.therionSKBB => MPTherionSymbolSet.skbb,
      MPTH2EditVisualizationMethod.therionBCRA => MPTherionSymbolSet.bcra,
      MPTH2EditVisualizationMethod.therionNSS => MPTherionSymbolSet.nss,
      MPTH2EditVisualizationMethod.therionNZSS => MPTherionSymbolSet.nzss,
      MPTH2EditVisualizationMethod.therionASF => MPTherionSymbolSet.asf,
    };
  }

  /// [lineHeight] is the line's `-height` option, `null` when it has none:
  /// some Therion line macros depend on it (see
  /// [MPLineDecorator.forLineHeight]).
  MPLineDecorator? getLineDecorator(
    THLineType lineType, {
    String? subtype,
    double? lineHeight,
  }) {
    if (mpLocator.mpSettingsController.tH2EditVisualizationMethod ==
        MPTH2EditVisualizationMethod.mapiahPlaceholder) {
      return null;
    }

    return getTherionLineDefinition(
      set: _selectedTherionSymbolSet,
      lineType: lineType,
      subtype: subtype,
    )?.decorator.forLineHeight(lineHeight);
  }

  /// Color to pair with [getLineDecorator]'s decorator for [lineType]. Set
  /// specific: the same [THLineType] can use a different color under a
  /// different Therion symbol set, so this must be looked up alongside the
  /// decorator rather than from a single set-neutral map.
  Paint? getLineDecoratorColor(THLineType lineType, {String? subtype}) {
    if (mpLocator.mpSettingsController.tH2EditVisualizationMethod ==
        MPTH2EditVisualizationMethod.mapiahPlaceholder) {
      return null;
    }

    return getTherionLineDefinition(
      set: _selectedTherionSymbolSet,
      lineType: lineType,
      subtype: subtype,
    )?.color;
  }

  THLinePaint getSelectedLinePaint({
    required THLineType lineType,
    String? subtype,
  }) {
    final THLinePaint linePaint = getDefaultLinePaintByTypeSubtype(
      lineType: lineType,
      subtype: subtype,
    );

    return linePaint.copyWith(
      primaryPaint: Paint.from(THPaint.thPaint1)
        ..strokeWidth = _th2FileEditController.lineThicknessOnCanvas,
      makeSecondaryPaintNull: true,
    );
  }

  /// The paint of a selected area: a green border and a transparent green
  /// fill. The Therion pattern's background clean is dropped with the
  /// pattern, or it would paint the area opaque white under the fill, and
  /// so is its fill opacity, as the green is already transparent.
  THLinePaint getSelectedAreaPaint(THArea area) {
    final THLinePaint areaPaint = getDefaultAreaPaint(areaType: area.areaType)
        .copyWith(
          primaryPaint: Paint.from(THPaint.thPaint1)
            ..strokeWidth = _th2FileEditController.lineThicknessOnCanvas,
          fillPaint: THPaint.thPaintSelectedAreaFill,
          cleanBeforeFill: false,
          makeAreaPainterNull: true,
          fillOpacity: 1.0,
        );

    return areaPaint;
  }

  THLinePaint getMultipleElementsClickedHighlightedFillPaint() {
    return THLinePaint(primaryPaint: THPaint.thPaint3001);
  }

  THLinePaint getMultipleElementsClickedHighlightedBorderPaint(THLine line) {
    final THLinePaint linePaint = getDefaultLinePaint(line);

    return linePaint.copyWith(
      primaryPaint: Paint.from(THPaint.thPaint1)
        ..strokeWidth = _th2FileEditController.lineThicknessOnCanvas,
      makeSecondaryPaintNull: true,
    );
  }

  THLinePaint getNewLinePaint() {
    return THLinePaint(
      primaryPaint: Paint.from(THPaint.thPaint1)
        ..strokeWidth = _th2FileEditController.lineThicknessOnCanvas,
    );
  }

  THLinePaint getEditLinePaint() {
    return THLinePaint(
      primaryPaint: Paint.from(THPaint.thPaint1)
        ..strokeWidth = _th2FileEditController.lineThicknessOnCanvas,
    );
  }

  List<Paint> getHighlightBorders({
    required bool isTHInvisible,
    required bool hasID,
    bool isSlopeWithoutLSize = false,
  }) {
    final List<Paint> highlightBorders = [];
    final bool isSpecialBorderForVisibilityOffEnabled = mpLocator
        .mpSettingsController
        .isTH2EditSpecialBorderForVisibilityOffEnabled;
    final bool isSpecialBorderForIDSetEnabled =
        mpLocator.mpSettingsController.isTH2EditSpecialBorderForIDSetEnabled;
    final bool isSpecialBorderForSlopeLineWithoutLSizeEnabled = mpLocator
        .mpSettingsController
        .isTH2EditSpecialBorderForSlopeLineWithoutLSizeEnabled;

    if (isTHInvisible && isSpecialBorderForVisibilityOffEnabled) {
      highlightBorders.add(
        Paint.from(THPaint.thPaintSpecialBorderVisibilityOff)
          ..strokeWidth = _th2FileEditController.lineThicknessOnCanvas,
      );
    }

    if (hasID && isSpecialBorderForIDSetEnabled) {
      highlightBorders.add(
        Paint.from(THPaint.thPaintSpecialBorderIDSet)
          ..strokeWidth = _th2FileEditController.lineThicknessOnCanvas,
      );
    }

    if (isSlopeWithoutLSize && isSpecialBorderForSlopeLineWithoutLSizeEnabled) {
      highlightBorders.add(
        Paint.from(THPaint.thPaintSpecialBorderSlopeWithoutLSize)
          ..strokeWidth = _th2FileEditController.lineThicknessOnCanvas,
      );
    }

    return highlightBorders;
  }

  THPointPaint getUnselectedPointPaint({
    required THPoint point,
    required bool isFromActiveScrap,
    THScrapPaint? parentScrapPaint,
  }) {
    THPointPaint pointPaint = getDefaultPointPaint(point)
        .copyWith(radius: _th2FileEditController.pointRadiusOnCanvas);

    if (isFromActiveScrap) {
      final bool pointIsTHInvisible = !MPCommandOptionAux.isTHVisible(point);
      final bool pointHasID = MPCommandOptionAux.hasID(point);

      if (pointIsTHInvisible || pointHasID) {
        final List<Paint> highlightBorders = (pointIsTHInvisible || pointHasID)
            ? getHighlightBorders(
                isTHInvisible: pointIsTHInvisible,
                hasID: pointHasID,
              )
            : const [];

        pointPaint = pointPaint.copyWith(highlightBorders: highlightBorders);
      }
    } else {
      if (pointPaint.border != null) {
        pointPaint = pointPaint.copyWith(
          border: Paint.from(
            (parentScrapPaint == null)
                ? THPaint.thPaint15
                : parentScrapPaint.border,
          )..strokeWidth = _th2FileEditController.lineThicknessOnCanvas,
        );
      }

      if (pointPaint.fill != null) {
        pointPaint = pointPaint.copyWith(
          fill: (parentScrapPaint == null)
              ? THPaint.thPaint1015
              : parentScrapPaint.fill,
        );
      }
    }

    return pointPaint;
  }

  THLinePaint getDefaultAreaPaint({required THAreaType areaType}) {
    return _resolveAreaPaint(
      areaPaint: _baseAreaPaint(areaType),
      areaType: areaType,
    );
  }

  /// The area paint of an element-type preview: a copy of [areaType]'s
  /// default paint, whose primary stroke is [lineThickness] wide and whose
  /// pattern, if any, is scaled by [symbolUnit] instead of the canvas zoom.
  /// Shared and on-screen paints are never changed.
  THLinePaint getPreviewAreaPaint({
    required THAreaType areaType,
    required MPSymbolUnit symbolUnit,
    required double lineThickness,
  }) {
    final THLinePaint basePaint = _baseAreaPaint(areaType)
        .copyWithCopiedPaints();
    final THLinePaint areaPaint = _resolveAreaPaint(
      areaPaint: basePaint,
      areaType: areaType,
      symbolUnit: symbolUnit,
    );

    areaPaint.primaryPaint?.strokeWidth = lineThickness;

    return areaPaint;
  }

  /// The shared, unresolved paint of [areaType]. Callers must not mutate it.
  THLinePaint _baseAreaPaint(THAreaType areaType) {
    return areaTypePaints[areaType] ??
        THLinePaint(
          primaryPaint: THPaint.thPaint0,
          fillPaint: THPaint.thPaint3001,
          type: MPLinePaintType.medium,
        );
  }

  /// Applies the active Therion pattern, if any, to [areaPaint]. The
  /// pattern is scaled by [symbolUnit], or by the canvas's unit when null.
  THLinePaint _resolveAreaPaint({
    required THLinePaint areaPaint,
    required THAreaType areaType,
    MPSymbolUnit? symbolUnit,
  }) {
    if (mpLocator.mpSettingsController.tH2EditVisualizationMethod ==
        MPTH2EditVisualizationMethod.mapiahPlaceholder) {
      return areaPaint;
    }

    final MPTherionSymbolSet? set = _selectedTherionSymbolSet;
    final MPTherionAreaPatternDefinition? definition =
        getTherionAreaPatternDefinition(set: set, areaType: areaType);

    if (definition == null) {
      return areaPaint;
    }

    if (definition.painter != null) {
      return areaPaint.copyWith(
        areaPainter: definition.painter,
        fillOpacity: mpLocator.mpSettingsController.areaPatternOpacity,
      );
    }

    return areaPaint.copyWith(
      fillPaint: _getTherionAreaPatternPaint(
        set: set,
        areaType: areaType,
        definition: definition,
        symbolUnit: symbolUnit,
      ),
      cleanBeforeFill: definition.cleanBeforeFill,
      fillOpacity: mpLocator.mpSettingsController.areaPatternOpacity,
    );
  }

  /// Builds (once, via [patternCache]) and scales the pattern tile fill
  /// for [definition]. The tile is cached per `(set, areaType)` because the
  /// same [THAreaType] can produce a different tile under a different
  /// Therion symbol set. The fill is scaled by [symbolUnit], or by the
  /// canvas's current unit when null.
  Paint _getTherionAreaPatternPaint({
    required MPTherionSymbolSet? set,
    required THAreaType areaType,
    required MPTherionAreaPatternDefinition definition,
    MPSymbolUnit? symbolUnit,
  }) {
    ui.Image? tile = patternCache.imageFor(set, areaType);

    if (tile == null) {
      tile = definition.tileBuilder!(definition.color);
      patternCache.store(set, areaType, tile);
    }

    final MPSymbolUnit effectiveSymbolUnit =
        symbolUnit ??
        MPSymbolUnit(
          canvasScale: _th2FileEditController.canvasScale,
          devicePixelRatio: _th2FileEditController.devicePixelRatio,
          scrapLengthUnitsPerPoint:
              _th2FileEditController.scrapLengthUnitsPerPoint,
          scrapLengthUnitType: _th2FileEditController.scrapLengthUnitType,
        );
    final double scale =
        effectiveSymbolUnit.areaCanvasValue /
        mpTherionAreaPatternTileUnitPixels;

    return Paint()
      ..shader = ui.ImageShader(
        tile,
        ui.TileMode.repeated,
        ui.TileMode.repeated,
        Matrix4.diagonal3Values(scale, scale, 1.0).storage,
      )
      // The tile is rasterized once at a fixed resolution and scaled to
      // match the current zoom; without filtering, that scaling defaults
      // to nearest-neighbor sampling and looks blocky at most zoom levels.
      ..filterQuality = ui.FilterQuality.medium;
  }

  THLinePaint getUnselectedAreaPaint({
    required THAreaType areaType,
    String? subtype,
    bool areaIsTHInvisible = false,
    bool areaHasID = false,
    required bool isFromActiveScrap,
    THScrapPaint? parentScrapPaint,
  }) {
    THLinePaint areaPaint = getDefaultAreaPaint(areaType: areaType);

    if (isFromActiveScrap) {
      final List<Paint> highlightBorders = (areaIsTHInvisible || areaHasID)
          ? getHighlightBorders(
              isTHInvisible: areaIsTHInvisible,
              hasID: areaHasID,
            )
          : const [];

      areaPaint = areaPaint.copyWith(
        primaryPaint: Paint.from(areaPaint.primaryPaint!)
          ..strokeWidth = _th2FileEditController.lineThicknessOnCanvas,
        highlightBorders: highlightBorders,
      );
    } else {
      areaPaint = areaPaint.copyWith(
        primaryPaint: Paint.from(
          (parentScrapPaint == null)
              ? THPaint.thPaint15
              : parentScrapPaint.border,
        )..strokeWidth = _th2FileEditController.lineThicknessOnCanvas,
        fillPaint: (parentScrapPaint == null)
            ? THPaint.thPaint3015
            : parentScrapPaint.fill,
        makeAreaPainterNull: true,
      );
    }

    return areaPaint;
  }

  THPointPaint getDefaultPointPaint(THPoint point) {
    final THPointType pointType = point.pointType;
    final String pointSubtype =
        MPCommandOptionAux.getSubtype(point) ?? mpNoSubtypeID;

    THPointPaint pointPaint = _basePointPaint(
      pointType: pointType,
      pointSubtype: pointSubtype,
    );

    if (pointPaint.border != null) {
      pointPaint = pointPaint.copyWith(
        border: Paint.from(pointPaint.border!)
          ..strokeWidth = _th2FileEditController.lineThicknessOnCanvas,
      );
    }

    final double orientation = MPCommandOptionAux.getOrientation(point) ?? 0;

    pointPaint = pointPaint.copyWith(rotation: orientation * math.pi / 180);

    if (mpLocator.mpSettingsController.tH2EditVisualizationMethod !=
        MPTH2EditVisualizationMethod.mapiahPlaceholder) {
      final MPTherionPointSymbol? therionSymbol = getTherionPointSymbol(
        set: _selectedTherionSymbolSet,
        pointType: pointType,
        subtype: pointSubtype,
      );

      if (therionSymbol != null) {
        pointPaint = pointPaint.copyWith(therionSymbol: therionSymbol);
      } else {
        final MPLabelData? labelData = MPLabelTextAux.resolve(point);

        if (labelData != null) {
          final THOptionChoicesAlignType align =
              MPCommandOptionAux.getAlign(point) ??
              THOptionChoicesAlignType.center;
          final THLabelSize size = switch (labelData.mode) {
            MPLabelMode.passageHeightPos ||
            MPLabelMode.passageHeightNeg ||
            MPLabelMode.passageHeightPosNeg ||
            MPLabelMode.passageHeightUnsigned ||
            MPLabelMode.plain => THLabelSize.tiny,
          };

          pointPaint = pointPaint.copyWith(
            labelPaint: MPLabelPaint(
              data: labelData,
              align: align,
              size: size,
              anchorRadius:
                  _th2FileEditController.lineThicknessOnCanvas *
                  mpLinePointRadiusToLineThicknessFactor *
                  mpTherionLabelAnchorRadiusToLinePointRadiusFactor,
              anchorFill: mpTherionLabelAnchorPaint,
              backgroundFill: THPaint.thPaintWhiteBackground,
              divider: THPaint.thPaintBlackBorder,
              textColor: Colors.black,
            ),
          );
        }
      }
    }

    return pointPaint;
  }

  /// The point paint of an element-type preview, from [pointType] and
  /// [pointSubtype] alone: a copy of the default paint with neutral
  /// rotation, the given [radius] and a [lineThickness] wide border, plus
  /// the active Therion symbol, if any. Label-mode types keep their
  /// placeholder shape and never get a label. Shared and on-screen paints
  /// are never changed.
  THPointPaint getPreviewPointPaint({
    required THPointType pointType,
    required String pointSubtype,
    required double radius,
    required double lineThickness,
  }) {
    final THPointPaint basePaint = _basePointPaint(
      pointType: pointType,
      pointSubtype: pointSubtype,
    ).copyWithCopiedPaints();

    basePaint.border?.strokeWidth = lineThickness;

    final MPTherionPointSymbol? therionSymbol =
        (mpLocator.mpSettingsController.tH2EditVisualizationMethod ==
            MPTH2EditVisualizationMethod.mapiahPlaceholder)
        ? null
        : getTherionPointSymbol(
            set: _selectedTherionSymbolSet,
            pointType: pointType,
            subtype: pointSubtype,
          );

    return basePaint.copyWith(
      radius: radius,
      rotation: 0,
      therionSymbol: therionSymbol,
      makeTherionSymbolNull: therionSymbol == null,
      makeLabelPaintNull: true,
    );
  }

  /// The shared, unresolved paint of [pointType] and [pointSubtype].
  /// Callers must not mutate it.
  THPointPaint _basePointPaint({
    required THPointType pointType,
    required String pointSubtype,
  }) {
    final THPointPaint? typePaint = pointTypePaints[pointType];

    if (typePaint != null) {
      return typePaint;
    }

    switch (pointType) {
      case THPointType.airDraught:
        return airDraughtSubtypesPaints[pointSubtype] ??
            airDraughtSubtypesPaints[mpNoSubtypeID]!;
      case THPointType.station:
        return stationSubtypesPaints[pointSubtype] ??
            stationSubtypesPaints[mpNoSubtypeID]!;
      case THPointType.waterFlow:
        return waterFlowPointSubtypesPaints[pointSubtype] ??
            waterFlowPointSubtypesPaints[mpNoSubtypeID]!;
      default:
        return THPointPaint(
          type: MPPointShapeType.exclamation,
          border: THPaint.thPaint0,
          fill: THPaint.thPaint1000,
        );
    }
  }

  THPointPaint getLineSegmentMarkPointPaint() {
    return THPointPaint(
      radius: _th2FileEditController.pointRadiusOnCanvas,
      border: Paint.from(THPaint.thPaint1)
        ..strokeWidth = _th2FileEditController.lineThicknessOnCanvas,
      type: MPPointShapeType.x,
      fill: THPaint.thPaint1001,
    );
  }

  THLinePaint getDefaultLinePaint(THLine line) {
    final THLineType lineType = line.lineType;
    final String? lineSubtype = (line.getOption(
      THCommandOptionType.subtype,
    ) as THSubtypeCommandOption?)?.subtype;

    return getDefaultLinePaintByTypeSubtype(
      lineType: lineType,
      subtype: lineSubtype,
    );
  }

  THLinePaint getDefaultLinePaintByTypeSubtype({
    required THLineType lineType,
    String? subtype,
  }) {
    final THLinePaint linePaint = _baseLinePaint(
      lineType: lineType,
      subtype: subtype,
    );

    return linePaint.copyWith(
      primaryPaint: Paint.from(linePaint.primaryPaint!)
        ..strokeWidth = _th2FileEditController.lineThicknessOnCanvas,
    );
  }

  /// The line paint of an element-type preview: a copy of [lineType] and
  /// [subtype]'s default paint whose primary stroke is [lineThickness]
  /// wide. Shared and on-screen paints are never changed.
  THLinePaint getPreviewLinePaint({
    required THLineType lineType,
    String? subtype,
    required double lineThickness,
  }) {
    final THLinePaint linePaint = _baseLinePaint(
      lineType: lineType,
      subtype: subtype,
    ).copyWithCopiedPaints();

    linePaint.primaryPaint?.strokeWidth = lineThickness;

    return linePaint;
  }

  /// The shared, unresolved paint of [lineType] and [subtype]. Callers must
  /// not mutate it.
  THLinePaint _baseLinePaint({required THLineType lineType, String? subtype}) {
    final THLinePaint? typePaint = lineTypePaints[lineType];

    if (typePaint != null) {
      return typePaint;
    }

    final String lineSubtype = subtype ?? mpNoSubtypeID;

    switch (lineType) {
      case THLineType.border:
        return borderSubtypesPaints[lineSubtype] ??
            borderSubtypesPaints[mpNoSubtypeID]!;
      case THLineType.survey:
        return surveySubtypesPaints[lineSubtype] ??
            surveySubtypesPaints[mpNoSubtypeID]!;
      case THLineType.unknown:
        return THLinePaint(
          primaryPaint: THPaint.thPaint0,
          type: MPLinePaintType.continuous,
        );
      case THLineType.wall:
        return wallSubtypesPaints[lineSubtype] ??
            wallSubtypesPaints[mpNoSubtypeID]!;
      case THLineType.waterFlow:
        return waterFlowLineSubtypesPaints[lineSubtype] ??
            waterFlowLineSubtypesPaints[mpNoSubtypeID]!;
      default:
        throw Exception('Line type $lineType not found in lineTypePaints map.');
    }
  }

  THLinePaint getLineDirectionTickPaint({
    required THLine line,
    required bool reverse,
  }) {
    final THLinePaint linePaint = lineDirectionTickPaints[reverse]!;
    final double lineThickness =
        _th2FileEditController.selectionController.isSelected.contains(
          line.mpID,
        )
        ? _th2FileEditController.lineThicknessOnCanvas * 2
        : _th2FileEditController.lineThicknessOnCanvas;

    return linePaint.copyWith(
      primaryPaint: Paint.from(
        _th2FileEditController.isFromActiveScrap(line)
            ? linePaint.primaryPaint!
            : THPaint.thPaint15,
      )..strokeWidth = lineThickness,
      makeSecondaryPaintNull: true,
    );
  }

  THLinePaint getUnselectedLinePaint({
    required THLineType lineType,
    String? subtype,
    bool lineIsTHInvisible = false,
    bool lineHasID = false,
    bool lineIsSlopeWithoutLSize = false,
    required bool isFromActiveScrap,
    THScrapPaint? parentScrapPaint,
  }) {
    final THLinePaint linePaintDefault = getDefaultLinePaintByTypeSubtype(
      lineType: lineType,
      subtype: subtype,
    );

    if (isFromActiveScrap) {
      final List<Paint> highlightBorders =
          (lineIsTHInvisible || lineHasID || lineIsSlopeWithoutLSize)
          ? getHighlightBorders(
              isTHInvisible: lineIsTHInvisible,
              hasID: lineHasID,
              isSlopeWithoutLSize: lineIsSlopeWithoutLSize,
            )
          : const [];
      final THLinePaint linePaintCopy = linePaintDefault.copyWith(
        primaryPaint: linePaintDefault.primaryPaint == null
            ? null
            : (Paint.from(linePaintDefault.primaryPaint!)
                ..strokeWidth = _th2FileEditController.lineThicknessOnCanvas),
        secondaryPaint: linePaintDefault.secondaryPaint == null
            ? null
            : (Paint.from(linePaintDefault.secondaryPaint!)
                ..strokeWidth = _th2FileEditController.lineThicknessOnCanvas),
        highlightBorders: highlightBorders,
      );

      return linePaintCopy;
    } else {
      return linePaintDefault.copyWith(
        primaryPaint: Paint.from(
          (parentScrapPaint == null)
              ? THPaint.thPaint15
              : parentScrapPaint.border,
        )..strokeWidth = _th2FileEditController.controlLineThicknessOnCanvas,
        makeSecondaryPaintNull: true,
      );
    }
  }

  Paint getControlPointLinePaint() {
    return Paint.from(THPaint.thPaintBlackBorder)
      ..strokeWidth = _th2FileEditController.controlLineThicknessOnCanvas;
  }

  THPointPaint getHighligthtedEndControlPointPaint() {
    return THPointPaint(
      radius: _th2FileEditController.pointRadiusOnCanvas,
      border: Paint.from(THPaint.thPaint1)
        ..strokeWidth = _th2FileEditController.lineThicknessOnCanvas,
    );
  }

  THPointPaint getSelectedControlPointPaint() {
    return THPointPaint(
      radius:
          _th2FileEditController.pointRadiusOnCanvas *
          mpControlPointRadiusFactor *
          mpSelectedEndControlPointFactor,
      border: THPaint.thPaintBlackBackground,
    );
  }

  THPointPaint getUnselectedControlPointPaint() {
    return THPointPaint(
      radius:
          _th2FileEditController.pointRadiusOnCanvas *
          mpControlPointRadiusFactor,
      border: Paint.from(THPaint.thPaintBlackBorder)
        ..strokeWidth = _th2FileEditController.controlLineThicknessOnCanvas,
    );
  }

  THPointPaint getSelectedEndPointPaint() {
    return THPointPaint(
      radius:
          _th2FileEditController.pointRadiusOnCanvas *
          mpSelectedEndControlPointFactor,
      border: THPaint.thPaintBlackBackground,
    );
  }

  THPointPaint getUnselectedStraightEndPointPaint() {
    return THPointPaint(
      radius: _th2FileEditController.pointRadiusOnCanvas,
      border: Paint.from(THPaint.thPaintBlackBorder)
        ..strokeWidth = _th2FileEditController.lineThicknessOnCanvas,
    );
  }

  THPointPaint getUnselectedBezierCurveEndPointPaint() {
    return THPointPaint(
      radius: _th2FileEditController.pointRadiusOnCanvas,
      border: Paint.from(THPaint.thPaintBlackBorder)
        ..strokeWidth = _th2FileEditController.lineThicknessOnCanvas,
      fill: THPaint.thPaint1015,
    );
  }

  THLinePaint getXVIGridLinePaint() {
    return THLinePaint(
      primaryPaint: Paint.from(THPaint.thPaintXVIGridLine)
        ..strokeWidth = _th2FileEditController.xviLineThicknessOnCanvas,
    );
  }

  Paint getXVIOutlineFillPaint() {
    return Paint.from(THPaint.thPaintXVIOutlineFill);
  }

  THLinePaint getXVIOutlineLinePaint() {
    return THLinePaint(
      primaryPaint: Paint.from(THPaint.thPaintXVIOutlineLine)
        ..strokeWidth = _th2FileEditController.xviLineThicknessOnCanvas,
    );
  }

  THLinePaint getXVIShotLinePaint() {
    return THLinePaint(
      primaryPaint: Paint.from(THPaint.thPaintXVIShotLine)
        ..strokeWidth = _th2FileEditController.lineThicknessOnCanvas,
    );
  }

  THPointPaint getXVIStationPointPaint() {
    return THPointPaint(
      radius: _th2FileEditController.pointRadiusOnCanvas * xviPointFactor,
      border: THPaint.thPaintBlackBackground,
    );
  }

  THLinePaint getXVISketchLinePaint(String tkColorName) {
    return THLinePaint(
      primaryPaint: Paint()
        ..color = TKColorMap.getColor(tkColorName)
        ..strokeWidth = _th2FileEditController.xviLineThicknessOnCanvas
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
  }

  THPointPaint getXVISketchPointPaint(String tkColorName) {
    return THPointPaint(
      radius: _th2FileEditController.pointRadiusOnCanvas * xviPointFactor,
      border: Paint()
        ..color = TKColorMap.getColor(tkColorName)
        ..strokeWidth = _th2FileEditController.xviLineThicknessOnCanvas
        ..style = PaintingStyle.stroke,
      type: MPPointShapeType.square,
    );
  }
}
