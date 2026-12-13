// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:material_ui/material_ui.dart';

/// Draws only the segments of a list of segments, pairs of points
/// (x1, y1, x2, y2), that may lie in an area of the canvas.
///
/// The segments are taken in chunks of [mpXVISegmentsPerCullingChunk], each
/// with its bounding box, computed once per list of segments.
class MPSegmentsCullingAux {
  static const int _floatsPerSegment = 4;
  static const int _floatsPerChunk =
      mpXVISegmentsPerCullingChunk * _floatsPerSegment;

  static final Expando<List<Rect>> _chunkBoundsBySegments =
      Expando<List<Rect>>();

  /// Draws, with one canvas call per run of consecutive chunks that overlap
  /// [cullArea], the segments of [segments] that may lie in it. Draws all of
  /// them when [cullArea] is null.
  static void drawSegments({
    required Canvas canvas,
    required Float32List segments,
    required Paint paint,
    Rect? cullArea,
  }) {
    if (cullArea == null) {
      canvas.drawRawPoints(ui.PointMode.lines, segments, paint);

      return;
    }

    final List<Rect> chunkBounds = chunkBoundsOf(segments);
    final int chunkCount = chunkBounds.length;
    int chunkIndex = 0;

    while (chunkIndex < chunkCount) {
      if (!chunkBounds[chunkIndex].overlaps(cullArea)) {
        chunkIndex++;
        continue;
      }

      final int firstChunkIndex = chunkIndex;

      while ((chunkIndex < chunkCount) &&
          chunkBounds[chunkIndex].overlaps(cullArea)) {
        chunkIndex++;
      }

      final int start = firstChunkIndex * _floatsPerChunk;
      final int end = (chunkIndex * _floatsPerChunk < segments.length)
          ? chunkIndex * _floatsPerChunk
          : segments.length;

      canvas.drawRawPoints(
        ui.PointMode.lines,
        Float32List.sublistView(segments, start, end),
        paint,
      );
    }
  }

  /// The bounding box of each chunk of [segments].
  static List<Rect> chunkBoundsOf(Float32List segments) {
    return _chunkBoundsBySegments[segments] ??= _getChunkBounds(segments);
  }

  static List<Rect> _getChunkBounds(Float32List segments) {
    final List<Rect> chunkBounds = <Rect>[];
    final int length = segments.length - (segments.length % 2);

    for (int start = 0; start < length; start += _floatsPerChunk) {
      final int end = (start + _floatsPerChunk < length)
          ? start + _floatsPerChunk
          : length;
      double left = double.infinity;
      double top = double.infinity;
      double right = double.negativeInfinity;
      double bottom = double.negativeInfinity;

      for (int i = start; i < end; i += 2) {
        final double x = segments[i];
        final double y = segments[i + 1];

        if (x < left) left = x;
        if (x > right) right = x;
        if (y < top) top = y;
        if (y > bottom) bottom = y;
      }

      chunkBounds.add(Rect.fromLTRB(left, top, right, bottom));
    }

    return chunkBounds;
  }
}
