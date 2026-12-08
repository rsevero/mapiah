import Cocoa
import FlutterMacOS

// SPIKE: phase 2 of docs/plans/2026-12-07-detachable-tabs.md. As in the
// SDK's multiple_windows example, no window comes from MainMenu.xib: a
// headless engine runs, and Dart creates every window through
// WindowController. Plugins register on the engine, since there is no
// FlutterViewController to register them on.
@main
class AppDelegate: FlutterAppDelegate {
  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return true
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }

  var engine: FlutterEngine?

  override func applicationDidFinishLaunching(_ notification: Notification) {
    let flutterEngine = FlutterEngine(name: "project", project: nil)
    engine = flutterEngine
    RegisterGeneratedPlugins(registry: flutterEngine)
    flutterEngine.run(withEntrypoint: nil)
  }
}
