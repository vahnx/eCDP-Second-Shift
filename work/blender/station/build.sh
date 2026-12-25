#!/bin/sh
# Test builds of the private copy, in stage/, at the same time. build.sh [Web] [Android] [Windows], default all three.
cd "$(dirname "$0")"; sh sync.sh
G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe); S="$(pwd -W)/stage"; mkdir -p stage/web stage/copies
one(){ MSYS2_ARG_CONV_EXCL='*' robocopy game stage\\copies\\$1 /E /XO /XD .godot /XF look3d.* /NFL /NDL /NJH /NJS /NP /MT:8 >/dev/null; cp game/*.gd stage/copies/$1/; rm -f stage/copies/$1/look3d.*
 "$G" --headless --path stage/copies/$1 $2 $1 "$S/$3" > stage/$1.log 2>&1; echo "$1 exit $?"; grep -E "^ERROR|SCRIPT ERROR" stage/$1.log | head -5; }
for t in ${*:-Web Android Windows}; do
 case $t in Web) one Web --export-release web/index.html & ;; Android) one Android --export-debug test.apk & ;; Windows) one Windows --export-release test.exe & ;; esac
done; wait; ls -la stage stage/web | grep -E 'apk$|exe|pck|wasm'
