// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
// Flutter's multi-window API is experimental: see
// `docs/plans/2026-12-07-detachable-tabs.md`, section 3.2.
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: implementation_imports

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/src/widgets/_window.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/multi_window/mp_flutter_window_host.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

/// Step 7A of `docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md`:
/// a debug-only button that opens a test panel, in a modeless dialog window
/// or, on Windows, a satellite window, to check those window kinds by hand
/// before overlay windows can pop out. Shows nothing in release builds, in
/// the regular build and in the X11 fallback. Step 7D removes it.
class MPTestPanelButton extends StatelessWidget {
  final MPWorkspaceWindowController window;
  final Color? color;

  const MPTestPanelButton({super.key, required this.window, this.color});

  static const Size panelSize = Size(320, 240);

  /// The host the button opens panels with, or null when it doesn't show.
  static MPFlutterWindowHost? get _host {
    final Object host = MPLocator().mpWindowHost;

    if (!kDebugMode ||
        (host is! MPFlutterWindowHost) ||
        !host.supportsMultipleWindows) {
      return null;
    }

    return host;
  }

  @override
  Widget build(BuildContext context) {
    final MPFlutterWindowHost? host = _host;

    if (host == null) {
      return const SizedBox.shrink();
    }

    final AppLocalizations appLocalizations = AppLocalizations.of(context);

    return PopupMenuButton<MPPanelKind>(
      key: const ValueKey<String>('MPTestPanelButton'),
      icon: Icon(Icons.picture_in_picture_alt, color: color),
      tooltip: appLocalizations.mpTestPanelTitle,
      onSelected: (MPPanelKind kind) => host.openTestPanel(
        owner: window,
        kind: kind,
        title: appLocalizations.mpTestPanelTitle,
        size: panelSize,
        builder: (BuildContext context) =>
            MPTestPanelWidget(host: host, window: window),
      ),
      itemBuilder: (BuildContext context) => <PopupMenuEntry<MPPanelKind>>[
        PopupMenuItem<MPPanelKind>(
          value: MPPanelKind.dialog,
          child: Text(appLocalizations.mpTestPanelDialogWindow),
        ),
        if (host.supportsSatellitePanels)
          PopupMenuItem<MPPanelKind>(
            value: MPPanelKind.satellite,
            child: Text(appLocalizations.mpTestPanelSatelliteWindow),
          ),
      ],
    );
  }
}

/// The test panel's content: what step 7A checks. The active file and its
/// selection, updated live from another window (MobX observers in another
/// view); a text field, for typing and focus; and a close button, since a
/// modeless dialog window's own one is disabled.
class MPTestPanelWidget extends StatelessWidget {
  final MPFlutterWindowHost host;
  final MPWorkspaceWindowController window;

  const MPTestPanelWidget({
    super.key,
    required this.host,
    required this.window,
  });

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = AppLocalizations.of(context);

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Observer(
              builder: (BuildContext context) {
                final String? filename = window.activeFilename;
                final TH2FileEditController? controller = (filename == null)
                    ? null
                    : MPLocator().mpGeneralController
                          .getTH2FileEditControllerIfExists(filename);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      (filename == null)
                          ? appLocalizations.mpTestPanelNoFile
                          : appLocalizations.mpTestPanelFile(
                              p.basename(filename),
                            ),
                    ),
                    if (controller != null)
                      Text(
                        appLocalizations.mpTestPanelSelectedElements(
                          controller
                              .selectionController
                              .mpSelectedElementsLogical
                              .length,
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(
                hintText: appLocalizations.mpTestPanelTypeHere,
              ),
            ),
            const Spacer(),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () =>
                    host.closePanelShownIn(WindowScope.of(context)),
                child: Text(appLocalizations.buttonClose),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
