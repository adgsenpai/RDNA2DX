"""NumPy wave32 execution independent of the HLSL emitter."""
import operator

import numpy as np

from . import instructions as isa
from .decoder import decode
from .registers import CompileError, abi

U32 = 0xffffffff
LANES = np.arange(32, dtype=np.uint32)
LANE_BITS = np.uint32(1) << LANES
PREDICATE = {"eq": operator.eq, "ne": operator.ne, "neq": operator.ne, "lg": operator.ne,
             "lt": operator.lt, "le": operator.le, "gt": operator.gt, "ge": operator.ge}
BINARY = {"add": operator.add, "sub": operator.sub, "mul": operator.mul,
          "and": operator.and_, "or": operator.or_, "xor": operator.xor}


def floating(x):
    return np.asarray(x, dtype=np.uint32).view(np.float32)


def predicate(op, operands):
    name, dtype = op.split("_")[-2:]
    a, b = (np.asarray(x, dtype=np.uint32).view({"f32": np.float32, "i32": np.int32, "u32": np.uint32}[dtype])
            for x in operands)
    value = PREDICATE[name](a, b)
    if dtype == "f32" and name == "lg":
        value &= ~(np.isnan(a) | np.isnan(b))
    return value


def vector_value(inst, operands, old):
    op = inst.op
    name = op.split("_")[1]
    if op in isa.FLOAT:
        a = [floating(x) for x in operands]
        if name in BINARY:
            result = BINARY[name](*a)
        elif name == "subrev":
            result = a[1] - a[0]
        elif name in ("fma", "fmac"):
            c = a[2] if name == "fma" else floating(old)
            result = (a[0].astype(np.float64) * a[1].astype(np.float64) + c).astype(np.float32)
        elif name == "fract":
            result = a[0] - np.floor(a[0])
        elif name == "rsq":
            result = np.float32(1) / np.sqrt(a[0])
        elif name == "rcp":
            result = np.float32(1) / a[0]
        else:
            result = {"min": np.fmin, "max": np.fmax, "sqrt": np.sqrt, "floor": np.floor}[name](*a)
        if inst.clamp:
            result = np.clip(np.nan_to_num(result, nan=0), 0, 1)
        return np.asarray(result, dtype=np.float32).view(np.uint32)
    if name == "mov":
        return operands[0]
    if name == "cndmask":
        return np.where(operands[2] & LANE_BITS, operands[1], operands[0])
    if name == "cvt":
        _, _, dest, source = op.split("_")
        a = np.asarray(operands[0], dtype=np.uint32)
        if dest == "f32":
            return a.view(np.int32 if source == "i32" else np.uint32).astype(np.float32).view(np.uint32)
        value = np.nan_to_num(a.view(np.float32).astype(np.float64), nan=0)
        lo, hi = (-2**31, 2**31-1) if dest == "i32" else (0, U32)
        return np.clip(value, lo, hi).astype(np.int64).astype(np.uint32)
    if name == "subrev":
        return operands[1] - operands[0]
    if name.endswith("rev"):
        shift, value = operands[0] & np.uint32(31), operands[1]
        if name == "lshlrev":
            return value << shift
        if name == "ashrrev":
            return (np.asarray(value).view(np.int32) >> np.asarray(shift, dtype=np.int32)).astype(np.uint32)
        return value >> shift
    return BINARY[name](*operands)


