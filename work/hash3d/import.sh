#!/bin/sh
# Imports new pictures of the private copy once, before several Godots use it. Run after sync.sh.
cd "$(dirname "$0")"; "$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe)" --headless --path copies/game --import > import.log 2>&1; echo "import exit $?"
