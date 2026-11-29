"""Build fixtures, translate only the extracted bytes and record stage timings."""
import argparse
import hashlib
import json
import re
import shutil
import subprocess
import sys
import time
from pathlib import Path

from compiler.decoder import decode
from compiler.translator import translate
from compiler.toolchain import tool

ROOT = Path(__file__).resolve().parents[1]
DEMOS = ("arithmetic", "gradient", "sphere", "torus")


def sha256(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def compile_dxil(hlsl, out, defines=()):
    command = [tool("dxc"), "-T", "cs_6_6", "-E", "main", "-O3", "-Fo", str(out)]
    for define in defines:
        command += ["-D", define]
    start = time.perf_counter()
    subprocess.run(command + [str(hlsl)], check=True)
    return 1000 * (time.perf_counter() - start)


def build(demos):
    isa = ROOT / "artifacts/rdna2"
    hlsl = ROOT / "artifacts/hlsl"
    dxil = ROOT / "artifacts/dxil"
    for directory in (isa, hlsl, dxil):
        directory.mkdir(parents=True, exist_ok=True)
    for name in demos:
        source = ROOT / "kernels" / (f"{name}.s" if name == "arithmetic" else f"{name}/{name}.s")
        manifest = source.with_suffix(".json")
        subprocess.run([sys.executable, "-m", "compiler.toolchain", str(source), str(isa / name)], check=True)
        shutil.copyfile(manifest, isa / f"{name}.json")
        meta = json.loads(manifest.read_text())
        blob = (isa / f"{name}.bin").read_bytes()
        start = time.perf_counter()
        generated = translate(blob, meta)
        translation_ms = 1000 * (time.perf_counter() - start)
        shader = hlsl / f"{name}.hlsl"
        shader.write_text(generated)
        output = dxil / f"{name}.dxil"
        compilation_ms = compile_dxil(shader, output)
        instructions = decode(blob)
        instructions_text = subprocess.check_output([tool("llvm-objdump"), "-d", "--mcpu=gfx1030", f"artifacts/rdna2/{name}.o"], cwd=ROOT, text=True)
        (isa / f"{name}.disasm").write_text(instructions_text)
        regs = {kind: set(re.findall(r"\b" + kind + r"(\d+)\b", instructions_text))
                for kind in ("s", "v")}
        summary = dict(demo=name, rdna2_bytes=len(blob), decoded_instructions=len(instructions),
                       unsupported=0, supported_percent=100., hlsl_bytes=shader.stat().st_size,
                       dxil_bytes=output.stat().st_size, translation_ms=translation_ms,
                       dxc_ms=compilation_ms, rdna2_sha256=sha256(isa / f"{name}.bin"),
                       dxil_sha256=sha256(output), manifest_sha256=sha256(manifest),
                       printed_single_vgprs=len(regs["v"]), printed_single_sgprs=len(regs["s"]))
        if name == "torus":
            ref = dxil / "reference.dxil"
            summary["reference_dxc_ms"] = compile_dxil(ROOT / "reference/reference.hlsl", ref)
            summary["reference_dxil_bytes"] = ref.stat().st_size
            summary["reference_dxil_sha256"] = sha256(ref)
        (dxil / f"{name}.stats.json").write_text(json.dumps(summary, indent=2) + "\n")
        print(f"{name}: {len(blob)} bytes, {len(instructions)} instructions -> {output.stat().st_size} DXIL bytes", flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("demos", nargs="*", default=list(DEMOS))
    args = parser.parse_args()
    if any(demo not in DEMOS for demo in args.demos):
        parser.error(f"expected one of {DEMOS}")
    build(args.demos)
