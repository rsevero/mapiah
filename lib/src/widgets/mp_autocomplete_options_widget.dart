// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/scheduler.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:material_ui/material_ui.dart';

/// Builds one suggestion; [isHighlighted] is true for the one the arrow
/// keys moved to, which Enter picks.
typedef MPAutocompleteOptionBuilder<T> = Widget Function(
  BuildContext context,
  T option,
  bool isHighlighted,
);

/// The suggestion list of a `RawAutocomplete` field: the suggestion the
/// arrow keys moved to is shown highlighted and scrolled into view, and
/// Enter in the field picks it, as `RawAutocomplete` does.
class MPAutocompleteOptionsWidget<T extends Object> extends StatelessWidget {
  final Iterable<T> options;

  final double maxHeight;

  final double maxWidth;

  final MPAutocompleteOptionBuilder<T> optionBuilder;

  const MPAutocompleteOptionsWidget({
    super.key,
    required this.options,
    required this.maxHeight,
    required this.maxWidth,
    required this.optionBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final List<T> items = options.toList();
    final int highlighted = AutocompleteHighlightedOption.of(context);

    return Align(
      alignment: AlignmentDirectional.topStart,
      child: Material(
        elevation: mpAutocompleteOptionsElevation,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight, maxWidth: maxWidth),
          child: ListView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            itemCount: items.length,
            itemBuilder: (BuildContext context, int index) => Builder(
              builder: (BuildContext itemContext) {
                final bool isHighlighted = index == highlighted;

                if (isHighlighted) {
                  /// After layout, so the item has a size to scroll to.
                  SchedulerBinding.instance.addPostFrameCallback((_) {
                    if (itemContext.mounted) {
                      Scrollable.ensureVisible(
                        itemContext,
                        alignment: mpAutocompleteHighlightAlignment,
                      );
                    }
                  });
                }

                return optionBuilder(itemContext, items[index], isHighlighted);
              },
            ),
          ),
        ),
      ),
    );
  }
}
