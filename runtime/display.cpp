#include "display.hpp"
#include <iomanip>
#include <sstream>
#include <stdexcept>

LRESULT CALLBACK Display::proc(HWND window, UINT message, WPARAM key, LPARAM param) {
    auto* view = reinterpret_cast<Display*>(GetWindowLongPtrW(window, GWLP_USERDATA));
    if (message == WM_NCCREATE) {
        view = static_cast<Display*>(reinterpret_cast<CREATESTRUCTW*>(param)->lpCreateParams);
        SetWindowLongPtrW(window, GWLP_USERDATA, reinterpret_cast<LONG_PTR>(view));
    }
    if (!view) return DefWindowProcW(window, message, key, param);
    switch (message) {
    case WM_CLOSE: view->closed = true; return 0;
    case WM_KEYDOWN:
        if (param & (1L << 30)) return 0;
        switch (key) {
        case VK_ESCAPE: view->closed = true; break;
        case VK_SPACE: view->paused = !view->paused; break;
        case '1': case '2': case '3': case '4': view->requestedQuality = key - '0'; break;
        case 'F': view->flags ^= 1; break;
        case 'S': view->flags ^= 2; break;
        case 'B': view->benchmark = true; break;
        case 'P': view->capture = true; break;
        case 'R': view->reset = true; break;
        }
        return 0;
    case WM_CTLCOLORSTATIC:
        SetTextColor(reinterpret_cast<HDC>(key), RGB(234,241,248));
        SetBkColor(reinterpret_cast<HDC>(key), RGB(17,22,27));
        SetDCBrushColor(reinterpret_cast<HDC>(key), RGB(17,22,27));
        return reinterpret_cast<LRESULT>(GetStockObject(DC_BRUSH));
    }
    return DefWindowProcW(window, message, key, param);
}

static RECT outer(unsigned w, unsigned h, DWORD style) {
    RECT rect{0, 0, static_cast<LONG>(w), static_cast<LONG>(h)};
    if (!AdjustWindowRect(&rect, style, FALSE)) throw std::runtime_error("AdjustWindowRect failed");
    return rect;
}
static constexpr DWORD windowStyle = WS_OVERLAPPED | WS_CAPTION | WS_SYSMENU | WS_MINIMIZEBOX | WS_CLIPCHILDREN;

Display::Display(Device& d, unsigned w, unsigned h, unsigned initialFlags) : width(w), height(h), flags(initialFlags) {
    HINSTANCE instance = GetModuleHandleW(nullptr);
    WNDCLASSW type{};
    type.lpfnWndProc = proc;
    type.hInstance = instance;
    type.lpszClassName = L"RDNA2DX.Window";
    type.hCursor = LoadCursor(nullptr, IDC_ARROW);
    if (!RegisterClassW(&type)) throw std::runtime_error("RegisterClass failed");
    RECT rect = outer(w,h,windowStyle);
    window = CreateWindowExW(0, type.lpszClassName, L"RDNA2DX Research Prototype", windowStyle, CW_USEDEFAULT, CW_USEDEFAULT,
                             rect.right - rect.left, rect.bottom - rect.top, nullptr, nullptr, instance, this);
    if (!window) throw std::runtime_error("CreateWindow failed");
    overlay = CreateWindowExA(0, "STATIC", "RDNA2DX Research Prototype", WS_CHILD | WS_VISIBLE | SS_LEFT | SS_NOPREFIX,
                              6, 6, 252, 86, window, nullptr, instance, nullptr);
    if (!overlay) throw std::runtime_error("Create diagnostic overlay failed");
    SendMessageW(overlay, WM_SETFONT, reinterpret_cast<WPARAM>(GetStockObject(DEFAULT_GUI_FONT)), TRUE);
    DXGI_SWAP_CHAIN_DESC1 desc{};
    desc.Width = w;
    desc.Height = h;
    desc.Format = DXGI_FORMAT_R8G8B8A8_UNORM;
    desc.SampleDesc.Count = 1;
    desc.BufferUsage = DXGI_USAGE_RENDER_TARGET_OUTPUT;
    desc.BufferCount = 2;
    desc.SwapEffect = DXGI_SWAP_EFFECT_FLIP_DISCARD;
    Com<IDXGISwapChain1> swap;
    check(d.factory->CreateSwapChainForHwnd(d.queue.Get(), window, &desc, nullptr, nullptr, &swap), "CreateSwapChainForHwnd");
    check(swap.As(&chain), "Query swap chain");
    check(d.factory->MakeWindowAssociation(window, DXGI_MWA_NO_ALT_ENTER), "MakeWindowAssociation");
    ShowWindow(window, SW_SHOWNORMAL);
    UpdateWindow(window);
}
Display::~Display() { chain.Reset(); if (window) DestroyWindow(window); }
void Display::resize(unsigned w, unsigned h) {
    width = w; height = h;
    auto rect = outer(w,h,windowStyle);
    SetWindowPos(window, nullptr, 0, 0, rect.right-rect.left, rect.bottom-rect.top, SWP_NOMOVE|SWP_NOZORDER);
    check(chain->ResizeBuffers(2,w,h,DXGI_FORMAT_R8G8B8A8_UNORM,0), "ResizeBuffers");
}
void Display::poll() {
    MSG msg{};
    while (PeekMessageW(&msg, nullptr, 0, 0, PM_REMOVE)) {
        TranslateMessage(&msg);
        DispatchMessageW(&msg);
    }
}
void Display::present() { check(chain->Present(1,0), "Present"); }
void Display::diagnostics(const std::string& name, double fps, double gpuMs, unsigned count) {
    std::ostringstream line;
    line << "RDNA2DX Research Prototype\r\nAMD gfx1030  /  DirectX 12  /  Vulkan\r\n" << name
         << "\r\n" << width << "x" << height << "    " << std::fixed << std::setprecision(1) << fps
         << " FPS    " << std::setprecision(2) << gpuMs << " ms GPU\r\n"
         << count << " translated    0 unsupported";
    SetWindowTextA(overlay, line.str().c_str());
    InvalidateRect(overlay,nullptr,TRUE);
    UpdateWindow(overlay);
}
Com<ID3D12Resource> Display::target() {
    Com<ID3D12Resource> out;
    check(chain->GetBuffer(chain->GetCurrentBackBufferIndex(), IID_PPV_ARGS(&out)), "GetBuffer");
    return out;
}
