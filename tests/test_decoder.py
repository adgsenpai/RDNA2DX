import pytest

from compiler.decoder import decode
from compiler.registers import CompileError
from compiler.toolchain import assemble


def test_instruction_boundaries_and_modifiers(program):
    code = decode(program('v_mul_f32_e64 v3, -|v2|, v1 clamp\ns_endpgm\n'))
    assert [(i.pc, i.size, i.op) for i in code] == [(0, 8, 'v_mul_f32'), (8, 4, 's_endpgm')]
    assert code[0].clamp and code[0].args[1].absolute and code[0].args[1].negate


def test_invalid_and_unsupported_bytes(program):
    with pytest.raises(CompileError, match='nonempty dwords'):
        decode(b'\x00')
    with pytest.raises(CompileError, match='unsupported instruction'):
        decode(program('s_nop 0\ns_endpgm\n'))
    with pytest.raises(CompileError, match='instruction boundary'):
        decode(program('s_branch 1\nv_add_f32_e64 v0, v1, v2\ns_endpgm\n'))


def test_llvm_ir_machine_code(tmp_path):
    src = tmp_path / 'entry.ll'
    src.write_text('define amdgpu_kernel void @entry() { ret void }\n')
    blob = assemble(src, tmp_path / 'out')
    assert b'\x00\x00\x81\xbf' in blob
