# Components and licensing

The RDNA2DX compiler, runtime, kernels, references, harness and report were authored for this project. The LICENSE file reserves the owner's rights pending a distribution-license choice.

| Component | Use | Upstream terms |
|---|---|---|
| LLVM AMDGPU / LLVM MC | Assembly, ELF extraction and instruction decoding | [Apache 2.0 with LLVM exceptions](https://llvm.org/LICENSE.txt) |
| Microsoft DXC | HLSL compilation and validation | [DXC license and third-party notices](https://github.com/microsoft/DirectXShaderCompiler/blob/main/LICENSE.TXT) |
| Wine / Valve Proton | Windows executable, DirectX and Vulkan interoperability | [Proton licenses](https://github.com/ValveSoftware/Proton/blob/proton_10.0/LICENSE) |
| VKD3D-Proton | Direct3D 12 over Vulkan | [LGPL 2.1 and project notices](https://github.com/HansKristian-Work/vkd3d-proton/blob/master/LICENSE) |
| MinGW-w64 and GCC | C++ cross-compiler and Windows runtime/header interfaces | [MinGW-w64 licensing](https://www.mingw-w64.org/license/) · [GCC runtime exception](https://www.gnu.org/licenses/gcc-exception-3.1.html) |
| NumPy, Pillow and pytest | Numerical validation, image output and tests | [NumPy](https://numpy.org/doc/stable/license.html) · [Pillow](https://github.com/python-pillow/Pillow/blob/main/LICENSE) · [pytest](https://github.com/pytest-dev/pytest/blob/main/LICENSE) |

Tool downloads are kept in the ignored local tool directory. The shader baseline and the procedural scene use original code and no external texture or geometry assets. Mesa ACO, shadPS4, Ocelot and HetGPU are literature references.
