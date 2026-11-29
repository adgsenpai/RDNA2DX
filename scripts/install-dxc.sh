#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/env.sh"
if command -v dxc >/dev/null; then dxc --version; exit; fi
url=https://github.com/microsoft/DirectXShaderCompiler/releases/download/v1.8.2505.1/linux_dxc_2025_07_14.x86_64.tar.gz
mkdir -p .tools/dxc .tools/debs
curl -fL --retry 2 "$url" -o .tools/debs/dxc.tar.gz
echo 'f2213da1fc99dc8778c8823078e16ba97c7f80f86a1d4520ab1adf4b462bc48c  .tools/debs/dxc.tar.gz' | sha256sum -c -
tar -xzf .tools/debs/dxc.tar.gz -C .tools/dxc
dxc --version
