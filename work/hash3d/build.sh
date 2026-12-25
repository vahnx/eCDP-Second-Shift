#!/bin/sh
# Test builds of the private copy, in stage/. build.sh [Web] [Android] [Windows]
cd "$(dirname "$0")"; G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe); S="$(pwd -W)/stage"; mkdir -p stage/web
one(){ MSYS2_ARG_CONV_EXCL='*' robocopy copies\\game copies\\$1 /E /XO /XF look3d.* /NFL /NDL /NJH /NJS /NP /MT:8 >/dev/null; cp copies/game/*.gd copies/$1/; rm -f copies/$1/look3d.*
 "$G" --headless --path copies/$1 $2 $1 "$S/$3" > stage/$1.log 2>&1; echo "$1 exit $?"; grep -E "^ERROR|SCRIPT ERROR" stage/$1.log | head -5; }
for t in ${*:-Web}; do case $t in Web) one Web --export-release web/index.html & ;; Android) one Android --export-debug test.apk & ;; Windows) one Windows --export-release test.exe & ;; esac; done; wait; ls -la stage stage/web | grep -E 'apk$|exe|pck|wasm'
