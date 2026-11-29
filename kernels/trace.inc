// Shared LLVM MC source. TORUS selects one of two distance functions at assembly time.
// Persistent registers: v2 byte address; v4:6 camera ray; v7 march t; v8 limit;
// v10:12 hit position; v14:16 normal; v17 hit flag; v20:22 reflection;
// v23:25 reflected radiance; v26:28 shaded metal; v29:31 background;
// v35 shadow visibility; v65:67 torus axis. v55:64 are macro scratch.
.text

.macro dot3 out, x, y, z, a, b, c
    v_mul_f32 v55, \x, \a
    v_mul_f32 v56, \y, \b
    v_add_f32 v55, v55, v56
    v_mul_f32 v56, \z, \c
    v_add_f32 \out, v55, v56
.endm

.macro normalize3 x, y, z
    dot3 v57, \x, \y, \z, \x, \y, \z
    v_max_f32 v57, 0.000000000001, v57
    v_rsq_f32 v57, v57
    v_mul_f32 \x, \x, v57
    v_mul_f32 \y, \y, v57
    v_mul_f32 \z, \z, v57
.endm

// The squared distance from p to the rotation axis is |p|^2 - dot(p,axis)^2.
.macro sdf out, x, y, z
    dot3 v58, \x, \y, \z, \x, \y, \z
.if TORUS
    dot3 v59, \x, \y, \z, v65, v66, v67
    v_mul_f32 v59, v59, v59
    v_sub_f32 v58, v58, v59
    v_max_f32 v58, 0, v58
    v_sqrt_f32 v58, v58
    v_add_f32 v58, -1.0, v58
    v_mul_f32 v58, v58, v58
    v_add_f32 v58, v58, v59
    v_sqrt_f32 v58, v58
    v_add_f32 \out, -0.35, v58
.else
    v_sqrt_f32 v58, v58
    v_add_f32 \out, -1.0, v58
.endif
.endm

.macro cameraPoint
    v_mul_f32 v10, v4, v7
    v_mul_f32 v11, v5, v7
    v_add_f32 v11, 1.0, v11
    v_mul_f32 v12, v6, v7
    v_add_f32 v12, -4.0, v12
.endm

.macro clamp01 reg
    v_max_f32 \reg, 0, \reg
    v_min_f32 \reg, 1.0, \reg
.endm

.macro sky r, g, b, dy
    v_sub_f32 v60, 1.0, \dy
    clamp01 v60
    v_mul_f32 \r, 0.035, v60
    v_add_f32 \r, 0.012, \r
    v_mul_f32 \g, 0.049, v60
    v_add_f32 \g, 0.019, \g
    v_mul_f32 \b, 0.069, v60
    v_add_f32 \b, 0.032, \b
.endm

.macro checker lum, x, z
    v_floor_f32 v60, \x
    v_floor_f32 v61, \z
    v_cvt_i32_f32 v60, v60
    v_cvt_i32_f32 v61, v61
    v_xor_b32 v60, v60, v61
    v_and_b32 v60, 1, v60
    v_cmp_ne_u32 vcc_lo, 0, v60
    v_mov_b32 \lum, 0.34
    v_cndmask_b32 \lum, 0.09, \lum, vcc_lo
.endm

// Fade checker into the sky over the last six world units before the far plane.
.macro mixFloor r, g, b, lum, t
    v_sub_f32 v60, 14.0, \t
    v_mul_f32 v60, 0.166666667, v60
    clamp01 v60
    v_mul_f32 v61, 0.86, \lum
    v_sub_f32 v61, v61, \r
    v_mul_f32 v61, v60, v61
    v_add_f32 \r, \r, v61
    v_mul_f32 v61, 0.93, \lum
    v_sub_f32 v61, v61, \g
    v_mul_f32 v61, v60, v61
    v_add_f32 \g, \g, v61
    v_sub_f32 v61, \lum, \b
    v_mul_f32 v61, v60, v61
    v_add_f32 \b, \b, v61
.endm

.macro panel out, dx, dy, level, sharpness, side, bias
    v_sub_f32 v60, \level, \dy
    v_and_b32 v60, 0x7fffffff, v60
    v_mul_f32 v60, \sharpness, v60
    v_sub_f32 v60, 1.0, v60
    v_max_f32 v60, 0, v60
    v_mul_f32 v61, \side, \dx
    v_add_f32 v61, \bias, v61
    v_max_f32 v61, 0, v61
    v_mul_f32 \out, v60, v61
