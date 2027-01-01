// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/rendering.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:material_ui/material_ui.dart';

/// Lays [child] out as large as it wants, up to [mpSubPanelMaxSize], whatever
/// its window's size, and calls [onSize] after each frame that changes its
/// size: for a window that Flutter can't fit to its content by itself.
class MPMeasuredPanelWidget extends StatelessWidget {
  final ValueChanged<Size> onSize;
  final Widget child;

  const MPMeasuredPanelWidget({
    super.key,
    required this.onSize,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return OverflowBox(
      alignment: Alignment.topLeft,
      minWidth: 0,
      minHeight: 0,
      maxWidth: mpSubPanelMaxSize.width,
      maxHeight: mpSubPanelMaxSize.height,
      child: _MPSizeReporter(onSize: onSize, child: child),
    );
  }
}

class _MPSizeReporter extends SingleChildRenderObjectWidget {
  final ValueChanged<Size> onSize;

  const _MPSizeReporter({required this.onSize, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _MPSizeReporterRenderBox(onSize);

  @override
  void updateRenderObject(
    BuildContext context,
    _MPSizeReporterRenderBox renderObject,
  ) {
    renderObject.onSize = onSize;
  }
}

class _MPSizeReporterRenderBox extends RenderProxyBox {
  ValueChanged<Size> onSize;
  Size? _reportedSize;

  _MPSizeReporterRenderBox(this.onSize);

  @override
  void performLayout() {
    super.performLayout();

    if (size == _reportedSize) {
      return;
    }

    final Size newSize = _reportedSize = size;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (attached && (newSize == _reportedSize)) {
        onSize(newSize);
      }
    });
  }
}
