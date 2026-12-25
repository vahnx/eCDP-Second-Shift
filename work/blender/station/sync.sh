#!/bin/sh
# Fresh private copy of the game (game/) with the live kitchen added. Changes nothing in outputs/source.
cd "$(dirname "$0")"
MSYS2_ARG_CONV_EXCL='*' robocopy ..\\..\\..\\outputs\\source game /E /XO /XD .godot /NFL /NDL /NJH /NJS /NP /MT:8 >/dev/null
cp ../../../outputs/source/*.gd game/; cp -r add/. game/; cp look3d.gd look3d.tscn game/; python hook.py game/main.gd
