#!/usr/bin/env bash
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
if command -v x86_64-w64-mingw32-g++ >/dev/null || command -v x86_64-w64-mingw32-g++-posix >/dev/null; then exit 0; fi
install_dir="$root/.tools/mingw"
if [ -x "$install_dir/usr/bin/x86_64-w64-mingw32-g++-posix" ]; then exit 0; fi
command -v apt-get >/dev/null || { echo 'Install a MinGW-w64 x86_64 C++ cross-compiler first.' >&2; exit 1; }
mkdir -p "$install_dir/debs"
cd "$install_dir/debs"
packages=(g++-mingw-w64-x86-64-posix gcc-mingw-w64-x86-64-posix gcc-mingw-w64-base gcc-mingw-w64-x86-64-posix-runtime binutils-mingw-w64-x86-64 mingw-w64-x86-64-dev mingw-w64-common)
apt-get download "${packages[@]}"
for deb in *.deb; do dpkg-deb -x "$deb" "$install_dir"; done
