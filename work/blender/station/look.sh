#!/bin/sh
# Steps beside the stills and the best place of every prop. look.sh -> _c.png
cd "$(dirname "$0")"; G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe)
timeout 100 "$G" --path game --disable-vsync res://look3d.tscn 2>&1 | grep -vE 'Godot E|OpenGL|^$' | cut -c1-200 | head -70; python sheet3d.py
