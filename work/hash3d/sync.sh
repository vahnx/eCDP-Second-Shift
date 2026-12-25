#!/bin/sh
# Fresh private copy of the game (copies/game) with the live Hashbrowns kitchen added. Changes nothing in outputs/source.
cd "$(dirname "$0")"; mkdir -p copies
MSYS2_ARG_CONV_EXCL='*' robocopy ..\\..\\outputs\\source copies\\game /E /XO /XD .godot /NFL /NDL /NJH /NJS /NP /MT:8 >/dev/null
cp ../../outputs/source/*.gd copies/game/; python hook.py copies/game || exit 1; cp -r add/. copies/game/; cp look3d.gd look3d.tscn copies/game/ 2>/dev/null
