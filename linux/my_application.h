#ifndef FLUTTER_MY_APPLICATION_H_
#define FLUTTER_MY_APPLICATION_H_

#include <gtk/gtk.h>

G_DECLARE_FINAL_TYPE(MyApplication, my_application, MY, APPLICATION,
                     GtkApplication)

/**
 * my_application_new:
 *
 * @unique: whether this Mapiah takes part in the handover of files to the
 * running Mapiah (docs/plans/2026-12-13-file-associations.md, decision 20):
 * the first such launch receives the command lines of the later ones, which
 * send them and exit. When %FALSE, it runs on its own.
 *
 * Creates a new Flutter-based application.
 *
 * Returns: a new #MyApplication.
 */
MyApplication* my_application_new(gboolean unique);

#endif  // FLUTTER_MY_APPLICATION_H_
