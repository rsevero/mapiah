// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/auxiliary/mp_file_kind_icon_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

class MPFileTabWidget extends StatelessWidget {
  final String filename;
  final bool isActive;
  final VoidCallback onClose;
  final VoidCallback? onProperties;

  /// When false, the Properties button stays visible but disabled.
  final bool propertiesEnabled;

  const MPFileTabWidget({
    required this.filename,
    required this.isActive,
    required this.onClose,
    this.onProperties,
    this.propertiesEnabled = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String basename = p.basenameWithoutExtension(filename);
    final Color backgroundColor = isActive
        ? theme.colorScheme.primary.withAlpha(80)
        : theme.colorScheme.surfaceContainerLow;
    final Color textColor = isActive
        ? theme.colorScheme.onPrimary
        : theme.colorScheme.onSurfaceVariant;

    /// Ctrl+W closes only the active tab.
    final String closeTooltip =
        mpLocator.appLocalizations.th2FileTabsPageCloseTabTooltip;

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(24.0),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: theme.colorScheme.primary.withAlpha(30),
                  blurRadius: 8.0,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      margin: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 6.0),
      padding: const EdgeInsets.only(
        left: 12.0,
        right: 8.0,
        top: 10.0,
        bottom: 10.0,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Tooltip(
            message: filename,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  MPFileKindIconAux.iconForTab(filename),
                  size: mpTabFileKindIconSize,
                  color: textColor,
                ),
                const SizedBox(width: mpTabFileKindIconSpacing),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: mpTabLabelMaxWidth,
                  ),
                  child: Text(
                    basename,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: textColor,
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                      fontSize: isActive ? 14.0 : 13.0,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4.0),
          if (onProperties != null)
            SizedBox(
              width: mpTabCloseIconSize + 8.0,
              height: mpTabCloseIconSize + 8.0,
              child: IconButton(
                icon: Icon(
                  Icons.info_outline,
                  size: mpTabCloseIconSize,
                  color: textColor,
                ),
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.all(2.0),
                onPressed: propertiesEnabled ? onProperties : null,
                tooltip: mpLocator
                    .appLocalizations
                    .th2FileTabsPagePropertiesTabTooltip,
                hoverColor: theme.colorScheme.primary.withAlpha(20),
              ),
            ),
          SizedBox(
            width: mpTabCloseIconSize + 8.0,
            height: mpTabCloseIconSize + 8.0,
            child: IconButton(
              icon: Icon(
                Icons.close,
                size: mpTabCloseIconSize,
                color: textColor,
              ),
              constraints: const BoxConstraints(),
              padding: const EdgeInsets.all(2.0),
              onPressed: onClose,
              tooltip: isActive
                  ? MPShortcut.closeTab.tooltip(closeTooltip)
                  : closeTooltip,
              hoverColor: theme.colorScheme.primary.withAlpha(20),
            ),
          ),
        ],
      ),
    );
  }
}
