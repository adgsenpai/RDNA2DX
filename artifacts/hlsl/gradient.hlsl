// Generated from gfx1030 machine bytes. Each instruction retains its byte PC.
cbuffer Constants : register(b0) { uint4 cb[4]; }
RWTexture2D<float4> image : register(u0);
RWByteAddressBuffer raw : register(u1);
float rd_add(float x, float y) { precise float z = x+y; return z; }
float rd_sub(float x, float y) { precise float z = x-y; return z; }
float rd_subrev(float x, float y) { precise float z = y-x; return z; }
float rd_mul(float x, float y) { precise float z = x*y; return z; }
uint rd_u32(float x) { return isnan(x) || x <= 0.0 ? 0u : (x >= 4294967296.0 ? 0xffffffffu : uint(x)); }
uint rd_i32(float x) { return isnan(x) ? 0u : (x >= 2147483648.0 ? 0x7fffffffu : (x <= -2147483648.0 ? 0x80000000u : asuint(int(x)))); }
[WaveSize(32)]
[numthreads(32,1,1)]
void main(uint3 group : SV_GroupID) {
    uint lane = WaveGetLaneIndex(), laneBit = 1u << lane;
    uint2 tid = uint2(group.x * 32u + lane, group.y);
    bool inside = all(tid < cb[0].xy);
    uint exec_lo = WaveActiveBallot(inside).x, vcc_lo = 0u, scc = 0u;
    bool laneVcc = false;
    uint s0 = cb[0][0];
    uint s16 = 0u;
    uint s17 = 0u;
    uint v0 = tid.x;
    uint v1 = tid.y;
    uint v2 = 0u;
    uint v3 = 0u;
    uint v4 = 0u;
    uint v5 = 0u;
    // 0000  v_mul_lo_u32 v2, s0, v1
    v2 = (s0 * v1);
    // 0008  v_add_nc_u32_e32 v2, v0, v2
    v2 = (v0 + v2);
    // 000c  v_lshlrev_b32_e32 v2, 2, v2
    v2 = asuint(v2 << (0x00000002u & 31u));
    // 0010  v_and_b32_e32 v3, 0xff, v0
    v3 = (0x000000ffu & v0);
    // 0018  v_and_b32_e32 v4, 0xff, v1
    v4 = (0x000000ffu & v1);
    // 0020  v_xor_b32_e32 v5, v3, v4
    v5 = (v3 ^ v4);
    // 0024  v_lshlrev_b32_e32 v4, 8, v4
    v4 = asuint(v4 << (0x00000008u & 31u));
    // 0028  v_lshlrev_b32_e32 v5, 16, v5
    v5 = asuint(v5 << (0x00000010u & 31u));
    // 002c  v_or_b32_e32 v3, v3, v4
    v3 = (v3 | v4);
    // 0030  v_or_b32_e32 v3, v3, v5
    v3 = (v3 | v5);
    // 0034  v_or_b32_e32 v3, 0xff000000, v3
    v3 = (0xff000000u | v3);
    // 003c  global_store_dword v2, v3, s[16:17]
    {
        uint64_t addr = (uint64_t(s17) << 32) + s16 + v2 + (0);
        uint word = uint(addr) >> 2;
        uint2 xy = uint2(word % cb[0].x, word / cb[0].x);
        if (inside && addr <= 0xffffffffu && (addr & 3u) == 0u && xy.y < cb[0].y) image[xy] = float4((v3 >> uint4(0,8,16,24)) & 255u) / 255.0;
    }
    // 0044  s_endpgm
    return;
}
