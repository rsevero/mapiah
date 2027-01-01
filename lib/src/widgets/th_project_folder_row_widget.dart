// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_file_location_aux.dart';
import 'package:mapiah/src/auxiliary/th_project_tree_visible_row.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/th_project_tree_row_context_menu_widget.dart';
import 'package:material_ui/material_ui.dart';

/// A folder of the project tree shown by folder: a tap expands or collapses
/// it, and its menu copies its path or opens it. See
/// `docs/plans/2027-01-01-project-file-locations.md`, decision 9.
class THProjectFolderRowWidget extends StatelessWidget {
  final THProjectFolderRow row;

  const THProjectFolderRowWidget({super.key, required this.row});

  @override
  Widget build(BuildContext context) {
    final Color color = Theme.of(context).colorScheme.onSurfaceVariant;

    return THProjectTreeRowContextMenuWidget(
      key: ValueKey('THProjectTreeRowContextMenu|${row.rowId}'),
      rowId: row.rowId,
      menuChildrenBuilder: () => MPFileLocationAux.folderMenuItems(
        rowId: row.rowId,
        path: row.folder.path,
        appLocalizations: AppLocalizations.of(context),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: ValueKey('THProjectFolderRow|${row.folder.path}'),
          onTap: () =>
              mpLocator.thProjectTreeUIController.toggleExpanded(row.rowId),
          child: Tooltip(
            message: row.folder.path,
            child: SizedBox(
              height: row.extent,
              child: Row(
                children: <Widget>[
                  SizedBox(width: row.depth * mpProjectTreeIndent),
                  Icon(
                    row.isExpanded ? Icons.expand_more : Icons.chevron_right,
                    size: mpSmallIconSize,
                    color: color,
                  ),
                  Icon(
                    row.isExpanded
                        ? Icons.folder_open_outlined
                        : Icons.folder_outlined,
                    size: mpSmallIconSize,
                    color: color,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      row.folder.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: mpProjectTreeRowEndPadding),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
