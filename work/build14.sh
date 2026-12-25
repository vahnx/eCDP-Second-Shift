#!/bin/sh
# Build 14: exports Web, Windows and Android at the same time into work/b14/stage, each from its own project copy.
# Check the results there before copying to outputs. Usage: sh work/build14.sh
G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe)
W="$(pwd -W)"; S="$W/work/b14/stage"; mkdir -p work/b14/stage/web work/b14/copies
one(){ mkdir -p work/b14/copies/$1; cp -r outputs/source/. work/b14/copies/$1/
 "$G" --headless --path work/b14/copies/$1 $2 $1 "$S/$3" > work/b14/$1.log 2>&1; echo "$1 exit $?"; grep -E "^ERROR|SCRIPT ERROR" work/b14/$1.log | head -5; }
one Web --export-release web/index.html & one Windows --export-release eCDP-Remastered.exe & one Android --export-debug eCDP-Remastered.apk & wait
