#include "utils.h"

#include <flutter_windows.h>
#include <io.h>
#include <stdio.h>
#include <windows.h>

#include <iostream>

void CreateAndAttachConsole() {
  if (::AllocConsole()) {
    FILE *unused;
    if (freopen_s(&unused, "CONOUT$", "w", stdout)) {
      _dup2(_fileno(stdout), 1);
    }
    if (freopen_s(&unused, "CONOUT$", "w", stderr)) {
      _dup2(_fileno(stdout), 2);
    }
    std::ios::sync_with_stdio();
    FlutterDesktopResyncOutputStreams();
  }
}

namespace {

// Whether the launch sends this output to a file, a pipe or NUL. Only
// meaningful before AttachConsole, which replaces the standard handles.
bool IsOutputRedirected(DWORD standard_handle) {
  const HANDLE output = ::GetStdHandle(standard_handle);

  if ((output == nullptr) || (output == INVALID_HANDLE_VALUE)) {
    return false;
  }

  const DWORD type = ::GetFileType(output);

  if (type == FILE_TYPE_CHAR) {
    DWORD mode = 0;

    // NUL is a character device too, but has no console mode.
    return !::GetConsoleMode(output, &mode);
  }

  return type != FILE_TYPE_UNKNOWN;
}

}  // namespace

bool AttachToParentConsole() {
  const bool is_redirected = IsOutputRedirected(STD_OUTPUT_HANDLE) ||
                             IsOutputRedirected(STD_ERROR_HANDLE);

  if (!::AttachConsole(ATTACH_PARENT_PROCESS)) {
    return false;
  }

  // The Flutter library can only point both outputs to the console at once,
  // so a redirected one, as in `mapiah --help | more`, leaves both as they are.
  if (!is_redirected) {
    FlutterDesktopResyncOutputStreams();
  }

  return true;
}

std::vector<std::string> GetCommandLineArguments() {
  // Convert the UTF-16 command line arguments to UTF-8 for the Engine to use.
  int argc;
  wchar_t** argv = ::CommandLineToArgvW(::GetCommandLineW(), &argc);
  if (argv == nullptr) {
    return std::vector<std::string>();
  }

  std::vector<std::string> command_line_arguments;

  // Skip the first argument as it's the binary name.
  for (int i = 1; i < argc; i++) {
    command_line_arguments.push_back(Utf8FromUtf16(argv[i]));
  }

  ::LocalFree(argv);

  return command_line_arguments;
}

std::string Utf8FromUtf16(const wchar_t* utf16_string) {
  if (utf16_string == nullptr) {
    return std::string();
  }
  unsigned int target_length = ::WideCharToMultiByte(
      CP_UTF8, WC_ERR_INVALID_CHARS, utf16_string,
      -1, nullptr, 0, nullptr, nullptr)
    -1; // remove the trailing null character
  int input_length = (int)wcslen(utf16_string);
  std::string utf8_string;
  if (target_length == 0 || target_length > utf8_string.max_size()) {
    return utf8_string;
  }
  utf8_string.resize(target_length);
  int converted_length = ::WideCharToMultiByte(
      CP_UTF8, WC_ERR_INVALID_CHARS, utf16_string,
      input_length, utf8_string.data(), target_length, nullptr, nullptr);
  if (converted_length == 0) {
    return std::string();
  }
  return utf8_string;
}
