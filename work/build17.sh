#!/bin/sh
# Build 17: exports Web, Windows and Android at the same time into work/b17/stage, each from its own project copy.
# Check the results there before copying to outputs. Usage: sh work/build17.sh
cd "$(dirname "$0")/.." || exit 1
G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe)
W="$(pwd -W)"; S="$W/work/b17/stage"; mkdir -p work/b17/stage/web work/b17/copies
one(){ mkdir -p work/b17/copies/$1; cp -r outputs/source/. work/b17/copies/$1/
 "$G" --headless --path work/b17/copies/$1 $2 $1 "$S/$3" > work/b17/$1.log 2>&1; echo "$1 exit $?"; grep -E "^ERROR|SCRIPT ERROR" work/b17/$1.log | head -5; }
one Web --export-release web/index.html & one Windows --export-release eCDP-Remastered.exe & one Android --export-debug eCDP-Remastered.apk & wait
