import Cocoa
import FlutterMacOS

/// The menu bar. Its items show all the keys of their commands, but those
/// without ⌘, ⌃ or ⌥, such as R, belong to the drawing area: from here they
/// would act wherever the focus is, as in the project tree. The function keys
/// still act.
class MapiahMainMenu: NSMenu {
  override func performKeyEquivalent(with event: NSEvent) -> Bool {
    let hasModifier = !event.modifierFlags
      .intersection([.command, .control, .option]).isEmpty

    guard hasModifier || MapiahMainMenu.isFunctionKey(event) else {
      return false
    }

    return super.performKeyEquivalent(with: event)
  }

  private static func isFunctionKey(_ event: NSEvent) -> Bool {
    guard let key = event.charactersIgnoringModifiers?.unicodeScalars.first else {
      return false
    }

    return (NSF1FunctionKey...NSF12FunctionKey).contains(Int(key.value))
  }
}

@main
class AppDelegate: FlutterAppDelegate {
  /// Files Finder asks Mapiah to open reach Dart over this channel; see
  /// `MPSystemOpenFilesAux` and docs/plans/2026-12-13-file-associations.md,
  /// decision 8.
  private static let openFilesChannelName = "org.mapiah.mapiah/open_files"
  private static let takePendingFilesMethod = "takePendingFiles"
  private static let openFilesMethod = "openFiles"

  private var openFilesChannel: FlutterMethodChannel?
  private var desktopChannel: FlutterMethodChannel?

  /// Files that arrived before Dart asked for them.
  private var pendingFiles: [String] = []

  /// Whether Dart took the pending files: from then on new files go to it
  /// at once.
  private var isDartReady = false

  /// Replaces the `main` that AppKit gives the delegate, which loads the main
  /// menu nib, and with it Mapiah's window.
  static func main() {
    if asksForInformation {
      runWithoutWindow()
    } else {
      _ = NSApplicationMain(CommandLine.argc, CommandLine.unsafeArgv)
    }
  }

  /// Whether Mapiah only writes its help or its version in the terminal.
  private static var asksForInformation: Bool {
    return CommandLine.arguments.dropFirst().contains {
      ["--help", "-h", "--version"].contains($0)
    }
  }

  /// --help and --version need Dart to run, but no window, menu bar or Dock
  /// icon. Dart quits Mapiah once it has written them.
  private static func runWithoutWindow() {
    silenceStderr()

    let application = NSApplication.shared
    application.setActivationPolicy(.prohibited)

    let flutterEngine = FlutterEngine(name: "information", project: nil)
    RegisterGeneratedPlugins(registry: flutterEngine)

    guard flutterEngine.run(withEntrypoint: nil) else {
      exit(EXIT_FAILURE)
    }

    withExtendedLifetime(flutterEngine) {
      application.run()
    }
  }

