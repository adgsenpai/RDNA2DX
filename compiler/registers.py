"""Raw 32-bit operands as rendered by LLVM's gfx1030 MC decoder."""
from dataclasses import dataclass
import re
import struct


class CompileError(ValueError):
    pass


def float_bits(value):
    return struct.unpack('<I', struct.pack('<f', value))[0]


@dataclass(frozen=True)
class Operand:
    value: int | str | tuple[str, str]
    absolute: bool = False
    negate: bool = False


def operand(text):
    if re.fullmatch(r'-?(?:0x[\da-fA-F]+|\d+)', text):
        return Operand(int(text, 0) & 0xffffffff)
    if re.fullmatch(r'-?\d+\.\d+(?:[eE][+-]?\d+)?', text):
        return Operand(float_bits(float(text)))
    pair = re.fullmatch(r'([sv])\[(\d+):(\d+)\]', text)
    if pair and int(pair[3]) == int(pair[2]) + 1:
        return Operand((pair[1] + pair[2], pair[1] + pair[3]))
    negate = text.startswith('-')
    name = text[1:] if negate else text
    absolute = name.startswith('|') and name.endswith('|')
    name = name[1:-1] if absolute else name
    if re.fullmatch(r'[vs]\d+|exec_lo|vcc_lo|scc', name):
        return Operand(name, absolute, negate)
    raise CompileError(f'unsupported operand or instruction modifier {text!r}')


def abi(metadata):
    allowed = {'wave_size', 'output', 'initial_vgprs', 'exports'}
    if set(metadata) - allowed:
        raise CompileError(f'unknown metadata keys: {sorted(set(metadata)-allowed)}')
    if metadata.get('wave_size', 32) != 32:
        raise CompileError('only wave32 is implemented')
    output = metadata.get('output', 'texture')
    if output not in ('raw', 'texture'):
        raise CompileError(f'unsupported output aperture {output!r}')
    initial = metadata.get('initial_vgprs', {})
    exports = metadata.get('exports', [])
    if not isinstance(initial, dict) or not isinstance(exports, list):
        raise CompileError('initial_vgprs must be an object and exports a list')
    for name in [*initial, *exports]:
        if not isinstance(name, str) or not re.fullmatch(r'v(?:0|[1-9]\d{0,2})', name) or int(name[1:]) > 255:
            raise CompileError(f'invalid vector register {name!r}')
    for value in initial.values():
        literal = type(value) is int and 0 <= value <= 0xffffffff
        binding = isinstance(value, str) and re.fullmatch(r's(?:[0-9]|1[0-5])', value)
        if not (literal or binding):
            raise CompileError('initial_vgprs requires uint32 bit patterns or an s0..s15 binding')
    if exports and (output != 'raw' or len(exports) > 16):
        raise CompileError('register exports require raw output and at most 16 words')
    return output, initial, exports
