#!/bin/sh
# Build 08: exports Web, Windows and Android at the same time into work/b8/stage, each from its own project copy.
# Check the results there before copying to outputs. Usage: sh work/build8.sh
G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe)
W="$(pwd -W)"; S="$W/work/b8/stage"; mkdir -p work/b8/stage/web work/b8/copies
one(){ mkdir -p work/b8/copies/$1; cp -r outputs/source/. work/b8/copies/$1/
 "$G" --headless --path work/b8/copies/$1 $2 $1 "$S/$3" > work/b8/$1.log 2>&1; echo "$1 exit $?"; grep -E "^ERROR|SCRIPT ERROR" work/b8/$1.log | head -5; }
one Web --export-release web/index.html & one Windows --export-release StackShift.exe & one Android --export-debug StackShift.apk & wait
