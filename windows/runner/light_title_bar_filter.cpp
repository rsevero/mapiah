#include "light_title_bar_filter.h"

#include <dwmapi.h>

// Redefined in case the developer's machine has a Windows SDK older than
// version 10.0.22000.0.
#ifndef DWMWA_USE_IMMERSIVE_DARK_MODE
#define DWMWA_USE_IMMERSIVE_DARK_MODE 20
#endif

bool LightTitleBarFilter(HWND window, UINT message, WPARAM wparam,
                         LPARAM lparam, void* user_data, LRESULT* result) {
  switch (message) {
    // The engine sets the color of the title bar when it creates the window,
    // before showing it.
    case WM_SHOWWINDOW: {
      BOOL const is_dark = FALSE;

      ::DwmSetWindowAttribute(window, DWMWA_USE_IMMERSIVE_DARK_MODE, &is_dark,
                              sizeof(is_dark));
      break;
    }

    // The engine would set it again, which is all it does with this message.
    case WM_DWMCOLORIZATIONCOLORCHANGED:
      *result = 0;
      return true;
  }

  return false;
}
