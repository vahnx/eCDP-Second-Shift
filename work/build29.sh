#!/bin/sh
# Build 29: exports Web, Windows and Android at the same time into work/b29/stage, each from its own project copy.
# Check the results there before copying to outputs. Usage: sh work/build29.sh [Web] [Windows] [Android] (all three without arguments)
cd "$(dirname "$0")/.." || exit 1
G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe)
W="$(pwd -W)"; S="$W/work/b29/stage"; mkdir -p work/b29/stage/web work/b29/copies
one(){ mkdir -p work/b29/copies; MSYS2_ARG_CONV_EXCL="*" robocopy outputs\\source work\\b29\\copies\\$1 /E /XO /XD .godot /NFL /NDL /NJH /NJS /NP /MT:8 >/dev/null
 "$G" --headless --path work/b29/copies/$1 $2 $1 "$S/$3" > work/b29/$1.log 2>&1; echo "$1 exit $?"; grep -E "^ERROR|SCRIPT ERROR" work/b29/$1.log | head -5; }
[ $# -gt 0 ] || set -- Web Windows Android
for p; do case $p in Web) one Web --export-release web/index.html & ;; Windows) one Windows --export-release eCDP-Second-Shift.exe & ;; Android) one Android --export-debug eCDP-Second-Shift.apk & ;; esac; done; wait
