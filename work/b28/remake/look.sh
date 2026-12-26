#!/bin/sh
# Pictures of every step of the Modern activities, in work/b28/remake/shots, six languages at a time. Usage: sh work/b28/remake/look.sh [language ...]
cd "$(dirname "$0")/../../.." || exit 1
export G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe) W="$(pwd -W)"; mkdir -p work/b28/remake/shots
[ $# -gt 0 ] || set -- en
printf '%s\n' "$@" | xargs -P 6 -I{} sh -c 'timeout -k 2 90 "$G" --path outputs/source --script "$W/work/b28/remake/look.gd" -- "$W/work/b28/remake/shots" {} > work/b28/remake/shots/{}.log 2>&1; echo "{} exit $?"; grep -E -A2 "PROBLEM|DONE|SCRIPT ERROR" work/b28/remake/shots/{}.log | head -20'
