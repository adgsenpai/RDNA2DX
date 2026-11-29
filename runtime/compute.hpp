#pragma once
#include "device.hpp"
#include <array>

struct Frame {
    std::array<uint32_t, 16> constants{};
    Frame(unsigned width, unsigned height, unsigned steps, unsigned flags, double time);
};

struct Compute {
    Device& d;
    Com<ID3D12RootSignature> root;
    Com<ID3D12PipelineState> pipeline;
    Com<ID3D12Resource> texture, raw, textureReadback, rawReadback, timestamps;
    Com<ID3D12DescriptorHeap> views;
    Com<ID3D12QueryHeap> queries;
    D3D12_PLACED_SUBRESOURCE_FOOTPRINT footprint{};
    UINT64 frequency = 0;
    unsigned width, height;

    Compute(Device& d, const std::string& shader, unsigned width, unsigned height);
    double render(const Frame& frame, ID3D12Resource* backbuffer, bool copyImage, bool copyArithmetic);
    void save(const std::string& path);
    std::array<float, 2> arithmeticResult();
};
