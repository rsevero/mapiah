#ifndef RUNNER_PANEL_MOVE_FILTER_H_
#define RUNNER_PANEL_MOVE_FILTER_H_

#include <windows.h>

// Keeps the popped-out panels of the Mapiah Multiwindow build in place when
// the window they belong to moves: Flutter's engine moves a satellite window
// along with its parent, with no option to leave it. The lists opened from a
// panel's rows are attached to it, so they do follow it. See
// docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md.
//
// A FlutterDesktopWindowProcCallback, which sees the messages of every window
// Flutter creates. It never handles a message: it only takes the move out of
// the engine's request (WM_WINDOWPOSCHANGING).
//
// MPWin32PanelFrame marks its moves with SWP_NOOWNERZORDER, so they pass.
bool PanelMoveFilter(HWND window, UINT message, WPARAM wparam, LPARAM lparam,
                     void* user_data, LRESULT* result);

#endif  // RUNNER_PANEL_MOVE_FILTER_H_
