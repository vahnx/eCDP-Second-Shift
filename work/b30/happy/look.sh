#!/bin/sh
# Pictures of every step of Happy Meal, from this chat's copy, in work/b30/happy/shots. Usage: sh work/b30/happy/look.sh
cd "$(dirname "$0")/../../.." || exit 1
G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe); W="$(pwd -W)"; O=work/b30/happy/shots; mkdir -p $O; rm -f $O/en_*.png
"$G" --headless --path work/b30/copies/happy --import > work/b30/happy/import.log 2>&1
timeout -k 2 90 "$G" --path work/b30/copies/happy --script "$W/work/b30/happy/look.gd" -- "$W/$O" en > $O/en.log 2>&1; echo "exit $?"
grep -E -A2 "PROBLEM|DONE|SCRIPT ERROR|stuck" $O/en.log | head -20
python work/b30/happy/wall.py
