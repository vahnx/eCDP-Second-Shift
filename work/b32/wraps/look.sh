#!/bin/sh
# Pictures of every step of the Snack Wraps from this chat's copy, in work/b32/wraps/shots. Two halves run side by side.
cd "$(dirname "$0")/../../.." || exit 1
G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe); W="$(pwd -W)/work/b32/wraps"; O=work/b32/wraps/shots
mkdir -p $O; rm -f $O/a_*.png $O/b_*.png
for p in a b; do timeout -k 2 55 "$G" --path work/b32/copies/wraps --script "$W/look.gd" -- "$W/shots" $p > $O/$p.log 2>&1 & done; wait
for p in a b; do echo "part $p"; grep -E -A2 "PROBLEM|DONE|SCRIPT ERROR|stuck" $O/$p.log | head -20; done
python work/b32/wraps/wall.py
