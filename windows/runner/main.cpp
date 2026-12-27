#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>
#include <shobjidl.h>

#include "flutter_window.h"
#include "utils.h"

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  // A second copy would save over the first one's progress, so it only brings
  // that one forward. The mutex lives as long as the process.
  const wchar_t kTitle[] = L"\u05ea\u05d3\u05e8";
  ::CreateMutexW(nullptr, FALSE, L"com.alex99ka.tadar");
  if (::GetLastError() == ERROR_ALREADY_EXISTS) {
    if (HWND open = ::FindWindowW(L"FLUTTER_RUNNER_WIN32_WINDOW", kTitle)) {
      if (::IsIconic(open)) ::ShowWindow(open, SW_RESTORE);
      ::SetForegroundWindow(open);
    }
    return EXIT_SUCCESS;
  }
  // The same id as on the installer's shortcut: one taskbar button, and the
  // reminders' name and icon.
  ::SetCurrentProcessExplicitAppUserModelID(L"com.alex99ka.tadar");

  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  flutter::DartProject project(L"data");
  // Impeller builds all its shaders again on every start: five seconds before
  // the window shows, against half a second with Skia (Flutter 3.47.4).
  project.set_impeller_switch(flutter::ImpellerSwitch::Disabled);
  // Text and thin lines don't need the big graphics card woken up.
  project.set_gpu_preference(flutter::GpuPreference::LowPowerPreference);

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();

  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  FlutterWindow window(project);
  Win32Window::Point origin(10, 10);
  Win32Window::Size size(1000, 860);
  // The title is AppConfig.name, escaped: MSVC reads this file without a BOM.
  if (!window.Create(kTitle, origin, size)) {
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
