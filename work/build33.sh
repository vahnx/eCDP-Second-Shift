#!/bin/sh
# Build 33: exports Web, Windows and Android at the same time, each from its own project copy.
# FAST is a folder on the SSD: D: is a hard drive, where three exports at once take very long. The cache of imported
# assets (.godot) comes along, or every copy would prepare all 2100 assets again. The results and the Windows copy
# (for release.sh) go to work/b33. Usage: FAST=C:/some/folder sh work/build33.sh [Web] [Windows] [Android]
cd "$(dirname "$0")/.." || exit 1
G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe)
F=${FAST:-C:/Temp/ecdp-b33}; mkdir -p "$F/stage/web" work/b33/stage/web work/b33/copies/Windows
rc(){ MSYS2_ARG_CONV_EXCL="*" robocopy "$@" /NFL /NDL /NJH /NJS /NP /MT:16 >/dev/null; }
rc 'outputs\source' "$(cygpath -w "$F/base")" /MIR; echo "copied"
one(){ rc "$(cygpath -w "$F/base")" "$(cygpath -w "$F/$1")" /MIR
 "$G" --headless --path "$F/$1" $2 $1 "$F/stage/$3" > work/b33/$1.log 2>&1; echo "$1 exit $?"; grep -E "^ERROR|SCRIPT ERROR" work/b33/$1.log | head -5; }
[ $# -gt 0 ] || set -- Web Windows Android
for p; do case $p in Web) one Web --export-release web/index.html & ;; Windows) one Windows --export-release eCDP-Second-Shift.exe & ;; Android) one Android --export-debug eCDP-Second-Shift.apk & ;; esac; done; wait
cp -r "$F"/stage/* work/b33/stage/ && echo "ALL DONE"
