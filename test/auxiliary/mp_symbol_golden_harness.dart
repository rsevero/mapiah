// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'package:flutter/widgets.dart';

typedef MPSymbolGoldenDraw = void Function(Canvas canvas, Offset center);

class MPSymbolGoldenEntry {
  final MPSymbolGoldenDraw draw;

  const MPSymbolGoldenEntry({required this.draw});
}

/// Renders registered symbol examples in fixed-size cells, side by side,
/// wrapping after [columns] cells; by default all in one row.
class MPSymbolGoldenHarness extends StatelessWidget {
  final List<MPSymbolGoldenEntry> entries;
  final double cellSize;
  final int? columns;

  const MPSymbolGoldenHarness({
    super.key,
    required this.entries,
    this.cellSize = 80,
    this.columns,
  });

  /// The size the harness paints: [columns] cells wide and as many rows
  /// tall as [entries] need.
  static Size sizeFor({
    required int entryCount,
    required double cellSize,
    int? columns,
  }) {
    final int columnCount = columns ?? entryCount;
    final int rowCount = (entryCount / columnCount).ceil();

    return Size(cellSize * columnCount, cellSize * rowCount);
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        size: sizeFor(
          entryCount: entries.length,
          cellSize: cellSize,
          columns: columns,
        ),
        painter: _MPSymbolGoldenHarnessPainter(
          entries: entries,
          cellSize: cellSize,
          columns: columns ?? entries.length,
        ),
      ),
    );
  }
}

class _MPSymbolGoldenHarnessPainter extends CustomPainter {
  final List<MPSymbolGoldenEntry> entries;
  final double cellSize;
  final int columns;

  const _MPSymbolGoldenHarnessPainter({
    required this.entries,
    required this.cellSize,
    required this.columns,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint backgroundPaint = Paint()..color = const Color(0xFFFFFFFF);
    final Paint separatorPaint = Paint()
      ..color = const Color(0xFFE0E0E0)
      ..strokeWidth = 1;

    canvas.drawRect(Offset.zero & size, backgroundPaint);

    for (int index = 0; index < entries.length; index++) {
      final double left = cellSize * (index % columns);
      final double top = cellSize * (index ~/ columns);
      final Offset center = Offset(left + (cellSize / 2), top + (cellSize / 2));

      if (left > 0) {
        canvas.drawLine(
          Offset(left, top),
          Offset(left, top + cellSize),
          separatorPaint,
        );
      }

      if (top > 0) {
        canvas.drawLine(
          Offset(left, top),
          Offset(left + cellSize, top),
          separatorPaint,
        );
      }

      entries[index].draw(canvas, center);
    }
  }

  @override
  bool shouldRepaint(covariant _MPSymbolGoldenHarnessPainter oldDelegate) {
    return entries != oldDelegate.entries ||
        cellSize != oldDelegate.cellSize ||
        columns != oldDelegate.columns;
  }
}
