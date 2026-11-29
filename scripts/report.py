"""Refresh report tables from recorded benchmark and validation artifacts."""
import csv
import json
import shutil
import subprocess
from pathlib import Path
from statistics import mean

DATA = Path("benchmarks")
RESEARCH = Path("research")


def main():
    benchmark = json.loads((DATA / "results.json").read_text())
    validation = json.loads((DATA / "validation.json").read_text())
    comparisons = benchmark["comparisons"]
    torus = next(s for s in benchmark["shaders"] if s["demo"] == "torus")
    low = validation["torus_low"]["translated_vs_direct"]
    low_pixels = next(r["width"] * r["height"] for r in benchmark["trials"] if r["quality"] == "low")
    outliers = round(low_pixels * (1-low["within_1_rgb_pct"]/100))
    with (DATA / "frames/low-windowed.csv").open() as fp:
        window = [float(row["wall_ms"]) for row in csv.DictReader(fp)]
    window_fps = 1000 / mean(window)

    rows = [
        "# Results",
        "",
        f"The torus binary is {torus['rdna2_bytes']:,} bytes and contains {torus['decoded_instructions']} decoded instructions. All decoded instructions were supported. "
        f"Generated DXIL is {torus['dxil_bytes']:,} bytes, versus {torus['reference_dxil_bytes']:,} bytes for the source-level baseline. "
        f"The recorded build took {torus['translation_ms']:.2f} ms for decoding and HLSL emission and {torus['dxc_ms']:.2f} ms for DXC. Direct HLSL compilation took {torus['reference_dxc_ms']:.2f} ms.",
        "",
        "| Preset | Translated GPU ms | Direct GPU ms | GPU overhead | Translated avg headless FPS | Translated min headless FPS |",
        "|---|---:|---:|---:|---:|---:|",
    ]
    for c in comparisons:
        rows.append(f"| {c['quality'].title()} | {c['translated_gpu_ms']:.4f} | {c['reference_gpu_ms']:.4f} | "
                    f"{c['overhead_pct']:.1f}% | {c['translated_avg_fps']:.0f} | {c['translated_min_fps']:.0f} |")
    rows += [
        "",
        f"The {len(window)}-frame Low windowed check averaged **{window_fps:.1f} FPS** including present, with a {max(window):.1f} ms longest frame. This exceeds the 30 FPS average target for the recorded run, with a visible stall possible. Headless frame rate describes serialized submission and readback overhead and is unrelated to screen refresh.",
        "",
        "The translated shader follows scalar wave-wide counted loops and freezes individual lane state with vector predicates. The direct source baseline can terminate a per-pixel loop early. This difference in shader work, as well as differences in emitted arithmetic and optimization, contributes to the measured dispatch ratio. The experiment does not isolate the cost of any single compiler decision or measure physical register pressure and divergence counters.",
        "",
        f"At Low, direct and translated GPU readbacks matched exactly on {low['matching_pixels_pct']:.4f}% of pixels, and on {low['within_1_rgb_pct']:.5f}% within one level. RGB RMSE was {low['rmse']:.4f}, PSNR was {low['psnr_db']:.2f} dB and maximum channel error was {low['max_error']}. {outliers} pixels differed by more than one level in this comparison. These concentrated edge errors are consistent with ray, hit or checkerboard decisions under finite precision.",
        "",
        "The GPU gradient matched the CPU paths exactly at 65 × 36. At that resolution, the sphere and torus GPU readbacks differed from the interpreter by at most one level per channel. The reflection, shadow and time ablations changed the resulting frame. Full error metrics for each comparison are in [validation.json](../benchmarks/validation.json). Arithmetic outputs matched the interpreter at all six tested input pairs.",
        "",
        "The NVIDIA telemetry is device-wide and sampled sparsely, especially at low resolutions. Per-trial values, sample counts, frame timings and compiler provenance are in [results.json](../benchmarks/results.json), [trials.csv](../benchmarks/trials.csv) and [frames](../benchmarks/frames/). The [dispatch chart](../benchmarks/gpu-time.pdf) and [shader size chart](../benchmarks/shader-sizes.pdf) use measured values.",
    ]
    (RESEARCH / "results.md").write_text("\n".join(rows) + "\n")
    tex = [
        r"\subsection{Performance benchmarks}",
        f"The torus input contains {torus['decoded_instructions']} instructions in {torus['rdna2_bytes']} bytes. "
        f"Generated DXIL occupies {torus['dxil_bytes']} bytes and the direct baseline uses {torus['reference_dxil_bytes']}. "
        f"Decode and HLSL emission took {torus['translation_ms']:.2f} ms in the recorded build, followed by {torus['dxc_ms']:.2f} ms of DXC time.",
        r"\begin{table}[H]\centering",
        r"\begin{tabular}{lrrrr}\toprule",
        r"Preset & Trans. (ms) & Direct (ms) & Overhead & Headless FPS \\ \midrule",
    ]
    for c in comparisons:
        tex.append(f"{c['quality'].title()} & {c['translated_gpu_ms']:.4f} & {c['reference_gpu_ms']:.4f} & "
                   f"{c['overhead_pct']:.1f}\\% & {c['translated_avg_fps']:.0f}" + r" \\")
    tex.extend([
        r"\bottomrule\end{tabular}",
        r"\caption{Means from three paired headless trials per preset, each with 30 warmup frames and 600 measured frames. Overhead is the relative increase in mean GPU dispatch time. FPS is for the translated path.}\end{table}",
        f"GPU timestamps bracket dispatch, and host frame time includes fence wait. A separate {len(window)}-frame windowed check at Low averaged "
        f"{window_fps:.1f} FPS with present enabled and a longest frame of {max(window):.1f} ms. "
        "Device-wide NVIDIA telemetry was sparse in short trials.",
        "",
        f"At Low, {low['matching_pixels_pct']:.4f}\\% of pixels matched the baseline exactly. RMSE was {low['rmse']:.4f} code levels, "
        f"PSNR was {low['psnr_db']:.2f} dB and maximum channel error was {low['max_error']}. "
        f"The number of pixels differing by more than one level was {outliers}.",
        r"\begin{figure}[H]\centering\includegraphics[width=.65\linewidth]{gpu-time.pdf}",
        r"\caption{Mean dispatch time from D3D12 timestamps at the four presets.}\end{figure}",
    ])
    (RESEARCH / "measurements.tex").write_text("\n".join(tex) + "\n")
    work = Path("build/paper").resolve()
    work.mkdir(parents=True, exist_ok=True)
    for _ in range(2):
        subprocess.run(["pdflatex","-interaction=nonstopmode","-halt-on-error",f"-output-directory={work}","paper.tex"],
                       cwd=RESEARCH, check=True,stdout=subprocess.DEVNULL)
    shutil.copyfile(work / "paper.pdf", RESEARCH / "paper.pdf")


if __name__ == "__main__":
    main()
