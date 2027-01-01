// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show FlutterVersion;
import 'package:mapiah/src/auxiliary/mp_platform.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';

/// The Flutter build mode of a Mapiah build.
enum MPBuildMode { debug, profile, release }

/// The package a Mapiah build was made for, as set with `--dart-define` by
/// the release builds or, for the deb, the rpm, the tar.xz and the AUR package,
/// made from one build, by a file in the package (see [MPPlatform.linuxPackageMarker]).
enum MPBuildPackage {
  appImage,
  aur,
  deb,
  flatpak,
  macOSDmg,
  rpm,
  tarball,
  windowsInstaller,
}

/// What a running Mapiah is: its platform, package, window mode and build
/// mode, shown in the _About Mapiah_ dialog.
///
/// Avoids `dart:io` itself, so it also describes a web build.
class MPBuildDescription {
  /// The build mode of this build.
  static MPBuildMode get currentBuildMode {
    if (kReleaseMode) {
      return MPBuildMode.release;
    }

    if (kProfileMode) {
      return MPBuildMode.profile;
    }

    return MPBuildMode.debug;
  }

  /// The package this build was made for, or null when it was made for none,
  /// as a build from a checkout.
  static MPBuildPackage? get currentPackage {
    if (mpIsAppImage) {
      return MPBuildPackage.appImage;
    }

    if (mpIsFlatpak) {
      return MPBuildPackage.flatpak;
    }

    if (mpIsMacOSDmg) {
      return MPBuildPackage.macOSDmg;
    }

    if (mpIsWindowsInstaller) {
      return MPBuildPackage.windowsInstaller;
    }

    return packageFromLinuxMarker(MPPlatform.linuxPackageMarker);
  }

  /// The package [marker] names (see [MPPlatform.linuxPackageMarker]), or
  /// null when it names none.
  static MPBuildPackage? packageFromLinuxMarker(String marker) {
    return switch (marker) {
      mpLinuxPackageMarkerAur => MPBuildPackage.aur,
      mpLinuxPackageMarkerDeb => MPBuildPackage.deb,
      mpLinuxPackageMarkerRpm => MPBuildPackage.rpm,
      mpLinuxPackageMarkerTarball => MPBuildPackage.tarball,
      _ => null,
    };
  }

  /// The platform's name: the operating system, or _Web_ with the language
  /// it was compiled to.
  static String platformName({
    required bool isWeb,
    required bool isWasm,
    required TargetPlatform targetPlatform,
  }) {
    if (isWeb) {
      return isWasm ? 'Web (WebAssembly)' : 'Web (JavaScript)';
    }

    return switch (targetPlatform) {
      TargetPlatform.android => 'Android',
      TargetPlatform.fuchsia => 'Fuchsia',
      TargetPlatform.iOS => 'iOS',
      TargetPlatform.linux => 'Linux',
      TargetPlatform.macOS => 'macOS',
      TargetPlatform.windows => 'Windows',
    };
  }

  static String packageName(
    MPBuildPackage package,
    AppLocalizations appLocalizations,
  ) {
    return switch (package) {
      MPBuildPackage.appImage => 'AppImage',
      MPBuildPackage.aur => 'AUR',
      MPBuildPackage.deb => 'deb',
      MPBuildPackage.flatpak => 'Flatpak',
      MPBuildPackage.macOSDmg => 'DMG',
      MPBuildPackage.rpm => 'rpm',
      MPBuildPackage.tarball => 'tar.xz',
      MPBuildPackage.windowsInstaller =>
        appLocalizations.aboutMapiahDialogPackageWindowsInstaller,
    };
  }

  /// The build mode's name: Flutter's own name, the same in every language.
  static String buildModeName(MPBuildMode buildMode) {
    return switch (buildMode) {
      MPBuildMode.debug => 'debug',
      MPBuildMode.profile => 'profile',
      MPBuildMode.release => 'release',
    };
  }

  /// The platform line of the _About Mapiah_ dialog, such as _Linux,
  /// AppImage, single window_.
  static String platformDescription({
    required AppLocalizations appLocalizations,
    required bool isWeb,
    required bool isWasm,
    required TargetPlatform targetPlatform,
    required MPBuildPackage? package,
    required bool supportsMultipleWindows,
  }) {
    final List<String> parts = <String>[
      platformName(
        isWeb: isWeb,
        isWasm: isWasm,
        targetPlatform: targetPlatform,
      ),
      if (package != null) packageName(package, appLocalizations),
      supportsMultipleWindows
          ? appLocalizations.aboutMapiahDialogMultipleWindows
          : appLocalizations.aboutMapiahDialogSingleWindow,
    ];

    return appLocalizations.aboutMapiahDialogPlatform(parts.join(', '));
  }

  /// The platform line of the _About Mapiah_ dialog for this build.
  static String currentPlatformDescription({
    required AppLocalizations appLocalizations,
    required bool supportsMultipleWindows,
  }) {
    return platformDescription(
      appLocalizations: appLocalizations,
      isWeb: kIsWeb,
      isWasm: kIsWasm,
      targetPlatform: defaultTargetPlatform,
      package: currentPackage,
      supportsMultipleWindows: supportsMultipleWindows,
    );
  }

  /// The build mode line of the _About Mapiah_ dialog for this build.
  static String currentBuildModeDescription(AppLocalizations appLocalizations) {
    return appLocalizations.aboutMapiahDialogBuildMode(
      buildModeName(currentBuildMode),
    );
  }

  /// The line of the _About Mapiah_ dialog with the Flutter and Dart versions
  /// that compiled a build, or null when either is unknown.
  static String? compilerDescription({
    required AppLocalizations appLocalizations,
    required String? flutterVersion,
    required String? dartVersion,
  }) {
    if ((flutterVersion == null) || (dartVersion == null)) {
      return null;
    }

    return appLocalizations.aboutMapiahDialogCompiledWith(
      flutterVersion,
      dartVersion,
    );
  }

  /// [compilerDescription] for this build. The `flutter` tool sets both
  /// versions in everything it compiles, so no build has to pass them.
  static String? currentCompilerDescription(AppLocalizations appLocalizations) {
    return compilerDescription(
      appLocalizations: appLocalizations,
      flutterVersion: FlutterVersion.version,
      dartVersion: FlutterVersion.dartVersion,
    );
  }
}
