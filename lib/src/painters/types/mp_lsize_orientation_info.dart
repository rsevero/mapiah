// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:material_ui/material_ui.dart';

class MPLSizeOrientationInfo {
  final int lineSegmentMPID;
  final Offset offset;

  /// Null when the line point has no `l-size`.
  final double? lSize;
  final double orientation;

  const MPLSizeOrientationInfo({
    required this.lineSegmentMPID,
    required this.offset,
    required this.lSize,
    required this.orientation,
  });
}
