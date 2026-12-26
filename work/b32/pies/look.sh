#!/bin/sh
# Pictures of every step of the Apple Pies from this chat's copy, in work/b32/pies/shots, and how long their tests take. Parts run side by side.
cd "$(dirname "$0")/../../.." || exit 1
G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe); W="$(pwd -W)/work/b32/pies"; O=work/b32/pies/shots
mkdir -p $O; rm -f $O/[abc]_*.png
for p in ${*:-a b c t}; do H=""; [ $p = t ] && H=--headless; timeout -k 2 55 "$G" $H --path work/b32/copies/pies --script "$W/look.gd" -- "$W/shots" $p > $O/$p.log 2>&1 & done; wait
for p in ${*:-a b c t}; do echo "part $p"; grep -E -A2 "PROBLEM|DONE|SCRIPT ERROR|stuck|does not" $O/$p.log | head -20; done
python work/b32/pies/wall.py
