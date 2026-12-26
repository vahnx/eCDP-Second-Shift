#!/bin/sh
# Pictures of every step of Personal Pizza, in work/b29/pizza/shots. Usage: sh work/b29/pizza/look.sh [language ...]
cd "$(dirname "$0")/../../.." || exit 1
export G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe) W="$(pwd -W)"; mkdir -p work/b29/pizza/shots
[ $# -gt 0 ] || set -- en
printf '%s\n' "$@" | xargs -P 6 -I{} sh -c 'timeout -k 2 90 "$G" --path outputs/source --script "$W/work/b29/pizza/look.gd" -- "$W/work/b29/pizza/shots" {} > work/b29/pizza/shots/{}.log 2>&1; echo "{} exit $?"; grep -E -A2 "PROBLEM|DONE|SCRIPT ERROR|stuck" work/b29/pizza/shots/{}.log | head -20'
