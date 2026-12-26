#!/bin/sh
# Several chats build the second batch of Build 30 at once, each in its own copy of the project. NAME is nuggets, drinks or donuts.
#   sync.sh NAME pull   fetch the shared project into work/b31/copies/NAME, leaving NAME's own files there alone, and import new pictures
#   sync.sh NAME test   editor tests in that copy (log: work/b31/NAME/test.log)
#   sync.sh NAME push   put NAME's own files into outputs/source, after the tests pass
# Own files: NAME.gd, NAME_*.gd, NAME_*.dat, en/r_NAME_*.png, en/r_small_NAME.png, en/r_icon_NAME.png
cd "$(dirname "$0")/../.." || exit 1
case $1 in nuggets|drinks|donuts) ;; *) echo "unknown name"; exit 1;; esac
N=$1; C=work/b31/copies/$N; S=outputs/source; mkdir -p "$C" work/b31/$N
G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe); L=work/b31/$N/test.log
own(){ (cd "$1" && for f in $N.gd $N.gd.uid ${N}_*.gd ${N}_*.gd.uid ${N}_*.dat en/r_${N}_*.png en/r_${N}_*.png.import en/r_small_$N.png en/r_small_$N.png.import en/r_icon_$N.png en/r_icon_$N.png.import; do [ -f "$f" ] && echo "$f"; done); }
tests(){ : > $L; "$G" --headless --path "$C" -- --test > $L 2>&1 & P=$!; i=0
 while kill -0 $P 2>/dev/null && [ $i -lt 180 ]; do sleep 0.5; i=$((i+1)); if grep -q "SCRIPT ERROR" $L; then sleep 1; break; fi; done
 if kill -0 $P 2>/dev/null; then kill $P; echo stopped; else wait $P; echo "exit $?"; fi; grep -vE "^\s*$" $L | head -20; grep -q "^PASS" $L && ! grep -q "SCRIPT ERROR" $L; }
case $2 in
pull) X=""; [ -f "$C/$N.gd" ] && X="/XF $N.gd ${N}_*.* r_${N}_*.* r_small_$N.* r_icon_$N.*"; D=""; [ -d "$C/.godot" ] && D="/XD .godot"
 MSYS2_ARG_CONV_EXCL="*" robocopy outputs\\source work\\b31\\copies\\$N /E $D $X /NFL /NDL /NJH /NJS /NP /MT:8 >/dev/null; [ $? -lt 8 ] || { echo "copy failed"; exit 1; }
 "$G" --headless --path "$C" --import > work/b31/$N/import.log 2>&1; echo "pulled, import exit $?";;
test) tests;;
push) tests || { echo "NOT pushed: tests failed"; exit 1; }
 own "$C" | sort -r | while read f; do cp -p "$C/$f" "$S/$f" && echo "pushed $f"; done;;
*) echo "pull, test or push"; exit 1;;
esac
