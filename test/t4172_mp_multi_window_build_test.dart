// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart' show FlutterExceptionHandler;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/multi_window/mp_multi_window_aux.dart';
import 'package:mapiah/src/widgets/mp_material_app_widget.dart';
import 'package:material_ui/material_ui.dart';

import 'th_test_aux.dart';

/// Detachable file tabs, phase 3A, step 1
/// (`docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md`):
/// the Multiwindow build's flavor, its X11 check and the `MaterialApp` every
/// window shares.
void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  group('the build flavor', () {
    test('is the Multiwindow build only with the multiwindow flavor', () {
      expect(mpMultiWindowFlavor, 'multiwindow');

      /// `flutter test` gives no flavor; `flutter test --flavor multiwindow`
      /// gives the Multiwindow one.
      if (appFlavor == null) {
        expect(mpMultiWindowBuild, isFalse);
      } else {
        expect(appFlavor, mpMultiWindowFlavor);
        expect(mpMultiWindowBuild, isTrue);
      }
    });
  });

  group('MPMultiWindowAux.canShowMultipleWindows', () {
    bool canShow(Map<String, String> environment, {bool isLinux = true}) =>
        MPMultiWindowAux.canShowMultipleWindows(
          isLinux: isLinux,
          environment: environment,
        );

    test('macOS and Windows always can', () {
      expect(canShow(<String, String>{}, isLinux: false), isTrue);
    });

    test('a Wayland session can', () {
      expect(canShow(<String, String>{'WAYLAND_DISPLAY': 'wayland-0'}), isTrue);
      expect(
        canShow(<String, String>{
          'WAYLAND_DISPLAY': 'wayland-0',
          'GDK_BACKEND': 'wayland,x11',
        }),
        isTrue,
      );
    });

    test('X11 can\'t: no Wayland display, or GDK choosing x11 first', () {
      expect(canShow(<String, String>{}), isFalse);
      expect(canShow(<String, String>{'WAYLAND_DISPLAY': '  '}), isFalse);
      expect(
        canShow(<String, String>{
          'WAYLAND_DISPLAY': 'wayland-0',
          'GDK_BACKEND': 'x11',
        }),
        isFalse,
      );
      expect(
        canShow(<String, String>{
          'WAYLAND_DISPLAY': 'wayland-0',
          'GDK_BACKEND': ' x11 ,wayland',
        }),
        isFalse,
      );
    });
  });

  group('MPMaterialAppWidget', () {
    setUp(() {
      MPLocator().appLocalizations = AppLocalizationsEn();
    });

    testWidgets('builds the app around its home, with its navigator key', (
      WidgetTester tester,
    ) async {
      final GlobalKey<NavigatorState> navigatorKey =
          GlobalKey<NavigatorState>();

      await tester.pumpWidget(
        MPMaterialAppWidget(
          navigatorKey: navigatorKey,
          home: const Text('home of this window'),
        ),
      );
      await tester.pump();

      expect(find.text('home of this window'), findsOneWidget);
      expect(navigatorKey.currentState, isNotNull);
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).navigatorKey,
        same(navigatorKey),
      );
    });
  });

  /// Windows closes the native window before Flutter disposes of its text
  /// field, whose last text input call then finds no view.
  testWidgets('the text input of a closed window is no error to show', (
    WidgetTester tester,
  ) async {
    final TestDefaultBinaryMessenger messenger =
        tester.binding.defaultBinaryMessenger;
    final FlutterExceptionHandler? originalOnError = FlutterError.onError;
    final List<Object> errors = <Object>[];
    bool isViewClosed = false;

    /// Instead of the test's own text input, which accepts every call.
    tester.testTextInput.unregister();
    messenger.setMockMethodCallHandler(SystemChannels.textInput, (
      MethodCall call,
    ) async {
      if (isViewClosed && (call.method == 'TextInput.clearClient')) {
        throw PlatformException(
          code: 'Internal Consistency Error',
          message:
              'Text input is not available because view with view_id=0 '
              'cannot be found',
        );
      }

      return null;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(SystemChannels.textInput, null);
      tester.testTextInput.register();
    });

    await tester.pumpWidget(
      const MaterialApp(home: Material(child: TextField(autofocus: true))),
    );
    await tester.pump();
    isViewClosed = true;
    FlutterError.onError = (FlutterErrorDetails details) =>
        errors.add(details.exception);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    FlutterError.onError = originalOnError;

    expect(errors, hasLength(1));
    expect(
      MPMultiWindowAux.isTextInputOfClosedWindowError(errors.single),
      isTrue,
    );
  });

  test('other errors are still shown', () {
    for (final Object error in <Object>[
      StateError('Text input is not available'),
      PlatformException(code: 'Internal Consistency Error'),
      PlatformException(
        code: 'Internal Consistency Error',
        message:
            'Text input is not available because view with view_id=3 '
            'cannot be found',
      ),
    ]) {
      expect(
        MPMultiWindowAux.isTextInputOfClosedWindowError(error),
        isFalse,
        reason: '$error',
      );
    }
  });
}
