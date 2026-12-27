#!/bin/sh
# Build 33: exports Web, Windows and Android at the same time into work/b33/stage, each from its own project copy.
# Check the results there before copying to outputs. Usage: sh work/build33.sh [Web] [Windows] [Android] (all three without arguments)
cd "$(dirname "$0")/.." || exit 1
G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe)
W="$(pwd -W)"; S="$W/work/b33/stage"; mkdir -p work/b33/stage/web work/b33/copies
one(){ mkdir -p work/b33/copies; MSYS2_ARG_CONV_EXCL="*" robocopy outputs\\source work\\b33\\copies\\$1 /E /XO /XD .godot /NFL /NDL /NJH /NJS /NP /MT:8 >/dev/null
 "$G" --headless --path work/b33/copies/$1 $2 $1 "$S/$3" > work/b33/$1.log 2>&1; echo "$1 exit $?"; grep -E "^ERROR|SCRIPT ERROR" work/b33/$1.log | head -5; }
[ $# -gt 0 ] || set -- Web Windows Android
for p; do case $p in Web) one Web --export-release web/index.html & ;; Windows) one Windows --export-release eCDP-Second-Shift.exe & ;; Android) one Android --export-debug eCDP-Second-Shift.apk & ;; esac; done; wait
