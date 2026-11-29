"""Lower register-transfer instructions into a Shader Model 6.6 wave32 compute entry."""
from . import instructions as isa
from .control_flow import blocks, structured
from .registers import abi


def bits(arg):
    value = arg.value
    s = f'0x{value:08x}u' if isinstance(value,int) else value
    if arg.absolute:
        s = f'({s} & 0x7fffffffu)'
    if arg.negate:
        s = f'({s} ^ 0x80000000u)'
    return s


def vector_expr(i, lane_vcc):
    op = i.op
    a = [bits(x) for x in i.args[1:]]
    f = [f'asfloat({x})' for x in a]
    if op in isa.FLOAT:
        name = op.split('_')[1]
        if name in ('add','sub','subrev','mul'):
            expr = f'rd_{name}({f[0]}, {f[1]})'
        elif name in ('fma','fmac'):
            third = f[2] if name=='fma' else f'asfloat({i.args[0].value})'
            expr = f'mad({f[0]}, {f[1]}, {third})'
        else:
            fn = {'fract':'frac','rsq':'rsqrt'}.get(name,name)
            expr = f'{fn}({", ".join(f)})'
        if i.clamp:
            expr = f'saturate({expr})'
        return f'asuint({expr})'
    if op == 'v_mov_b32':
        return a[0]
    if op == 'v_cndmask_b32':
        cond = 'laneVcc' if a[2]=='vcc_lo' and lane_vcc else f'(({a[2]} & laneBit) != 0u)'
        return f'({cond} ? {a[1]} : {a[0]})'
    if op.startswith('v_cvt_'):
        to,src = op.split('_')[2:]
        if to=='f32':
            return f'asuint(float({"asint("+a[0]+")" if src=="i32" else a[0]}))'
        return f'rd_{to}({f[0]})'
    if op in ('v_lshlrev_b32','v_lshrrev_b32','v_ashrrev_i32'):
        sign = f'asint({a[1]})' if op=='v_ashrrev_i32' else a[1]
        return f'asuint({sign} {"<<" if op=="v_lshlrev_b32" else ">>"} ({a[0]} & 31u))'
    symbol = {'add':'+','sub':'-','subrev':'-','and':'&','or':'|','xor':'^','mul':'*'}[op.split('_')[1]]
    if op=='v_subrev_nc_u32':
        a.reverse()
    return f'({a[0]} {symbol} {a[1]})'


def compare(i):
    pred,ty = i.op.split('_')[-2:]
    a,b = (bits(t) for t in i.args[-2:])
    cast = {'f32':'asfloat','i32':'asint','u32':'uint'}[ty]
    x,y = f'{cast}({a})', f'{cast}({b})'
    symbol = {'lt':'<','le':'<=','gt':'>','ge':'>=','eq':'==','lg':'!=','ne':'!=','neq':'!='}[pred]
    expr = f'({x} {symbol} {y})'
    if ty=='f32' and pred=='lg':
        expr = f'({expr} && !isnan({x}) && !isnan({y}))'
    return expr


COND = {'s_branch':'true','s_cbranch_scc1':'scc != 0u','s_cbranch_scc0':'scc == 0u',
        's_cbranch_execz':'exec_lo == 0u','s_cbranch_execnz':'exec_lo != 0u',
        's_cbranch_vccz':'vcc_lo == 0u','s_cbranch_vccnz':'vcc_lo != 0u'}


def lane_predicate_only(code):
    for i in code:
        if i.op in ('s_cbranch_vccz','s_cbranch_vccnz'):
            return False
        for n,a in enumerate(i.args):
            if a.value=='vcc_lo' and not ((n==0 and i.op in isa.VECTOR_CMP)
                                          or (n==3 and i.op=='v_cndmask_b32')):
                return False
    return True


