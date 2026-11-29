#pragma once
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <d3d12.h>
#include <dxgi1_4.h>
#include <wrl/client.h>
#include <cstdint>
#include <string>
#include <vector>

template<class T> using Com = Microsoft::WRL::ComPtr<T>;
void check(HRESULT result, const char* where);
std::vector<char> readFile(const std::string& path);
void transition(ID3D12GraphicsCommandList* list, ID3D12Resource* r,
                D3D12_RESOURCE_STATES from, D3D12_RESOURCE_STATES to);

struct Device {
    Com<IDXGIFactory4> factory;
    Com<IDXGIAdapter1> adapter;
    Com<ID3D12Device> gpu;
    Com<ID3D12CommandQueue> queue;
    Com<ID3D12CommandAllocator> allocator;
    Com<ID3D12GraphicsCommandList> list;
    Com<ID3D12Fence> fence;
    HANDLE event = nullptr;
    UINT64 sequence = 0;
    std::string name;

    Device();
    ~Device();
    void begin();
    void submit();
    Com<ID3D12Resource> resource(D3D12_RESOURCE_DESC desc, D3D12_HEAP_TYPE heap,
                                  D3D12_RESOURCE_STATES state);
    Com<ID3D12Resource> buffer(UINT64 size, D3D12_HEAP_TYPE heap, D3D12_RESOURCE_STATES state,
                               D3D12_RESOURCE_FLAGS flags = D3D12_RESOURCE_FLAG_NONE);
    Com<ID3D12RootSignature> root(const D3D12_ROOT_PARAMETER* params, UINT count);
    Com<ID3D12PipelineState> pipeline(ID3D12RootSignature* root, const std::string& shader);
};
