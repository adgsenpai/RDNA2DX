#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/scripts/env.sh"
mode=${1:-gpu}
if [[ "$mode" != gpu && "$mode" != --cpu-only ]]; then echo "Usage: ./setup.sh [--cpu-only]" >&2; exit 2; fi
uname -srmo
if [[ -r /etc/os-release ]]; then (. /etc/os-release; echo "$PRETTY_NAME"); fi
if command -v lspci >/dev/null; then lspci | grep -Ei 'VGA|3D controller' || true; fi
if [[ "$mode" == gpu ]]; then
    nvidia-smi --query-gpu=name,driver_version,memory.total --format=csv
    vulkaninfo --summary
fi
for program in python3 cmake ninja; do command -v "$program"; done
if ! command -v llvm-mc >/dev/null; then
    if [[ -x /usr/lib/llvm-21/bin/llvm-mc ]]; then
        mkdir -p .tools/llvm/usr/lib
        ln -sfn /usr/lib/llvm-21 .tools/llvm/usr/lib/llvm-21
    else
        mkdir -p .tools/debs .tools/llvm
        (cd .tools/debs && apt-get download llvm-21 libpfm4 libllvm21)
        for pkg in .tools/debs/{llvm-21_,libpfm4_,libllvm21_}*.deb; do dpkg-deb -x "$pkg" .tools/llvm; done
    fi
fi
llvm-mc --version | grep amdgcn
scripts/install-dxc.sh
if ! python3 -c 'import pytest, numpy, PIL' 2>/dev/null; then
    python3 -m venv .venv
    .venv/bin/python -m pip install -r requirements.txt
fi
if [[ "$mode" == gpu ]]; then
    scripts/setup-mingw.sh
    scripts/smoke.sh
fi
