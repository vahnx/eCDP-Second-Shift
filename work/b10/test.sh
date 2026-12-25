#!/bin/sh
# Editor tests with a time limit: a failed assert stops the script and Godot would wait forever.
G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe)
timeout -k 2 ${1:-50} "$G" --headless --path outputs/source -- --test > work/b10/test.log 2>&1; echo "exit $?"; grep -vE "^\s*$" work/b10/test.log | head -${2:-25}
