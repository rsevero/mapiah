#include "my_application.h"

#include <fcntl.h>
#include <string.h>
#include <unistd.h>

#include <flutter_linux/flutter_linux.h>
#ifdef GDK_WINDOWING_X11
#include <gdk/gdkx.h>
#endif
#ifdef GDK_WINDOWING_WAYLAND
#include <gdk/gdkwayland.h>
#endif

#include "flutter/generated_plugin_registrant.h"
#include "pointer_warp.h"

// The channel over which the command lines of later launches reach Dart:
// see MPSystemOpenFilesAux and docs/plans/2026-12-13-file-associations.md,
// decisions 13 and 20.
static const char kOpenFilesChannel[] = "org.mapiah.mapiah/open_files";
static const char kTakePendingCommandLinesMethod[] = "takePendingCommandLines";
static const char kOpenCommandLineMethod[] = "openCommandLine";
static const char kCwdKey[] = "cwd";
static const char kArgumentsKey[] = "arguments";

// What Dart tells the desktop: see MPDesktopAux.
static const char kDesktopChannel[] = "org.mapiah.mapiah/desktop";
static const char kAddRecentFileMethod[] = "addRecentFile";
static const char kMovePointerMethod[] = "movePointer";
static const char kPointerXKey[] = "x";
static const char kPointerYKey[] = "y";

struct _MyApplication {
  GtkApplication parent_instance;
  char** dart_entrypoint_arguments;

  // Whether this Mapiah takes part in the handover of files (decision 20).
  gboolean unique;

  // The main window, once created.
  GtkWindow* window;

  FlMethodChannel* open_files_channel;
  FlMethodChannel* desktop_channel;

  // Whether Dart took the pending command lines: from then on new ones go
  // to it at once.
  gboolean is_dart_ready;

  // Command lines that arrived before Dart asked for them: a list of maps.
  FlValue* pending_command_lines;
};

G_DEFINE_TYPE(MyApplication, my_application, GTK_TYPE_APPLICATION)

#ifdef MAPIAH_MULTI_WINDOW
// The Multiwindow build shows the implicit window only when Flutter draws
// into it. Through runWidget it never does, since every window comes from
// Dart; under X11 the build runs through runApp, which draws into it.
static void first_frame_cb(MyApplication* self, FlView* view) {
  gtk_widget_show(gtk_widget_get_toplevel(GTK_WIDGET(view)));
}
#endif

// Whether Mapiah only writes its help or its version in the terminal.
static gboolean asks_for_information(gchar** arguments) {
  const gchar* const* list = const_cast<const gchar* const*>(arguments);

  return (list != nullptr) && (g_strv_contains(list, "--help") ||
                               g_strv_contains(list, "-h") ||
                               g_strv_contains(list, "--version"));
}

// Discards what is written to stderr from now on.
static void silence_stderr() {
  const int null_device = open("/dev/null", O_WRONLY | O_CLOEXEC);

  if (null_device >= 0) {
    dup2(null_device, STDERR_FILENO);
    close(null_device);
  }
}

// The sizes of the window icons installed in data/icons, next to the
// executable (see linux/CMakeLists.txt).
static const int kWindowIconSizes[] = {16, 32, 48, 64, 128, 256};

// Sets the window icon (_NET_WM_ICON) in several sizes, so each window
// manager picks the size it draws. Without it, xfwm4 looks the icon up by
// the window class and draws it too large, cut by its title bar. Falls back
// to the icon theme's icon when the files aren't found.
static void set_window_icon(GtkWindow* window) {
  g_autofree gchar* executable = g_file_read_link("/proc/self/exe", nullptr);
  GList* icons = nullptr;

  if (executable != nullptr) {
    g_autofree gchar* executable_dir = g_path_get_dirname(executable);
    for (int size : kWindowIconSizes) {
      g_autofree gchar* name = g_strdup_printf("m-%dx%d.png", size, size);
      g_autofree gchar* path =
          g_build_filename(executable_dir, "data", "icons", name, nullptr);
      GdkPixbuf* icon = gdk_pixbuf_new_from_file(path, nullptr);
      if (icon != nullptr) {
        icons = g_list_append(icons, icon);
      }
    }
  }

  if (icons != nullptr) {
    gtk_window_set_icon_list(window, icons);
    g_list_free_full(icons, g_object_unref);
  } else {
    gtk_window_set_icon_name(window, APPLICATION_ID);
  }
}

