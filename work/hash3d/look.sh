#!/bin/sh
# Plays the filmed pen movements in ours: look.sh [film ...]. Differences of the lower screen, 0 to 255. Then pairs.py shows them.
cd "$(dirname "$0")"; cp add/*.gd look3d.* copies/game/; G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe)
timeout 100 "$G" --path copies/game --disable-vsync res://look3d.tscn -- "$@" 2>&1 | grep -E 'FILM|FIT|rror|at:' | cut -c1-200 | head -40
