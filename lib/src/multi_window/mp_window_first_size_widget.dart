// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:material_ui/material_ui.dart';

/// Builds [child], a window's whole app, only once its window has a real
/// size. On Linux a new window's first frame is laid out in a single pixel,
/// before the system gives the window the size asked for, and Mapiah's bars
/// don't fit in it.
///
/// From then on [child] stays, whatever the window's size, to keep its state.
class MPWindowFirstSizeWidget extends StatefulWidget {
  final Widget child;

  const MPWindowFirstSizeWidget({super.key, required this.child});

  @override
  State<MPWindowFirstSizeWidget> createState() =>
      _MPWindowFirstSizeWidgetState();
}

class _MPWindowFirstSizeWidgetState extends State<MPWindowFirstSizeWidget> {
  bool _hasRealSize = false;

  @override
  Widget build(BuildContext context) {
    if (!_hasRealSize) {
      final Size size = MediaQuery.sizeOf(context);

      _hasRealSize =
          (size.width > mpPlaceholderWindowMaxLength) &&
          (size.height > mpPlaceholderWindowMaxLength);
    }

    return _hasRealSize ? widget.child : const SizedBox.shrink();
  }
}
