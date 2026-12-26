#!/bin/sh
# Editor tests. Stops at the first failed assert (Godot would wait forever) or after the time limit.
# FINAL=--final sh work/b29/test.sh also fails on untranslated drafts (see drafts in main.gd).
# test.sh [seconds] [program]: give a built .exe to test that instead of the editor project.
cd "$(dirname "$0")/../.." || exit 1
G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe); L=work/b29/test$([ -n "$2" ] && echo _exe).log; : > $L
if [ -n "$2" ]; then "$2" --headless -- --test $FINAL > $L 2>&1 & else "$G" --headless --path outputs/source -- --test $FINAL > $L 2>&1 & fi
P=$!; i=0; while kill -0 $P 2>/dev/null && [ $i -lt $((${1:-60}*2)) ]; do sleep 0.5; i=$((i+1)); if grep -q "SCRIPT ERROR" $L; then sleep 1; break; fi; done
if kill -0 $P 2>/dev/null; then kill $P; echo "stopped"; else wait $P; echo "exit $?"; fi; grep -vE "^\s*$" $L | head -20
