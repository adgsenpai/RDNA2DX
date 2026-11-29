import numpy as np

from compiler.decoder import decode
from compiler.interpreter import run
from compiler.translator import translate
from reference.cpu_renderer import constants


def test_backedge_and_scc(program):
    blob = program('s_mov_b32 s20, 3\nv_mov_b32 v5, 0\nrepeat:\n'
                   'v_add_nc_u32 v5, 1, v5\ns_sub_u32 s20, s20, 1\n'
                   's_cmp_gt_u32 s20, 0\ns_cbranch_scc1 repeat\ns_endpgm\n')
    branch = decode(blob)[-2]
    assert branch.target < branch.pc
    abi = {'output':'raw', 'exports':['v5']}
    assert run(blob,abi,constants(1,1,32),1,1)[0] == 3
    assert '[loop] do' in translate(blob, abi)


def test_wave_mask_and_restore(program):
    blob = program('v_mov_b32 v2, 0\nv_cmp_lt_u32 vcc_lo, 0, v0\n'
                   's_and_saveexec_b32 s24, vcc_lo\ns_cbranch_execz done\n'
                   'v_mov_b32 v2, 127\ndone:\ns_mov_b32 exec_lo, s24\n'
                   'v_lshlrev_b32 v3, 2, v0\nglobal_store_dword v3, v2, s[16:17]\ns_endpgm\n')
    result = run(blob,{},constants(33,1,32),33,1)
    np.testing.assert_array_equal(result[0], [0]+[127]*32)


def test_loop_exit_uses_pc_dispatch(program):
    blob = program('v_mov_b32 v5, 0\nagain:\n'
                   'v_add_nc_u32 v5, 1, v5\n'
                   's_cmp_eq_u32 s0, 1\ns_cbranch_scc1 out\ns_branch again\nout:\ns_endpgm\n')
    abi = {'output':'raw', 'exports':['v5']}
    assert run(blob,abi,constants(1,1,32),1,1)[0] == 1
    assert 'switch (pc)' in translate(blob, abi)
