// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:file_picker/file_picker.dart';

/// Minimal [PlatformFile] fake for tests that only need its [path]/[name]
/// -- exercising the real `FilePicker.pickFile` platform channel is neither
/// possible nor desirable in a unit/widget test.
base class MPFakePlatformFile extends PlatformFile {
  MPFakePlatformFile(String path)
    : name = path.split('/').last,
      uri = Uri.file(path);

  @override
  final String name;

  @override
  final Uri uri;

  @override
  XFile get xFile => XFile(uri.toFilePath(), name: name);

  @override
  int? lengthSync() => 0;

  @override
  Future<int> length() async => 0;

  @override
  Future<Uint8List> readAsBytes() async => Uint8List(0);

  @override
  Stream<Uint8List> readAsByteStream() => const Stream<Uint8List>.empty();
}
