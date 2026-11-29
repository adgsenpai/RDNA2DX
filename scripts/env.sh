# Sourced by the project entry points.
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
export PATH="$root/.tools/dxc/bin:$root/.tools/llvm/usr/lib/llvm-21/bin:$root/.tools/mingw/usr/bin:$PATH"
if [[ -d "$root/.venv" ]]; then export PATH="$root/.venv/bin:$PATH"; fi
export LD_LIBRARY_PATH="$root/.tools/llvm/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
cd "$root"
