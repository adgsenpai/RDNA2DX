#include "compute.hpp"
#include <cmath>
#include <cstring>
#include <fstream>
#include <stdexcept>

Frame::Frame(unsigned width, unsigned height, unsigned steps, unsigned flags, double time) {
    constants = {width, height, steps, flags};
    float tilt = static_cast<float>(.86 + .36 * std::sin(.7 * time));
    float lx = static_cast<float>(-.6 * std::cos(.8 * time));
    float ly = .8f;
    float lz = static_cast<float>(-.5 + .3 * std::sin(.8 * time));
    float length = std::sqrt(lx*lx + ly*ly + lz*lz);
    float floats[] = {static_cast<float>(time), std::cos(tilt), std::sin(tilt), lx/length, ly/length, lz/length};
    std::memcpy(constants.data() + 4, floats, sizeof(floats));
}

Compute::Compute(Device& device, const std::string& shader, unsigned w, unsigned h) : d(device), width(w), height(h) {
    D3D12_ROOT_PARAMETER params[2]{};
    params[0].ParameterType = D3D12_ROOT_PARAMETER_TYPE_32BIT_CONSTANTS;
    params[0].Constants = {0, 0, 16};
    D3D12_DESCRIPTOR_RANGE range{D3D12_DESCRIPTOR_RANGE_TYPE_UAV, 2, 0, 0, 0};
    params[1].ParameterType = D3D12_ROOT_PARAMETER_TYPE_DESCRIPTOR_TABLE;
    params[1].DescriptorTable = {1, &range};
    root = d.root(params, 2);
    pipeline = d.pipeline(root.Get(), shader);

    D3D12_RESOURCE_DESC tex{};
    tex.Dimension = D3D12_RESOURCE_DIMENSION_TEXTURE2D;
    tex.Width = w;
    tex.Height = h;
    tex.DepthOrArraySize = tex.MipLevels = tex.SampleDesc.Count = 1;
    tex.Format = DXGI_FORMAT_R8G8B8A8_UNORM;
    tex.Flags = D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS;
    texture = d.resource(tex, D3D12_HEAP_TYPE_DEFAULT, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
    UINT64 bytes = 0;
    d.gpu->GetCopyableFootprints(&tex, 0, 1, 0, &footprint, nullptr, nullptr, &bytes);
    textureReadback = d.buffer(bytes, D3D12_HEAP_TYPE_READBACK, D3D12_RESOURCE_STATE_COPY_DEST);
    raw = d.buffer(64, D3D12_HEAP_TYPE_DEFAULT, D3D12_RESOURCE_STATE_UNORDERED_ACCESS, D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS);
    rawReadback = d.buffer(64, D3D12_HEAP_TYPE_READBACK, D3D12_RESOURCE_STATE_COPY_DEST);
    timestamps = d.buffer(16, D3D12_HEAP_TYPE_READBACK, D3D12_RESOURCE_STATE_COPY_DEST);

    D3D12_DESCRIPTOR_HEAP_DESC dh{};
    dh.Type = D3D12_DESCRIPTOR_HEAP_TYPE_CBV_SRV_UAV;
    dh.NumDescriptors = 2;
    dh.Flags = D3D12_DESCRIPTOR_HEAP_FLAG_SHADER_VISIBLE;
    check(d.gpu->CreateDescriptorHeap(&dh, IID_PPV_ARGS(&views)), "CreateDescriptorHeap");
    auto cpu = views->GetCPUDescriptorHandleForHeapStart();
    D3D12_UNORDERED_ACCESS_VIEW_DESC uav{};
    uav.Format = tex.Format;
    uav.ViewDimension = D3D12_UAV_DIMENSION_TEXTURE2D;
    d.gpu->CreateUnorderedAccessView(texture.Get(), nullptr, &uav, cpu);
    cpu.ptr += d.gpu->GetDescriptorHandleIncrementSize(dh.Type);
    uav = {};
    uav.Format = DXGI_FORMAT_R32_TYPELESS;
    uav.ViewDimension = D3D12_UAV_DIMENSION_BUFFER;
    uav.Buffer.NumElements = 16;
    uav.Buffer.Flags = D3D12_BUFFER_UAV_FLAG_RAW;
    d.gpu->CreateUnorderedAccessView(raw.Get(), nullptr, &uav, cpu);

    D3D12_QUERY_HEAP_DESC q{};
    q.Type = D3D12_QUERY_HEAP_TYPE_TIMESTAMP;
    q.Count = 2;
    check(d.gpu->CreateQueryHeap(&q, IID_PPV_ARGS(&queries)), "CreateQueryHeap");
    check(d.queue->GetTimestampFrequency(&frequency), "GetTimestampFrequency");
    if (!frequency) throw std::runtime_error("Zero timestamp frequency");
}

double Compute::render(const Frame& frame, ID3D12Resource* backbuffer, bool copyImage, bool copyArithmetic) {
    d.begin();
    auto* list = d.list.Get();
    list->SetComputeRootSignature(root.Get());
    list->SetPipelineState(pipeline.Get());
    ID3D12DescriptorHeap* heaps[]{views.Get()};
    list->SetDescriptorHeaps(1, heaps);
    list->SetComputeRoot32BitConstants(0, 16, frame.constants.data(), 0);
    list->SetComputeRootDescriptorTable(1, views->GetGPUDescriptorHandleForHeapStart());
    D3D12_RESOURCE_BARRIER order{};
    order.Type = D3D12_RESOURCE_BARRIER_TYPE_UAV;
    list->ResourceBarrier(1, &order);
    list->EndQuery(queries.Get(), D3D12_QUERY_TYPE_TIMESTAMP, 0);
    list->Dispatch((width + 31) / 32, height, 1);
    list->EndQuery(queries.Get(), D3D12_QUERY_TYPE_TIMESTAMP, 1);
    list->ResolveQueryData(queries.Get(), D3D12_QUERY_TYPE_TIMESTAMP, 0, 2, timestamps.Get(), 0);

    if (copyImage || backbuffer) {
        transition(list, texture.Get(), D3D12_RESOURCE_STATE_UNORDERED_ACCESS, D3D12_RESOURCE_STATE_COPY_SOURCE);
        if (copyImage) {
            D3D12_TEXTURE_COPY_LOCATION dst{};
            dst.pResource = textureReadback.Get();
            dst.Type = D3D12_TEXTURE_COPY_TYPE_PLACED_FOOTPRINT;
            dst.PlacedFootprint = footprint;
            D3D12_TEXTURE_COPY_LOCATION src{};
            src.pResource = texture.Get();
            src.Type = D3D12_TEXTURE_COPY_TYPE_SUBRESOURCE_INDEX;
            list->CopyTextureRegion(&dst, 0, 0, 0, &src, nullptr);
        }
        if (backbuffer) {
            transition(list, backbuffer, D3D12_RESOURCE_STATE_PRESENT, D3D12_RESOURCE_STATE_COPY_DEST);
            list->CopyResource(backbuffer, texture.Get());
            transition(list, backbuffer, D3D12_RESOURCE_STATE_COPY_DEST, D3D12_RESOURCE_STATE_PRESENT);
        }
        transition(list, texture.Get(), D3D12_RESOURCE_STATE_COPY_SOURCE, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
    }
    if (copyArithmetic) {
        transition(list, raw.Get(), D3D12_RESOURCE_STATE_UNORDERED_ACCESS, D3D12_RESOURCE_STATE_COPY_SOURCE);
        list->CopyResource(rawReadback.Get(), raw.Get());
        transition(list, raw.Get(), D3D12_RESOURCE_STATE_COPY_SOURCE, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
    }
    d.submit();
    void* values;
    D3D12_RANGE used{0, 16}, none{};
    check(timestamps->Map(0, &used, &values), "Map GPU time");
    UINT64 t[2];
    std::memcpy(t, values, sizeof(t));
    timestamps->Unmap(0, &none);
    return static_cast<double>(t[1] - t[0]) * 1000.0 / frequency;
}

void Compute::save(const std::string& path) {
    std::ofstream out(path, std::ios::binary);
    if (!out) throw std::runtime_error("Cannot write PPM: " + path);
    out << "P6\n" << width << ' ' << height << "\n255\n";
    void* data;
    D3D12_RANGE none{};
    check(textureReadback->Map(0, nullptr, &data), "Map screenshot");
    const auto* row = static_cast<const uint8_t*>(data) + footprint.Offset;
    std::vector<char> rgb(width * 3);
    for (unsigned y = 0; y < height; ++y) {
        for (unsigned x = 0; x < width; ++x) std::memcpy(rgb.data() + x * 3, row + x * 4, 3);
        out.write(rgb.data(), rgb.size());
        row += footprint.Footprint.RowPitch;
    }
    textureReadback->Unmap(0, &none);
    out.close();
    if (!out) throw std::runtime_error("Incomplete PPM: " + path);
}

std::array<float, 2> Compute::arithmeticResult() {
    std::array<float, 2> result{};
    void* data;
    D3D12_RANGE used{0, 8}, none{};
    check(rawReadback->Map(0, &used, &data), "Map arithmetic output");
    std::memcpy(result.data(), data, 8);
    rawReadback->Unmap(0, &none);
    return result;
}
