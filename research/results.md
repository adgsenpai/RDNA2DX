# Results

The torus binary is 2,108 bytes and contains 429 decoded instructions. All decoded instructions were supported. Generated DXIL is 7,216 bytes, versus 6,496 bytes for the source-level baseline. The recorded build took 4.20 ms for decoding and HLSL emission and 26.24 ms for DXC. Direct HLSL compilation took 14.99 ms.

| Preset | Translated GPU ms | Direct GPU ms | GPU overhead | Translated avg headless FPS | Translated min headless FPS |
|---|---:|---:|---:|---:|---:|
| Potato | 0.0179 | 0.0089 | 100.5% | 13215 | 526 |
| Low | 0.0822 | 0.0244 | 236.7% | 7039 | 450 |
| Medium | 0.4110 | 0.0857 | 379.5% | 1858 | 378 |
| High | 1.4085 | 0.2596 | 442.6% | 650 | 267 |

The 150-frame Low windowed check averaged **45.6 FPS** including present, with a 759.0 ms longest frame. This exceeds the 30 FPS average target for the recorded run, with a visible stall possible. Headless frame rate describes serialized submission and readback overhead and is unrelated to screen refresh.

The translated shader follows scalar wave-wide counted loops and freezes individual lane state with vector predicates. The direct source baseline can terminate a per-pixel loop early. This difference in shader work, as well as differences in emitted arithmetic and optimization, contributes to the measured dispatch ratio. The experiment does not isolate the cost of any single compiler decision or measure physical register pressure and divergence counters.

At Low, direct and translated GPU readbacks matched exactly on 99.8702% of pixels, and on 99.99826% within one level. RGB RMSE was 0.1947, PSNR was 62.34 dB and maximum channel error was 55. 4 pixels differed by more than one level in this comparison. These concentrated edge errors are consistent with ray, hit or checkerboard decisions under finite precision.

The GPU gradient matched the CPU paths exactly at 65 × 36. At that resolution, the sphere and torus GPU readbacks differed from the interpreter by at most one level per channel. The reflection, shadow and time ablations changed the resulting frame. Full error metrics for each comparison are in [validation.json](../benchmarks/validation.json). Arithmetic outputs matched the interpreter at all six tested input pairs.

The NVIDIA telemetry is device-wide and sampled sparsely, especially at low resolutions. Per-trial values, sample counts, frame timings and compiler provenance are in [results.json](../benchmarks/results.json), [trials.csv](../benchmarks/trials.csv) and [frames](../benchmarks/frames/). The [dispatch chart](../benchmarks/gpu-time.pdf) and [shader size chart](../benchmarks/shader-sizes.pdf) use measured values.
