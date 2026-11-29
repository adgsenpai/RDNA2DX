#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/scripts/env.sh"
python3 -m scripts.build_shaders "$@"
cmake -S . -B build -G Ninja -DCMAKE_TOOLCHAIN_FILE=cmake/mingw.cmake -DCMAKE_BUILD_TYPE=Release
cmake --build build
mkdir -p artifacts/runtime
cp build/rdna2dx.exe artifacts/runtime/rdna2dx.exe
