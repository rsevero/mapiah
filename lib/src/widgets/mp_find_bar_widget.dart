// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/controllers/mp_find_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The row of a find bar: the find field, the count of matches and the buttons.
/// Used by the text editors and the help pages.
class MPFindBarWidget extends StatelessWidget {
  /// The start of the keys of the field and the buttons.
  final String keyPrefix;
  final MPFindController find;
  final TextEditingController textController;
  final FocusNode focusNode;
  final TapRegionCallback onTapOutside;

  /// Replaces what Enter does to the focus, which by default leaves the field.
  final VoidCallback? onEditingComplete;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final VoidCallback onClose;

  const MPFindBarWidget({
    super.key,
    required this.keyPrefix,
    required this.find,
    required this.textController,
    required this.focusNode,
    required this.onTapOutside,
    this.onEditingComplete,
    required this.onNext,
    required this.onPrevious,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = AppLocalizations.of(context);

    return Row(
      children: <Widget>[
        Expanded(
          child: TextField(
            key: ValueKey<String>('$keyPrefix|FindField'),
            controller: textController,
            focusNode: focusNode,
            onTapOutside: onTapOutside,
            decoration: InputDecoration(
              isDense: true,
              border: InputBorder.none,
              hintText: appLocalizations.textEditorFindHint,
            ),
            onEditingComplete: onEditingComplete,
            onSubmitted: (_) => onNext(),
          ),
        ),
        Observer(
          builder: (_) => Text(
            key: ValueKey<String>('$keyPrefix|FindMatchCountLabel'),
            appLocalizations.textEditorFindMatchCount(
              (find.activeMatchIndex ?? -1) + 1,
              find.findMatches.length,
            ),
          ),
        ),
        Observer(
          builder: (BuildContext context) => IconButton(
            key: ValueKey<String>('$keyPrefix|FindCaseSensitiveToggle'),
            icon: Icon(
              Icons.text_fields,
              color: find.findCaseSensitive
                  ? Theme.of(context).colorScheme.primary
                  : null,
            ),
            tooltip: appLocalizations.textEditorFindCaseSensitiveTooltip,
            onPressed: () => find.setFindCaseSensitive(!find.findCaseSensitive),
          ),
        ),
        IconButton(
          key: ValueKey<String>('$keyPrefix|FindPreviousButton'),
          icon: const Icon(Icons.keyboard_arrow_up),
          tooltip: MPShortcut.findPrevious.tooltip(
            appLocalizations.textEditorFindPreviousTooltip,
          ),
          onPressed: onPrevious,
        ),
        IconButton(
          key: ValueKey<String>('$keyPrefix|FindNextButton'),
          icon: const Icon(Icons.keyboard_arrow_down),
          tooltip: MPShortcut.findNext.tooltip(
            appLocalizations.textEditorFindNextTooltip,
          ),
          onPressed: onNext,
        ),
        IconButton(
          key: ValueKey<String>('$keyPrefix|FindCloseButton'),
          icon: const Icon(Icons.close),
          tooltip: appLocalizations.textEditorFindCloseTooltip,
          onPressed: onClose,
        ),
      ],
    );
  }
}
