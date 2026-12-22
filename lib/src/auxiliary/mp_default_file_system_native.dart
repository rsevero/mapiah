// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_file_system.dart';
import 'package:mapiah/src/auxiliary/mp_local_file_system.dart';

/// The [MPFileSystem] Mapiah starts with on Linux, macOS and Windows: the
/// computer's disk.
///
/// Keep the name the same as in `mp_default_file_system_web.dart`.
MPFileSystem mpDefaultFileSystem() => const MPLocalFileSystem();
