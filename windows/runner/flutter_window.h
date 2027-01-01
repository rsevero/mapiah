#ifndef RUNNER_FLUTTER_WINDOW_H_
#define RUNNER_FLUTTER_WINDOW_H_

#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>

#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>

#include <memory>

#include "win32_window.h"

// A window that does nothing but host a Flutter view.
class FlutterWindow : public Win32Window {
 public:
  // Creates a new FlutterWindow hosting a Flutter view running |project|.
  // When |is_receiving|, it receives the command lines of later launches
  // (docs/plans/2026-12-13-file-associations.md, decision 21).
  FlutterWindow(const flutter::DartProject& project, bool is_receiving);
  virtual ~FlutterWindow();

 protected:
  // Win32Window:
  bool OnCreate() override;
  void OnDestroy() override;
  LRESULT MessageHandler(HWND window, UINT const message, WPARAM const wparam,
                         LPARAM const lparam) noexcept override;

 private:
  // The project to run.
  flutter::DartProject project_;

  // The Flutter instance hosted by this window.
  std::unique_ptr<flutter::FlutterViewController> flutter_controller_;

  // Whether this window receives the command lines of later launches.
  bool is_receiving_;

  // The channel over which they reach Dart (MPSystemOpenFilesAux).
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
      open_files_channel_;

  // The channel over which Dart moves the mouse pointer (MPDesktopAux).
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
      desktop_channel_;

  // Whether Dart took the pending command lines: from then on new ones go
  // to it at once.
  bool is_dart_ready_ = false;

  // Command lines that arrived before Dart asked for them.
  flutter::EncodableList pending_command_lines_;

  // Sends a command line received with WM_COPYDATA to Dart, or keeps it
  // until Dart asks.
  void OnCommandLineReceived(const COPYDATASTRUCT* data);
};

#endif  // RUNNER_FLUTTER_WINDOW_H_
