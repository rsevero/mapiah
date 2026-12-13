import Cocoa
import FlutterMacOS

@main
class AppDelegate: FlutterAppDelegate {
  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return true
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }

#if MAPIAH_MULTI_WINDOW
  // The Mapiah Multiwindow build: its main menu nib has no window, so no
  // FlutterViewController exists. A headless engine runs, and Dart creates
  // every window through Flutter's multi-window API. Plugins register on the
  // engine. See
  // docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md.
  var engine: FlutterEngine?

  override func applicationDidFinishLaunching(_ notification: Notification) {
    let flutterEngine = FlutterEngine(name: "project", project: nil)
    engine = flutterEngine
    RegisterGeneratedPlugins(registry: flutterEngine)
    flutterEngine.run(withEntrypoint: nil)
  }
#endif
}
