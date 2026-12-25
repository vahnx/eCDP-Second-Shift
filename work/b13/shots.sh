#!/bin/sh
# Draws every screen, the three languages at the same time.
cd "$(dirname "$0")/../.." || exit 1
G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe); W="$(pwd -W)"; mkdir -p work/b13/shots
for l in en fr ja; do (timeout -k 2 300 "$G" --path outputs/source --script "$W/work/b13/shots.gd" -- "$W/work/b13/shots" $l > work/b13/shots_$l.log 2>&1; echo "$l $?"; grep -E "PROBLEM|DONE|SCRIPT ERROR" work/b13/shots_$l.log | head -8) & done; wait
