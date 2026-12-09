// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
/// Updates the desktop window title when the plugin is available.
Future<void> mpSetWindowTitleIfAvailable(String title) async {
  // SPIKE: window_size sets the title of its registrar's view, and under a
  // headless engine there is none: on Windows its handler dereferences a
  // null FlutterView and crashes the app (0xC0000005) when the tabs page
  // first builds. Multi-window titles go through WindowController.setTitle,
  // so the spike never calls window_size.
}
