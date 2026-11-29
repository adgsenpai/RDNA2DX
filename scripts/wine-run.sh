#!/usr/bin/env bash
# Use a project-owned prefix so the experiment never reconfigures a game.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"
export VKD3D_FILTER_DEVICE_NAME="${VKD3D_FILTER_DEVICE_NAME:-NVIDIA}"
export DXVK_FILTER_DEVICE_NAME="${DXVK_FILTER_DEVICE_NAME:-NVIDIA}"
export __NV_PRIME_RENDER_OFFLOAD=1
export __VK_LAYER_NV_optimus=NVIDIA_only
export DXVK_LOG_LEVEL="${DXVK_LOG_LEVEL:-none}"
export VKD3D_DEBUG="${VKD3D_DEBUG:-warn}"
export VKD3D_SHADER_CACHE_PATH="${VKD3D_SHADER_CACHE_PATH:-$root/build/cache}"
mkdir -p "$VKD3D_SHADER_CACHE_PATH"
if [ -n "${RDNA2DX_WINE:-}" ]; then
    exec "$RDNA2DX_WINE" "$@"
fi
steam="${STEAM_COMPAT_CLIENT_INSTALL_PATH:-$HOME/.steam/steam}"
proton="${RDNA2DX_PROTON:-$steam/steamapps/common/Proton - Experimental/proton}"
if [ -x "$proton" ]; then
    export STEAM_COMPAT_CLIENT_INSTALL_PATH="$steam"
    export STEAM_COMPAT_DATA_PATH="${STEAM_COMPAT_DATA_PATH:-$root/build/proton}"
    mkdir -p "$STEAM_COMPAT_DATA_PATH"
    if [ ! -f "$STEAM_COMPAT_DATA_PATH/pfx/drive_c/windows/system32/d3d12core.dll" ]; then
        "$proton" run cmd.exe /c exit
    fi
    export WINEDLLOVERRIDES="dxgi,d3d12,d3d12core=n;${WINEDLLOVERRIDES:-}"
    exec "$proton" runinprefix "$@"
fi
if command -v wine >/dev/null; then
    exec wine "$@"
fi
echo "Install Steam Proton Experimental, set RDNA2DX_PROTON to its proton script, or set RDNA2DX_WINE to Wine with VKD3D-Proton configured." >&2
exit 1
