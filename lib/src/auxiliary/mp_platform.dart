// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_platform_native.dart'
    if (dart.library.js_interop) 'mp_platform_web.dart';

/// The platform Mapiah runs on. Use it instead of `dart:io`'s `Platform`,
/// whose members all throw on the web.
///
/// On the web no desktop system is the current one, [environment] is empty
/// and [resolvedExecutable] is the empty string.
class MPPlatform {
  static bool get isWeb => mpPlatformIsWeb;

  static bool get isLinux => mpPlatformIsLinux;

  static bool get isMacOS => mpPlatformIsMacOS;

  static bool get isWindows => mpPlatformIsWindows;

  /// Whether this build of Mapiah is for 64-bit ARM computers. Always false
  /// on the web.
  static bool get isArm64 => mpPlatformIsArm64;

  /// `linux`, `macos` or `windows`, as `Platform.operatingSystem` names them,
  /// or `web`.
  static String get operatingSystem => mpPlatformOperatingSystem;

  /// The version of the operating system, empty on the web.
  static String get operatingSystemVersion => mpPlatformOperatingSystemVersion;

  /// The environment variables, none on the web.
  static Map<String, String> get environment => mpPlatformEnvironment;

  /// The path of Mapiah's executable, empty on the web.
  static String get resolvedExecutable => mpPlatformResolvedExecutable;

  /// What the file `data/package` next to Mapiah's executable says on Linux:
  /// `deb`, `rpm` or `tarball`, written by
  /// `packaging/linux/native/build_packages.sh`, as the three are made from
  /// one build, or `aur`, written by the AUR package. Empty without that file and on other platforms.
  static String get linuxPackageMarker => mpPlatformLinuxPackageMarker;
}
