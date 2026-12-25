#!/bin/sh
# Test exports for the loading screen into work/splash/stage. Does not touch the numbered builds.
cd "$(dirname "$0")/../.." || exit 1
G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe)
W="$(pwd -W)"; S="$W/work/splash/stage"; mkdir -p work/splash/stage/web
one(){ mkdir -p work/splash/copies/$1; cp -r outputs/source/. work/splash/copies/$1/
 "$G" --headless --path work/splash/copies/$1 $2 $1 "$S/$3" > work/splash/$1.log 2>&1; echo "$1 exit $?"; grep -E "^ERROR|SCRIPT ERROR" work/splash/$1.log | head -5; }
one Web --export-release web/index.html & one Windows --export-release eCDP-Remastered.exe & one Android --export-debug eCDP-Remastered.apk & wait
