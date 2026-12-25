#!/bin/sh
# Draws the crew screens in the given languages (all without arguments), six at a time, into work/b17/shots.
cd "$(dirname "$0")/../.." || exit 1
export G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe) W="$(pwd -W)"; mkdir -p work/b17/shots
[ $# -gt 0 ] || set -- en zh zh-TW hi es ar fr bn pt ru ur id de ja ko it tr pl
printf '%s\n' "$@" | xargs -P 6 -I{} sh -c 'timeout -k 2 60 "$G" --path outputs/source --script "$W/work/b17/shots.gd" -- "$W/work/b17/shots" {} > work/b17/shots_{}.log 2>&1; echo "{} exit $?"; grep -E "PROBLEM|SCRIPT ERROR|Parse" work/b17/shots_{}.log | head -12'
