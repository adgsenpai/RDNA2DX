"""The accepted, explicitly enumerated RDNA2 instruction forms."""
FLOAT = {
    'v_add_f32': 2, 'v_sub_f32': 2, 'v_subrev_f32': 2, 'v_mul_f32': 2,
    'v_min_f32': 2, 'v_max_f32': 2, 'v_fma_f32': 3, 'v_fmac_f32': 2,
    'v_sqrt_f32': 1, 'v_rsq_f32': 1, 'v_rcp_f32': 1, 'v_floor_f32': 1,
    'v_fract_f32': 1,
}
VECTOR = {
    'v_mov_b32': 1, 'v_add_nc_u32': 2, 'v_sub_nc_u32': 2, 'v_subrev_nc_u32': 2,
    'v_and_b32': 2, 'v_or_b32': 2, 'v_xor_b32': 2, 'v_lshlrev_b32': 2,
    'v_lshrrev_b32': 2, 'v_ashrrev_i32': 2, 'v_mul_lo_u32': 2, 'v_cndmask_b32': 3,
    'v_cvt_f32_u32': 1, 'v_cvt_f32_i32': 1, 'v_cvt_u32_f32': 1, 'v_cvt_i32_f32': 1,
}
SCALAR = {
    's_mov_b32': 1, 's_and_b32': 2, 's_or_b32': 2, 's_xor_b32': 2,
    's_add_u32': 2, 's_sub_u32': 2, 's_and_saveexec_b32': 1,
}
VECTOR_CMP = {f'v_cmp_{p}_{t}' for t in ('u32', 'i32', 'f32')
              for p in ('lt','le','eq','gt','ge')}
VECTOR_CMP |= {'v_cmp_ne_u32','v_cmp_ne_i32','v_cmp_lg_f32','v_cmp_neq_f32'}
SCALAR_CMP = {f's_cmp_{p}_{t}' for t in ('i32','u32') for p in ('eq','lg','lt','le','gt','ge')}
BRANCH = {'s_branch'} | {f's_cbranch_{c}' for c in ('scc0','scc1','vccz','vccnz','execz','execnz')}
ARITY = {op: n+1 for group in (FLOAT,VECTOR,SCALAR) for op,n in group.items()}
ARITY.update(dict.fromkeys(VECTOR_CMP,3))
ARITY.update(dict.fromkeys(SCALAR_CMP,2))
ARITY.update(dict.fromkeys(BRANCH,1))
ARITY.update(s_endpgm=0,s_waitcnt=0,global_load_dword=3,global_store_dword=3,s_load_dword=3)