def generate(code, metadata):
    output, initial, exports = abi(metadata)
    lane_vcc = lane_predicate_only(code)
    dynamic = any(i.op=='s_and_saveexec_b32' or (i.args and i.args[0].value=='exec_lo' and i.op in (isa.SCALAR.keys() | isa.VECTOR_CMP))
                  for i in code)
    regs = {'v0','v1','exec_lo','vcc_lo','scc',*initial,*exports}
    for i in code:
        for a in i.args:
            if isinstance(a.value,tuple):
                regs.update(a.value)
            elif isinstance(a.value,str):
                regs.add(a.value)
    preamble = '''// Generated from gfx1030 machine bytes. Each instruction retains its byte PC.
cbuffer Constants : register(b0) { uint4 cb[4]; }
RWTexture2D<float4> image : register(u0);
RWByteAddressBuffer raw : register(u1);
float rd_add(float x, float y) { precise float z = x+y; return z; }
float rd_sub(float x, float y) { precise float z = x-y; return z; }
float rd_subrev(float x, float y) { precise float z = y-x; return z; }
float rd_mul(float x, float y) { precise float z = x*y; return z; }
uint rd_u32(float x) { return isnan(x) || x <= 0.0 ? 0u : (x >= 4294967296.0 ? 0xffffffffu : uint(x)); }
uint rd_i32(float x) { return isnan(x) ? 0u : (x >= 2147483648.0 ? 0x7fffffffu : (x <= -2147483648.0 ? 0x80000000u : asuint(int(x)))); }
[WaveSize(32)]
[numthreads(32,1,1)]
void main(uint3 group : SV_GroupID) {
    uint lane = WaveGetLaneIndex(), laneBit = 1u << lane;
    uint2 tid = uint2(group.x * 32u + lane, group.y);
    bool inside = all(tid < cb[0].xy);
    uint exec_lo = WaveActiveBallot(inside).x, vcc_lo = 0u, scc = 0u;
    bool laneVcc = false;'''
    lines = preamble.splitlines()
    depth = 1
    def emit(s):
        lines.append('    '*depth+s)
    for name in sorted(regs-{'vcc_lo','exec_lo','scc'}):
        n = int(name[1:])
        val = f'cb[{n//4}][{n%4}]' if name.startswith('s') and n<16 else {'v0':'tid.x','v1':'tid.y'}.get(name,'0u')
        if name in initial:
            source = initial[name]
            if isinstance(source,str):
                k = int(source[1:])
                val = f'cb[{k//4}][{k%4}]'
            else:
                val = f'0x{source:08x}u'
        emit(f'uint {name} = {val};')
    active = '((exec_lo & laneBit) != 0u)' if dynamic else 'inside'

    def ins(i):
        nonlocal depth
        op = i.op
        emit(f'// {i.pc:04x}  {i.text}')
        if op=='s_endpgm':
            for n,r in enumerate(exports):
                emit(f'if (all(tid == 0u)) raw.Store({n*4}u, {r});')
            emit('return;')
            return
        if op=='s_waitcnt':
            return
        dst = i.args[0].value
        if op in isa.FLOAT or op in isa.VECTOR:
            prefix = f'if ({active}) ' if dynamic else ''
            emit(f'{prefix}{dst} = {vector_expr(i,lane_vcc)};')
        elif op in isa.VECTOR_CMP:
            expr = f'({active} && {compare(i)})'
            if lane_vcc and dst=='vcc_lo':
                emit(f'laneVcc = {expr};')
            else:
                emit(f'{dst} = WaveActiveBallot({expr}).x;')
        elif op in isa.SCALAR_CMP:
            emit(f'scc = uint({compare(i)});')
        elif op in isa.SCALAR:
            a = [bits(t) for t in i.args[1:]]
            if op=='s_mov_b32':
                emit(f'{dst} = {a[0]};')
            elif op=='s_and_saveexec_b32':
                emit(f'{{ uint newExec = exec_lo & {a[0]}; {dst} = exec_lo; exec_lo = newExec; scc = uint(newExec != 0u); }}')
            else:
                symbol = {'and':'&','or':'|','xor':'^','add':'+','sub':'-'}[op.split('_')[1]]
                expr = f'({a[0]} {symbol} {a[1]})'
                cc = {'s_add_u32': f'{expr} < {a[0]}', 's_sub_u32': f'{a[0]} < {a[1]}'}.get(op, f'{expr} != 0u')
                # Both destinations observe the old inputs.
                emit(f'{{ uint value = {expr}; uint flag = uint({cc}); {dst} = value; scc = flag; }}')
        elif op=='s_load_dword':
            lo,hi = i.args[1].value
            emit(f'{{ uint64_t addr = (uint64_t({hi}) << 32) + {lo} + {bits(i.args[2])};')
            emit(f'  {dst} = (addr < 64u && (addr & 3u) == 0u) ? cb[uint(addr) >> 4][(uint(addr) >> 2) & 3u] : 0u; }}')
        elif op.startswith('global_'):
            store = op=='global_store_dword'
            address = bits(i.args[0 if store else 1])
            lo,hi = i.args[2].value
            emit('{')
            depth+=1
            # Apertures are aligned dword arrays. Overflow is outside the ABI.
            emit(f'uint64_t addr = (uint64_t({hi}) << 32) + {lo} + {address} + ({i.offset});')
            if output=='texture':
                emit('uint word = uint(addr) >> 2;')
                emit('uint2 xy = uint2(word % cb[0].x, word / cb[0].x);')
                valid = 'addr <= 0xffffffffu && (addr & 3u) == 0u && xy.y < cb[0].y'
                if store:
                    data = bits(i.args[1])
                    emit(f'if ({active} && {valid}) image[xy] = float4(({data} >> uint4(0,8,16,24)) & 255u) / 255.0;')
                else:
                    emit(f'if ({active}) {{ uint4 p = {valid} ? uint4(round(image[xy]*255.0)) : 0u; {dst} = p.x|(p.y<<8)|(p.z<<16)|(p.w<<24); }}')
            else:
                emit('uint length; raw.GetDimensions(length);')
                valid = '(addr & 3u) == 0u && addr < length'
                if store:
                    emit(f'if ({active} && {valid}) raw.Store(uint(addr), {bits(i.args[1])});')
                else:
                    emit(f'if ({active}) {dst} = {valid} ? raw.Load(uint(addr)) : 0u;')
            depth-=1
            emit('}')
        else:
            raise AssertionError(op)
    spans = structured(code)
    if spans is not None:
        for i in code:
            for a,b,kind,j in spans:
                if b==i.pc and kind=='skip':
                    depth-=1
                    emit('}')
            for a,b,kind,j in sorted(spans,key=lambda s:-s[1]):
                if a==i.pc and kind=='loop':
                    emit('[loop] do {')
                    depth+=1
            if i.target is None:
                ins(i)
            elif i.target<=i.pc:
                depth-=1
                emit(f'}} while ({COND[i.op]}); // {i.pc:04x} {i.text}')
            else:
                emit(f'if (!({COND[i.op]})) {{ // {i.pc:04x} {i.text}')
                depth+=1
    else:
        emit('uint pc = 0u;')
        emit('[loop] for (uint visits=0; visits<1048576u; ++visits) { switch (pc) {')
        depth+=1
        for block in blocks(code):
            emit(f'case {block.pc}u: {{')
            depth+=1
            for i in block.instructions:
                if i.target is None:
                    ins(i)
            last = block.instructions[-1]
            if last.op!='s_endpgm':
                nxt = (f'({COND[last.op]}) ? {last.target}u : {block.next_pc}u'
                       if last.target is not None else f'{block.next_pc}u')
                emit(f'pc = {nxt}; break;')
            depth-=1
            emit('}')
        emit('default: return;')
        depth-=1
        emit('} }')
    lines.append('}')
    return '\n'.join(lines)+'\n'
