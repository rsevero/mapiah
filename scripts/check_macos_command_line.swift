// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

// Checks a built Mapiah.app from the command line, for the "Mapiah macOS
// build" workflow:
// - --help, -h and --version write only their text, in the language of the
//   system, and quit without a window.
// - A launch without options still opens Mapiah's window.
//
// Usage: check_macos_command_line path/to/Mapiah.app
import AppKit

struct Launch {
  var output = ""
  var errors = ""
  var exitStatus: Int32?
  var showedWindow = false
  var showedDockIcon = false
}

let secondsToQuit: TimeInterval = 30
let secondsToShowWindow: TimeInterval = 60
let secondsBetweenLooks: TimeInterval = 0.02
let normalWindowLayer = 0

func hasWindowOnScreen(_ processID: pid_t) -> Bool {
  let windows =
    CGWindowListCopyWindowInfo(.optionOnScreenOnly, kCGNullWindowID) as? [[String: Any]] ?? []

  return windows.contains {
    ($0[kCGWindowOwnerPID as String] as? NSNumber)?.int32Value == processID
      && ($0[kCGWindowLayer as String] as? NSNumber)?.intValue == normalWindowLayer
  }
}

// Runs the app until it quits, its time ends or, with `untilWindow`, it shows
// a window and a Dock icon. The output goes to files, as a full pipe would stop the app.
func launch(_ executable: URL, _ arguments: [String], untilWindow: Bool = false) throws -> Launch {
  let folder = FileManager.default.temporaryDirectory
    .appendingPathComponent(UUID().uuidString)
  try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

  let outputFile = folder.appendingPathComponent("stdout")
  let errorsFile = folder.appendingPathComponent("stderr")
  try Data().write(to: outputFile)
  try Data().write(to: errorsFile)

  let process = Process()
  process.executableURL = executable
  process.arguments = arguments
  process.standardOutput = try FileHandle(forWritingTo: outputFile)
  process.standardError = try FileHandle(forWritingTo: errorsFile)
  try process.run()

  var result = Launch()
  let deadline = Date(timeIntervalSinceNow: untilWindow ? secondsToShowWindow : secondsToQuit)

  while process.isRunning && Date() < deadline {
    if hasWindowOnScreen(process.processIdentifier) {
      result.showedWindow = true
    }
    if NSRunningApplication(processIdentifier: process.processIdentifier)?.activationPolicy
      == .regular
    {
      result.showedDockIcon = true
    }
    if untilWindow && result.showedWindow && result.showedDockIcon {
      break
    }
    // Also lets NSRunningApplication follow the app.
    RunLoop.current.run(until: Date(timeIntervalSinceNow: secondsBetweenLooks))
  }

  if process.isRunning {
    kill(process.processIdentifier, SIGKILL)
    process.waitUntilExit()
  } else {
    result.exitStatus = process.terminationReason == .exit ? process.terminationStatus : -1
  }

  result.output = String(decoding: try Data(contentsOf: outputFile), as: UTF8.self)
  result.errors = String(decoding: try Data(contentsOf: errorsFile), as: UTF8.self)

  let status = result.exitStatus.map { "\($0)" } ?? "none, still running"

  print("== \(arguments): exit status \(status)")
  print("window: \(result.showedWindow), Dock icon: \(result.showedDockIcon)")
  print("-- stdout\n\(result.output)-- stderr\n\(result.errors)")

  return result
}

var failures: [String] = []

func check(_ condition: Bool, _ failure: String) {
  if !condition {
    failures.append(failure)
  }
}

setvbuf(stdout, nil, _IOLBF, 0)

guard CommandLine.arguments.count == 2,
  let bundle = Bundle(url: URL(fileURLWithPath: CommandLine.arguments[1])),
  let executable = bundle.executableURL,
  let name = bundle.object(forInfoDictionaryKey: "CFBundleName") as? String,
  let version = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
else {
  print("Usage: check_macos_command_line path/to/Mapiah.app")
  exit(EXIT_FAILURE)
}

let inEnglish = ["-AppleLanguages", "(en-US)"]
let inPortuguese = ["-AppleLanguages", "(pt-BR)"]

// The arguments, and how the text begins.
let informationLaunches: [([String], String)] = [
  (["--help"] + inEnglish, "Usage: mapiah "),
  (["-h"] + inEnglish, "Usage: mapiah "),
  (["--help"] + inPortuguese, "Uso: mapiah "),
  (["--version"], "\(name) \(version)\n"),
]

for (arguments, start) in informationLaunches {
  let result = try launch(executable, arguments)

  check(result.exitStatus == 0, "\(arguments) didn't quit with exit status 0")
  check(result.output.hasPrefix(start), "\(arguments) didn't write its text first")
  check(result.errors.isEmpty, "\(arguments) wrote to stderr")
  check(!result.showedWindow, "\(arguments) showed a window")
  // showedDockIcon isn't checked: macOS takes Mapiah for a regular app for an
  // instant, before Mapiah says it isn't one, but shows no icon in the Dock.

  if arguments.first == "--version" {
    check(result.output == start, "\(arguments) wrote more than the version")
  }
}

let regular = try launch(executable, [], untilWindow: true)

check(regular.showedWindow, "a launch without options showed no window")
check(regular.showedDockIcon, "a launch without options showed no Dock icon")

for failure in failures {
  print("::error::\(failure)")
}

exit(failures.isEmpty ? EXIT_SUCCESS : EXIT_FAILURE)
