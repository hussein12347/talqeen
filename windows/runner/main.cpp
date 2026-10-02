#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#include <algorithm>
#include <cctype>
#include <cstdlib>
#include <string>
#include <vector>

#include "flutter_window.h"
#include "utils.h"

namespace {

bool IsTalqeenFile(const std::string& path) {
  if (path.length() < 8) {
    return false;
  }

  std::string lower_path = path;

  std::transform(
      lower_path.begin(),
      lower_path.end(),
      lower_path.begin(),
      [](unsigned char c) {
        return static_cast<char>(std::tolower(c));
      });

  return lower_path.compare(
             lower_path.length() - 8,
             8,
             ".talqeen") == 0;
}

}  // namespace

int APIENTRY wWinMain(
    _In_ HINSTANCE instance,
    _In_opt_ HINSTANCE prev,
    _In_ wchar_t* command_line,
    _In_ int show_command) {
  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  flutter::DartProject project(L"data");

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();

  std::string initial_file_path;

  for (const auto& argument : command_line_arguments) {
    if (IsTalqeenFile(argument)) {
      initial_file_path = argument;
      break;
    }
  }

  project.set_dart_entrypoint_arguments(
      std::move(command_line_arguments));

  FlutterWindow window(project);


  Win32Window::Point origin(10, 10);
  Win32Window::Size size(1280, 720);

if (!window.Create(L"تلقين – Offline AI Quran", origin, size)) {
  return EXIT_FAILURE;
}

  window.SetQuitOnClose(true);

  ::MSG msg;

  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  ::CoUninitialize();

  return EXIT_SUCCESS;
}