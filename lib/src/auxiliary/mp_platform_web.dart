// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

/// What [MPPlatform] answers on the web, where `dart:io`'s `Platform` throws
/// on every member: Mapiah runs on none of the desktop systems, has no
/// environment variables and no executable.
///
/// Keep the names the same as in `mp_platform_native.dart`.
const bool mpPlatformIsWeb = true;

const bool mpPlatformIsLinux = false;

const bool mpPlatformIsMacOS = false;

const bool mpPlatformIsWindows = false;

const bool mpPlatformIsArm64 = false;

const String mpPlatformOperatingSystem = 'web';

const String mpPlatformOperatingSystemVersion = '';

const Map<String, String> mpPlatformEnvironment = <String, String>{};

const String mpPlatformResolvedExecutable = '';

const String mpPlatformLinuxPackageMarker = '';
