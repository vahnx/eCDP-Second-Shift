#!/bin/sh
# Pictures of every step of the McNuggets from this chat's copy, in work/b31/nuggets/shots. Two halves run side by side.
cd "$(dirname "$0")/../../.." || exit 1
G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe); W="$(pwd -W)/work/b31/nuggets"; O=work/b31/nuggets/shots
mkdir -p $O; rm -f $O/a_*.png $O/b_*.png
for p in a b; do timeout -k 2 55 "$G" --path work/b31/copies/nuggets --script "$W/look.gd" -- "$W/shots" $p > $O/$p.log 2>&1 & done; wait
for p in a b; do echo "part $p"; grep -E -A2 "PROBLEM|DONE|SCRIPT ERROR|stuck" $O/$p.log | head -20; done
python work/b31/nuggets/wall.py
