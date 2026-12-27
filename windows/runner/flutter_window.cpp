#include "flutter_window.h"

#include <flutter/standard_method_codec.h>

#include <cmath>
#include <optional>
#include <variant>

#include "flutter/generated_plugin_registrant.h"
#include "single_instance.h"

namespace {

// See MPSystemOpenFilesAux and docs/plans/2026-12-13-file-associations.md,
// decisions 13 and 21.
constexpr const char kOpenFilesChannel[] = "org.mapiah.mapiah/open_files";
constexpr const char kTakePendingCommandLinesMethod[] =
    "takePendingCommandLines";
constexpr const char kOpenCommandLineMethod[] = "openCommandLine";
constexpr const char kCwdKey[] = "cwd";
constexpr const char kArgumentsKey[] = "arguments";

// See MPDesktopAux.
constexpr const char kDesktopChannel[] = "org.mapiah.mapiah/desktop";
constexpr const char kMovePointerMethod[] = "movePointer";
constexpr const char kPointerXKey[] = "x";
constexpr const char kPointerYKey[] = "y";

// Moves the mouse pointer to the position in |arguments|, in logical pixels
// from the top left corner of |view|.
void MovePointer(HWND view, const flutter::EncodableValue* arguments) {
  const auto* position = std::get_if<flutter::EncodableMap>(arguments);

  if (position == nullptr) {
    return;
  }

  const auto x = position->find(flutter::EncodableValue(kPointerXKey));
  const auto y = position->find(flutter::EncodableValue(kPointerYKey));

  if ((x == position->end()) || (y == position->end()) ||
      !std::holds_alternative<double>(x->second) ||
      !std::holds_alternative<double>(y->second)) {
    return;
  }

  const double scale =
      static_cast<double>(::GetDpiForWindow(view)) / USER_DEFAULT_SCREEN_DPI;
  POINT point = {std::lround(std::get<double>(x->second) * scale),
                 std::lround(std::get<double>(y->second) * scale)};

  if (::ClientToScreen(view, &point)) {
    ::SetCursorPos(point.x, point.y);
  }
}

}  // namespace

FlutterWindow::FlutterWindow(const flutter::DartProject& project,
                             bool is_receiving)
    : project_(project), is_receiving_(is_receiving) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  open_files_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          flutter_controller_->engine()->messenger(), kOpenFilesChannel,
          &flutter::StandardMethodCodec::GetInstance());
  open_files_channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        if (call.method_name() == kTakePendingCommandLinesMethod) {
          flutter::EncodableList pending = std::move(pending_command_lines_);

          pending_command_lines_.clear();
          is_dart_ready_ = true;
          result->Success(flutter::EncodableValue(std::move(pending)));
        } else {
          result->NotImplemented();
        }
      });

  desktop_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          flutter_controller_->engine()->messenger(), kDesktopChannel,
          &flutter::StandardMethodCodec::GetInstance());
  desktop_channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        if (call.method_name() == kMovePointerMethod) {
          MovePointer(flutter_controller_->view()->GetNativeWindow(),
                      call.arguments());
          result->Success();
        } else {
          result->NotImplemented();
        }
      });

  // The mark later launches look for (decision 21).
  if (is_receiving_) {
    ::SetPropW(GetHandle(), kReceivingWindowProperty,
               reinterpret_cast<HANDLE>(static_cast<INT_PTR>(1)));
  }

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  if (is_receiving_) {
    ::RemovePropW(GetHandle(), kReceivingWindowProperty);
  }

  open_files_channel_ = nullptr;
  desktop_channel_ = nullptr;

  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  if (is_receiving_ && (message == WM_COPYDATA)) {
    const COPYDATASTRUCT* data = reinterpret_cast<const COPYDATASTRUCT*>(lparam);

    if ((data != nullptr) && (data->dwData == kCommandLineCopyDataId)) {
      OnCommandLineReceived(data);

      return TRUE;
    }
  }

  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}

void FlutterWindow::OnCommandLineReceived(const COPYDATASTRUCT* data) {
  ReceivedCommandLine command_line;

  if (!ReadCommandLine(data, &command_line)) {
    return;
  }

  flutter::EncodableList arguments;

  for (const std::string& argument : command_line.arguments) {
    arguments.emplace_back(argument);
  }

  flutter::EncodableMap received = {
      {flutter::EncodableValue(kCwdKey),
       flutter::EncodableValue(command_line.cwd)},
      {flutter::EncodableValue(kArgumentsKey),
       flutter::EncodableValue(std::move(arguments))},
  };

  if (is_dart_ready_ && open_files_channel_) {
    open_files_channel_->InvokeMethod(
        kOpenCommandLineMethod,
        std::make_unique<flutter::EncodableValue>(std::move(received)));
  } else {
    pending_command_lines_.emplace_back(std::move(received));
  }

  BringToFront(GetHandle());
}
