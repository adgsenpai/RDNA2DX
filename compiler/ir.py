"""Wave instructions preserve byte addresses, typed operations and operand bit patterns."""
from dataclasses import dataclass
from .instructions import BRANCH
from .registers import Operand


@dataclass(frozen=True)
class Instruction:
    pc: int
    size: int
    op: str
    args: tuple[Operand, ...]
    text: str
    clamp: bool = False
    offset: int = 0

    @property
    def target(self):
        if self.op not in BRANCH:
            return None
        imm = self.args[0].value & 0xffff
        return self.pc + 4 + 4 * (imm - 65536 if imm & 0x8000 else imm)


@dataclass(frozen=True)
class Block:
    pc: int
    instructions: tuple[Instruction, ...]
    next_pc: int
