"""Repeated, paired headless D3D12 measurements with GPU-side timestamps."""
import argparse
import csv
import json
import math
import shutil
import statistics
import subprocess
import threading
import time
from pathlib import Path

from scripts.image_metrics import image_metrics
import numpy as np
from PIL import Image

OUT = Path("benchmarks")
QUALITIES = ("potato", "low", "medium", "high")


def telemetry(active, stop, samples):
    """Device-wide NVML metrics; utilization uses the driver's own sample interval."""
    if not shutil.which("nvidia-smi"):
        return
    while not stop.is_set():
        if not active.wait(.05):
            continue
        start = time.monotonic()
        result = subprocess.run(["nvidia-smi", "-i", "0", "--query-gpu=utilization.gpu,memory.used",
                                 "--format=csv,noheader,nounits"], capture_output=True, text=True)
        if result.returncode == 0 and active.is_set():
            try:
                util, memory = map(float, result.stdout.strip().split(","))
                samples.append((start, util, memory))
            except ValueError:
                pass
        stop.wait(.07)


def trial(kind, quality, index, frames, warmup):
    label = f"{quality}-{index}-{kind}"
    frame_csv = OUT / "frames" / f"{label}.csv"
    ppm = Path("build/bench-images") / f"{quality}-{kind}.ppm"
    cmd = ["./run.sh", "--demo", "torus", "--quality", quality, "--headless",
           "--time", "0", "--time-step", "0", "--frames", str(frames), "--warmup", str(warmup),
           "--metrics", str(frame_csv), "--output", str(ppm)]
    if kind == "reference":
        cmd.extend(["--shader", "artifacts/dxil/reference.dxil"])
    samples = []
    active, stop = threading.Event(), threading.Event()
    sampler = threading.Thread(target=telemetry, args=(active, stop, samples), daemon=True)
    sampler.start()
    try:
        with subprocess.Popen(cmd, stdout=subprocess.PIPE, text=True) as child:
            summary = None
            for line in child.stdout:
                s = line.strip()
                if s == "MEASURE_BEGIN":
                    active.set()
                elif s == "MEASURE_END":
                    active.clear()
                elif s.startswith("{"):
                    summary = json.loads(s)
            if child.wait() or summary is None:
                raise RuntimeError(f"runtime failed for {label}")
    finally:
        active.clear()
        stop.set()
        sampler.join()
    with frame_csv.open() as fd:
        rows = list(csv.DictReader(fd))
    if len(rows) != frames:
        raise RuntimeError(f"requested {frames} measurements, received {len(rows)}")
    gpu_ms = [float(row["gpu_ms"]) for row in rows]
    wall_ms = [float(row["wall_ms"]) for row in rows]
    if not all(math.isfinite(x) and x > 0 for x in gpu_ms + wall_ms):
        raise ValueError(f"invalid timings for {label}")
    result = dict(quality=quality, trial=index, shader=kind, adapter=summary["adapter"],
                  width=summary["width"], height=summary["height"], warmup=warmup, frames=frames,
                  mean_gpu_ms=statistics.mean(gpu_ms), median_gpu_ms=statistics.median(gpu_ms),
                  p95_gpu_ms=float(np.percentile(gpu_ms, 95)), mean_wall_ms=statistics.mean(wall_ms),
                  avg_fps=1000/statistics.mean(wall_ms), min_fps=1000/max(wall_ms),
                  telemetry_samples=len(samples), utilization_pct=statistics.mean(s[1] for s in samples) if samples else None,
                  peak_device_vram_mib=max((s[2] for s in samples), default=None))
    with (OUT / "frames" / f"{label}-telemetry.csv").open("w") as fp:
        writer = csv.writer(fp)
        writer.writerow(["time_monotonic_s", "gpu_utilization_pct", "device_memory_used_mib"])
        writer.writerows(samples)
    print(f"{label}: {result['mean_gpu_ms']:.3f} ms compute, {result['avg_fps']:.1f} fps headless", flush=True)
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--qualities", nargs="+", choices=QUALITIES, default=["low"])
    parser.add_argument("--trials", type=int, default=3)
    parser.add_argument("--frames", type=int, default=120)
    parser.add_argument("--warmup", type=int, default=12)
    args = parser.parse_args()
    if args.frames < 1 or args.trials < 1 or args.warmup < 0:
        parser.error("frames and trials must be positive and warmup nonnegative")
    (OUT / "frames").mkdir(parents=True, exist_ok=True)
    captures = Path("build/bench-images")
    captures.mkdir(parents=True, exist_ok=True)
    records, summaries = [], []
    for q in args.qualities:
        for i in range(1, args.trials+1):
            for kind in (("translated","reference") if i % 2 else ("reference","translated")):
                records.append(trial(kind, q, i, args.frames, args.warmup))
        ts, rs = ([row for row in records if row["quality"] == q and row["shader"] == k] for k in ("translated","reference"))
        t, r = (statistics.mean(row["mean_gpu_ms"] for row in rows) for rows in (ts,rs))
        with Image.open(captures / f"{q}-translated.ppm") as trans, Image.open(captures / f"{q}-reference.ppm") as ref:
            accuracy = image_metrics(trans, ref)
        summaries.append(dict(quality=q, translated_gpu_ms=t, reference_gpu_ms=r, overhead_pct=(t/r-1)*100,
                              translated_avg_fps=1000/statistics.mean(row["mean_wall_ms"] for row in ts),
                              translated_min_fps=min(row["min_fps"] for row in ts),
                              reference_avg_fps=1000/statistics.mean(row["mean_wall_ms"] for row in rs), accuracy=accuracy))
    with (OUT / "trials.csv").open("w") as file:
        writer = csv.DictWriter(file, fieldnames=records[0])
        writer.writeheader()
        writer.writerows(records)
    compilers = [json.loads(path.read_text()) for path in sorted(Path("artifacts/dxil").glob("*.stats.json"))]
    document = dict(method="Serialized headless D3D12, fixed t=0, final framebuffer capture, alternating shader order",
                    trials=records, comparisons=summaries, shaders=compilers)
    (OUT / "results.json").write_text(json.dumps(document, indent=2, allow_nan=False) + "\n")
    from scripts.chart import make_charts
    make_charts(summaries, compilers)


if __name__ == "__main__":
    main()
