// R = x modulo 256, G = y modulo 256, B = (x XOR y) modulo 256.
.text
v_mul_lo_u32 v2, s0, v1
v_add_nc_u32 v2, v0, v2
v_lshlrev_b32 v2, 2, v2
v_and_b32 v3, 255, v0
v_and_b32 v4, 255, v1
v_xor_b32 v5, v3, v4
v_lshlrev_b32 v4, 8, v4
v_lshlrev_b32 v5, 16, v5
v_or_b32 v3, v3, v4
v_or_b32 v3, v3, v5
v_or_b32 v3, 0xff000000, v3
global_store_dword v2, v3, s[16:17]
s_endpgm
