// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoColors,
        CupertinoDesktopTextSelectionToolbarButton,
        CupertinoDynamicColor,
        CupertinoTheme;
import 'package:mapiah/src/auxiliary/mp_shortcut_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:material_ui/material_ui.dart';

/// A text editor context menu item with its keyboard shortcut at the right
/// end, as menus show them.
///
/// Drawn as the platform's desktop text selection toolbar button: the
/// Cupertino one on macOS, the Material one elsewhere. Builds the platform's
/// plain button when [shortcut] is null.
class THTextEditorContextMenuButtonWidget extends StatefulWidget {
  final String label;
  final SingleActivator? shortcut;
  final VoidCallback? onPressed;

  const THTextEditorContextMenuButtonWidget({
    super.key,
    required this.label,
    required this.shortcut,
    required this.onPressed,
  });

  @override
  State<THTextEditorContextMenuButtonWidget> createState() =>
      _THTextEditorContextMenuButtonWidgetState();
}

class _THTextEditorContextMenuButtonWidgetState
    extends State<THTextEditorContextMenuButtonWidget> {
  static const TextStyle _baseStyle = TextStyle(
    inherit: false,
    fontSize: mpTextEditorContextMenuFontSize,
    letterSpacing: mpTextEditorContextMenuLetterSpacing,
    fontWeight: FontWeight.w400,
  );

  /// Whether the pointer is over a macOS item, which the Cupertino button
  /// highlights: its text then turns to the contrasting color.
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final bool isMacOS = Theme.of(context).platform == TargetPlatform.macOS;

    if (isMacOS) {
      final Color color = _isHovered
          ? CupertinoTheme.of(context).primaryContrastingColor
          : const CupertinoDynamicColor.withBrightness(
              color: CupertinoColors.black,
              darkColor: CupertinoColors.white,
            ).resolveFrom(context);

      return MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: CupertinoDesktopTextSelectionToolbarButton(
          onPressed: widget.onPressed,
          child: _content(context, color),
        ),
      );
    }

    final Color color =
        (Theme.of(context).colorScheme.brightness == Brightness.dark)
        ? Colors.white
        : Colors.black87;

    return DesktopTextSelectionToolbarButton(
      onPressed: widget.onPressed,
      child: _content(context, color),
    );
  }

  Widget _content(BuildContext context, Color color) {
    final TextStyle style = _baseStyle.copyWith(color: color);
    final Text label = Text(
      widget.label,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
    final SingleActivator? shortcut = widget.shortcut;

    if (shortcut == null) {
      return label;
    }

    return Row(
      children: <Widget>[
        Expanded(child: label),
        const SizedBox(width: mpTextEditorContextMenuShortcutGap),
        Text(
          MPShortcutAux.label(shortcut, MaterialLocalizations.of(context)),
          style: style.copyWith(
            color: color.withValues(
              alpha: color.a * mpTextEditorContextMenuShortcutOpacity,
            ),
          ),
        ),
      ],
    );
  }
}
