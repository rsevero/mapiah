// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Mapiah's `MaterialApp`: its theme, localizations and locale, around
/// [home]. Each window has one, with its own [navigatorKey].
class MPMaterialAppWidget extends StatelessWidget {
  final GlobalKey<NavigatorState> navigatorKey;
  final Widget home;

  const MPMaterialAppWidget({
    super.key,
    required this.navigatorKey,
    required this.home,
  });

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (BuildContext context) {
        MPLocator().mpSettingsController.getTrigger(MPSettingID.Main_LocaleID);

        return MaterialApp(
          navigatorKey: navigatorKey,
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Color.fromARGB(255, 0xe2, 0x5b, 0x30),
              dynamicSchemeVariant: DynamicSchemeVariant.content,
            ),
            iconButtonTheme: IconButtonThemeData(
              style: ButtonStyle(
                padding: WidgetStateProperty.all<EdgeInsets>(
                  EdgeInsets.symmetric(horizontal: 0),
                ),
              ),
            ),
          ),
          // darkTheme: ThemeData(
          //   useMaterial3: true,
          //   colorScheme: MaterialTheme.darkScheme().toColorScheme(),
          // ),
          onGenerateTitle: (BuildContext context) =>
              AppLocalizations.of(context).appTitle,
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          locale: MPLocator().mpSettingsController.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (BuildContext context, Widget? child) {
            // markdown_widget still imports package:flutter/material.dart.
            // ignore: deprecated_member_use
            return MaterialUiCompatibilityBridge(child: child!);
          },
          home: home,
        );
      },
    );
  }
}