static void open_files_method_call_cb(FlMethodChannel* channel,
                                      FlMethodCall* method_call,
                                      gpointer user_data) {
  MyApplication* self = MY_APPLICATION(user_data);
  g_autoptr(FlMethodResponse) response = nullptr;

  if (strcmp(fl_method_call_get_name(method_call),
             kTakePendingCommandLinesMethod) == 0) {
    response = FL_METHOD_RESPONSE(
        fl_method_success_response_new(self->pending_command_lines));
    fl_value_unref(self->pending_command_lines);
    self->pending_command_lines = fl_value_new_list();
    self->is_dart_ready = TRUE;
  } else {
    response = FL_METHOD_RESPONSE(fl_method_not_implemented_response_new());
  }

  g_autoptr(GError) error = nullptr;
  if (!fl_method_call_respond(method_call, response, &error)) {
    g_warning("Failed to answer %s: %s", fl_method_call_get_name(method_call),
              error->message);
  }
}

// Adds a file to the desktop's recent files. The command that opens it again
// is this executable, or the AppImage it runs from, whose own path only
// exists while it runs.
static void add_recent_file(const gchar* path) {
  g_autofree gchar* uri = g_filename_to_uri(path, nullptr, nullptr);
  if (uri == nullptr) {
    return;
  }

  const gchar* appimage = g_getenv("APPIMAGE");
  g_autofree gchar* executable =
      (appimage != nullptr) ? g_strdup(appimage)
                            : g_file_read_link("/proc/self/exe", nullptr);
  if (executable == nullptr) {
    return;
  }

  g_autofree gchar* quoted_executable = g_shell_quote(executable);
  g_autofree gchar* command = g_strdup_printf("%s %%f", quoted_executable);
  g_autofree gchar* content_type =
      g_content_type_guess(path, nullptr, 0, nullptr);
  g_autofree gchar* mime_type = g_content_type_get_mime_type(content_type);
  gchar application_name[] = "Mapiah";
  gchar default_mime_type[] = "text/plain";
  GtkRecentData data = {};

  data.mime_type = (mime_type != nullptr) ? mime_type : default_mime_type;
  data.app_name = application_name;
  data.app_exec = command;
  gtk_recent_manager_add_full(gtk_recent_manager_get_default(), uri, &data);
}

// Moves the mouse pointer to the position in |arguments|, in the coordinates
// of the Flutter view of |window|.
static void move_pointer(GtkWindow* window, FlValue* arguments) {
  FlValue* x = fl_value_lookup_string(arguments, kPointerXKey);
  FlValue* y = fl_value_lookup_string(arguments, kPointerYKey);
  GtkWidget* view =
      (window != nullptr) ? gtk_bin_get_child(GTK_BIN(window)) : nullptr;

  if ((view == nullptr) || (x == nullptr) || (y == nullptr) ||
      (fl_value_get_type(x) != FL_VALUE_TYPE_FLOAT) ||
      (fl_value_get_type(y) != FL_VALUE_TYPE_FLOAT)) {
    return;
  }

  pointer_warp_to(view, fl_value_get_float(x), fl_value_get_float(y));
}

