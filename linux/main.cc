#include <string.h>

#include "my_application.h"

// See docs/plans/2026-12-13-file-associations.md, decisions 16 to 20.
// Only release builds read it: elsewhere it would be unused, which -Wall
// -Werror turns into an error.
#ifdef MAPIAH_SINGLE_INSTANCE
static gboolean has_argument(int argc, char** argv, const char* argument) {
  for (int i = 1; i < argc; i++) {
    if (strcmp(argv[i], argument) == 0) {
      return TRUE;
    }
  }

  return FALSE;
}

// Whether an argument is the IDE bridge option, `--ide_bridge host:port` or
// `--ide_bridge=host:port`. The link belongs to the Mapiah the IDE started,
// so such a launch always runs on its own, as with `--new_instance`:
// handing it to the running Mapiah would leave the IDE without a link. See
// docs/ide_bridge_protocol.md, section 1.
static gboolean has_ide_bridge_argument(int argc, char** argv) {
  const char* option = "--ide_bridge";
  const size_t option_length = strlen(option);

  for (int i = 1; i < argc; i++) {
    if ((strncmp(argv[i], option, option_length) == 0) &&
        ((argv[i][option_length] == '\0') ||
         (argv[i][option_length] == '='))) {
      return TRUE;
    }
  }

  return FALSE;
}
#endif

// Whether a Mapiah that receives files already runs: whether the session
// bus has an owner for its application ID.
static gboolean is_receiving_mapiah_running() {
  g_autoptr(GDBusConnection) bus =
      g_bus_get_sync(G_BUS_TYPE_SESSION, nullptr, nullptr);

  if (bus == nullptr) {
    return FALSE;
  }

  g_autoptr(GVariant) reply = g_dbus_connection_call_sync(
      bus, "org.freedesktop.DBus", "/org/freedesktop/DBus",
      "org.freedesktop.DBus", "NameHasOwner",
      g_variant_new("(s)", APPLICATION_ID), G_VARIANT_TYPE("(b)"),
      G_DBUS_CALL_FLAGS_NONE, -1, nullptr, nullptr);
  gboolean has_owner = FALSE;

  if (reply != nullptr) {
    g_variant_get(reply, "(b)", &has_owner);
  }

  return has_owner;
}

int main(int argc, char** argv) {
#ifdef MAPIAH_SINGLE_INSTANCE
  // --help and --version write to the terminal of this launch.
  gboolean unique = !has_argument(argc, argv, "--new_instance") &&
                    !has_argument(argc, argv, "--help") &&
                    !has_argument(argc, argv, "-h") &&
                    !has_argument(argc, argv, "--version") &&
                    !has_ide_bridge_argument(argc, argv);
#else
  gboolean unique = FALSE;
#endif

  // A launch without arguments becomes the receiving Mapiah when none runs,
  // but never sends anything to another one: it runs on its own instead
  // (decision 18).
  if (unique && (argc <= 1) && is_receiving_mapiah_running()) {
    unique = FALSE;
  }

  g_autoptr(MyApplication) app = my_application_new(unique);

  return g_application_run(G_APPLICATION(app), argc, argv);
}
