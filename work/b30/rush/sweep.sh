#!/bin/sh
# 24 shuffled shifts, four processes at once (about 15 seconds). sh work/b30/rush/sweep.sh
cd "$(dirname "$0")/../../.." || exit 1
export G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe) W="$(pwd -W)"
printf '%s\n' 0 6 12 18 | xargs -P 4 -I{} sh -c 'timeout -k 2 55 "$G" --headless --path work/b30/copies/rush --script "$W/work/b30/rush/sweep.gd" -- {} 6 2>&1 | grep -E "SWEEP|SCRIPT ERROR|stuck|seed" || echo "{}: no result"'
