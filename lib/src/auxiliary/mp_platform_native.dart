// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:ffi' show Abi;
import 'dart:io';

import 'package:path/path.dart' as p;

/// What [MPPlatform] answers on Linux, macOS and Windows: what `dart:io`'s
/// [Platform] says.
///
/// Keep the names the same as in `mp_platform_web.dart`.
const bool mpPlatformIsWeb = false;

bool get mpPlatformIsLinux => Platform.isLinux;

bool get mpPlatformIsMacOS => Platform.isMacOS;

bool get mpPlatformIsWindows => Platform.isWindows;

bool get mpPlatformIsArm64 => const <Abi>{
  Abi.linuxArm64,
  Abi.macosArm64,
  Abi.windowsArm64,
}.contains(Abi.current());

String get mpPlatformOperatingSystem => Platform.operatingSystem;

String get mpPlatformOperatingSystemVersion => Platform.operatingSystemVersion;

Map<String, String> get mpPlatformEnvironment => Platform.environment;

String get mpPlatformResolvedExecutable => Platform.resolvedExecutable;

/// Read once, the first time it is asked for.
final String mpPlatformLinuxPackageMarker = _readLinuxPackageMarker();

String _readLinuxPackageMarker() {
  if (!Platform.isLinux) {
    return '';
  }

  try {
    return File(
      p.join(p.dirname(Platform.resolvedExecutable), 'data', 'package'),
    ).readAsStringSync().trim();
  } on FileSystemException {
    return '';
  }
}
