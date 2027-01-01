#include "single_instance.h"

#include <string.h>

#include "utils.h"

const wchar_t kReceivingWindowProperty[] = L"org.mapiah.mapiah.main";

// 'MPCL', Mapiah command line.
const ULONG_PTR kCommandLineCopyDataId = 0x4D50434C;

// Only release builds send command lines (decision 17): elsewhere these
// helpers would be unused, which /W4 /WX turns into an error.
#ifdef MAPIAH_SINGLE_INSTANCE

namespace {

// Scoped to the user's session.
constexpr const wchar_t kMutexName[] = L"Local\\org.mapiah.mapiah";

constexpr const char kNewInstanceArgument[] = "--new_instance";

// They write to the terminal of this launch, so it runs on its own.
bool IsInformationArgument(const std::string& argument) {
  return (argument == "--help") || (argument == "-h") ||
         (argument == "--version");
}

// The link with an IDE belongs to the Mapiah the IDE started, so a launch
// with `--ide_bridge host:port` or `--ide_bridge=host:port` always runs on
// its own, as with --new_instance. See docs/ide_bridge_protocol.md,
// section 1.
constexpr const char kIDEBridgeArgument[] = "--ide_bridge";

bool IsIDEBridgeArgument(const std::string& argument) {
  const std::string option(kIDEBridgeArgument);

  return (argument == option) || (argument.rfind(option + "=", 0) == 0);
}

// The receiving Mapiah may still be starting: its window shows up within
// this time (decision 21).
constexpr int kFindWindowAttempts = 50;
constexpr DWORD kFindWindowIntervalMs = 100;
constexpr UINT kSendTimeoutMs = 5000;

BOOL CALLBACK FindReceivingWindowCallback(HWND window, LPARAM found) {
  if (::GetPropW(window, kReceivingWindowProperty) != nullptr) {
    *reinterpret_cast<HWND*>(found) = window;
    return FALSE;
  }

  return TRUE;
}

HWND FindReceivingWindow() {
  HWND found = nullptr;

  ::EnumWindows(FindReceivingWindowCallback, reinterpret_cast<LPARAM>(&found));

  return found;
}

std::string CurrentDirectory() {
  DWORD length = ::GetCurrentDirectoryW(0, nullptr);

  if (length == 0) {
    return std::string();
  }

  std::wstring directory(length, L'\0');
  DWORD written = ::GetCurrentDirectoryW(length, directory.data());

  directory.resize(written);

  return Utf8FromUtf16(directory.c_str());
}

// The working directory, then each argument, each ending with a NUL.
std::string EncodeCommandLine(const std::vector<std::string>& arguments) {
  std::string payload = CurrentDirectory();

  payload.push_back('\0');

  for (const std::string& argument : arguments) {
    payload.append(argument);
    payload.push_back('\0');
  }

  return payload;
}

bool SendCommandLine(const std::vector<std::string>& arguments) {
  HWND receiving_window = nullptr;

  for (int attempt = 0; attempt < kFindWindowAttempts; attempt++) {
    receiving_window = FindReceivingWindow();

    if (receiving_window != nullptr) {
      break;
    }

    ::Sleep(kFindWindowIntervalMs);
  }

  if (receiving_window == nullptr) {
    return false;
  }

  // Only the foreground process may give the foreground away, and this
  // one, just started by Explorer, holds that right (decision 19).
  DWORD receiving_process_id = 0;

  ::GetWindowThreadProcessId(receiving_window, &receiving_process_id);
  ::AllowSetForegroundWindow(receiving_process_id);

  std::string payload = EncodeCommandLine(arguments);
  COPYDATASTRUCT data = {};

  data.dwData = kCommandLineCopyDataId;
  data.cbData = static_cast<DWORD>(payload.size());
  data.lpData = payload.data();

  DWORD_PTR result = 0;
  LRESULT sent = ::SendMessageTimeoutW(
      receiving_window, WM_COPYDATA, 0, reinterpret_cast<LPARAM>(&data),
      SMTO_ABORTIFHUNG, kSendTimeoutMs, &result);

  return (sent != 0) && (result == TRUE);
}

}  // namespace

#endif  // MAPIAH_SINGLE_INSTANCE

LaunchRole DecideLaunchRole(const std::vector<std::string>& arguments) {
#ifdef MAPIAH_SINGLE_INSTANCE
  for (const std::string& argument : arguments) {
    if ((argument == kNewInstanceArgument) || IsIDEBridgeArgument(argument) ||
        IsInformationArgument(argument)) {
      return LaunchRole::kOnItsOwn;
    }
  }

  // Kept open for the life of the receiving Mapiah, so the next launches
  // find it.
  HANDLE mutex = ::CreateMutexW(nullptr, FALSE, kMutexName);

  if (mutex == nullptr) {
    return LaunchRole::kOnItsOwn;
  }

  if (::GetLastError() != ERROR_ALREADY_EXISTS) {
    return LaunchRole::kReceiving;
  }

  // Another Mapiah receives: this one doesn't keep the mutex alive after it.
  ::CloseHandle(mutex);

  // A launch without arguments runs on its own (decision 18).
  if (arguments.empty()) {
    return LaunchRole::kOnItsOwn;
  }

  return SendCommandLine(arguments) ? LaunchRole::kSent : LaunchRole::kOnItsOwn;
#else
  (void)arguments;

  return LaunchRole::kOnItsOwn;
#endif
}

bool ReadCommandLine(const COPYDATASTRUCT* data, ReceivedCommandLine* result) {
  if ((data == nullptr) || (data->dwData != kCommandLineCopyDataId) ||
      (data->lpData == nullptr) || (data->cbData == 0)) {
    return false;
  }

  const char* payload = static_cast<const char*>(data->lpData);
  const size_t size = data->cbData;

  // Every field ends with a NUL, so the last byte must be one.
  if (payload[size - 1] != '\0') {
    return false;
  }

  std::vector<std::string> fields;
  size_t start = 0;

  while (start < size) {
    const size_t length = strnlen(payload + start, size - start);

    fields.emplace_back(payload + start, length);
    start += length + 1;
  }

  result->cwd = fields.front();
  result->arguments.assign(fields.begin() + 1, fields.end());

  return true;
}

void BringToFront(HWND window) {
  if (::IsIconic(window)) {
    ::ShowWindow(window, SW_RESTORE);
  }

  ::SetForegroundWindow(window);
}
