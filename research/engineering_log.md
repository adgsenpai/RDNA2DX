# Engineering log

## Environment gate · 29 November 2026

- The workspace started empty. Ubuntu 26.04.1 x86-64 had CMake, Ninja, Python, NumPy, pytest, Pillow, TeX Live, FFmpeg, Vulkan, an LLVM 21 shared library and Steam Proton Experimental.
- PCI and the NVIDIA kernel driver identified a GeForce RTX 5060 Laptop GPU. The restricted development session lacked GPU device files. A direct host check succeeded. NVIDIA driver 615.71.09 reported 8151 MiB and Vulkan device API 1.4.351. Intel graphics and llvmpipe were also enumerated. Explicit NVIDIA selection is necessary on this host.
- Downloaded Ubuntu's LLVM 21.1.8 command-line tools into the workspace. LLVM reported the AMDGPU target. Downloaded Microsoft's Linux DXC release v1.8.2505.1 and verified its archive against the publisher's SHA-256.
- Phase 1 passed. A C++ Direct3D 12 command list dispatched a DXC shader, transitioned its UAV for copy, and read back the marker `0x1234abcd`. The selected adapter was the RTX 5060 Laptop GPU. Steam Proton Experimental 11.0-20261112 and VKD3D-Proton 3.2.0 (2576c0b4adfae4a) ran in a project-owned prefix. The launcher uses Proton native DLL overrides. Translation work started after this check.

## Binary translation, runtime and evaluation

- LLVM assembled four fixtures. The translator rejects unimplemented forms and invalid branch targets with the byte PC. A raw-byte CLI rebuild from a directory containing only the torus binary and its manifest produced byte-identical DXIL. The generated source retains each decoded instruction's original PC.
- The final NVIDIA GPU run verified six dynamic arithmetic input pairs against the CPU interpreter. GPU readbacks for gradient, sphere and torus at a partial-wave width passed the defined image tolerances. Low torus toggles and a second animation time were checked. An initial translation attempt exposed the need to handle a jump to the first instruction past a loop using the PC dispatcher. A regression test covers that layout.
- Three alternating headless D3D12 trials per preset recorded GPU and host timestamps, single-frame image captures and device-wide telemetry. The runtime also completed 150 windowed presentation frames. The overlay was visually checked in the prototype window. Proton emitted a FreeType startup warning, while the captured application window displayed the diagnostic text.
- The final frame and six-second animation came directly from the translated shader. The report and charts are generated from the saved measurements. The automated suite passed 17 tests.
- Open items for broader research include measurements on physical AMD hardware, performance-counter profiling and a wider set of graphics and memory instructions.
