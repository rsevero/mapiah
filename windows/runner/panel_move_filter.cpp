#include "panel_move_filter.h"

namespace {

// The flags the engine moves a satellite window with, and the ones compared.
constexpr UINT kFollowFlags = SWP_NOSIZE | SWP_NOACTIVATE | SWP_NOZORDER;
constexpr UINT kComparedFlags = kFollowFlags | SWP_NOMOVE | SWP_NOOWNERZORDER;

// The window the user is moving or resizing by its system frame, if any.
HWND window_in_move_loop = nullptr;

}  // namespace

bool PanelMoveFilter(HWND window, UINT message, WPARAM wparam, LPARAM lparam,
                     void* user_data, LRESULT* result) {
  switch (message) {
    case WM_ENTERSIZEMOVE:
      window_in_move_loop = window;
      break;

    case WM_EXITSIZEMOVE:
      window_in_move_loop = nullptr;
      break;

    case WM_WINDOWPOSCHANGING: {
      auto* const position = reinterpret_cast<WINDOWPOS*>(lparam);
      HWND const owner = ::GetWindow(window, GW_OWNER);

      // The owner of a list opened from a panel's row is the panel, which has
      // an owner too: the list follows it.
      if ((position->flags & kComparedFlags) == kFollowFlags &&
          window != window_in_move_loop && ::IsWindowVisible(window) &&
          owner != nullptr && ::GetWindow(owner, GW_OWNER) == nullptr) {
        position->flags |= SWP_NOMOVE;
      }
      break;
    }
  }

  return false;
}