.endm

.macro tintAdd rgb, factor, tint
    v_mul_f32 v61, \tint, \factor
    v_add_f32 \rgb, \rgb, v61
.endm

.macro metalChannel out, reflected, tint
    v_mul_f32 \out, 0.83, \reflected
    v_add_f32 \out, \out, v37
    v_mul_f32 \out, \tint, \out
    v_add_f32 \out, \out, v36
.endm

// Display uses a gamma of 2.0 and nearest 8-bit quantization.
.macro quantize reg
    clamp01 \reg
    v_sqrt_f32 \reg, \reg
    v_mul_f32 \reg, 255.0, \reg
    v_add_f32 \reg, 0.5, \reg
    v_cvt_u32_f32 \reg, \reg
.endm

v_mul_lo_u32 v2, s0, v1
v_add_nc_u32 v2, v0, v2
v_lshlrev_b32 v2, 2, v2
v_cvt_f32_u32 v3, s1
v_rcp_f32 v3, v3
v_mul_f32 v3, 0.47, v3
v_cvt_f32_u32 v4, v0
v_cvt_f32_u32 v5, v1
v_cvt_f32_u32 v38, s0
v_cvt_f32_u32 v39, s1
v_mul_f32 v4, 2.0, v4
v_add_f32 v4, 1.0, v4
v_sub_f32 v4, v4, v38
v_mul_f32 v4, v3, v4
v_mul_f32 v5, 2.0, v5
v_add_f32 v5, 1.0, v5
v_sub_f32 v5, v39, v5
v_mul_f32 v5, v3, v5
v_mul_f32 v6, 0.2, v5
v_add_f32 v6, 1.0, v6
v_add_f32 v5, -0.2, v5
normalize3 v4, v5, v6
v_mov_b32 v38, s5
v_mul_f32 v65, -0.422618262, v38
v_mul_f32 v66, 0.906307787, v38
v_sub_f32 v67, 0, s6

// Intersect the plane y=-1.35 and clamp to a far distance of 14.
v_sub_f32 v8, 0, v5
v_max_f32 v8, 0.0001, v8
v_rcp_f32 v8, v8
v_mul_f32 v8, 2.35, v8
v_min_f32 v8, 14.0, v8
v_mov_b32 v7, 0
s_mov_b32 s20, s2
.Lprimary:
    cameraPoint
    sdf v13, v10, v11, v12
    v_cmp_gt_f32 vcc_lo, v13, 0.001
    v_cndmask_b32 v39, 0, v13, vcc_lo
    v_add_f32 v7, v39, v7
    v_min_f32 v7, v7, v8
    s_sub_u32 s20, s20, 1
    s_cmp_lg_u32 s20, 0
    s_cbranch_scc1 .Lprimary
cameraPoint
sdf v13, v10, v11, v12
v_cmp_le_f32 vcc_lo, v13, 0.001
v_cndmask_b32 v17, 0, 1, vcc_lo
v_cmp_lt_f32 vcc_lo, v7, v8
v_cndmask_b32 v17, 0, v17, vcc_lo

// Forward differences with a four-millimetre baseline in scene units.
v_add_f32 v38, 0.004, v10
sdf v14, v38, v11, v12
v_sub_f32 v14, v14, v13
v_add_f32 v38, 0.004, v11
sdf v15, v10, v38, v12
v_sub_f32 v15, v15, v13
v_add_f32 v38, 0.004, v12
sdf v16, v10, v11, v38
v_sub_f32 v16, v16, v13
normalize3 v14, v15, v16
v_cmp_ne_u32 vcc_lo, 0, v17
v_cndmask_b32 v7, v8, v7, vcc_lo
v_cndmask_b32 v14, 0, v14, vcc_lo
v_cndmask_b32 v15, 1.0, v15, vcc_lo
v_cndmask_b32 v16, 0, v16, vcc_lo
cameraPoint

