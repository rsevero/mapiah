// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of '../mp_th2_file_edit_state.dart';

enum MPTH2FileEditStateType {
  addArea,
  addFreehandLine,
  addLine,
  addLineToArea,
  addPoint,
  elementRotate,
  editSingleLine,
  imageMoveScale,
  imageRotate,
  movingBezierCurve,
  movingElements,
  movingEndControlPoints,
  movingSingleControlPoint,
  selectEmptySelection,
  selectionWindowZoom,
  selectNonEmptySelection,
}
