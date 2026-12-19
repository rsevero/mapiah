// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_file_system.dart';
import 'package:mapiah/src/auxiliary/mp_memory_file_system.dart';
import 'package:path/path.dart' as p;

/// The [MPFileSystem] Mapiah starts with on the web, where `dart:io` has no
/// disk: an empty one in memory, with POSIX paths relative to `/`, not the
/// URL paths `package:path` uses there.
///
/// Keep the name the same as in `mp_default_file_system_native.dart`.
MPFileSystem mpDefaultFileSystem() => MPMemoryFileSystem(
  context: p.Context(style: p.Style.posix, current: '/'),
);
