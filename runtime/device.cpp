#include "device.hpp"
#include <fstream>
#include <iomanip>
#include <sstream>
#include <stdexcept>

void check(HRESULT result, const char* where) {
    if (SUCCEEDED(result)) return;
    std::ostringstream message;
    message << where << " failed (HRESULT 0x" << std::hex << static_cast<unsigned>(result) << ")";
    throw std::runtime_error(message.str());
}

std::vector<char> readFile(const std::string& path) {
    std::ifstream in(path, std::ios::binary | std::ios::ate);
    if (!in || in.tellg() <= 0) throw std::runtime_error("Cannot open shader: " + path);
    std::vector<char> data(static_cast<size_t>(in.tellg()));
    in.seekg(0);
    if (!in.read(data.data(), data.size())) throw std::runtime_error("Cannot read shader: " + path);
    return data;
}

Device::Device() {
    check(CreateDXGIFactory1(IID_PPV_ARGS(&factory)), "CreateDXGIFactory1");
    for (UINT index = 0;; ++index) {
        Com<IDXGIAdapter1> item;
        HRESULT hr = factory->EnumAdapters1(index, &item);
        if (hr == DXGI_ERROR_NOT_FOUND) break;
        check(hr, "EnumAdapters1");
        DXGI_ADAPTER_DESC1 info{};
        check(item->GetDesc1(&info), "GetDesc1");
        if (info.VendorId != 0x10de || (info.Flags & DXGI_ADAPTER_FLAG_SOFTWARE)) continue;
        check(D3D12CreateDevice(item.Get(), D3D_FEATURE_LEVEL_12_0, IID_PPV_ARGS(&gpu)), "D3D12CreateDevice");
        adapter = item;
        char nameUtf8[512]{};
        WideCharToMultiByte(CP_UTF8, 0, info.Description, -1, nameUtf8, sizeof(nameUtf8), nullptr, nullptr);
        name = nameUtf8;
        break;
    }
    if (!gpu) throw std::runtime_error("No NVIDIA D3D12 hardware adapter");
    D3D12_COMMAND_QUEUE_DESC desc{};
    desc.Type = D3D12_COMMAND_LIST_TYPE_DIRECT;
    check(gpu->CreateCommandQueue(&desc, IID_PPV_ARGS(&queue)), "CreateCommandQueue");
    check(gpu->CreateCommandAllocator(desc.Type, IID_PPV_ARGS(&allocator)), "CreateCommandAllocator");
    check(gpu->CreateCommandList(0, desc.Type, allocator.Get(), nullptr, IID_PPV_ARGS(&list)), "CreateCommandList");
    check(list->Close(), "Close initial list");
    check(gpu->CreateFence(0, D3D12_FENCE_FLAG_NONE, IID_PPV_ARGS(&fence)), "CreateFence");
    event = CreateEventW(nullptr, FALSE, FALSE, nullptr);
    if (!event) throw std::runtime_error("CreateEvent failed");
}
Device::~Device() { if (event) CloseHandle(event); }

void Device::begin() {
    check(allocator->Reset(), "Reset allocator");
    check(list->Reset(allocator.Get(), nullptr), "Reset command list");
}
void Device::submit() {
    check(list->Close(), "Close commands");
    ID3D12CommandList* lists[] = {list.Get()};
    queue->ExecuteCommandLists(1, lists);
    check(queue->Signal(fence.Get(), ++sequence), "Signal");
    check(fence->SetEventOnCompletion(sequence, event), "SetEventOnCompletion");
    if (WaitForSingleObject(event, 60000) != WAIT_OBJECT_0) throw std::runtime_error("Timed out waiting for D3D12 queue");
    check(gpu->GetDeviceRemovedReason(), "GPU after submit");
}
Com<ID3D12Resource> Device::resource(D3D12_RESOURCE_DESC desc, D3D12_HEAP_TYPE heap, D3D12_RESOURCE_STATES state) {
    D3D12_HEAP_PROPERTIES props{};
    props.Type = heap;
    props.CreationNodeMask = props.VisibleNodeMask = 1;
    Com<ID3D12Resource> result;
    check(gpu->CreateCommittedResource(&props, D3D12_HEAP_FLAG_NONE, &desc, state, nullptr,
                                       IID_PPV_ARGS(&result)), "CreateCommittedResource");
    return result;
}
Com<ID3D12Resource> Device::buffer(UINT64 size, D3D12_HEAP_TYPE heap, D3D12_RESOURCE_STATES state, D3D12_RESOURCE_FLAGS flags) {
    D3D12_RESOURCE_DESC desc{};
    desc.Dimension = D3D12_RESOURCE_DIMENSION_BUFFER;
    desc.Width = size;
    desc.Height = desc.DepthOrArraySize = desc.MipLevels = desc.SampleDesc.Count = 1;
    desc.Layout = D3D12_TEXTURE_LAYOUT_ROW_MAJOR;
    desc.Flags = flags;
    return resource(desc, heap, state);
}
Com<ID3D12RootSignature> Device::root(const D3D12_ROOT_PARAMETER* params, UINT count) {
    D3D12_ROOT_SIGNATURE_DESC desc{};
    desc.NumParameters = count;
    desc.pParameters = params;
    Com<ID3DBlob> binary, error;
    HRESULT hr = D3D12SerializeRootSignature(&desc, D3D_ROOT_SIGNATURE_VERSION_1, &binary, &error);
    if (FAILED(hr) && error) throw std::runtime_error(static_cast<const char*>(error->GetBufferPointer()));
    check(hr, "SerializeRootSignature");
    Com<ID3D12RootSignature> result;
    check(gpu->CreateRootSignature(0, binary->GetBufferPointer(), binary->GetBufferSize(), IID_PPV_ARGS(&result)), "CreateRootSignature");
    return result;
}
Com<ID3D12PipelineState> Device::pipeline(ID3D12RootSignature* root, const std::string& shader) {
    auto shaderBytes = readFile(shader);
    D3D12_COMPUTE_PIPELINE_STATE_DESC desc{};
    desc.pRootSignature = root;
    desc.CS = {shaderBytes.data(), shaderBytes.size()};
    Com<ID3D12PipelineState> result;
    check(gpu->CreateComputePipelineState(&desc, IID_PPV_ARGS(&result)), "CreateComputePipelineState");
    return result;
}
void transition(ID3D12GraphicsCommandList* list, ID3D12Resource* r, D3D12_RESOURCE_STATES from, D3D12_RESOURCE_STATES to) {
    D3D12_RESOURCE_BARRIER b{};
    b.Type = D3D12_RESOURCE_BARRIER_TYPE_TRANSITION;
    b.Transition = {r, D3D12_RESOURCE_BARRIER_ALL_SUBRESOURCES, from, to};
    list->ResourceBarrier(1, &b);
}
