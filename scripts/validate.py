"""Compare interpreted ISA, NVIDIA readback and the independent scene model."""
import argparse
import json
import subprocess
from pathlib import Path

import numpy as np
from PIL import Image

from scripts.image_metrics import image_metrics
from compiler.interpreter import run
from compiler.registers import float_bits
from reference.cpu_renderer import constants, render

RESULTS = Path("benchmarks")
IMAGES = Path("artifacts/screenshots")


def interpreter_image(name, width, height, steps, flags=3, time=0):
    source = Path("artifacts/rdna2") / name
    words = run(source.with_suffix(".bin").read_bytes(), json.loads(source.with_suffix(".json").read_text()),
                constants(width, height, steps, flags=flags, time=time), width, height)
    return np.ascontiguousarray(words, dtype="<u4").view(np.uint8).reshape(height, width, 4)


def capture(name, output, width, height, flags=3, time=0, reference=False):
    cmd = ["./run.sh", "--demo", name, "--quality", "low", "--headless", "--width", str(width),
           "--height", str(height), "--time", str(time), "--output", str(output)]
    if reference:
        cmd.extend(["--shader", "artifacts/dxil/reference.dxil"])
    if not flags & 1:
        cmd.append("--no-reflections")
    if not flags & 2:
        cmd.append("--no-shadows")
    result = subprocess.run(cmd, check=True, stdout=subprocess.PIPE, text=True)
    print(result.stdout.strip(), flush=True)
    with Image.open(output) as image:
        return np.array(image.convert("RGB"))


def validate(cpu_only):
    IMAGES.mkdir(parents=True, exist_ok=True)
    work = Path("build/validation")
    work.mkdir(parents=True, exist_ok=True)
    comparison = {}
    for name in ("gradient", "sphere", "torus"):
        w, h = 65, 36  # A partial final wave in every row.
        cpu = render(name, w, h, 48)
        interp = interpreter_image(name, w, h, 48)
        comparisons = {"interpreter_vs_numpy": image_metrics(interp, cpu)}
        if not cpu_only:
            gpu = capture(name, work / f"{name}.ppm", w, h)
            comparisons["translated_vs_interpreter"] = image_metrics(gpu, interp)
            comparisons["translated_vs_numpy"] = image_metrics(gpu, cpu)
        comparison[name] = comparisons
    if not cpu_only:
        w, h = 640, 360
        final = capture("torus", work / "torus-low.ppm", w, h)
        direct = capture("torus", work / "direct.ppm", w, h, reference=True)
        cpu = render("torus", w, h, 48)
        comparison["torus_low"] = {"translated_vs_direct": image_metrics(final, direct),
                                   "translated_vs_numpy": image_metrics(final, cpu),
                                   "direct_vs_numpy": image_metrics(direct, cpu)}
        Image.fromarray(final).save(IMAGES / "torus.png")
        Image.fromarray(direct).save(IMAGES / "torus-direct.png")
        for key, flags, time in (("reflections_off", 2, 0), ("shadows_off", 1, 0), ("rotated", 3, 1.6)):
            variant = capture("torus", work / f"{key}.ppm", w, h, flags, time)
            comparison["torus_low"][key] = {"vs_enabled": image_metrics(variant, final),
                                            "vs_numpy": image_metrics(variant, render("torus", w, h, 48, flags=flags, time=time))}
    for name in ("gradient", "sphere", "torus"):
        for metrics in comparison[name].values():
            threshold = 100 if name == "gradient" else 99.5
            if metrics["within_1_rgb_pct"] < threshold:
                raise AssertionError(f"{name}: RGB tolerance failed: {metrics}")
    if not cpu_only:
        for name in ("translated_vs_direct", "translated_vs_numpy", "direct_vs_numpy"):
            if comparison["torus_low"][name]["within_1_rgb_pct"] < 99.5:
                raise AssertionError(f"torus_low: RGB tolerance failed for {name}")
        comparison["arithmetic"] = validate_arithmetic()
    RESULTS.mkdir(exist_ok=True)
    dest = RESULTS / ("validation-cpu.json" if cpu_only else "validation.json")
    dest.write_text(json.dumps(comparison, indent=2, allow_nan=False) + "\n")
    print(dest)
    return comparison


def validate_arithmetic():
    name = Path("artifacts/rdna2/arithmetic")
    blob = name.with_suffix(".bin").read_bytes()
    abi = json.loads(name.with_suffix(".json").read_text())
    records = []
    for a,b in ((5,3), (-5,3), (0,-2), (1e18,1e18), (1e-18,1e-18), (.1,.3)):
        command = ["./run.sh", "--demo", "arithmetic", "--headless", "--a", str(a), "--b", str(b)]
        text = subprocess.check_output(command, text=True)
        gpu = json.loads(next(line for line in text.splitlines() if line.startswith("{")))
        cb = constants(1, 1, 32)
        cb[10:12] = map(float_bits, (a,b))
        cpu = run(blob, abi, cb, 1, 1)[:2].view(np.float32)
        observed = np.array([gpu["v0"], gpu["v3"]], np.float32)
        np.testing.assert_array_equal(observed, cpu)
        errors = np.abs(observed.astype(float)-cpu)
        records.append(dict(a=a,b=b,gpu=[float(x) for x in observed],cpu=[float(x) for x in cpu],
                            max_abs_error=float(errors.max()),
                            max_relative_error=float(np.max(errors / np.maximum(np.abs(cpu), 1e-45)))))
    return records


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--cpu-only", action="store_true")
    validate(parser.parse_args().cpu_only)
