#include "flutter_window.h"

#include <optional>
#include <string>
#include <vector>

#include "flutter/generated_plugin_registrant.h"

namespace {

// قراءة مسار الملف من command line
std::string GetFileArgument() {
  int argc = 0;
  LPWSTR* argv = ::CommandLineToArgvW(::GetCommandLineW(), &argc);
  if (argv == nullptr) return "";

  std::string result;
  // argv[0] = مسار الـ exe، نبدأ من 1
  for (int i = 1; i < argc; i++) {
    std::wstring w(argv[i]);
    if (w.size() > 1 && w.front() == L'"' && w.back() == L'"') {
      w = w.substr(1, w.size() - 2);
    }
    // نتجاهل أي flag يبدأ بـ --
    if (w.rfind(L"--", 0) == 0) continue;

    int size = ::WideCharToMultiByte(CP_UTF8, 0, w.c_str(), -1, nullptr, 0,
                                     nullptr, nullptr);
    result.resize(size - 1);
    ::WideCharToMultiByte(CP_UTF8, 0, w.c_str(), -1, result.data(), size,
                          nullptr, nullptr);
    break;
  }
  ::LocalFree(argv);
  return result;
}

// الحصول على مسار الـ exe الحالي
std::wstring GetExecutablePath() {
  wchar_t buffer[MAX_PATH];
  ::GetModuleFileNameW(nullptr, buffer, MAX_PATH);
  return std::wstring(buffer);
}

}  // namespace

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }

  RegisterPlugins(flutter_controller_->engine());

  // ✅ سجّل الامتداد أول مرة
  RegisterFileAssociation();

  // ✅ أنشئ MethodChannel
  channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          flutter_controller_->engine()->messenger(),
          "com.talqeen/file_intent",
          &flutter::StandardMethodCodec::GetInstance());

  channel_->SetMethodCallHandler(
      [this](const auto& call, auto result) {
        HandleMethodCall(call, std::move(result));
      });

  SetChildContent(flutter_controller_->view()->GetNativeWindow());
  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::RegisterFileAssociation() {
  const std::wstring exe = GetExecutablePath();
  const std::wstring command = L"\"" + exe + L"\" \"%1\"";
  const std::wstring progId = L"Talqeen.LessonFile";

  auto setKey = [](const std::wstring& subkey, const wchar_t* valueName,
                   const std::wstring& value) {
    HKEY hKey;
    if (::RegCreateKeyExW(HKEY_CURRENT_USER, subkey.c_str(), 0, nullptr,
                          REG_OPTION_NON_VOLATILE, KEY_WRITE, nullptr, &hKey,
                          nullptr) == ERROR_SUCCESS) {
      ::RegSetValueExW(hKey, valueName, 0, REG_SZ,
                       reinterpret_cast<const BYTE*>(value.c_str()),
                       static_cast<DWORD>((value.size() + 1) * sizeof(wchar_t)));
      ::RegCloseKey(hKey);
    }
  };

  // .talqeen → ProgID
  setKey(L"Software\\Classes\\.talqeen", nullptr, progId);

  // ProgID → الوصف
  setKey(L"Software\\Classes\\" + progId, nullptr,
         L"Talqeen Lesson File");

  // ProgID → الأيقونة (نفس أيقونة الـ exe)
  setKey(L"Software\\Classes\\" + progId + L"\\DefaultIcon", nullptr, exe + L",0");

  // ProgID → أمر الفتح
  setKey(L"Software\\Classes\\" + progId + L"\\shell\\open\\command",
         nullptr, command);

  // إضافة "Open with" في قائمة النقر بزر الفأرة الأيمن
  setKey(L"Software\\Classes\\" + progId + L"\\shell\\open", L"FriendlyAppName",
         L"تلقين – Offline AI Quran");
}

void FlutterWindow::HandleMethodCall(
    const flutter::MethodCall<flutter::EncodableValue>& call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  if (call.method_name() == "getInitialFile") {
    const std::string path = GetFileArgument();
    result->Success(flutter::EncodableValue(path));
    return;
  }
  result->NotImplemented();
}

void FlutterWindow::OnDestroy() {
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }
  Win32Window::OnDestroy();
}

LRESULT FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                                      WPARAM const wparam,
                                      LPARAM const lparam) noexcept {
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) return *result;
  }

  switch (message) {
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}