#!/bin/bash
# Builds the DS game: sh ds/build.sh [NAME ...]   With names only those activities are in it (for a chat that works on one).
# "autotest" instead of a name: a ROM that runs the tests of every activity on the DS itself (tools/autotest.py)
# Result: ds/out/eCDP-Second-Shift-DS.nds, or ds/out/NAME.nds
cd "$(dirname "$0")"
if [ -z "$WSL_DISTRO_NAME" ]; then MSYS_NO_PATHCONV=1 exec wsl -d Ubuntu-22.04 -- bash "$(pwd -W | sed 's#^\(.\):#/mnt/\L\1#')/build.sh" "$@"; fi
T=${1:-all}; B=~/ecdp/nds_$T; mkdir -p $B/source out; rsync -a --delete include nitro icon.gif Makefile Makefile.base $B/ 2>/dev/null
X=""; [ $T = autotest ] && X="DEFINES=-DAUTOTEST"
if [ $T = all ] || [ $T = autotest ]; then rsync -a --delete source/ $B/source/; OUT=eCDP-Second-Shift-DS; [ $T = autotest ] && OUT=autotest; else OUT=$T; F=""; for f in eng shift menu activities platform_ds "$@"; do F="$F source/$f.cpp"; done; rsync -a $F $B/source/; fi
export WONDERFUL_TOOLCHAIN=/opt/wonderful BLOCKSDS=/opt/wonderful/thirdparty/blocksds/core PATH=/opt/wonderful/bin:$PATH
cd $B && make -j8 NAME=game ${X:+"$X"} 2>&1 | grep -vE '^  (CXX|CC|AS|MKDIR)' ; [ ${PIPESTATUS[0]} = 0 ] || exit 1
cd - >/dev/null; cp $B/game.nds out/$OUT.nds && ls -la out/$OUT.nds
