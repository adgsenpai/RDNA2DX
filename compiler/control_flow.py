from .ir import Block
from .registers import CompileError


def blocks(code):
    addresses = {i.pc for i in code}
    leaders = {0}
    for i in code:
        if i.target is not None:
            if i.target not in addresses:
                raise CompileError(f'0x{i.pc:x}: branch target 0x{i.target:x} is not an instruction boundary')
            leaders.add(i.target)
        if i.target is not None or i.op == 's_endpgm':
            leaders.add(i.pc+i.size)
    if code[-1].op not in ('s_endpgm', 's_branch'):
        raise CompileError('program falls through end of binary')
    rows = []
    start = 0
    for j,i in enumerate(code):
        if i.pc+i.size in leaders or j+1 == len(code):
            rows.append(Block(code[start].pc,code[start:j+1],i.pc+i.size))
            start = j+1
    return rows


def structured(code):
    """Intervals delimit forward skips and natural do/while loops. Reject crossing edges."""
    spans = []
    for i in code:
        if i.target is None:
            continue
        if i.target <= i.pc:
            spans.append((i.target, i.pc+i.size, 'loop', i))
        else:
            spans.append((i.pc, i.target, 'skip', i))
    for j,(a,b,kind,_) in enumerate(spans):
        for c,d,other_kind,_ in spans[:j]:
            if a<c<b<d or c<a<d<b or (a,b)==(c,d):
                return None
            # A branch from a loop body to immediately after its backedge
            # leaves the loop. A nested forward-skip guard cannot express it.
            if b == d and ((kind == 'loop' and other_kind == 'skip' and a < c)
                           or (other_kind == 'loop' and kind == 'skip' and c < a)):
                return None
    return spans
