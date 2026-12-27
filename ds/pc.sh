#!/bin/bash
# Tests or pictures of one activity on the PC, without a DS. In Git Bash, from the project's root:
#   sh ds/pc.sh NAME test|shots [other activity files it needs]
# Pictures land in ds/shots/NAME.png, one sheet (each cell: upper and lower screen).
cd "$(dirname "$0")"; N=$1; W=$2; shift 2
if [ -z "$WSL_DISTRO_NAME" ]; then
	MSYS_NO_PATHCONV=1 wsl -d Ubuntu-22.04 -- bash "$(pwd -W | sed 's#^\(.\):#/mnt/\L\1#')/pc.sh" "$N" "$W" "$@"; R=$?
	[ "$W" = shots ] && "$HOME"/.dstools/Scripts/python tools/sheet.py "$N"
	exit $R
fi
B=~/ecdp/pc_$N; mkdir -p $B; F="eng shift menu activities platform_pc"; [ -f source/$N.cpp ] && [ $N != menu ] && F="$F $N"; F="$F $*"; O=""
for f in $F; do o=$B/$f.o; O="$O $o"; if [ ! -f $o ] || [ -n "$(find source/$f.cpp include -newer $o -print -quit)" ]; then rm -f $o; g++ -std=c++20 -DPC -O1 -g -fsanitize=address,undefined -Wall -Wno-misleading-indentation -Iinclude -c source/$f.cpp -o $o & fi; done; wait
g++ -fsanitize=address,undefined $O -o $B/pc || exit 1
[ "$W" = shots ] && { mkdir -p shots; rm -f shots/${N}_*.ppm; }
ASAN_OPTIONS=detect_leaks=0 timeout 120 $B/pc $N $W shots
