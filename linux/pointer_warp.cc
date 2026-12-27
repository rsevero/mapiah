#include "pointer_warp.h"

#include <string.h>

#ifdef GDK_WINDOWING_X11
#include <gdk/gdkx.h>
#endif

#if defined(GDK_WINDOWING_WAYLAND) && defined(MAPIAH_WAYLAND_CLIENT)
#include <gdk/gdkwayland.h>
#include <wayland-client.h>
#define MAPIAH_WAYLAND_POINTER_WARP
#endif

#ifdef MAPIAH_WAYLAND_POINTER_WARP
// The pointer-warp-v1 protocol, which is too new for the wayland-protocols of
// the systems Mapiah is built on. This is what wayland-scanner makes of it.
static const struct wl_interface* kWarpPointerTypes[] = {
    &wl_surface_interface, &wl_pointer_interface, nullptr, nullptr, nullptr,
};
static const struct wl_message kPointerWarpRequests[] = {
    {"destroy", "", kWarpPointerTypes + 2},
    {"warp_pointer", "ooffu", kWarpPointerTypes},
};
static const struct wl_interface kPointerWarpInterface = {
    "wp_pointer_warp_v1", 1, 2, kPointerWarpRequests, 0, nullptr,
};
static const uint32_t kWarpPointerRequest = 1;

// The enter event of wl_pointer.
static const uint32_t kPointerEnterEvent = 0;

// The compositor's object that moves the pointer; null when it has none.
static struct wl_proxy* pointer_warp = nullptr;

// Mapiah's own wl_pointer, as GDK's doesn't tell the serial number of its
// last enter event, which the compositor asks for.
static struct wl_pointer* warped_pointer = nullptr;
static uint32_t enter_serial = 0;
static gboolean has_entered = FALSE;

// A dispatcher instead of a wl_pointer_listener: the version of wl_pointer is
// the one GDK asked for when Mapiah runs, which may have more events than the
// listener of the wayland-client Mapiah was built with.
static int pointer_dispatcher(const void* implementation, void* target,
                              uint32_t opcode, const struct wl_message* message,
                              union wl_argument* arguments) {
  if (opcode == kPointerEnterEvent) {
    enter_serial = arguments[0].u;
    has_entered = TRUE;
  }

  return 0;
}

static void registry_global_cb(void* data, struct wl_registry* registry,
                               uint32_t name, const char* interface,
                               uint32_t version) {
  if ((pointer_warp == nullptr) &&
      (strcmp(interface, kPointerWarpInterface.name) == 0)) {
    pointer_warp = static_cast<struct wl_proxy*>(
        wl_registry_bind(registry, name, &kPointerWarpInterface, 1));
  }
}

static void registry_global_remove_cb(void* data, struct wl_registry* registry,
                                      uint32_t name) {}

static const struct wl_registry_listener kRegistryListener = {
    registry_global_cb,
    registry_global_remove_cb,
};

static void wayland_init(GdkDisplay* display) {
  GdkSeat* seat = gdk_display_get_default_seat(display);
  if ((seat == nullptr) ||
      ((gdk_seat_get_capabilities(seat) & GDK_SEAT_CAPABILITY_POINTER) == 0)) {
    return;
  }

  // GDK dispatches the events of both along with its own.
  struct wl_registry* registry =
      wl_display_get_registry(gdk_wayland_display_get_wl_display(display));
  wl_registry_add_listener(registry, &kRegistryListener, nullptr);

  warped_pointer = wl_seat_get_pointer(gdk_wayland_seat_get_wl_seat(seat));
  wl_proxy_add_dispatcher(reinterpret_cast<struct wl_proxy*>(warped_pointer),
                          pointer_dispatcher, nullptr, nullptr);
}

static void wayland_warp(GdkWindow* window, double x, double y) {
  struct wl_surface* surface = gdk_wayland_window_get_wl_surface(window);

  if ((pointer_warp == nullptr) || !has_entered || (surface == nullptr)) {
    return;
  }

  wl_proxy_marshal(pointer_warp, kWarpPointerRequest, surface, warped_pointer,
                   wl_fixed_from_double(x), wl_fixed_from_double(y),
                   enter_serial);
  wl_display_flush(
      gdk_wayland_display_get_wl_display(gdk_window_get_display(window)));
}
#endif

void pointer_warp_init(GdkDisplay* display) {
#ifdef MAPIAH_WAYLAND_POINTER_WARP
  if (GDK_IS_WAYLAND_DISPLAY(display) && (warped_pointer == nullptr)) {
    wayland_init(display);
  }
#endif
}

void pointer_warp_to(GtkWidget* widget, double x, double y) {
  GtkWidget* toplevel = gtk_widget_get_toplevel(widget);
  gint origin_x = 0;
  gint origin_y = 0;

  if (!gtk_widget_get_mapped(toplevel) ||
      !gtk_widget_translate_coordinates(widget, toplevel, 0, 0, &origin_x,
                                        &origin_y)) {
    return;
  }

  GdkWindow* window = gtk_widget_get_window(toplevel);
  const double window_x = origin_x + x;
  const double window_y = origin_y + y;

#ifdef MAPIAH_WAYLAND_POINTER_WARP
  if (GDK_IS_WAYLAND_WINDOW(window)) {
    wayland_warp(window, window_x, window_y);
    return;
  }
#endif
#ifdef GDK_WINDOWING_X11
  if (GDK_IS_X11_WINDOW(window)) {
    GdkDisplay* display = gdk_window_get_display(window);
    gint root_x = 0;
    gint root_y = 0;

    gdk_window_get_root_coords(window, static_cast<gint>(window_x + 0.5),
                               static_cast<gint>(window_y + 0.5), &root_x,
                               &root_y);
    gdk_device_warp(gdk_seat_get_pointer(gdk_display_get_default_seat(display)),
                    gdk_window_get_screen(window), root_x, root_y);
  }
#endif
}
