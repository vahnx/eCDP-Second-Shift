#!/bin/sh
# Pictures of every step of Li'L Donuts, from this chat's copy, in work/b31/donuts/shots. Two halves run side by side. Usage: sh work/b31/donuts/look.sh
cd "$(dirname "$0")/../../.." || exit 1
G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe); W="$(pwd -W)/work/b31/donuts"; O=work/b31/donuts/shots; mkdir -p $O; rm -f $O/a_*.png $O/b_*.png
[ -n "$(find work/b31/copies/donuts/en -name "r_*donuts*.png" -newer work/b31/donuts/import.log | head -1)" ] && "$G" --headless --path work/b31/copies/donuts --import > work/b31/donuts/import.log 2>&1
for p in a b; do timeout -k 2 55 "$G" --path work/b31/copies/donuts --script "$W/look.gd" -- "$W/shots" $p > $O/$p.log 2>&1 & done; wait
for p in a b; do echo "part $p"; grep -E -A2 "PROBLEM|DONE|SCRIPT ERROR|stuck" $O/$p.log | head -20; done
python work/b31/donuts/wall.py
