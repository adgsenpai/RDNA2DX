#pragma once
#include "device.hpp"

class Display {
public:
    HWND window{}, overlay{};
    Com<IDXGISwapChain3> chain;
    unsigned width{}, height{};
    bool closed{}, paused{}, capture{}, reset{}, benchmark{};
    unsigned flags, requestedQuality = 0;
    Display(Device& d, unsigned w, unsigned h, unsigned flags);
    ~Display();
    void resize(unsigned w, unsigned h);
    void poll();
    void present();
    void diagnostics(const std::string& name, double fps, double gpuMs, unsigned instructionCount);
    Com<ID3D12Resource> target();
private:
    static LRESULT CALLBACK proc(HWND window, UINT message, WPARAM key, LPARAM param);
};
