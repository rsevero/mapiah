// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_url_launcher.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class MPURLTextWidget extends StatelessWidget {
  final String url;
  final String label;

  const MPURLTextWidget({super.key, required this.url, required this.label});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = AppLocalizations.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        mouseCursor: SystemMouseCursors.click,
        onTap: () async {
          final Uri? uri = Uri.tryParse(url);

          if (uri == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(appLocalizations.mpURLInvalid(url))),
            );
            return;
          }

          try {
            final bool opened = await MPUrlLauncher.openUrl(uri);

            if (!opened) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(appLocalizations.mpURLCannotOpen(url))),
              );
            }
          } catch (_) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(appLocalizations.mpURLOpenFailed(url))),
            );
          }
        },
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.blue,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    );
  }
}
