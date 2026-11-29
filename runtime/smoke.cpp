#include "device.hpp"
#include <iostream>
#include <stdexcept>
int main(int argc, char** argv) try {
    if (argc != 2) throw std::runtime_error("Usage: smoke.exe smoke.dxil");
    Device d;
    D3D12_ROOT_PARAMETER p{};
    p.ParameterType = D3D12_ROOT_PARAMETER_TYPE_UAV;
    auto root = d.root(&p, 1);
    auto pipeline = d.pipeline(root.Get(), argv[1]);
    auto output = d.buffer(4, D3D12_HEAP_TYPE_DEFAULT, D3D12_RESOURCE_STATE_UNORDERED_ACCESS, D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS);
    auto readback = d.buffer(4, D3D12_HEAP_TYPE_READBACK, D3D12_RESOURCE_STATE_COPY_DEST);
    d.begin();
    d.list->SetPipelineState(pipeline.Get());
    d.list->SetComputeRootSignature(root.Get());
    d.list->SetComputeRootUnorderedAccessView(0, output->GetGPUVirtualAddress());
    d.list->Dispatch(1, 1, 1);
    transition(d.list.Get(), output.Get(), D3D12_RESOURCE_STATE_UNORDERED_ACCESS, D3D12_RESOURCE_STATE_COPY_SOURCE);
    d.list->CopyResource(readback.Get(), output.Get());
    d.submit();
    void* data;
    D3D12_RANGE range{0, 4};
    check(readback->Map(0, &range, &data), "Map readback");
    auto value = *static_cast<uint32_t*>(data);
    D3D12_RANGE none{};
    readback->Unmap(0, &none);
    std::cout << "adapter=" << d.name << " compute_readback=0x" << std::hex << value << std::endl;
    return value == 0x1234abcd ? 0 : 1;
} catch (const std::exception& error) { std::cerr << error.what() << std::endl; return 1; }