def execute_wave(code, initial, exports, cb, x, y, width, memory):
    vector = {f"v{i}": np.zeros(32, np.uint32) for i in range(256)}
    vector["v0"] = LANES + np.uint32(x)
    vector["v1"].fill(y)
    for name, value in initial.items():
        vector[name].fill(cb[int(value[1:])] if isinstance(value, str) else value)
    scalar = {f"s{i}": np.uint32(value) for i, value in enumerate(cb)}
    active_count = min(32, width-x)
    scalar.update(scc=np.uint32(0), vcc_lo=np.uint32(0), exec_lo=np.uint32((1 << active_count)-1))

    def read(arg):
        key = arg.value
        if isinstance(key, int):
            value = np.uint32(key)
        elif key.startswith("v") and key != "vcc_lo":
            value = vector[key]
        else:
            value = scalar.get(key, np.uint32(0))
        if arg.absolute:
            value = value & np.uint32(0x7fffffff)
        if arg.negate:
            value = value ^ np.uint32(0x80000000)
        return value

    def base(pair):
        lo, hi = pair.value
        return int(scalar.get(lo, 0)) + (int(scalar.get(hi, 0)) << 32)

    pc = 0
    for _ in range(1_048_576):
        inst = code[pc]
        op = inst.op
        pc += inst.size
        if op in isa.BRANCH:
            if op == "s_branch":
                pc = inst.target
            else:
                suffix = op.rsplit("_", 1)[1]
                key = {"scc0":"scc", "scc1":"scc", "execz":"exec_lo", "execnz":"exec_lo",
                       "vccz":"vcc_lo", "vccnz":"vcc_lo"}[suffix]
                if bool(scalar[key]) == (suffix in ("scc1", "execnz", "vccnz")):
                    pc = inst.target
            continue
        active = (scalar["exec_lo"] & LANE_BITS) != 0
        if op == "s_endpgm":
            if x == 0 and y == 0:
                for i, reg in enumerate(exports):
                    memory[i] = vector[reg][0]
            return
        if op == "s_waitcnt":
            continue
        dest, *args = inst.args
        d = dest.value
        if op in isa.VECTOR or op in isa.FLOAT:
            result = vector_value(inst, [read(a) for a in args], vector[d])
            np.copyto(vector[d], np.asarray(result, dtype=np.uint32), where=active)
        elif op in isa.VECTOR_CMP:
            lanes = active & predicate(op, [read(a) for a in args])
            scalar[d] = np.bitwise_or.reduce(np.where(lanes, LANE_BITS, np.uint32(0)))
        elif op in isa.SCALAR_CMP:
            scalar["scc"] = np.uint32(predicate(op, [read(a) for a in inst.args]))
        elif op in isa.SCALAR:
            a, *rest = (int(read(t)) for t in args)
            if op == "s_mov_b32":
                scalar[d] = np.uint32(a)
            elif op == "s_and_saveexec_b32":
                old = int(scalar["exec_lo"])
                scalar[d], scalar["exec_lo"], scalar["scc"] = map(np.uint32, (old, old & a, bool(old & a)))
            else:
                b = rest[0]
                action = op.split("_")[1]
                value = BINARY[action](a, b) & U32
                cc = value < a if action == "add" else a < b if action == "sub" else value != 0
                scalar[d], scalar["scc"] = np.uint32(value), np.uint32(cc)
        elif op == "s_load_dword":
            address = base(args[0]) + int(read(args[1]))
            scalar[d] = cb[address//4] if address % 4 == 0 and address < 64 else np.uint32(0)
        elif op.startswith("global_"):
            store = op == "global_store_dword"
            address = np.broadcast_to(read(dest if store else args[0]), (32,))
            address = address.astype(np.uint64) + np.uint64((base(args[1]) + inst.offset) % 2**64)
            valid = ((address & 3) == 0) & (address // 4 < len(memory))
            indices = (address[active & valid] // 4).astype(np.intp)
            if store:
                memory[indices] = np.broadcast_to(read(args[0]), (32,))[active & valid]
            else:
                vector[d][active] = 0
                vector[d][active & valid] = memory[indices]
    raise CompileError("interpreter instruction limit exceeded")


def run(blob, metadata, constants, width, height):
    output, initial, exports = abi(metadata)
    if width <= 0 or height <= 0 or len(constants) != 16:
        raise ValueError("positive dimensions and sixteen constants are required")
    cb = np.asarray(constants, dtype=np.uint32)
    code = {inst.pc: inst for inst in decode(blob)}
    memory = np.zeros(width*height if output == "texture" else 16, dtype=np.uint32)
    with np.errstate(all="ignore"):
        for y in range(height):
            for x in range(0, width, 32):
                execute_wave(code, initial, exports, cb, x, y, width, memory)
    return memory.reshape(height, width) if output == "texture" else memory
