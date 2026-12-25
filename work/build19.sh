#!/bin/sh
# Build 19: exports Web, Windows and Android at the same time into work/b19/stage, each from its own project copy.
# Check the results there before copying to outputs. Usage: sh work/build19.sh
cd "$(dirname "$0")/.." || exit 1
G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe)
W="$(pwd -W)"; S="$W/work/b19/stage"; mkdir -p work/b19/stage/web work/b19/copies
one(){ mkdir -p work/b19/copies; MSYS2_ARG_CONV_EXCL="*" robocopy outputs\\source work\\b19\\copies\\$1 /E /XO /XD .godot /NFL /NDL /NJH /NJS /NP /MT:8 >/dev/null
 "$G" --headless --path work/b19/copies/$1 $2 $1 "$S/$3" > work/b19/$1.log 2>&1; echo "$1 exit $?"; grep -E "^ERROR|SCRIPT ERROR" work/b19/$1.log | head -5; }
one Web --export-release web/index.html & one Windows --export-release eCDP-Remastered.exe & one Android --export-debug eCDP-Remastered.apk & wait
