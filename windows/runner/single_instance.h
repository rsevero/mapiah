#ifndef RUNNER_SINGLE_INSTANCE_H_
#define RUNNER_SINGLE_INSTANCE_H_

#include <windows.h>

#include <string>
#include <vector>

// The handover of files to the running Mapiah: see
// docs/plans/2026-12-13-file-associations.md, decisions 13, 17, 18, 19 and
// 21.

// The window property that marks the main window of the Mapiah that
// receives the command lines of later launches.
extern const wchar_t kReceivingWindowProperty[];

// The COPYDATASTRUCT::dwData of a command line sent with WM_COPYDATA.
extern const ULONG_PTR kCommandLineCopyDataId;

// What a launch does, decided before the Flutter engine starts.
enum class LaunchRole {
  // The receiving Mapiah: its main window gets kReceivingWindowProperty.
  kReceiving,
  // A Mapiah of its own, which neither sends nor receives command lines.
  kOnItsOwn,
  // The command line went to the running Mapiah: exit.
  kSent,
};

// Decides the role of this launch, with |arguments| its command line
// arguments without the program name, and sends them to the running Mapiah
// when there is one and they aren't empty. Only release builds take part;
// the others are always kOnItsOwn.
LaunchRole DecideLaunchRole(const std::vector<std::string>& arguments);

// A command line received with WM_COPYDATA: the sender's working directory
// and its arguments, in UTF-8.
struct ReceivedCommandLine {
  std::string cwd;
  std::vector<std::string> arguments;
};

// Reads a WM_COPYDATA command line; false when |data| isn't one.
bool ReadCommandLine(const COPYDATASTRUCT* data, ReceivedCommandLine* result);

// Restores |window| if minimized and brings it to the front.
void BringToFront(HWND window);

#endif  // RUNNER_SINGLE_INSTANCE_H_
