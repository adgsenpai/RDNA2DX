"""Decode source-free machine bytes through LLVM's stable C disassembler API."""
import ctypes as C
from ctypes.util import find_library
from functools import lru_cache
import os
from pathlib import Path
import re

from . import instructions as isa
from .control_flow import blocks
from .ir import Instruction
from .registers import CompileError, operand


@lru_cache
def _llvm():
    local = Path(__file__).resolve().parents[1] / '.tools/llvm/usr/lib/x86_64-linux-gnu'
    candidates = [os.getenv('LLVM_LIBRARY'), *map(str, sorted(local.glob('libLLVM.so.*')))] + [find_library(f'LLVM-{n}') for n in range(22,15,-1)] + [find_library('LLVM')]
    for path in filter(None,candidates):
        try:
            lib = C.CDLL(path)
            for component in ('TargetInfo','Target','TargetMC','Disassembler'):
                getattr(lib,'LLVMInitializeAMDGPU'+component)()
            break
        except (OSError, AttributeError):
            continue
    else:
        raise CompileError('libLLVM with AMDGPU MC is required (set LLVM_LIBRARY)')
    lib.LLVMCreateDisasmCPUFeatures.argtypes = [C.c_char_p]*3+[C.c_void_p,C.c_int,C.c_void_p,C.c_void_p]
    lib.LLVMCreateDisasmCPUFeatures.restype = C.c_void_p
    lib.LLVMDisasmInstruction.argtypes = [C.c_void_p,C.c_void_p,C.c_uint64,C.c_uint64,C.c_void_p,C.c_size_t]
    lib.LLVMDisasmInstruction.restype = C.c_size_t
    lib.LLVMDisasmDispose.argtypes = [C.c_void_p]
    return lib


def _parse(pc,size,text):
    parts = text.split(None,1)
    op = re.sub(r'_e(?:32|64)$','',parts[0])
    if op not in isa.ARITY:
        raise CompileError(f'unsupported instruction {parts[0]}')
    tail = parts[1] if len(parts)==2 else ''
    if op == 's_waitcnt':
        # In the sequential model all loads/stores are issued synchronously.
        if not re.fullmatch(r'(?:[a-z]+cnt\(\d+\)(?:\s*&?\s*)?)+|0x[0-9a-f]+|\d+',tail):
            raise CompileError(f'unsupported wait counters {tail}')
        tail = ''
    clamp = tail.endswith(' clamp')
    if clamp:
        if op not in isa.FLOAT:
            raise CompileError('clamp on a non-float operation')
        tail = tail[:-6]
    offset = 0
    match = re.search(r' offset:(-?\d+)$',tail)
    if match and op.startswith('global_'):
        offset = int(match[1])
        tail = tail[:match.start()]
    args = tuple(operand(a.strip()) for a in tail.split(',')) if tail else ()
    if len(args) != isa.ARITY[op]:
        raise CompileError(f'unexpected operand count for {op}')
    for n,arg in enumerate(args):
        if arg.absolute or arg.negate:
            if n==0 or (op not in isa.FLOAT and op not in isa.VECTOR_CMP and op not in ('v_cvt_u32_f32','v_cvt_i32_f32')):
                raise CompileError('unsupported source modifier')
        if isinstance(arg.value,tuple) and not ((op.startswith('global_') and n==2) or (op=='s_load_dword' and n==1)):
            raise CompileError('unsupported register pair')
    if op.startswith('global_') or op=='s_load_dword':
        pair = args[1 if op=='s_load_dword' else 2].value
        if not isinstance(pair,tuple) or not pair[0].startswith('s'):
            raise CompileError('only scalar base pair + byte offset addressing is implemented')
    return Instruction(pc,size,op,args,text,clamp,offset)


def decode(blob: bytes):
    if not blob or len(blob)%4:
        raise CompileError('gfx1030 input must contain a whole number of nonempty dwords')
    lib = _llvm()
    context = lib.LLVMCreateDisasmCPUFeatures(b'amdgcn-amd-amdhsa',b'gfx1030',b'+wavefrontsize32',None,0,None,None)
    if not context:
        raise CompileError('LLVM could not create gfx1030 wave32 disassembler')
    data, buf = C.create_string_buffer(blob), C.create_string_buffer(1024)
    code, pc = [], 0
    try:
        while pc < len(blob):
            size = lib.LLVMDisasmInstruction(context,C.byref(data,pc),len(blob)-pc,pc,buf,len(buf))
            if not size:
                raise CompileError(f'0x{pc:x}: invalid or truncated gfx1030 instruction')
            s = buf.value.decode().strip()
            try:
                code.append(_parse(pc,size,s))
            except CompileError as exc:
                raise CompileError(f'0x{pc:x} ({s}): {exc}') from exc
            pc += size
    finally:
        lib.LLVMDisasmDispose(context)
    result = tuple(code)
    blocks(result)
    return result
