#!/bin/sh
# Draws every question of the Challenge and every film title in the given languages (all without arguments), six at a time, into work/b28/shots.
cd "$(dirname "$0")/../.." || exit 1
export G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe) W="$(pwd -W)"; mkdir -p work/b28/shots
[ $# -gt 0 ] || set -- en zh zh-TW hi es ar fr bn pt ru ur id de ja ko it tr pl
printf '%s\n' "$@" | xargs -P 6 -I{} sh -c 'L=work/b28/shots_{}.log; "$G" --path outputs/source --script "$W/work/b28/all.gd" -- "$W/work/b28/shots" {} > $L 2>&1 & P=$!; i=0
while kill -0 $P 2>/dev/null && [ $i -lt 180 ]; do sleep 0.5; i=$((i+1)); grep -q "SCRIPT ERROR" $L && break; done; kill $P 2>/dev/null; echo "{} $(grep -c DONE $L)"; grep -E "PROBLEM|SMALL|SIZES|TITLE|SCRIPT ERROR|Parse" $L | head -40'
