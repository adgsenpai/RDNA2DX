#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
compiler=${DXC:-$(command -v dxc || true)}
if [ -z "$compiler" ]; then compiler="$PWD/.tools/dxc/bin/dxc"; fi
cmake -S . -B build -G Ninja -DCMAKE_TOOLCHAIN_FILE="$PWD/cmake/mingw.cmake" -DCMAKE_BUILD_TYPE=Release
cmake --build build --target smoke
"$compiler" -E main -T cs_6_0 runtime/smoke.hlsl -Fo build/smoke.dxil
scripts/wine-run.sh build/smoke.exe build/smoke.dxil
