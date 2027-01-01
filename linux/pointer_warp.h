#ifndef RUNNER_POINTER_WARP_H_
#define RUNNER_POINTER_WARP_H_

#include <gtk/gtk.h>

// Prepares moving the mouse pointer. To call once, when the display is open:
// on Wayland it only works for the times the pointer enters a window of
// Mapiah from then on.
void pointer_warp_init(GdkDisplay* display);

// Moves the mouse pointer to (x, y), in the coordinates of |widget|. Does
// nothing where the system doesn't let a program do it: on Wayland, it takes
// a compositor with the pointer-warp-v1 protocol.
void pointer_warp_to(GtkWidget* widget, double x, double y);

#endif  // RUNNER_POINTER_WARP_H_
