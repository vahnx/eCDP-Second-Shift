#!/bin/bash
# sh ds/tools/emu.sh ROMNAME STEPS...   -> ds/shots/ROMNAME_emu.png (see emu.py)
cd "$(dirname "$0")/.."; R=$1; shift; "$HOME"/.dstools/Scripts/python tools/emu.py out/$R.nds shots/${R}_emu.png "$@" 2>/dev/null | grep -E '^wait|png'
