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
    uint s1 = cb[0][1];
    uint s16 = 0u;
    uint s17 = 0u;
    uint s2 = cb[0][2];
    uint s20 = 0u;
    uint s3 = cb[0][3];
    uint s5 = cb[1][1];
    uint s6 = cb[1][2];
    uint s7 = cb[1][3];
    uint s8 = cb[2][0];
    uint s9 = cb[2][1];
    uint v0 = tid.x;
    uint v1 = tid.y;
    uint v10 = 0u;
    uint v11 = 0u;
    uint v12 = 0u;
    uint v13 = 0u;
    uint v14 = 0u;
    uint v15 = 0u;
    uint v16 = 0u;
    uint v17 = 0u;
    uint v2 = 0u;
    uint v20 = 0u;
    uint v21 = 0u;
    uint v22 = 0u;
    uint v23 = 0u;
    uint v24 = 0u;
    uint v25 = 0u;
    uint v26 = 0u;
    uint v27 = 0u;
    uint v28 = 0u;
    uint v29 = 0u;
    uint v3 = 0u;
    uint v30 = 0u;
    uint v31 = 0u;
    uint v35 = 0u;
    uint v36 = 0u;
    uint v37 = 0u;
    uint v38 = 0u;
    uint v39 = 0u;
    uint v4 = 0u;
    uint v40 = 0u;
    uint v41 = 0u;
    uint v48 = 0u;
    uint v49 = 0u;
    uint v5 = 0u;
    uint v50 = 0u;
    uint v51 = 0u;
    uint v52 = 0u;
    uint v53 = 0u;
    uint v54 = 0u;
    uint v55 = 0u;
    uint v56 = 0u;
    uint v57 = 0u;
    uint v58 = 0u;
    uint v59 = 0u;
    uint v6 = 0u;
    uint v60 = 0u;
    uint v61 = 0u;
    uint v65 = 0u;
    uint v66 = 0u;
    uint v67 = 0u;
    uint v7 = 0u;
    uint v8 = 0u;
    // 0000  v_mul_lo_u32 v2, s0, v1
    v2 = (s0 * v1);
    // 0008  v_add_nc_u32_e32 v2, v0, v2
    v2 = (v0 + v2);
    // 000c  v_lshlrev_b32_e32 v2, 2, v2
    v2 = asuint(v2 << (0x00000002u & 31u));
    // 0010  v_cvt_f32_u32_e32 v3, s1
    v3 = asuint(float(s1));
    // 0014  v_rcp_f32_e32 v3, v3
    v3 = asuint(rcp(asfloat(v3)));
    // 0018  v_mul_f32_e32 v3, 0x3ef0a3d7, v3
    v3 = asuint(rd_mul(asfloat(0x3ef0a3d7u), asfloat(v3)));
    // 0020  v_cvt_f32_u32_e32 v4, v0
    v4 = asuint(float(v0));
    // 0024  v_cvt_f32_u32_e32 v5, v1
    v5 = asuint(float(v1));
    // 0028  v_cvt_f32_u32_e32 v38, s0
    v38 = asuint(float(s0));
    // 002c  v_cvt_f32_u32_e32 v39, s1
    v39 = asuint(float(s1));
    // 0030  v_mul_f32_e32 v4, 2.0, v4
    v4 = asuint(rd_mul(asfloat(0x40000000u), asfloat(v4)));
    // 0034  v_add_f32_e32 v4, 1.0, v4
    v4 = asuint(rd_add(asfloat(0x3f800000u), asfloat(v4)));
    // 0038  v_sub_f32_e32 v4, v4, v38
    v4 = asuint(rd_sub(asfloat(v4), asfloat(v38)));
    // 003c  v_mul_f32_e32 v4, v3, v4
    v4 = asuint(rd_mul(asfloat(v3), asfloat(v4)));
    // 0040  v_mul_f32_e32 v5, 2.0, v5
    v5 = asuint(rd_mul(asfloat(0x40000000u), asfloat(v5)));
    // 0044  v_add_f32_e32 v5, 1.0, v5
    v5 = asuint(rd_add(asfloat(0x3f800000u), asfloat(v5)));
    // 0048  v_sub_f32_e32 v5, v39, v5
    v5 = asuint(rd_sub(asfloat(v39), asfloat(v5)));
    // 004c  v_mul_f32_e32 v5, v3, v5
    v5 = asuint(rd_mul(asfloat(v3), asfloat(v5)));
    // 0050  v_mul_f32_e32 v6, 0x3e4ccccd, v5
    v6 = asuint(rd_mul(asfloat(0x3e4ccccdu), asfloat(v5)));
    // 0058  v_add_f32_e32 v6, 1.0, v6
    v6 = asuint(rd_add(asfloat(0x3f800000u), asfloat(v6)));
    // 005c  v_add_f32_e32 v5, 0xbe4ccccd, v5
    v5 = asuint(rd_add(asfloat(0xbe4ccccdu), asfloat(v5)));
    // 0064  v_mul_f32_e32 v55, v4, v4
    v55 = asuint(rd_mul(asfloat(v4), asfloat(v4)));
    // 0068  v_mul_f32_e32 v56, v5, v5
    v56 = asuint(rd_mul(asfloat(v5), asfloat(v5)));
    // 006c  v_add_f32_e32 v55, v55, v56
    v55 = asuint(rd_add(asfloat(v55), asfloat(v56)));
    // 0070  v_mul_f32_e32 v56, v6, v6
    v56 = asuint(rd_mul(asfloat(v6), asfloat(v6)));
    // 0074  v_add_f32_e32 v57, v55, v56
    v57 = asuint(rd_add(asfloat(v55), asfloat(v56)));
    // 0078  v_max_f32_e32 v57, 0x2b8cbccc, v57
    v57 = asuint(max(asfloat(0x2b8cbcccu), asfloat(v57)));
    // 0080  v_rsq_f32_e32 v57, v57
    v57 = asuint(rsqrt(asfloat(v57)));
    // 0084  v_mul_f32_e32 v4, v4, v57
    v4 = asuint(rd_mul(asfloat(v4), asfloat(v57)));
    // 0088  v_mul_f32_e32 v5, v5, v57
    v5 = asuint(rd_mul(asfloat(v5), asfloat(v57)));
    // 008c  v_mul_f32_e32 v6, v6, v57
    v6 = asuint(rd_mul(asfloat(v6), asfloat(v57)));
    // 0090  v_mov_b32_e32 v38, s5
    v38 = s5;
    // 0094  v_mul_f32_e32 v65, 0xbed8616c, v38
    v65 = asuint(rd_mul(asfloat(0xbed8616cu), asfloat(v38)));
    // 009c  v_mul_f32_e32 v66, 0x3f6803ca, v38
    v66 = asuint(rd_mul(asfloat(0x3f6803cau), asfloat(v38)));
    // 00a4  v_sub_f32_e64 v67, 0, s6
    v67 = asuint(rd_sub(asfloat(0x00000000u), asfloat(s6)));
    // 00ac  v_sub_f32_e32 v8, 0, v5
    v8 = asuint(rd_sub(asfloat(0x00000000u), asfloat(v5)));
    // 00b0  v_max_f32_e32 v8, 0x38d1b717, v8
    v8 = asuint(max(asfloat(0x38d1b717u), asfloat(v8)));
    // 00b8  v_rcp_f32_e32 v8, v8
    v8 = asuint(rcp(asfloat(v8)));
    // 00bc  v_mul_f32_e32 v8, 0x40166666, v8
    v8 = asuint(rd_mul(asfloat(0x40166666u), asfloat(v8)));
    // 00c4  v_min_f32_e32 v8, 0x41600000, v8
    v8 = asuint(min(asfloat(0x41600000u), asfloat(v8)));
    // 00cc  v_mov_b32_e32 v7, 0
    v7 = 0x00000000u;
    // 00d0  s_mov_b32 s20, s2
    s20 = s2;
    [loop] do {
        // 00d4  v_mul_f32_e32 v10, v4, v7
        v10 = asuint(rd_mul(asfloat(v4), asfloat(v7)));
        // 00d8  v_mul_f32_e32 v11, v5, v7
        v11 = asuint(rd_mul(asfloat(v5), asfloat(v7)));
        // 00dc  v_add_f32_e32 v11, 1.0, v11
        v11 = asuint(rd_add(asfloat(0x3f800000u), asfloat(v11)));
        // 00e0  v_mul_f32_e32 v12, v6, v7
        v12 = asuint(rd_mul(asfloat(v6), asfloat(v7)));
        // 00e4  v_add_f32_e32 v12, -4.0, v12
        v12 = asuint(rd_add(asfloat(0xc0800000u), asfloat(v12)));
        // 00e8  v_mul_f32_e32 v55, v10, v10
        v55 = asuint(rd_mul(asfloat(v10), asfloat(v10)));
        // 00ec  v_mul_f32_e32 v56, v11, v11
        v56 = asuint(rd_mul(asfloat(v11), asfloat(v11)));
        // 00f0  v_add_f32_e32 v55, v55, v56
        v55 = asuint(rd_add(asfloat(v55), asfloat(v56)));
        // 00f4  v_mul_f32_e32 v56, v12, v12
        v56 = asuint(rd_mul(asfloat(v12), asfloat(v12)));
        // 00f8  v_add_f32_e32 v58, v55, v56
        v58 = asuint(rd_add(asfloat(v55), asfloat(v56)));
        // 00fc  v_mul_f32_e32 v55, v10, v65
        v55 = asuint(rd_mul(asfloat(v10), asfloat(v65)));
        // 0100  v_mul_f32_e32 v56, v11, v66
        v56 = asuint(rd_mul(asfloat(v11), asfloat(v66)));
        // 0104  v_add_f32_e32 v55, v55, v56
        v55 = asuint(rd_add(asfloat(v55), asfloat(v56)));
        // 0108  v_mul_f32_e32 v56, v12, v67
        v56 = asuint(rd_mul(asfloat(v12), asfloat(v67)));
        // 010c  v_add_f32_e32 v59, v55, v56
        v59 = asuint(rd_add(asfloat(v55), asfloat(v56)));
        // 0110  v_mul_f32_e32 v59, v59, v59
        v59 = asuint(rd_mul(asfloat(v59), asfloat(v59)));
        // 0114  v_sub_f32_e32 v58, v58, v59
        v58 = asuint(rd_sub(asfloat(v58), asfloat(v59)));
        // 0118  v_max_f32_e32 v58, 0, v58
        v58 = asuint(max(asfloat(0x00000000u), asfloat(v58)));
        // 011c  v_sqrt_f32_e32 v58, v58
        v58 = asuint(sqrt(asfloat(v58)));
        // 0120  v_add_f32_e32 v58, -1.0, v58
        v58 = asuint(rd_add(asfloat(0xbf800000u), asfloat(v58)));
        // 0124  v_mul_f32_e32 v58, v58, v58
        v58 = asuint(rd_mul(asfloat(v58), asfloat(v58)));
        // 0128  v_add_f32_e32 v58, v58, v59
        v58 = asuint(rd_add(asfloat(v58), asfloat(v59)));
        // 012c  v_sqrt_f32_e32 v58, v58
        v58 = asuint(sqrt(asfloat(v58)));
        // 0130  v_add_f32_e32 v13, 0xbeb33333, v58
        v13 = asuint(rd_add(asfloat(0xbeb33333u), asfloat(v58)));
        // 0138  v_cmp_gt_f32_e64 vcc_lo, v13, 0x3a83126f
        laneVcc = (inside && (asfloat(v13) > asfloat(0x3a83126fu)));
        // 0144  v_cndmask_b32_e32 v39, 0, v13, vcc_lo
        v39 = (laneVcc ? v13 : 0x00000000u);
        // 0148  v_add_f32_e32 v7, v39, v7
        v7 = asuint(rd_add(asfloat(v39), asfloat(v7)));
        // 014c  v_min_f32_e32 v7, v7, v8
        v7 = asuint(min(asfloat(v7), asfloat(v8)));
        // 0150  s_sub_u32 s20, s20, 1
        { uint value = (s20 - 0x00000001u); uint flag = uint(s20 < 0x00000001u); s20 = value; scc = flag; }
        // 0154  s_cmp_lg_u32 s20, 0
        scc = uint((uint(s20) != uint(0x00000000u)));
    } while (scc != 0u); // 0158 s_cbranch_scc1 65502
    // 015c  v_mul_f32_e32 v10, v4, v7
    v10 = asuint(rd_mul(asfloat(v4), asfloat(v7)));
    // 0160  v_mul_f32_e32 v11, v5, v7
    v11 = asuint(rd_mul(asfloat(v5), asfloat(v7)));
    // 0164  v_add_f32_e32 v11, 1.0, v11
    v11 = asuint(rd_add(asfloat(0x3f800000u), asfloat(v11)));
    // 0168  v_mul_f32_e32 v12, v6, v7
    v12 = asuint(rd_mul(asfloat(v6), asfloat(v7)));
    // 016c  v_add_f32_e32 v12, -4.0, v12
    v12 = asuint(rd_add(asfloat(0xc0800000u), asfloat(v12)));
    // 0170  v_mul_f32_e32 v55, v10, v10
    v55 = asuint(rd_mul(asfloat(v10), asfloat(v10)));
    // 0174  v_mul_f32_e32 v56, v11, v11
    v56 = asuint(rd_mul(asfloat(v11), asfloat(v11)));
    // 0178  v_add_f32_e32 v55, v55, v56
    v55 = asuint(rd_add(asfloat(v55), asfloat(v56)));
    // 017c  v_mul_f32_e32 v56, v12, v12
    v56 = asuint(rd_mul(asfloat(v12), asfloat(v12)));
    // 0180  v_add_f32_e32 v58, v55, v56
    v58 = asuint(rd_add(asfloat(v55), asfloat(v56)));
    // 0184  v_mul_f32_e32 v55, v10, v65
    v55 = asuint(rd_mul(asfloat(v10), asfloat(v65)));
    // 0188  v_mul_f32_e32 v56, v11, v66
    v56 = asuint(rd_mul(asfloat(v11), asfloat(v66)));
    // 018c  v_add_f32_e32 v55, v55, v56
    v55 = asuint(rd_add(asfloat(v55), asfloat(v56)));
    // 0190  v_mul_f32_e32 v56, v12, v67
    v56 = asuint(rd_mul(asfloat(v12), asfloat(v67)));
    // 0194  v_add_f32_e32 v59, v55, v56
    v59 = asuint(rd_add(asfloat(v55), asfloat(v56)));
    // 0198  v_mul_f32_e32 v59, v59, v59
    v59 = asuint(rd_mul(asfloat(v59), asfloat(v59)));
    // 019c  v_sub_f32_e32 v58, v58, v59
    v58 = asuint(rd_sub(asfloat(v58), asfloat(v59)));
    // 01a0  v_max_f32_e32 v58, 0, v58
    v58 = asuint(max(asfloat(0x00000000u), asfloat(v58)));
    // 01a4  v_sqrt_f32_e32 v58, v58
    v58 = asuint(sqrt(asfloat(v58)));
    // 01a8  v_add_f32_e32 v58, -1.0, v58
    v58 = asuint(rd_add(asfloat(0xbf800000u), asfloat(v58)));
    // 01ac  v_mul_f32_e32 v58, v58, v58
    v58 = asuint(rd_mul(asfloat(v58), asfloat(v58)));
    // 01b0  v_add_f32_e32 v58, v58, v59
    v58 = asuint(rd_add(asfloat(v58), asfloat(v59)));
    // 01b4  v_sqrt_f32_e32 v58, v58
    v58 = asuint(sqrt(asfloat(v58)));
    // 01b8  v_add_f32_e32 v13, 0xbeb33333, v58
    v13 = asuint(rd_add(asfloat(0xbeb33333u), asfloat(v58)));
    // 01c0  v_cmp_le_f32_e64 vcc_lo, v13, 0x3a83126f
    laneVcc = (inside && (asfloat(v13) <= asfloat(0x3a83126fu)));
    // 01cc  v_cndmask_b32_e64 v17, 0, 1, vcc_lo
    v17 = (laneVcc ? 0x00000001u : 0x00000000u);
    // 01d4  v_cmp_lt_f32_e32 vcc_lo, v7, v8
    laneVcc = (inside && (asfloat(v7) < asfloat(v8)));
    // 01d8  v_cndmask_b32_e32 v17, 0, v17, vcc_lo
    v17 = (laneVcc ? v17 : 0x00000000u);
    // 01dc  v_add_f32_e32 v38, 0x3b83126f, v10
    v38 = asuint(rd_add(asfloat(0x3b83126fu), asfloat(v10)));
    // 01e4  v_mul_f32_e32 v55, v38, v38
    v55 = asuint(rd_mul(asfloat(v38), asfloat(v38)));
    // 01e8  v_mul_f32_e32 v56, v11, v11
    v56 = asuint(rd_mul(asfloat(v11), asfloat(v11)));
    // 01ec  v_add_f32_e32 v55, v55, v56
    v55 = asuint(rd_add(asfloat(v55), asfloat(v56)));
    // 01f0  v_mul_f32_e32 v56, v12, v12
    v56 = asuint(rd_mul(asfloat(v12), asfloat(v12)));
    // 01f4  v_add_f32_e32 v58, v55, v56
    v58 = asuint(rd_add(asfloat(v55), asfloat(v56)));
    // 01f8  v_mul_f32_e32 v55, v38, v65
    v55 = asuint(rd_mul(asfloat(v38), asfloat(v65)));
    // 01fc  v_mul_f32_e32 v56, v11, v66
    v56 = asuint(rd_mul(asfloat(v11), asfloat(v66)));
    // 0200  v_add_f32_e32 v55, v55, v56
    v55 = asuint(rd_add(asfloat(v55), asfloat(v56)));
    // 0204  v_mul_f32_e32 v56, v12, v67
    v56 = asuint(rd_mul(asfloat(v12), asfloat(v67)));
    // 0208  v_add_f32_e32 v59, v55, v56
    v59 = asuint(rd_add(asfloat(v55), asfloat(v56)));
    // 020c  v_mul_f32_e32 v59, v59, v59
    v59 = asuint(rd_mul(asfloat(v59), asfloat(v59)));
    // 0210  v_sub_f32_e32 v58, v58, v59
    v58 = asuint(rd_sub(asfloat(v58), asfloat(v59)));
    // 0214  v_max_f32_e32 v58, 0, v58
    v58 = asuint(max(asfloat(0x00000000u), asfloat(v58)));
    // 0218  v_sqrt_f32_e32 v58, v58
    v58 = asuint(sqrt(asfloat(v58)));
    // 021c  v_add_f32_e32 v58, -1.0, v58
    v58 = asuint(rd_add(asfloat(0xbf800000u), asfloat(v58)));
    // 0220  v_mul_f32_e32 v58, v58, v58
    v58 = asuint(rd_mul(asfloat(v58), asfloat(v58)));
    // 0224  v_add_f32_e32 v58, v58, v59
    v58 = asuint(rd_add(asfloat(v58), asfloat(v59)));
    // 0228  v_sqrt_f32_e32 v58, v58
    v58 = asuint(sqrt(asfloat(v58)));
    // 022c  v_add_f32_e32 v14, 0xbeb33333, v58
    v14 = asuint(rd_add(asfloat(0xbeb33333u), asfloat(v58)));
    // 0234  v_sub_f32_e32 v14, v14, v13
    v14 = asuint(rd_sub(asfloat(v14), asfloat(v13)));
    // 0238  v_add_f32_e32 v38, 0x3b83126f, v11
    v38 = asuint(rd_add(asfloat(0x3b83126fu), asfloat(v11)));
    // 0240  v_mul_f32_e32 v55, v10, v10
    v55 = asuint(rd_mul(asfloat(v10), asfloat(v10)));
    // 0244  v_mul_f32_e32 v56, v38, v38
    v56 = asuint(rd_mul(asfloat(v38), asfloat(v38)));
    // 0248  v_add_f32_e32 v55, v55, v56
    v55 = asuint(rd_add(asfloat(v55), asfloat(v56)));
    // 024c  v_mul_f32_e32 v56, v12, v12
    v56 = asuint(rd_mul(asfloat(v12), asfloat(v12)));
    // 0250  v_add_f32_e32 v58, v55, v56
    v58 = asuint(rd_add(asfloat(v55), asfloat(v56)));
    // 0254  v_mul_f32_e32 v55, v10, v65
    v55 = asuint(rd_mul(asfloat(v10), asfloat(v65)));
    // 0258  v_mul_f32_e32 v56, v38, v66
    v56 = asuint(rd_mul(asfloat(v38), asfloat(v66)));
    // 025c  v_add_f32_e32 v55, v55, v56
    v55 = asuint(rd_add(asfloat(v55), asfloat(v56)));
    // 0260  v_mul_f32_e32 v56, v12, v67
    v56 = asuint(rd_mul(asfloat(v12), asfloat(v67)));
    // 0264  v_add_f32_e32 v59, v55, v56
    v59 = asuint(rd_add(asfloat(v55), asfloat(v56)));
    // 0268  v_mul_f32_e32 v59, v59, v59
    v59 = asuint(rd_mul(asfloat(v59), asfloat(v59)));
    // 026c  v_sub_f32_e32 v58, v58, v59
    v58 = asuint(rd_sub(asfloat(v58), asfloat(v59)));
    // 0270  v_max_f32_e32 v58, 0, v58
    v58 = asuint(max(asfloat(0x00000000u), asfloat(v58)));
    // 0274  v_sqrt_f32_e32 v58, v58
    v58 = asuint(sqrt(asfloat(v58)));
    // 0278  v_add_f32_e32 v58, -1.0, v58
    v58 = asuint(rd_add(asfloat(0xbf800000u), asfloat(v58)));
    // 027c  v_mul_f32_e32 v58, v58, v58
    v58 = asuint(rd_mul(asfloat(v58), asfloat(v58)));
    // 0280  v_add_f32_e32 v58, v58, v59
    v58 = asuint(rd_add(asfloat(v58), asfloat(v59)));
    // 0284  v_sqrt_f32_e32 v58, v58
    v58 = asuint(sqrt(asfloat(v58)));
    // 0288  v_add_f32_e32 v15, 0xbeb33333, v58
    v15 = asuint(rd_add(asfloat(0xbeb33333u), asfloat(v58)));
    // 0290  v_sub_f32_e32 v15, v15, v13
    v15 = asuint(rd_sub(asfloat(v15), asfloat(v13)));
    // 0294  v_add_f32_e32 v38, 0x3b83126f, v12
    v38 = asuint(rd_add(asfloat(0x3b83126fu), asfloat(v12)));
    // 029c  v_mul_f32_e32 v55, v10, v10
    v55 = asuint(rd_mul(asfloat(v10), asfloat(v10)));
    // 02a0  v_mul_f32_e32 v56, v11, v11
    v56 = asuint(rd_mul(asfloat(v11), asfloat(v11)));
    // 02a4  v_add_f32_e32 v55, v55, v56
    v55 = asuint(rd_add(asfloat(v55), asfloat(v56)));
    // 02a8  v_mul_f32_e32 v56, v38, v38
    v56 = asuint(rd_mul(asfloat(v38), asfloat(v38)));
    // 02ac  v_add_f32_e32 v58, v55, v56
    v58 = asuint(rd_add(asfloat(v55), asfloat(v56)));
    // 02b0  v_mul_f32_e32 v55, v10, v65
    v55 = asuint(rd_mul(asfloat(v10), asfloat(v65)));
    // 02b4  v_mul_f32_e32 v56, v11, v66
    v56 = asuint(rd_mul(asfloat(v11), asfloat(v66)));
    // 02b8  v_add_f32_e32 v55, v55, v56
    v55 = asuint(rd_add(asfloat(v55), asfloat(v56)));
    // 02bc  v_mul_f32_e32 v56, v38, v67
    v56 = asuint(rd_mul(asfloat(v38), asfloat(v67)));
    // 02c0  v_add_f32_e32 v59, v55, v56
    v59 = asuint(rd_add(asfloat(v55), asfloat(v56)));
    // 02c4  v_mul_f32_e32 v59, v59, v59
    v59 = asuint(rd_mul(asfloat(v59), asfloat(v59)));
    // 02c8  v_sub_f32_e32 v58, v58, v59
    v58 = asuint(rd_sub(asfloat(v58), asfloat(v59)));
    // 02cc  v_max_f32_e32 v58, 0, v58
    v58 = asuint(max(asfloat(0x00000000u), asfloat(v58)));
    // 02d0  v_sqrt_f32_e32 v58, v58
    v58 = asuint(sqrt(asfloat(v58)));
    // 02d4  v_add_f32_e32 v58, -1.0, v58
    v58 = asuint(rd_add(asfloat(0xbf800000u), asfloat(v58)));
    // 02d8  v_mul_f32_e32 v58, v58, v58
    v58 = asuint(rd_mul(asfloat(v58), asfloat(v58)));
    // 02dc  v_add_f32_e32 v58, v58, v59
    v58 = asuint(rd_add(asfloat(v58), asfloat(v59)));
    // 02e0  v_sqrt_f32_e32 v58, v58
    v58 = asuint(sqrt(asfloat(v58)));
    // 02e4  v_add_f32_e32 v16, 0xbeb33333, v58
    v16 = asuint(rd_add(asfloat(0xbeb33333u), asfloat(v58)));
    // 02ec  v_sub_f32_e32 v16, v16, v13
    v16 = asuint(rd_sub(asfloat(v16), asfloat(v13)));
    // 02f0  v_mul_f32_e32 v55, v14, v14
    v55 = asuint(rd_mul(asfloat(v14), asfloat(v14)));
    // 02f4  v_mul_f32_e32 v56, v15, v15
    v56 = asuint(rd_mul(asfloat(v15), asfloat(v15)));
    // 02f8  v_add_f32_e32 v55, v55, v56
    v55 = asuint(rd_add(asfloat(v55), asfloat(v56)));
    // 02fc  v_mul_f32_e32 v56, v16, v16
    v56 = asuint(rd_mul(asfloat(v16), asfloat(v16)));
    // 0300  v_add_f32_e32 v57, v55, v56
    v57 = asuint(rd_add(asfloat(v55), asfloat(v56)));
    // 0304  v_max_f32_e32 v57, 0x2b8cbccc, v57
    v57 = asuint(max(asfloat(0x2b8cbcccu), asfloat(v57)));
    // 030c  v_rsq_f32_e32 v57, v57
    v57 = asuint(rsqrt(asfloat(v57)));
    // 0310  v_mul_f32_e32 v14, v14, v57
    v14 = asuint(rd_mul(asfloat(v14), asfloat(v57)));
    // 0314  v_mul_f32_e32 v15, v15, v57
    v15 = asuint(rd_mul(asfloat(v15), asfloat(v57)));
    // 0318  v_mul_f32_e32 v16, v16, v57
    v16 = asuint(rd_mul(asfloat(v16), asfloat(v57)));
    // 031c  v_cmp_ne_u32_e32 vcc_lo, 0, v17
    laneVcc = (inside && (uint(0x00000000u) != uint(v17)));
    // 0320  v_cndmask_b32_e32 v7, v8, v7, vcc_lo
    v7 = (laneVcc ? v7 : v8);
    // 0324  v_cndmask_b32_e32 v14, 0, v14, vcc_lo
    v14 = (laneVcc ? v14 : 0x00000000u);
    // 0328  v_cndmask_b32_e32 v15, 1.0, v15, vcc_lo
    v15 = (laneVcc ? v15 : 0x3f800000u);
    // 032c  v_cndmask_b32_e32 v16, 0, v16, vcc_lo
    v16 = (laneVcc ? v16 : 0x00000000u);
    // 0330  v_mul_f32_e32 v10, v4, v7
    v10 = asuint(rd_mul(asfloat(v4), asfloat(v7)));
    // 0334  v_mul_f32_e32 v11, v5, v7
    v11 = asuint(rd_mul(asfloat(v5), asfloat(v7)));
    // 0338  v_add_f32_e32 v11, 1.0, v11
    v11 = asuint(rd_add(asfloat(0x3f800000u), asfloat(v11)));
    // 033c  v_mul_f32_e32 v12, v6, v7
    v12 = asuint(rd_mul(asfloat(v6), asfloat(v7)));
    // 0340  v_add_f32_e32 v12, -4.0, v12
    v12 = asuint(rd_add(asfloat(0xc0800000u), asfloat(v12)));
    // 0344  v_mul_f32_e32 v48, 0x3c656042, v14
    v48 = asuint(rd_mul(asfloat(0x3c656042u), asfloat(v14)));
    // 034c  v_add_f32_e32 v48, v10, v48
    v48 = asuint(rd_add(asfloat(v10), asfloat(v48)));
    // 0350  v_mul_f32_e32 v49, 0x3c656042, v15
    v49 = asuint(rd_mul(asfloat(0x3c656042u), asfloat(v15)));
    // 0358  v_add_f32_e32 v49, v11, v49
    v49 = asuint(rd_add(asfloat(v11), asfloat(v49)));
    // 035c  v_mul_f32_e32 v50, 0x3c656042, v16
    v50 = asuint(rd_mul(asfloat(0x3c656042u), asfloat(v16)));
    // 0364  v_add_f32_e32 v50, v12, v50
    v50 = asuint(rd_add(asfloat(v12), asfloat(v50)));
    // 0368  v_mov_b32_e32 v54, 0x3d0f5c29
    v54 = 0x3d0f5c29u;
    // 0370  v_mov_b32_e32 v35, 1.0
    v35 = 0x3f800000u;
    // 0374  s_mov_b32 s20, 20
    s20 = 0x00000014u;
    [loop] do {
        // 0378  v_mul_f32_e32 v51, s7, v54
        v51 = asuint(rd_mul(asfloat(s7), asfloat(v54)));
        // 037c  v_add_f32_e32 v51, v48, v51
        v51 = asuint(rd_add(asfloat(v48), asfloat(v51)));
        // 0380  v_mul_f32_e32 v52, s8, v54
        v52 = asuint(rd_mul(asfloat(s8), asfloat(v54)));
        // 0384  v_add_f32_e32 v52, v49, v52
        v52 = asuint(rd_add(asfloat(v49), asfloat(v52)));
        // 0388  v_mul_f32_e32 v53, s9, v54
        v53 = asuint(rd_mul(asfloat(s9), asfloat(v54)));
        // 038c  v_add_f32_e32 v53, v50, v53
        v53 = asuint(rd_add(asfloat(v50), asfloat(v53)));
        // 0390  v_mul_f32_e32 v55, v51, v51
        v55 = asuint(rd_mul(asfloat(v51), asfloat(v51)));
        // 0394  v_mul_f32_e32 v56, v52, v52
        v56 = asuint(rd_mul(asfloat(v52), asfloat(v52)));
        // 0398  v_add_f32_e32 v55, v55, v56
        v55 = asuint(rd_add(asfloat(v55), asfloat(v56)));
        // 039c  v_mul_f32_e32 v56, v53, v53
        v56 = asuint(rd_mul(asfloat(v53), asfloat(v53)));
        // 03a0  v_add_f32_e32 v58, v55, v56
        v58 = asuint(rd_add(asfloat(v55), asfloat(v56)));
        // 03a4  v_mul_f32_e32 v55, v51, v65
        v55 = asuint(rd_mul(asfloat(v51), asfloat(v65)));
        // 03a8  v_mul_f32_e32 v56, v52, v66
        v56 = asuint(rd_mul(asfloat(v52), asfloat(v66)));
        // 03ac  v_add_f32_e32 v55, v55, v56
        v55 = asuint(rd_add(asfloat(v55), asfloat(v56)));
        // 03b0  v_mul_f32_e32 v56, v53, v67
        v56 = asuint(rd_mul(asfloat(v53), asfloat(v67)));
        // 03b4  v_add_f32_e32 v59, v55, v56
        v59 = asuint(rd_add(asfloat(v55), asfloat(v56)));
        // 03b8  v_mul_f32_e32 v59, v59, v59
        v59 = asuint(rd_mul(asfloat(v59), asfloat(v59)));
        // 03bc  v_sub_f32_e32 v58, v58, v59
        v58 = asuint(rd_sub(asfloat(v58), asfloat(v59)));
        // 03c0  v_max_f32_e32 v58, 0, v58
        v58 = asuint(max(asfloat(0x00000000u), asfloat(v58)));
        // 03c4  v_sqrt_f32_e32 v58, v58
        v58 = asuint(sqrt(asfloat(v58)));
        // 03c8  v_add_f32_e32 v58, -1.0, v58
        v58 = asuint(rd_add(asfloat(0xbf800000u), asfloat(v58)));
        // 03cc  v_mul_f32_e32 v58, v58, v58
        v58 = asuint(rd_mul(asfloat(v58), asfloat(v58)));
        // 03d0  v_add_f32_e32 v58, v58, v59
        v58 = asuint(rd_add(asfloat(v58), asfloat(v59)));
        // 03d4  v_sqrt_f32_e32 v58, v58
        v58 = asuint(sqrt(asfloat(v58)));
        // 03d8  v_add_f32_e32 v13, 0xbeb33333, v58
        v13 = asuint(rd_add(asfloat(0xbeb33333u), asfloat(v58)));
        // 03e0  v_rcp_f32_e32 v38, v54
        v38 = asuint(rcp(asfloat(v54)));
        // 03e4  v_mul_f32_e32 v38, v13, v38
        v38 = asuint(rd_mul(asfloat(v13), asfloat(v38)));
        // 03e8  v_mul_f32_e32 v38, 0x41200000, v38
        v38 = asuint(rd_mul(asfloat(0x41200000u), asfloat(v38)));
        // 03f0  v_max_f32_e32 v38, 0, v38
        v38 = asuint(max(asfloat(0x00000000u), asfloat(v38)));
        // 03f4  v_min_f32_e32 v35, v38, v35
        v35 = asuint(min(asfloat(v38), asfloat(v35)));
        // 03f8  v_max_f32_e32 v13, 0, v13
        v13 = asuint(max(asfloat(0x00000000u), asfloat(v13)));
        // 03fc  v_add_f32_e32 v54, v13, v54
        v54 = asuint(rd_add(asfloat(v13), asfloat(v54)));
        // 0400  v_min_f32_e32 v54, 0x41000000, v54
        v54 = asuint(min(asfloat(0x41000000u), asfloat(v54)));
        // 0408  s_sub_u32 s20, s20, 1
        { uint value = (s20 - 0x00000001u); uint flag = uint(s20 < 0x00000001u); s20 = value; scc = flag; }
        // 040c  s_cmp_lg_u32 s20, 0
        scc = uint((uint(s20) != uint(0x00000000u)));
    } while (scc != 0u); // 0410 s_cbranch_scc1 65497
    // 0414  v_mov_b32_e32 v38, s3
    v38 = s3;
    // 0418  v_and_b32_e32 v38, 2, v38
    v38 = (0x00000002u & v38);
    // 041c  v_cmp_ne_u32_e32 vcc_lo, 0, v38
    laneVcc = (inside && (uint(0x00000000u) != uint(v38)));
    // 0420  v_cndmask_b32_e32 v35, 1.0, v35, vcc_lo
    v35 = (laneVcc ? v35 : 0x3f800000u);
    // 0424  v_mul_f32_e32 v55, v4, v14
    v55 = asuint(rd_mul(asfloat(v4), asfloat(v14)));
    // 0428  v_mul_f32_e32 v56, v5, v15
    v56 = asuint(rd_mul(asfloat(v5), asfloat(v15)));
    // 042c  v_add_f32_e32 v55, v55, v56
    v55 = asuint(rd_add(asfloat(v55), asfloat(v56)));
    // 0430  v_mul_f32_e32 v56, v6, v16
    v56 = asuint(rd_mul(asfloat(v6), asfloat(v16)));
    // 0434  v_add_f32_e32 v38, v55, v56
    v38 = asuint(rd_add(asfloat(v55), asfloat(v56)));
    // 0438  v_mul_f32_e32 v38, 2.0, v38
    v38 = asuint(rd_mul(asfloat(0x40000000u), asfloat(v38)));
    // 043c  v_mul_f32_e32 v20, v38, v14
    v20 = asuint(rd_mul(asfloat(v38), asfloat(v14)));
    // 0440  v_sub_f32_e32 v20, v4, v20
    v20 = asuint(rd_sub(asfloat(v4), asfloat(v20)));
    // 0444  v_mul_f32_e32 v21, v38, v15
    v21 = asuint(rd_mul(asfloat(v38), asfloat(v15)));
    // 0448  v_sub_f32_e32 v21, v5, v21
    v21 = asuint(rd_sub(asfloat(v5), asfloat(v21)));
    // 044c  v_mul_f32_e32 v22, v38, v16
    v22 = asuint(rd_mul(asfloat(v38), asfloat(v16)));
    // 0450  v_sub_f32_e32 v22, v6, v22
    v22 = asuint(rd_sub(asfloat(v6), asfloat(v22)));
    // 0454  v_sub_f32_e32 v60, 1.0, v21
    v60 = asuint(rd_sub(asfloat(0x3f800000u), asfloat(v21)));
    // 0458  v_max_f32_e32 v60, 0, v60
    v60 = asuint(max(asfloat(0x00000000u), asfloat(v60)));
    // 045c  v_min_f32_e32 v60, 1.0, v60
    v60 = asuint(min(asfloat(0x3f800000u), asfloat(v60)));
    // 0460  v_mul_f32_e32 v23, 0x3d0f5c29, v60
    v23 = asuint(rd_mul(asfloat(0x3d0f5c29u), asfloat(v60)));
    // 0468  v_add_f32_e32 v23, 0x3c449ba6, v23
    v23 = asuint(rd_add(asfloat(0x3c449ba6u), asfloat(v23)));
    // 0470  v_mul_f32_e32 v24, 0x3d48b439, v60
    v24 = asuint(rd_mul(asfloat(0x3d48b439u), asfloat(v60)));
    // 0478  v_add_f32_e32 v24, 0x3c9ba5e3, v24
    v24 = asuint(rd_add(asfloat(0x3c9ba5e3u), asfloat(v24)));
    // 0480  v_mul_f32_e32 v25, 0x3d8d4fdf, v60
    v25 = asuint(rd_mul(asfloat(0x3d8d4fdfu), asfloat(v60)));
    // 0488  v_add_f32_e32 v25, 0x3d03126f, v25
    v25 = asuint(rd_add(asfloat(0x3d03126fu), asfloat(v25)));
    // 0490  v_sub_f32_e32 v60, 0x3eeb851f, v21
    v60 = asuint(rd_sub(asfloat(0x3eeb851fu), asfloat(v21)));
    // 0498  v_and_b32_e32 v60, 0x7fffffff, v60
    v60 = (0x7fffffffu & v60);
    // 04a0  v_mul_f32_e32 v60, 0x40c00000, v60
    v60 = asuint(rd_mul(asfloat(0x40c00000u), asfloat(v60)));
    // 04a8  v_sub_f32_e32 v60, 1.0, v60
    v60 = asuint(rd_sub(asfloat(0x3f800000u), asfloat(v60)));
    // 04ac  v_max_f32_e32 v60, 0, v60
    v60 = asuint(max(asfloat(0x00000000u), asfloat(v60)));
    // 04b0  v_mul_f32_e32 v61, 1.0, v20
    v61 = asuint(rd_mul(asfloat(0x3f800000u), asfloat(v20)));
    // 04b4  v_add_f32_e32 v61, 0x3ecccccd, v61
    v61 = asuint(rd_add(asfloat(0x3ecccccdu), asfloat(v61)));
    // 04bc  v_max_f32_e32 v61, 0, v61
    v61 = asuint(max(asfloat(0x00000000u), asfloat(v61)));
    // 04c0  v_mul_f32_e32 v40, v60, v61
    v40 = asuint(rd_mul(asfloat(v60), asfloat(v61)));
    // 04c4  v_sub_f32_e32 v60, 0x3e19999a, v21
    v60 = asuint(rd_sub(asfloat(0x3e19999au), asfloat(v21)));
    // 04cc  v_and_b32_e32 v60, 0x7fffffff, v60
    v60 = (0x7fffffffu & v60);
    // 04d4  v_mul_f32_e32 v60, 0x41000000, v60
    v60 = asuint(rd_mul(asfloat(0x41000000u), asfloat(v60)));
    // 04dc  v_sub_f32_e32 v60, 1.0, v60
    v60 = asuint(rd_sub(asfloat(0x3f800000u), asfloat(v60)));
    // 04e0  v_max_f32_e32 v60, 0, v60
    v60 = asuint(max(asfloat(0x00000000u), asfloat(v60)));
    // 04e4  v_mul_f32_e32 v61, -1.0, v20
    v61 = asuint(rd_mul(asfloat(0xbf800000u), asfloat(v20)));
    // 04e8  v_add_f32_e32 v61, 0x3e3851ec, v61
    v61 = asuint(rd_add(asfloat(0x3e3851ecu), asfloat(v61)));
    // 04f0  v_max_f32_e32 v61, 0, v61
    v61 = asuint(max(asfloat(0x00000000u), asfloat(v61)));
    // 04f4  v_mul_f32_e32 v41, v60, v61
    v41 = asuint(rd_mul(asfloat(v60), asfloat(v61)));
    // 04f8  v_mul_f32_e32 v61, 0x3f47ae14, v40
    v61 = asuint(rd_mul(asfloat(0x3f47ae14u), asfloat(v40)));
    // 0500  v_add_f32_e32 v23, v23, v61
    v23 = asuint(rd_add(asfloat(v23), asfloat(v61)));
    // 0504  v_mul_f32_e32 v61, 0x3f6147ae, v40
    v61 = asuint(rd_mul(asfloat(0x3f6147aeu), asfloat(v40)));
    // 050c  v_add_f32_e32 v24, v24, v61
    v24 = asuint(rd_add(asfloat(v24), asfloat(v61)));
    // 0510  v_mul_f32_e32 v61, 1.0, v40
    v61 = asuint(rd_mul(asfloat(0x3f800000u), asfloat(v40)));
    // 0514  v_add_f32_e32 v25, v25, v61
    v25 = asuint(rd_add(asfloat(v25), asfloat(v61)));
    // 0518  v_mul_f32_e32 v61, 1.0, v41
    v61 = asuint(rd_mul(asfloat(0x3f800000u), asfloat(v41)));
    // 051c  v_add_f32_e32 v23, v23, v61
    v23 = asuint(rd_add(asfloat(v23), asfloat(v61)));
    // 0520  v_mul_f32_e32 v61, 0x3f266666, v41
    v61 = asuint(rd_mul(asfloat(0x3f266666u), asfloat(v41)));
    // 0528  v_add_f32_e32 v24, v24, v61
    v24 = asuint(rd_add(asfloat(v24), asfloat(v61)));
    // 052c  v_mul_f32_e32 v61, 0x3eae147b, v41
    v61 = asuint(rd_mul(asfloat(0x3eae147bu), asfloat(v41)));
    // 0534  v_add_f32_e32 v25, v25, v61
    v25 = asuint(rd_add(asfloat(v25), asfloat(v61)));
    // 0538  v_sub_f32_e32 v38, 0, v21
    v38 = asuint(rd_sub(asfloat(0x00000000u), asfloat(v21)));
    // 053c  v_max_f32_e32 v38, 0x38d1b717, v38
    v38 = asuint(max(asfloat(0x38d1b717u), asfloat(v38)));
    // 0544  v_rcp_f32_e32 v38, v38
    v38 = asuint(rcp(asfloat(v38)));
    // 0548  v_add_f32_e32 v39, 0x3faccccd, v11
    v39 = asuint(rd_add(asfloat(0x3faccccdu), asfloat(v11)));
    // 0550  v_mul_f32_e32 v38, v39, v38
    v38 = asuint(rd_mul(asfloat(v39), asfloat(v38)));
    // 0554  v_max_f32_e32 v38, 0, v38
    v38 = asuint(max(asfloat(0x00000000u), asfloat(v38)));
    // 0558  v_min_f32_e32 v38, 0x41600000, v38
    v38 = asuint(min(asfloat(0x41600000u), asfloat(v38)));
    // 0560  v_mul_f32_e32 v39, v20, v38
    v39 = asuint(rd_mul(asfloat(v20), asfloat(v38)));
    // 0564  v_add_f32_e32 v39, v39, v10
    v39 = asuint(rd_add(asfloat(v39), asfloat(v10)));
    // 0568  v_mul_f32_e32 v40, v22, v38
    v40 = asuint(rd_mul(asfloat(v22), asfloat(v38)));
    // 056c  v_add_f32_e32 v40, v40, v12
    v40 = asuint(rd_add(asfloat(v40), asfloat(v12)));
    // 0570  v_floor_f32_e32 v60, v39
    v60 = asuint(floor(asfloat(v39)));
    // 0574  v_floor_f32_e32 v61, v40
    v61 = asuint(floor(asfloat(v40)));
    // 0578  v_cvt_i32_f32_e32 v60, v60
    v60 = rd_i32(asfloat(v60));
    // 057c  v_cvt_i32_f32_e32 v61, v61
    v61 = rd_i32(asfloat(v61));
    // 0580  v_xor_b32_e32 v60, v60, v61
    v60 = (v60 ^ v61);
    // 0584  v_and_b32_e32 v60, 1, v60
    v60 = (0x00000001u & v60);
    // 0588  v_cmp_ne_u32_e32 vcc_lo, 0, v60
    laneVcc = (inside && (uint(0x00000000u) != uint(v60)));
    // 058c  v_mov_b32_e32 v41, 0x3eae147b
    v41 = 0x3eae147bu;
    // 0594  v_cndmask_b32_e32 v41, 0x3db851ec, v41, vcc_lo
    v41 = (laneVcc ? v41 : 0x3db851ecu);
    // 059c  v_mul_f32_e64 v39, 0x3f400000, s8
    v39 = asuint(rd_mul(asfloat(0x3f400000u), asfloat(s8)));
    // 05a8  v_add_f32_e32 v39, 0x3e800000, v39
    v39 = asuint(rd_add(asfloat(0x3e800000u), asfloat(v39)));
    // 05b0  v_mul_f32_e32 v41, v39, v41
    v41 = asuint(rd_mul(asfloat(v39), asfloat(v41)));
    // 05b4  v_sub_f32_e32 v60, 0x41600000, v38
    v60 = asuint(rd_sub(asfloat(0x41600000u), asfloat(v38)));
    // 05bc  v_mul_f32_e32 v60, 0x3e2aaaab, v60
    v60 = asuint(rd_mul(asfloat(0x3e2aaaabu), asfloat(v60)));
    // 05c4  v_max_f32_e32 v60, 0, v60
    v60 = asuint(max(asfloat(0x00000000u), asfloat(v60)));
    // 05c8  v_min_f32_e32 v60, 1.0, v60
    v60 = asuint(min(asfloat(0x3f800000u), asfloat(v60)));
    // 05cc  v_mul_f32_e32 v61, 0x3f5c28f6, v41
    v61 = asuint(rd_mul(asfloat(0x3f5c28f6u), asfloat(v41)));
    // 05d4  v_sub_f32_e32 v61, v61, v23
    v61 = asuint(rd_sub(asfloat(v61), asfloat(v23)));
    // 05d8  v_mul_f32_e32 v61, v60, v61
    v61 = asuint(rd_mul(asfloat(v60), asfloat(v61)));
    // 05dc  v_add_f32_e32 v23, v23, v61
    v23 = asuint(rd_add(asfloat(v23), asfloat(v61)));
    // 05e0  v_mul_f32_e32 v61, 0x3f6e147b, v41
    v61 = asuint(rd_mul(asfloat(0x3f6e147bu), asfloat(v41)));
    // 05e8  v_sub_f32_e32 v61, v61, v24
    v61 = asuint(rd_sub(asfloat(v61), asfloat(v24)));
    // 05ec  v_mul_f32_e32 v61, v60, v61
    v61 = asuint(rd_mul(asfloat(v60), asfloat(v61)));
    // 05f0  v_add_f32_e32 v24, v24, v61
    v24 = asuint(rd_add(asfloat(v24), asfloat(v61)));
    // 05f4  v_sub_f32_e32 v61, v41, v25
    v61 = asuint(rd_sub(asfloat(v41), asfloat(v25)));
    // 05f8  v_mul_f32_e32 v61, v60, v61
    v61 = asuint(rd_mul(asfloat(v60), asfloat(v61)));
    // 05fc  v_add_f32_e32 v25, v25, v61
    v25 = asuint(rd_add(asfloat(v25), asfloat(v61)));
    // 0600  v_mov_b32_e32 v38, s3
    v38 = s3;
    // 0604  v_and_b32_e32 v38, 1, v38
    v38 = (0x00000001u & v38);
    // 0608  v_cmp_ne_u32_e32 vcc_lo, 0, v38
    laneVcc = (inside && (uint(0x00000000u) != uint(v38)));
    // 060c  v_cndmask_b32_e32 v23, 0x3d0f5c29, v23, vcc_lo
    v23 = (laneVcc ? v23 : 0x3d0f5c29u);
    // 0614  v_cndmask_b32_e32 v24, 0x3d3851ec, v24, vcc_lo
    v24 = (laneVcc ? v24 : 0x3d3851ecu);
    // 061c  v_cndmask_b32_e32 v25, 0x3d851eb8, v25, vcc_lo
    v25 = (laneVcc ? v25 : 0x3d851eb8u);
    // 0624  v_mul_f32_e64 v55, v20, s7
    v55 = asuint(rd_mul(asfloat(v20), asfloat(s7)));
    // 062c  v_mul_f32_e64 v56, v21, s8
    v56 = asuint(rd_mul(asfloat(v21), asfloat(s8)));
    // 0634  v_add_f32_e32 v55, v55, v56
    v55 = asuint(rd_add(asfloat(v55), asfloat(v56)));
    // 0638  v_mul_f32_e64 v56, v22, s9
    v56 = asuint(rd_mul(asfloat(v22), asfloat(s9)));
    // 0640  v_add_f32_e32 v36, v55, v56
    v36 = asuint(rd_add(asfloat(v55), asfloat(v56)));
    // 0644  v_max_f32_e32 v36, 0, v36
    v36 = asuint(max(asfloat(0x00000000u), asfloat(v36)));
    // 0648  v_mul_f32_e32 v36, v36, v36
    v36 = asuint(rd_mul(asfloat(v36), asfloat(v36)));
    // 064c  v_mul_f32_e32 v36, v36, v36
    v36 = asuint(rd_mul(asfloat(v36), asfloat(v36)));
    // 0650  v_mul_f32_e32 v36, v36, v36
    v36 = asuint(rd_mul(asfloat(v36), asfloat(v36)));
    // 0654  v_mul_f32_e32 v36, v36, v36
    v36 = asuint(rd_mul(asfloat(v36), asfloat(v36)));
    // 0658  v_mul_f32_e32 v36, v36, v36
    v36 = asuint(rd_mul(asfloat(v36), asfloat(v36)));
    // 065c  v_mul_f32_e32 v36, v36, v36
    v36 = asuint(rd_mul(asfloat(v36), asfloat(v36)));
    // 0660  v_mul_f32_e32 v36, 0x3f666666, v36
    v36 = asuint(rd_mul(asfloat(0x3f666666u), asfloat(v36)));
    // 0668  v_mul_f32_e32 v36, v35, v36
    v36 = asuint(rd_mul(asfloat(v35), asfloat(v36)));
    // 066c  v_mul_f32_e64 v55, v14, s7
    v55 = asuint(rd_mul(asfloat(v14), asfloat(s7)));
    // 0674  v_mul_f32_e64 v56, v15, s8
    v56 = asuint(rd_mul(asfloat(v15), asfloat(s8)));
    // 067c  v_add_f32_e32 v55, v55, v56
    v55 = asuint(rd_add(asfloat(v55), asfloat(v56)));
    // 0680  v_mul_f32_e64 v56, v16, s9
    v56 = asuint(rd_mul(asfloat(v16), asfloat(s9)));
    // 0688  v_add_f32_e32 v37, v55, v56
    v37 = asuint(rd_add(asfloat(v55), asfloat(v56)));
    // 068c  v_max_f32_e32 v37, 0, v37
    v37 = asuint(max(asfloat(0x00000000u), asfloat(v37)));
    // 0690  v_mul_f32_e32 v37, v35, v37
    v37 = asuint(rd_mul(asfloat(v35), asfloat(v37)));
    // 0694  v_mul_f32_e32 v37, 0x3deb851f, v37
    v37 = asuint(rd_mul(asfloat(0x3deb851fu), asfloat(v37)));
    // 069c  v_add_f32_e32 v37, 0x3c449ba6, v37
    v37 = asuint(rd_add(asfloat(0x3c449ba6u), asfloat(v37)));
    // 06a4  v_mul_f32_e32 v26, 0x3f547ae1, v23
    v26 = asuint(rd_mul(asfloat(0x3f547ae1u), asfloat(v23)));
    // 06ac  v_add_f32_e32 v26, v26, v37
    v26 = asuint(rd_add(asfloat(v26), asfloat(v37)));
    // 06b0  v_mul_f32_e32 v26, 0x3f6147ae, v26
    v26 = asuint(rd_mul(asfloat(0x3f6147aeu), asfloat(v26)));
    // 06b8  v_add_f32_e32 v26, v26, v36
    v26 = asuint(rd_add(asfloat(v26), asfloat(v36)));
    // 06bc  v_mul_f32_e32 v27, 0x3f547ae1, v24
    v27 = asuint(rd_mul(asfloat(0x3f547ae1u), asfloat(v24)));
    // 06c4  v_add_f32_e32 v27, v27, v37
    v27 = asuint(rd_add(asfloat(v27), asfloat(v37)));
    // 06c8  v_mul_f32_e32 v27, 0x3f70a3d7, v27
    v27 = asuint(rd_mul(asfloat(0x3f70a3d7u), asfloat(v27)));
    // 06d0  v_add_f32_e32 v27, v27, v36
    v27 = asuint(rd_add(asfloat(v27), asfloat(v36)));
    // 06d4  v_mul_f32_e32 v28, 0x3f547ae1, v25
    v28 = asuint(rd_mul(asfloat(0x3f547ae1u), asfloat(v25)));
    // 06dc  v_add_f32_e32 v28, v28, v37
    v28 = asuint(rd_add(asfloat(v28), asfloat(v37)));
    // 06e0  v_mul_f32_e32 v28, 1.0, v28
    v28 = asuint(rd_mul(asfloat(0x3f800000u), asfloat(v28)));
    // 06e4  v_add_f32_e32 v28, v28, v36
    v28 = asuint(rd_add(asfloat(v28), asfloat(v36)));
    // 06e8  v_sub_f32_e32 v60, 1.0, v5
    v60 = asuint(rd_sub(asfloat(0x3f800000u), asfloat(v5)));
    // 06ec  v_max_f32_e32 v60, 0, v60
    v60 = asuint(max(asfloat(0x00000000u), asfloat(v60)));
    // 06f0  v_min_f32_e32 v60, 1.0, v60
    v60 = asuint(min(asfloat(0x3f800000u), asfloat(v60)));
    // 06f4  v_mul_f32_e32 v29, 0x3d0f5c29, v60
    v29 = asuint(rd_mul(asfloat(0x3d0f5c29u), asfloat(v60)));
    // 06fc  v_add_f32_e32 v29, 0x3c449ba6, v29
    v29 = asuint(rd_add(asfloat(0x3c449ba6u), asfloat(v29)));
    // 0704  v_mul_f32_e32 v30, 0x3d48b439, v60
    v30 = asuint(rd_mul(asfloat(0x3d48b439u), asfloat(v60)));
    // 070c  v_add_f32_e32 v30, 0x3c9ba5e3, v30
    v30 = asuint(rd_add(asfloat(0x3c9ba5e3u), asfloat(v30)));
    // 0714  v_mul_f32_e32 v31, 0x3d8d4fdf, v60
    v31 = asuint(rd_mul(asfloat(0x3d8d4fdfu), asfloat(v60)));
    // 071c  v_add_f32_e32 v31, 0x3d03126f, v31
    v31 = asuint(rd_add(asfloat(0x3d03126fu), asfloat(v31)));
    // 0724  v_floor_f32_e32 v60, v10
    v60 = asuint(floor(asfloat(v10)));
    // 0728  v_floor_f32_e32 v61, v12
    v61 = asuint(floor(asfloat(v12)));
    // 072c  v_cvt_i32_f32_e32 v60, v60
    v60 = rd_i32(asfloat(v60));
    // 0730  v_cvt_i32_f32_e32 v61, v61
    v61 = rd_i32(asfloat(v61));
    // 0734  v_xor_b32_e32 v60, v60, v61
    v60 = (v60 ^ v61);
    // 0738  v_and_b32_e32 v60, 1, v60
    v60 = (0x00000001u & v60);
    // 073c  v_cmp_ne_u32_e32 vcc_lo, 0, v60
    laneVcc = (inside && (uint(0x00000000u) != uint(v60)));
    // 0740  v_mov_b32_e32 v41, 0x3eae147b
    v41 = 0x3eae147bu;
    // 0748  v_cndmask_b32_e32 v41, 0x3db851ec, v41, vcc_lo
    v41 = (laneVcc ? v41 : 0x3db851ecu);
    // 0750  v_mul_f32_e32 v38, s8, v35
    v38 = asuint(rd_mul(asfloat(s8), asfloat(v35)));
    // 0754  v_mul_f32_e32 v38, 0x3f400000, v38
    v38 = asuint(rd_mul(asfloat(0x3f400000u), asfloat(v38)));
    // 075c  v_add_f32_e32 v38, 0x3e800000, v38
    v38 = asuint(rd_add(asfloat(0x3e800000u), asfloat(v38)));
    // 0764  v_mul_f32_e32 v41, v38, v41
    v41 = asuint(rd_mul(asfloat(v38), asfloat(v41)));
    // 0768  v_sub_f32_e32 v60, 0x41600000, v8
    v60 = asuint(rd_sub(asfloat(0x41600000u), asfloat(v8)));
    // 0770  v_mul_f32_e32 v60, 0x3e2aaaab, v60
    v60 = asuint(rd_mul(asfloat(0x3e2aaaabu), asfloat(v60)));
    // 0778  v_max_f32_e32 v60, 0, v60
    v60 = asuint(max(asfloat(0x00000000u), asfloat(v60)));
    // 077c  v_min_f32_e32 v60, 1.0, v60
    v60 = asuint(min(asfloat(0x3f800000u), asfloat(v60)));
    // 0780  v_mul_f32_e32 v61, 0x3f5c28f6, v41
    v61 = asuint(rd_mul(asfloat(0x3f5c28f6u), asfloat(v41)));
    // 0788  v_sub_f32_e32 v61, v61, v29
    v61 = asuint(rd_sub(asfloat(v61), asfloat(v29)));
    // 078c  v_mul_f32_e32 v61, v60, v61
    v61 = asuint(rd_mul(asfloat(v60), asfloat(v61)));
    // 0790  v_add_f32_e32 v29, v29, v61
    v29 = asuint(rd_add(asfloat(v29), asfloat(v61)));
    // 0794  v_mul_f32_e32 v61, 0x3f6e147b, v41
    v61 = asuint(rd_mul(asfloat(0x3f6e147bu), asfloat(v41)));
    // 079c  v_sub_f32_e32 v61, v61, v30
    v61 = asuint(rd_sub(asfloat(v61), asfloat(v30)));
    // 07a0  v_mul_f32_e32 v61, v60, v61
    v61 = asuint(rd_mul(asfloat(v60), asfloat(v61)));
    // 07a4  v_add_f32_e32 v30, v30, v61
    v30 = asuint(rd_add(asfloat(v30), asfloat(v61)));
    // 07a8  v_sub_f32_e32 v61, v41, v31
    v61 = asuint(rd_sub(asfloat(v41), asfloat(v31)));
    // 07ac  v_mul_f32_e32 v61, v60, v61
    v61 = asuint(rd_mul(asfloat(v60), asfloat(v61)));
    // 07b0  v_add_f32_e32 v31, v31, v61
    v31 = asuint(rd_add(asfloat(v31), asfloat(v61)));
    // 07b4  v_cmp_ne_u32_e32 vcc_lo, 0, v17
    laneVcc = (inside && (uint(0x00000000u) != uint(v17)));
    // 07b8  v_cndmask_b32_e32 v29, v29, v26, vcc_lo
    v29 = (laneVcc ? v26 : v29);
    // 07bc  v_cndmask_b32_e32 v30, v30, v27, vcc_lo
    v30 = (laneVcc ? v27 : v30);
    // 07c0  v_cndmask_b32_e32 v31, v31, v28, vcc_lo
    v31 = (laneVcc ? v28 : v31);
    // 07c4  v_max_f32_e32 v29, 0, v29
    v29 = asuint(max(asfloat(0x00000000u), asfloat(v29)));
    // 07c8  v_min_f32_e32 v29, 1.0, v29
    v29 = asuint(min(asfloat(0x3f800000u), asfloat(v29)));
    // 07cc  v_sqrt_f32_e32 v29, v29
    v29 = asuint(sqrt(asfloat(v29)));
    // 07d0  v_mul_f32_e32 v29, 0x437f0000, v29
    v29 = asuint(rd_mul(asfloat(0x437f0000u), asfloat(v29)));
    // 07d8  v_add_f32_e32 v29, 0.5, v29
    v29 = asuint(rd_add(asfloat(0x3f000000u), asfloat(v29)));
    // 07dc  v_cvt_u32_f32_e32 v29, v29
    v29 = rd_u32(asfloat(v29));
    // 07e0  v_max_f32_e32 v30, 0, v30
    v30 = asuint(max(asfloat(0x00000000u), asfloat(v30)));
    // 07e4  v_min_f32_e32 v30, 1.0, v30
    v30 = asuint(min(asfloat(0x3f800000u), asfloat(v30)));
    // 07e8  v_sqrt_f32_e32 v30, v30
    v30 = asuint(sqrt(asfloat(v30)));
    // 07ec  v_mul_f32_e32 v30, 0x437f0000, v30
    v30 = asuint(rd_mul(asfloat(0x437f0000u), asfloat(v30)));
    // 07f4  v_add_f32_e32 v30, 0.5, v30
    v30 = asuint(rd_add(asfloat(0x3f000000u), asfloat(v30)));
    // 07f8  v_cvt_u32_f32_e32 v30, v30
    v30 = rd_u32(asfloat(v30));
    // 07fc  v_max_f32_e32 v31, 0, v31
    v31 = asuint(max(asfloat(0x00000000u), asfloat(v31)));
    // 0800  v_min_f32_e32 v31, 1.0, v31
    v31 = asuint(min(asfloat(0x3f800000u), asfloat(v31)));
    // 0804  v_sqrt_f32_e32 v31, v31
    v31 = asuint(sqrt(asfloat(v31)));
    // 0808  v_mul_f32_e32 v31, 0x437f0000, v31
    v31 = asuint(rd_mul(asfloat(0x437f0000u), asfloat(v31)));
    // 0810  v_add_f32_e32 v31, 0.5, v31
    v31 = asuint(rd_add(asfloat(0x3f000000u), asfloat(v31)));
    // 0814  v_cvt_u32_f32_e32 v31, v31
    v31 = rd_u32(asfloat(v31));
    // 0818  v_lshlrev_b32_e32 v30, 8, v30
    v30 = asuint(v30 << (0x00000008u & 31u));
    // 081c  v_lshlrev_b32_e32 v31, 16, v31
    v31 = asuint(v31 << (0x00000010u & 31u));
    // 0820  v_or_b32_e32 v29, v30, v29
    v29 = (v30 | v29);
    // 0824  v_or_b32_e32 v29, v31, v29
    v29 = (v31 | v29);
    // 0828  v_or_b32_e32 v29, 0xff000000, v29
    v29 = (0xff000000u | v29);
    // 0830  global_store_dword v2, v29, s[16:17]
    {
        uint64_t addr = (uint64_t(s17) << 32) + s16 + v2 + (0);
        uint word = uint(addr) >> 2;
        uint2 xy = uint2(word % cb[0].x, word / cb[0].x);
        if (inside && addr <= 0xffffffffu && (addr & 3u) == 0u && xy.y < cb[0].y) image[xy] = float4((v29 >> uint4(0,8,16,24)) & 255u) / 255.0;
    }
    // 0838  s_endpgm
    return;
}
