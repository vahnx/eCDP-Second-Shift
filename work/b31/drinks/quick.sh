#!/bin/sh
# Tests of this activity alone, in this chat's copy.
cd "$(dirname "$0")/../../.." || exit 1
G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe)
timeout -k 2 50 "$G" --headless --path work/b31/copies/drinks --script "$(pwd -W)/work/b31/drinks/quick.gd" > work/b31/drinks/quick.log 2>&1
grep -E -A2 "QUICK|SCRIPT ERROR|stuck|too long" work/b31/drinks/quick.log | head -20
