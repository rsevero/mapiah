// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:material_ui/material_ui.dart';

/// Gives the focus to the first item of the menu it is in, when [isFirst], so
/// a menu opened with the keyboard is ready for the arrow keys and Enter.
class MPMenuFirstItemFocusWidget extends StatefulWidget {
  final bool isFirst;
  final Widget child;

  const MPMenuFirstItemFocusWidget({
    super.key,
    this.isFirst = true,
    this.child = const SizedBox.shrink(),
  });

  @override
  State<MPMenuFirstItemFocusWidget> createState() =>
      _MPMenuFirstItemFocusWidgetState();
}

class _MPMenuFirstItemFocusWidgetState
    extends State<MPMenuFirstItemFocusWidget> {
  @override
  void initState() {
    super.initState();

    if (widget.isFirst) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          FocusScope.of(context).traversalDescendants.firstOrNull
              ?.requestFocus();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
