// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:mapiah/src/auxiliary/mp_mac_control_press.dart';

/// Flutter's binding, with the Control key of macOS as the right button in
/// every window, dialog and text field.
class MPWidgetsBinding extends WidgetsFlutterBinding {
  static MPWidgetsBinding? _instance;

  final MPMacControlPress _macControlPress = MPMacControlPress();

  /// Creates the binding, unless there is one already, as in the tests.
  static void ensureInitialized() {
    if ((_instance == null) && (BindingBase.debugBindingType() == null)) {
      _instance = MPWidgetsBinding();
    }
  }

  @override
  void handlePointerEvent(PointerEvent event) =>
      super.handlePointerEvent(_macControlPress.convert(event));
}
