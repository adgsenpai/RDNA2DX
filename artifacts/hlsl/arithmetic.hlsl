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
    uint v0 = tid.x;
    uint v1 = cb[2][2];
    uint v2 = cb[2][3];
    uint v3 = 0u;
    // 0000  v_add_f32_e32 v0, v1, v2
    v0 = asuint(rd_add(asfloat(v1), asfloat(v2)));
    // 0004  v_mul_f32_e32 v3, v0, v2
    v3 = asuint(rd_mul(asfloat(v0), asfloat(v2)));
    // 0008  s_endpgm
    if (all(tid == 0u)) raw.Store(0u, v0);
    if (all(tid == 0u)) raw.Store(4u, v3);
    return;
}
