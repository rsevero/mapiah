import Cocoa
import FlutterMacOS

@main
class AppDelegate: FlutterAppDelegate {
  /// Files Finder asks Mapiah to open reach Dart over this channel; see
  /// `MPSystemOpenFilesAux` and docs/plans/2026-12-13-file-associations.md,
  /// decision 8.
  private static let openFilesChannelName = "org.mapiah.mapiah/open_files"
  private static let takePendingFilesMethod = "takePendingFiles"
  private static let openFilesMethod = "openFiles"

  private var openFilesChannel: FlutterMethodChannel?

  /// Files that arrived before Dart asked for them.
  private var pendingFiles: [String] = []

  /// Whether Dart took the pending files: from then on new files go to it
  /// at once.
  private var isDartReady = false

  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return true
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }

  /// Called by `MainFlutterWindow` once the Flutter engine exists.
  func registerOpenFilesChannel(binaryMessenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: AppDelegate.openFilesChannelName,
      binaryMessenger: binaryMessenger
    )

    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else {
        result([String]())
        return
      }

      if call.method == AppDelegate.takePendingFilesMethod {
        let files = self.pendingFiles

        self.pendingFiles = []
        self.isDartReady = true
        result(files)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }

    openFilesChannel = channel
  }

  /// Finder sends the files to open here, both at launch and while Mapiah
  /// runs, instead of passing them as command line arguments. Mapiah
  /// registers no URL scheme, so only file URLs are handled.
  override func application(_ application: NSApplication, open urls: [URL]) {
    let paths = urls.filter { $0.isFileURL }.map { $0.path }

    if paths.isEmpty {
      return
    }

    if isDartReady, let channel = openFilesChannel {
      channel.invokeMethod(AppDelegate.openFilesMethod, arguments: paths)
    } else {
      pendingFiles.append(contentsOf: paths)
    }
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
    registerOpenFilesChannel(binaryMessenger: flutterEngine.binaryMessenger)
    flutterEngine.run(withEntrypoint: nil)
  }
#endif
}
