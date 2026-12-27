#ifndef RUNNER_LIGHT_TITLE_BAR_FILTER_H_
#define RUNNER_LIGHT_TITLE_BAR_FILTER_H_

#include <windows.h>

// Keeps the title bars of the Mapiah Multiwindow build light, as Mapiah is,
// also when Windows is dark: Flutter's engine makes them follow Windows, with
// no option for it. The regular build's window, of win32_window.cpp, is light
// by default.
//
// A FlutterDesktopWindowProcCallback, which sees the messages of every window
// Flutter creates, before the engine does.
bool LightTitleBarFilter(HWND window, UINT message, WPARAM wparam,
                         LPARAM lparam, void* user_data, LRESULT* result);

#endif  // RUNNER_LIGHT_TITLE_BAR_FILTER_H_