  /// Discards what is written to stderr from now on: Flutter and macOS write
  /// messages of their own while they start, which would mix with the help or
  /// the version, written to stdout.
  private static func silenceStderr() {
    let nullDevice = open("/dev/null", O_WRONLY | O_CLOEXEC)

    if nullDevice >= 0 {
      dup2(nullDevice, STDERR_FILENO)
      close(nullDevice)
    }
  }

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
    registerDesktopChannel(binaryMessenger: binaryMessenger)
  }

  /// What Dart tells macOS about its files: see `MPDesktopAux`.
  private func registerDesktopChannel(binaryMessenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "org.mapiah.mapiah/desktop",
      binaryMessenger: binaryMessenger
    )

    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "addRecentFile":
        if let path = call.arguments as? String {
          NSDocumentController.shared.noteNewRecentDocumentURL(URL(fileURLWithPath: path))
        }
        result(nil)
      case "setDocumentEdited":
        let arguments = call.arguments as? [String: Any] ?? [:]
        let isEdited = (arguments["isEdited"] as? NSNumber)?.boolValue ?? false
        // Without an address, the only window of the regular build. A window
        // already closed is no error.
        let window =
          AppDelegate.window(arguments["window"])
          ?? NSApp.windows.first { $0 is MainFlutterWindow }

        window?.isDocumentEdited = isEdited
        result(nil)
      case "performSystemMenuAction":
        AppDelegate.performSystemMenuAction(call.arguments as? String)
        result(nil)
      case "setMenuRoles":
        AppDelegate.setMenuRoles(call.arguments as? [String: Any] ?? [:])
        result(nil)
      case "movePointer":
        AppDelegate.movePointer(call.arguments as? [String: Any] ?? [:])
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    desktopChannel = channel
  }

  // Moves the mouse pointer to a position of the regular build's window, from
  // the top left corner of its content.
  private static func movePointer(_ arguments: [String: Any]) {
    guard let x = (arguments["x"] as? NSNumber)?.doubleValue,
      let y = (arguments["y"] as? NSNumber)?.doubleValue,
      let window = NSApp.windows.first(where: { $0 is MainFlutterWindow }),
      let controller = window.contentViewController as? FlutterViewController,
      let primaryScreen = NSScreen.screens.first
    else {
      return
    }

    let view = controller.view
    let viewPoint = NSPoint(
      x: CGFloat(x),
      y: view.isFlipped ? CGFloat(y) : view.bounds.height - CGFloat(y)
    )
    let windowPoint = view.convert(viewPoint, to: nil)
    let screenPoint = window.convertPoint(toScreen: windowPoint)

    // Core Graphics measures from the top of the primary screen.
    CGWarpMouseCursorPosition(
      CGPoint(x: screenPoint.x, y: primaryScreen.frame.maxY - screenPoint.y)
    )
    // Without it, macOS ignores the mouse for a moment after the move.
    CGAssociateMouseAndMouseCursorPosition(1)

    // macOS doesn't tell the program of this move, so Flutter would only know
    // of it with the next one.
    if let event = NSEvent.mouseEvent(
      with: .mouseMoved,
      location: windowPoint,
      modifierFlags: NSEvent.modifierFlags,
      timestamp: ProcessInfo.processInfo.systemUptime,
      windowNumber: window.windowNumber,
      context: nil,
      eventNumber: 0,
      clickCount: 0,
      pressure: 0
    ) {
      controller.mouseMoved(with: event)
    }
  }

  // The items of the menu bar that macOS does itself. The names are those of
  // `MPSystemMenuAction`.
  private static func performSystemMenuAction(_ action: String?) {
    switch action {
    case "bringAllToFront":
      NSApp.arrangeInFront(nil)
    case "hide":
      NSApp.hide(nil)
    case "hideOthers":
      NSApp.hideOtherApplications(nil)
    case "minimize":
      NSApp.keyWindow?.performMiniaturize(nil)
    case "showAll":
      NSApp.unhideAllApplications(nil)
    case "toggleFullScreen":
      NSApp.keyWindow?.toggleFullScreen(nil)
    case "zoom":
      NSApp.keyWindow?.performZoom(nil)
    default:
      break
    }
  }

  // Flutter makes the menu bar, but doesn't tell macOS which menu gets the
  // list of windows and which one the search field.
  private static func setMenuRoles(_ arguments: [String: Any]) {
    useMapiahMainMenu()

    func menu(_ key: String) -> NSMenu? {
      guard let index = (arguments[key] as? NSNumber)?.intValue,
        let items = NSApp.mainMenu?.items, items.indices.contains(index)
      else {
        return nil
      }

      return items[index].submenu
    }

    NSApp.windowsMenu = menu("windowMenu")
    NSApp.helpMenu = menu("helpMenu")

    // The menu is a new one, without the windows already open.
    for window in NSApp.windows
    where window.isVisible && window.canBecomeMain && !window.isExcludedFromWindowsMenu {
      NSApp.addWindowsItem(window, title: window.title, filename: false)
    }
  }

  // Moves the menus Flutter has just made to a `MapiahMainMenu`. Flutter makes
  // a new menu bar each time and doesn't look at the old one again.
  private static func useMapiahMainMenu() {
    guard let flutterMenu = NSApp.mainMenu, !(flutterMenu is MapiahMainMenu) else {
      return
    }

    let items = flutterMenu.items
    let mainMenu = MapiahMainMenu(title: flutterMenu.title)

    // An item can't be in two menus.
    flutterMenu.removeAllItems()

    for item in items {
      mainMenu.addItem(item)
    }

    NSApp.mainMenu = mainMenu
  }

  // The app's window at an address, only compared, never followed.
  private static func window(_ address: Any?) -> NSWindow? {
    guard let address = (address as? NSNumber)?.intValue else {
      return nil
    }

    return NSApp.windows.first {
      Int(bitPattern: Unmanaged.passUnretained($0).toOpaque()) == address
    }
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
    registerPanelWindowsChannel(binaryMessenger: flutterEngine.binaryMessenger)
    flutterEngine.run(withEntrypoint: nil)
  }

  // Places the windows of the popped-out overlay windows, which Flutter's
  // multi-window API can't do on macOS: see `MPMacOSPanelPlacer`.
  private var panelWindowsChannel: FlutterMethodChannel?

  // The mouse and the window's origin, on the screen, when the user started
  // dragging a window by its own title.
  private var panelMoveStart: (mouse: NSPoint, origin: NSPoint)?

  private func registerPanelWindowsChannel(binaryMessenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "org.mapiah.mapiah/panel_windows",
      binaryMessenger: binaryMessenger
    )

    channel.setMethodCallHandler { [unowned self] call, result in
      let arguments = call.arguments as? [String: Any] ?? [:]

      if call.method == "hideApplication" {
        NSApp.hide(nil)
        result(nil)
        return
      }

      // A window already closed is no error.
      guard let panel = AppDelegate.window(arguments["panel"]) else {
        result(nil)
        return
      }

      let parent = AppDelegate.window(arguments["parent"])
      let position = NSPoint(
        x: AppDelegate.number(arguments["x"]),
        y: AppDelegate.number(arguments["y"])
      )

      switch call.method {
      case "placePanel":
        if let parent = parent {
          AppDelegate.place(panel, at: position, of: parent, isCentered: false)
          AppDelegate.attachWhenShown(panel, to: parent)
        }
        result(nil)
      case "takeTitleBarOff":
        AppDelegate.takeTitleBarOff(panel)
        result(nil)
      case "startMovingPanel":
        self.panelMoveStart = (mouse: NSEvent.mouseLocation, origin: panel.frame.origin)
        result(nil)
      case "movePanel":
        if let start = self.panelMoveStart {
          let mouse = NSEvent.mouseLocation

          panel.setFrameOrigin(
            NSPoint(
              x: start.origin.x + mouse.x - start.mouse.x,
              y: start.origin.y + mouse.y - start.mouse.y
            )
          )
        }
        result(nil)
      case "hideSubPanel":
        panel.alphaValue = 0
        panel.styleMask.remove(.resizable)
        AppDelegate.takeTitleBarOff(panel)
        result(nil)
      case "fitSubPanel":
        let size = NSSize(
          width: AppDelegate.number(arguments["width"]),
          height: AppDelegate.number(arguments["height"])
        )

        AppDelegate.fit(panel, to: size, at: position, of: parent)
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    panelWindowsChannel = channel
  }

  private static func number(_ value: Any?) -> CGFloat {
    return CGFloat((value as? NSNumber)?.doubleValue ?? 0)
  }

  // Puts the content's top left corner, or its left edge's middle when
  // `isCentered`, at `position` of `parent`'s content, measured from its top,
  // and keeps the window on the screen.
  private static func place(
    _ panel: NSWindow, at position: NSPoint, of parent: NSWindow, isCentered: Bool
  ) {
    let parentContent = parent.contentRect(forFrameRect: parent.frame)
    var content = panel.contentRect(forFrameRect: panel.frame)

    content.origin.x = parentContent.minX + position.x
    content.origin.y =
      parentContent.maxY - position.y - (isCentered ? content.height / 2 : content.height)

    var frame = panel.frameRect(forContentRect: content)

    if let screen = (parent.screen ?? NSScreen.main)?.visibleFrame {
      frame.origin.x = max(screen.minX, min(frame.minX, screen.maxX - frame.width))
      // The title bar wins when the window is taller than the screen.
      frame.origin.y = min(max(screen.minY, frame.minY), screen.maxY - frame.height)
    }

    panel.setFrameOrigin(frame.origin)
  }

  // Keeps `panel` above `parent`, which it then moves, minimizes and goes full
  // screen with. Attaching a window shows it, so it waits for Flutter to show
  // it, with its first frame, which gives it the keyboard.
  private static func attachWhenShown(_ panel: NSWindow, to parent: NSWindow) {
    var observer: NSObjectProtocol?

    observer = NotificationCenter.default.addObserver(
      forName: NSWindow.didBecomeKeyNotification, object: panel, queue: nil
    ) { [weak panel, weak parent] _ in
      if let shownObserver = observer {
        NotificationCenter.default.removeObserver(shownObserver)
        observer = nil
      }

      if let panel = panel, let parent = parent, panel.parent == nil {
        parent.addChildWindow(panel, ordered: .above)
      }
    }
  }

  // Hides the title bar, with the content over its place, and keeps the
  // content's size. The window stays a titled one, as macOS doesn't give the
  // keyboard, which the option values are typed with, to one that isn't.
  private static func takeTitleBarOff(_ panel: NSWindow) {
    let content = panel.contentRect(forFrameRect: panel.frame)
    let firstResponder = panel.firstResponder

    panel.styleMask.insert(.fullSizeContentView)
    panel.titlebarAppearsTransparent = true
    panel.titleVisibility = .hidden

    let buttons: [NSWindow.ButtonType] = [.closeButton, .miniaturizeButton, .zoomButton]

    for button in buttons {
      panel.standardWindowButton(button)?.isHidden = true
    }

    // The hidden title bar would still take the mouse from the content: a drag
    // moves the window and a double click zooms it. `movePanel` moves it.
    panel.isMovable = false
    panel.standardWindowButton(.closeButton)?.superview?.superview?.isHidden = true

    panel.setFrame(panel.frameRect(forContentRect: content), display: true)
    panel.makeFirstResponder(firstResponder)
    followMouseWhenInactive(panel)
  }

  // Flutter only follows the mouse over the window with the keyboard. A panel
  // must also do it while the user types in another of Mapiah's windows, or
  // the mouse pointer doesn't change over its title. `none` first, as only it
  // removes the previous tracking.
  private static func followMouseWhenInactive(_ panel: NSWindow) {
    guard let controller = panel.contentViewController as? FlutterViewController else {
      return
    }

    controller.mouseTrackingMode = .none
    controller.mouseTrackingMode = .inActiveApp
  }

  private static func fit(
    _ panel: NSWindow, to size: NSSize, at position: NSPoint, of parent: NSWindow?
  ) {
    let topLeft = NSPoint(x: panel.frame.minX, y: panel.frame.maxY)

    panel.contentMinSize = size
    panel.contentMaxSize = size
    panel.setContentSize(size)

    if panel.alphaValue > 0 {
      panel.setFrameTopLeftPoint(topLeft)
      return
    }

    if let parent = parent {
      place(panel, at: position, of: parent, isCentered: true)
      parent.addChildWindow(panel, ordered: .above)
    }

    panel.alphaValue = 1
  }
#endif
}
