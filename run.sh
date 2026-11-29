#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/scripts/env.sh"
demo=torus
args=("$@")
for ((i=0; i<${#args[@]}; i++)); do
    if [[ "${args[i]}" == --demo ]]; then demo="${args[i+1]:-}"; fi
done
case "$demo" in arithmetic|gradient|sphere|torus) ;; *) echo "Unknown demo: $demo" >&2; exit 2;; esac
stats="artifacts/dxil/$demo.stats.json"
if [[ ! -f "$stats" || ! -f build/rdna2dx.exe ]]; then echo "Run ./build.sh first." >&2; exit 1; fi
count=$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["decoded_instructions"])' "$stats")
exec scripts/wine-run.sh build/rdna2dx.exe --shader "artifacts/dxil/$demo.dxil" --instructions "$count" "$@"