static void desktop_method_call_cb(FlMethodChannel* channel,
                                   FlMethodCall* method_call,
                                   gpointer user_data) {
  FlValue* arguments = fl_method_call_get_args(method_call);
  g_autoptr(FlMethodResponse) response = nullptr;

  if ((strcmp(fl_method_call_get_name(method_call), kAddRecentFileMethod) ==
       0) &&
      (fl_value_get_type(arguments) == FL_VALUE_TYPE_STRING)) {
    add_recent_file(fl_value_get_string(arguments));
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
  } else if ((strcmp(fl_method_call_get_name(method_call),
                     kMovePointerMethod) == 0) &&
             (fl_value_get_type(arguments) == FL_VALUE_TYPE_MAP)) {
    move_pointer(MY_APPLICATION(user_data)->window, arguments);
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
  } else {
    response = FL_METHOD_RESPONSE(fl_method_not_implemented_response_new());
  }

  g_autoptr(GError) error = nullptr;
  if (!fl_method_call_respond(method_call, response, &error)) {
    g_warning("Failed to answer %s: %s", fl_method_call_get_name(method_call),
              error->message);
  }
}

// Implements GApplication::activate.
static void my_application_activate(GApplication* application) {
  MyApplication* self = MY_APPLICATION(application);

  if (self->window != nullptr) {
    gtk_window_present(self->window);
    return;
  }

  // Flutter and GTK write messages of their own while they start, which would
  // mix with the help or the version, written to stdout. GTK has already
  // connected to the display here, so a failure to do so is still shown.
  const gboolean is_information_launch =
      asks_for_information(self->dart_entrypoint_arguments);

  if (is_information_launch) {
    silence_stderr();
  }

  GtkWindow* window =
      GTK_WINDOW(gtk_application_window_new(GTK_APPLICATION(application)));

  // Use a header bar when running in GNOME as this is the common style used
  // by applications and is the setup most users will be using (e.g. Ubuntu
  // desktop).
  // Anywhere else, use a traditional title bar drawn by the window manager or
  // compositor, which shows the window's icon, as the other applications
  // there do: on X, in case the window manager does more exotic layout, e.g.
  // tiling; on Wayland, such as KDE Plasma's, whose title bar takes the icon
  // from the application's desktop file (a GTK header bar shows none).
  gboolean use_header_bar = TRUE;
  GdkScreen* screen = gtk_window_get_screen(window);
#ifdef GDK_WINDOWING_X11
  if (GDK_IS_X11_SCREEN(screen)) {
    const gchar* wm_name = gdk_x11_screen_get_window_manager_name(screen);
    if (g_strcmp0(wm_name, "GNOME Shell") != 0) {
      use_header_bar = FALSE;
    }
  }
#endif
#ifdef GDK_WINDOWING_WAYLAND
  if (GDK_IS_WAYLAND_DISPLAY(gdk_screen_get_display(screen))) {
    const gchar* desktop = g_getenv("XDG_CURRENT_DESKTOP");
    if ((desktop == nullptr) || (strstr(desktop, "GNOME") == nullptr)) {
      use_header_bar = FALSE;
    }
  }
#endif
  if (use_header_bar) {
    GtkHeaderBar* header_bar = GTK_HEADER_BAR(gtk_header_bar_new());
    gtk_widget_show(GTK_WIDGET(header_bar));
    gtk_header_bar_set_title(header_bar, "Mapiah");
    gtk_header_bar_set_show_close_button(header_bar, TRUE);
    gtk_window_set_titlebar(window, GTK_WIDGET(header_bar));
  } else {
    gtk_window_set_title(window, "Mapiah");
  }

  set_window_icon(window);
  gtk_window_set_default_size(window, 1280, 720);

  g_autoptr(FlDartProject) project = fl_dart_project_new();
  fl_dart_project_set_dart_entrypoint_arguments(project, self->dart_entrypoint_arguments);

  FlView* view = fl_view_new(project);
  gtk_widget_show(GTK_WIDGET(view));
  gtk_container_add(GTK_CONTAINER(window), GTK_WIDGET(view));
#ifdef MAPIAH_MULTI_WINDOW
  g_signal_connect_swapped(view, "first-frame", G_CALLBACK(first_frame_cb),
                           self);
  gtk_widget_realize(GTK_WIDGET(view));
#else
  // --help and --version need Dart to run, but no window.
  if (is_information_launch) {
    gtk_widget_realize(GTK_WIDGET(view));
  } else {
    gtk_widget_show(GTK_WIDGET(window));
  }
#endif

  fl_register_plugins(FL_PLUGIN_REGISTRY(view));

  self->window = window;

  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  self->open_files_channel = fl_method_channel_new(
      fl_engine_get_binary_messenger(fl_view_get_engine(view)),
      kOpenFilesChannel, FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(
      self->open_files_channel, open_files_method_call_cb, self, nullptr);
  self->desktop_channel = fl_method_channel_new(
      fl_engine_get_binary_messenger(fl_view_get_engine(view)),
      kDesktopChannel, FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(
      self->desktop_channel, desktop_method_call_cb, self, nullptr);

  pointer_warp_init(gtk_widget_get_display(GTK_WIDGET(window)));

  gtk_widget_grab_focus(GTK_WIDGET(view));
}

// Implements GApplication::command_line, for a Mapiah that takes part in the
// handover of files (decision 20). The first command line is this Mapiah's
// own: it starts Mapiah with it. Later ones come from later launches, which
// exit after sending them: they go to Dart, or wait until Dart asks for
// them, and the window comes to the front. GtkApplication has already taken
// the launcher's startup notification ID or activation token, which
// gtk_window_present uses (decision 19).
static int my_application_command_line(GApplication* application,
                                       GApplicationCommandLine* command_line) {
  MyApplication* self = MY_APPLICATION(application);
  gint argc = 0;
  g_auto(GStrv) arguments =
      g_application_command_line_get_arguments(command_line, &argc);
  // Strip out the first argument as it is the binary name.
  char** mapiah_arguments = (argc > 0) ? (arguments + 1) : arguments;

  if (self->window == nullptr) {
    g_clear_pointer(&self->dart_entrypoint_arguments, g_strfreev);
    self->dart_entrypoint_arguments = g_strdupv(mapiah_arguments);
    g_application_activate(application);

    return 0;
  }

  const gchar* cwd = g_application_command_line_get_cwd(command_line);
  g_autoptr(FlValue) received = fl_value_new_map();
  FlValue* received_arguments = fl_value_new_list();

  for (char** argument = mapiah_arguments; *argument != nullptr; argument++) {
    fl_value_append_take(received_arguments, fl_value_new_string(*argument));
  }

  fl_value_set_string_take(received, kCwdKey,
                           fl_value_new_string((cwd != nullptr) ? cwd : ""));
  fl_value_set_string_take(received, kArgumentsKey, received_arguments);

  if (self->is_dart_ready) {
    fl_method_channel_invoke_method(self->open_files_channel,
                                    kOpenCommandLineMethod, received, nullptr,
                                    nullptr, nullptr);
  } else {
    fl_value_append(self->pending_command_lines, received);
  }

  gtk_window_present(self->window);

  return 0;
}

// Implements GApplication::local_command_line.
static gboolean my_application_local_command_line(GApplication* application, gchar*** arguments, int* exit_status) {
  MyApplication* self = MY_APPLICATION(application);

  // GApplication registers this Mapiah and, when another one is running,
  // sends it the command line; otherwise my_application_command_line gets
  // it (decision 20).
  if (self->unique) {
    return G_APPLICATION_CLASS(my_application_parent_class)
        ->local_command_line(application, arguments, exit_status);
  }

  // Strip out the first argument as it is the binary name.
  self->dart_entrypoint_arguments = g_strdupv(*arguments + 1);

  g_autoptr(GError) error = nullptr;
  if (!g_application_register(application, nullptr, &error)) {
     g_warning("Failed to register: %s", error->message);
     *exit_status = 1;
     return TRUE;
  }

  g_application_activate(application);
  *exit_status = 0;

  return TRUE;
}

// Implements GApplication::add_platform_data, in a launch that sends its
// command line to the running Mapiah. GTK 3 passes on the X11 startup
// notification ID, DESKTOP_STARTUP_ID, which the running Mapiah's
// gtk_window_present uses, but not Wayland's XDG_ACTIVATION_TOKEN. Launchers
// built on GLib set both to the same token; for those that set only the
// Wayland one, it goes as the startup notification ID (decision 19).
static void my_application_add_platform_data(GApplication* application,
                                             GVariantBuilder* builder) {
  G_APPLICATION_CLASS(my_application_parent_class)
      ->add_platform_data(application, builder);

  const gchar* startup_id = g_getenv("DESKTOP_STARTUP_ID");
  const gchar* activation_token = g_getenv("XDG_ACTIVATION_TOKEN");

  if (((startup_id == nullptr) || (*startup_id == '\0')) &&
      (activation_token != nullptr) && (*activation_token != '\0')) {
    g_variant_builder_add(builder, "{sv}", "desktop-startup-id",
                          g_variant_new_string(activation_token));
  }
}

// Implements GObject::dispose.
static void my_application_dispose(GObject* object) {
  MyApplication* self = MY_APPLICATION(object);
  g_clear_pointer(&self->dart_entrypoint_arguments, g_strfreev);
  g_clear_object(&self->open_files_channel);
  g_clear_object(&self->desktop_channel);
  g_clear_pointer(&self->pending_command_lines, fl_value_unref);
  G_OBJECT_CLASS(my_application_parent_class)->dispose(object);
}

static void my_application_class_init(MyApplicationClass* klass) {
  G_APPLICATION_CLASS(klass)->activate = my_application_activate;
  G_APPLICATION_CLASS(klass)->local_command_line = my_application_local_command_line;
  G_APPLICATION_CLASS(klass)->command_line = my_application_command_line;
  G_APPLICATION_CLASS(klass)->add_platform_data =
      my_application_add_platform_data;
  G_OBJECT_CLASS(klass)->dispose = my_application_dispose;
}

static void my_application_init(MyApplication* self) {
  self->pending_command_lines = fl_value_new_list();
}

#ifdef MAPIAH_MULTI_WINDOW
// Whether this Mapiah came in a deb, an rpm, a tar.xz or the AUR package: they say so
// in the file data/package (see packaging/linux/native/build_packages.sh).
static gboolean is_native_package() {
  g_autofree gchar* executable = g_file_read_link("/proc/self/exe", nullptr);
  if (executable == nullptr) {
    return FALSE;
  }
  g_autofree gchar* executable_dir = g_path_get_dirname(executable);
  g_autofree gchar* marker =
      g_build_filename(executable_dir, "data", "package", nullptr);
  return g_file_test(marker, G_FILE_TEST_IS_REGULAR);
}
#endif

// The name of the .desktop file of this Mapiah, without its extension. A
// Flatpak's is named after the Flatpak's ID. Installed from a deb, an rpm or
// the AUR, the Mapiah Multiwindow build has one of its own, next to Mapiah's.
static const gchar* get_desktop_file_id() {
  const gchar* flatpak_id = g_getenv("FLATPAK_ID");
  if (flatpak_id != nullptr) {
    return flatpak_id;
  }
#ifdef MAPIAH_MULTI_WINDOW
  if (is_native_package()) {
    return APPLICATION_ID "_multiwindow";
  }
#endif
  return APPLICATION_ID;
}

MyApplication* my_application_new(gboolean unique) {
  // Set the program name to the name of the .desktop file, which helps various
  // systems like GTK and desktop environments map this running application to
  // it. This ensures better integration by allowing the application to be
  // recognized beyond its binary name.
  g_set_prgname(get_desktop_file_id());

  MyApplication* self = MY_APPLICATION(g_object_new(
      my_application_get_type(), "application-id", APPLICATION_ID, "flags",
      unique ? G_APPLICATION_HANDLES_COMMAND_LINE : G_APPLICATION_NON_UNIQUE,
      nullptr));
  self->unique = unique;

  return self;
}
