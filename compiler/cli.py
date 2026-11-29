import argparse
import json
from pathlib import Path
import sys
from .registers import CompileError
from .toolchain import compile_dxil
from .translator import translate


def main():
    p = argparse.ArgumentParser(description='Recompile raw wave32 gfx1030 instruction bytes to HLSL or DXIL.')
    p.add_argument('--input',type=Path,required=True)
    p.add_argument('--arch',choices=['gfx1030'],default='gfx1030')
    p.add_argument('--metadata',type=Path,required=True)
    p.add_argument('--target',choices=['hlsl','dxil'],default='dxil')
    p.add_argument('--output',type=Path,required=True)
    args = p.parse_args()
    source = translate(args.input.read_bytes(),json.loads(args.metadata.read_text()))
    args.output.parent.mkdir(parents=True,exist_ok=True)
    hlsl = args.output if args.target=='hlsl' else args.output.with_suffix('.hlsl')
    hlsl.write_text(source)
    if args.target=='dxil':
        compile_dxil(hlsl,args.output)


if __name__=='__main__':
    try:
        main()
    except (CompileError, OSError) as e:
        sys.exit(str(e))
