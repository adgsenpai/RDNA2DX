import numpy as np
import pytest

from compiler.interpreter import run
from compiler.registers import float_bits
from compiler.translator import translate
from reference.cpu_renderer import constants


@pytest.mark.parametrize('a,b', [(5,3),(-5,3),(0,-2),(1e18,1e18),(1e-18,1e-18),(.1,.3)])
def test_runtime_bit_patterns(sample, a, b):
    blob, abi = sample('arithmetic')
    config = constants(1,1,32)
    config[10:12] = map(float_bits, (a,b))
    words = run(blob, abi, config, 1, 1)
    p, q = np.float32(a), np.float32(b)
    np.testing.assert_array_equal(words[:2].view(np.float32), [p+q, (p+q)*q])
    assert 'cb[2][2]' in translate(blob, abi)


def test_signed_conversion_and_scalar_load(program):
    blob = program('s_load_dword s20, s[16:17], 40\ns_waitcnt lgkmcnt(0)\n'
                   'v_cvt_i32_f32 v2, s20\nv_cvt_f32_i32 v3, v2\ns_endpgm\n')
    cb = constants(1,1,32)
    cb[10] = float_bits(-3.75)
    module = {'output':'raw', 'exports':['v2','v3']}
    words = run(blob,module,cb,1,1)
    assert words[0] == 0xfffffffd
    assert words[1] == float_bits(-3)