// March toward the directional light. Retain the closest angular clearance
// for a soft shadow. Travel freezes after crossing a surface or the far bound.
v_mul_f32 v48, 0.014, v14
v_add_f32 v48, v10, v48
v_mul_f32 v49, 0.014, v15
v_add_f32 v49, v11, v49
v_mul_f32 v50, 0.014, v16
v_add_f32 v50, v12, v50
v_mov_b32 v54, 0.035
v_mov_b32 v35, 1.0
s_mov_b32 s20, 20
.Lshadow:
    v_mul_f32 v51, s7, v54
    v_add_f32 v51, v48, v51
    v_mul_f32 v52, s8, v54
    v_add_f32 v52, v49, v52
    v_mul_f32 v53, s9, v54
    v_add_f32 v53, v50, v53
    sdf v13, v51, v52, v53
    v_rcp_f32 v38, v54
    v_mul_f32 v38, v13, v38
    v_mul_f32 v38, 10.0, v38
    v_max_f32 v38, 0, v38
    v_min_f32 v35, v38, v35
    v_max_f32 v13, 0, v13
    v_add_f32 v54, v13, v54
    v_min_f32 v54, 8.0, v54
    s_sub_u32 s20, s20, 1
    s_cmp_lg_u32 s20, 0
    s_cbranch_scc1 .Lshadow
v_mov_b32 v38, s3
v_and_b32 v38, 2, v38
v_cmp_ne_u32 vcc_lo, 0, v38
v_cndmask_b32 v35, 1.0, v35, vcc_lo

// One specular bounce into an analytic floor and two procedural studio panels.
dot3 v38, v4, v5, v6, v14, v15, v16
v_mul_f32 v38, 2.0, v38
v_mul_f32 v20, v38, v14
v_sub_f32 v20, v4, v20
v_mul_f32 v21, v38, v15
v_sub_f32 v21, v5, v21
v_mul_f32 v22, v38, v16
v_sub_f32 v22, v6, v22
sky v23, v24, v25, v21
panel v40, v20, v21, 0.46, 6.0, 1.0, 0.40
panel v41, v20, v21, 0.15, 8.0, -1.0, 0.18
tintAdd v23, v40, 0.78
tintAdd v24, v40, 0.88
tintAdd v25, v40, 1.00
tintAdd v23, v41, 1.00
tintAdd v24, v41, 0.65
tintAdd v25, v41, 0.34
v_sub_f32 v38, 0, v21
v_max_f32 v38, 0.0001, v38
v_rcp_f32 v38, v38
v_add_f32 v39, 1.35, v11
v_mul_f32 v38, v39, v38
v_max_f32 v38, 0, v38
v_min_f32 v38, 14.0, v38
v_mul_f32 v39, v20, v38
v_add_f32 v39, v39, v10
v_mul_f32 v40, v22, v38
v_add_f32 v40, v40, v12
checker v41, v39, v40
v_mul_f32 v39, 0.75, s8
v_add_f32 v39, 0.25, v39
v_mul_f32 v41, v39, v41
mixFloor v23, v24, v25, v41, v38
v_mov_b32 v38, s3
v_and_b32 v38, 1, v38
v_cmp_ne_u32 vcc_lo, 0, v38
v_cndmask_b32 v23, 0.035, v23, vcc_lo
v_cndmask_b32 v24, 0.045, v24, vcc_lo
v_cndmask_b32 v25, 0.065, v25, vcc_lo

// Specular = max(dot(reflect(I,N),L),0)^64; diffuse uses clamped N.L.
dot3 v36, v20, v21, v22, s7, s8, s9
v_max_f32 v36, 0, v36
.rept 6
    v_mul_f32 v36, v36, v36
.endr
v_mul_f32 v36, 0.90, v36
v_mul_f32 v36, v35, v36
dot3 v37, v14, v15, v16, s7, s8, s9
v_max_f32 v37, 0, v37
v_mul_f32 v37, v35, v37
v_mul_f32 v37, 0.115, v37
v_add_f32 v37, 0.012, v37
metalChannel v26, v23, 0.88
metalChannel v27, v24, 0.94
metalChannel v28, v25, 1.00

sky v29, v30, v31, v5
checker v41, v10, v12
v_mul_f32 v38, s8, v35
v_mul_f32 v38, 0.75, v38
v_add_f32 v38, 0.25, v38
v_mul_f32 v41, v38, v41
mixFloor v29, v30, v31, v41, v8
v_cmp_ne_u32 vcc_lo, 0, v17
v_cndmask_b32 v29, v29, v26, vcc_lo
v_cndmask_b32 v30, v30, v27, vcc_lo
v_cndmask_b32 v31, v31, v28, vcc_lo
quantize v29
quantize v30
quantize v31
v_lshlrev_b32 v30, 8, v30
v_lshlrev_b32 v31, 16, v31
v_or_b32 v29, v30, v29
v_or_b32 v29, v31, v29
v_or_b32 v29, 0xff000000, v29
global_store_dword v2, v29, s[16:17]
s_endpgm
