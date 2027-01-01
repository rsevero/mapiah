#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#ifdef MAPIAH_MULTI_WINDOW
#include <flutter/flutter_engine.h>
#include <flutter/generated_plugin_registrant.h>

#include <memory>

#include "light_title_bar_filter.h"
#include "panel_move_filter.h"
#endif

#include "flutter_window.h"
#include "single_instance.h"
#include "utils.h"

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();

  // Before the Flutter engine starts: a launch whose files went to the
  // running Mapiah exits without a window. See
  // docs/plans/2026-12-13-file-associations.md, decision 21.
  const LaunchRole launch_role = DecideLaunchRole(command_line_arguments);

  if (launch_role == LaunchRole::kSent) {
    return EXIT_SUCCESS;
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  flutter::DartProject project(L"data");

  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

#ifdef MAPIAH_MULTI_WINDOW
  // The Mapiah Multiwindow build creates no window here: a headless engine
  // runs, and Dart creates every window through Flutter's multi-window API.
  // Plugins register on the engine, since there is no view controller. See
  // docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md.
  auto const engine = std::make_shared<flutter::FlutterEngine>(project);
  RegisterPlugins(engine.get());
  FlutterDesktopPluginRegistrarRegisterTopLevelWindowProcDelegate(
      engine->GetRegistrarForPlugin("MapiahPanelMoveFilter"), PanelMoveFilter,
      nullptr);
  FlutterDesktopPluginRegistrarRegisterTopLevelWindowProcDelegate(
      engine->GetRegistrarForPlugin("MapiahLightTitleBarFilter"),
      LightTitleBarFilter, nullptr);
  if (!engine->Run()) {
    return EXIT_FAILURE;
  }
#else
  FlutterWindow window(project, launch_role == LaunchRole::kReceiving);
  Win32Window::Point origin(10, 10);
  Win32Window::Size size(1280, 720);
  if (!window.Create(L"mapiah", origin, size)) {
    return EXIT_FAILURE;
  }
  window.SetQuitOnClose(true);
#endif

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  ::CoUninitialize();
  return EXIT_SUCCESS;
}
