# RDNA2DX

RDNA2DX recompiles a deliberately small subset of AMD RDNA2 wave32 machine code into DirectX 12 compute shaders. The showcase renders an animated reflective torus over a checkerboard using a shader translated from genuine gfx1030 bytes. Wine and VKD3D-Proton run that shader on an NVIDIA GPU under Linux.

![Frame captured from the translated torus shader](artifacts/screenshots/torus.png)

## Build and run

The tested host ran Ubuntu 26.04.1 x86-64 with a GeForce RTX 5060 Laptop GPU and NVIDIA driver 615.71.09. Install the distribution's Python 3, Python venv support, CMake, Ninja, Vulkan tools and curl if they are missing. The benchmark charts and paper also need TeX Live with PGFPlots and Poppler. Install Steam Proton Experimental, or provide a Wine launcher configured with VKD3D-Proton. Use a Linux session with access to the NVIDIA devices, and a desktop session for windowed mode.

```sh
./setup.sh
./build.sh
./run.sh
./run.sh --demo torus --quality low --headless --output artifacts/screenshots/torus.ppm
```

Setup checks NVIDIA and Vulkan before fetching anything. On the tested Ubuntu host it locates existing dependencies or downloads LLVM, MinGW and pinned DXC into `.tools/`. It then cross-compiles a D3D12 smoke test and checks GPU readback. Proton uses a separate prefix under `build/`. Set `RDNA2DX_PROTON` to a nonstandard Proton launcher path or `RDNA2DX_WINE` to a Wine launcher with VKD3D-Proton. On a CPU-only system use `./setup.sh --cpu-only`, then source `scripts/env.sh` and run `python3 -m scripts.build_shaders` and `python3 -m pytest -q`.

```sh
./run.sh --demo arithmetic --headless
./run.sh --demo gradient --headless
./run.sh --demo sphere --headless
./run.sh --demo torus --benchmark
./benchmark.sh --qualities potato low medium high --trials 3 --frames 600 --warmup 30
```

Default arithmetic is `(5 + 3) × 3`, with GPU register exports `v0=8` and `v3=24`. Use `--a` and `--b` to vary the live input. The interactive controls are Esc to exit, Space to pause, 1–4 for quality, R to reset the animated scene, F for reflections, S for shadows, B for a 60-frame presentation sample and P for a framebuffer capture.

| Preset | Resolution | Primary steps |
|---|---:|---:|
| Potato | 320 × 180 | 32 |
| Low (default) | 640 × 360 | 48 |
| Medium | 1280 × 720 | 64 |
| High | 1920 × 1080 | 96 |

## Input and validation

```sh
python3 -m compiler.cli --input artifacts/rdna2/torus.bin --arch gfx1030 \
    --metadata artifacts/rdna2/torus.json --target dxil --output build/torus-from-bytes.dxil
python3 -m pytest -q
python3 -m scripts.validate
```

The CLI needs the raw machine bytes, the ABI manifest and LLVM's AMDGPU disassembler. `compiler.toolchain` also accepts AMDGPU assembly and LLVM IR to produce an ELF object and extract its `.text` section. LLVM IR can produce an entry that exceeds the translator's instruction or ABI coverage. The sample assembly, ELF, raw bytes, disassembly, generated HLSL and DXIL are kept in the project. The reference HLSL is explicitly selected by the comparison harness.

The prototype implements wave32, a restricted register and memory ABI, and the instruction forms enumerated in `compiler/instructions.py`. Full ROCm binding conventions, arbitrary memory, wave64 and exact AMD numerical equivalence are outside this proof of concept. See the [methodology](research/methodology.md), [results](research/results.md), [engineering log](research/engineering_log.md) and [paper](research/paper.pdf).

The prebuilt Windows executable is at `artifacts/runtime/rdna2dx.exe`. With Proton configured, run it from the project root using `scripts/wine-run.sh artifacts/runtime/rdna2dx.exe --demo torus`. Use `python3 -m scripts.report` to regenerate the results summary, LaTeX measurement section and paper from recorded data.
