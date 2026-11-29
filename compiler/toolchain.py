"""Assemble/compile a single entry and extract the executable bytes from its ELF object."""
import argparse
import os
from pathlib import Path
import shutil
import subprocess
from .registers import CompileError


ROOT = Path(__file__).resolve().parents[1]


def tool(name):
    override = os.environ.get(name.upper().replace('-','_'))
    candidates = [override] if override else [name, *[f'{name}-{n}' for n in range(22,15,-1)]]
    for candidate in candidates:
        if path := shutil.which(candidate):
            return path
    if not override:
        folder = ROOT / ('.tools/dxc/bin' if name=='dxc' else '.tools/llvm/usr/lib/llvm-21/bin')
        if (folder/name).is_file():
            return str(folder/name)
    raise CompileError(f'cannot locate {name}; run setup.sh or set {name.upper().replace("-","_")}')


def assemble(source, stem):
    source, stem = Path(source), Path(stem)
    stem.parent.mkdir(parents=True,exist_ok=True)
    obj, binary = stem.with_suffix('.o'), stem.with_suffix('.bin')
    opts = ['-mcpu=gfx1030','-mattr=+wavefrontsize32','-filetype=obj']
    if source.suffix.lower()=='.s':
        argv = [tool('llvm-mc'),'-triple=amdgcn-amd-amdhsa']
    elif source.suffix.lower()=='.ll':
        argv = [tool('llc'),'-mtriple=amdgcn-amd-amdhsa']
    else:
        raise CompileError('input must be AMDGPU assembly (.s) or LLVM IR (.ll)')
    subprocess.run([*argv,*opts,str(source),'-o',str(obj)],check=True)
    # Relocations into .text cannot be resolved by a raw .text dump.
    sections = subprocess.check_output([tool('llvm-readobj'),'--sections',str(obj)],text=True)
    if any(f'Name: {name} ' in sections for name in ('.rel.text','.rela.text')):
        raise CompileError('unresolved .text relocations are unsupported')
    subprocess.run([tool('llvm-objcopy'),'--dump-section',f'.text={binary}',str(obj)],check=True)
    return binary.read_bytes()


def compile_dxil(hlsl, dxil):
    subprocess.run([tool('dxc'),'-T','cs_6_6','-E','main','-O3','-Fo',str(dxil),str(hlsl)],check=True)


if __name__=='__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('source')
    parser.add_argument('output_stem')
    args = parser.parse_args()
    assemble(args.source,args.output_stem)
