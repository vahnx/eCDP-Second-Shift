#!/bin/sh
# Build 03: exports into work/b3/stage. Copy to outputs only after checking. Usage: build3.sh Web|Windows|Android
G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe)
S="$(pwd -W)/work/b3/stage"; mkdir -p work/b3/stage/web
case $1 in Web) m=--export-release;f=web/index.html;; Windows) m=--export-release;f=StackShift.exe;; Android) m=--export-debug;f=StackShift.apk;; esac
"$G" --headless --path outputs/source $m $1 "$S/$f" > work/b3/$1.log 2>&1; echo "$1 exit $?"; grep -E "^ERROR|SCRIPT ERROR" work/b3/$1.log | head -5
