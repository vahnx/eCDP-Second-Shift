#!/bin/sh
# The source archived is the copy the Windows build was made from.
# Copies a checked build from work/bNN/stage to outputs and archives it with its source. Usage: sh work/release.sh NN (after README and HANDOFF are updated)
cd "$(dirname "$0")/.." || exit 1
N=$1; S=work/b$N/stage; A=archive/Build$N
[ -f $S/eCDP-Second-Shift.exe ] && [ -f $S/eCDP-Second-Shift.apk ] && [ -f $S/web/index.pck ] || { echo "stage incomplete"; exit 1; }
grep -q "^const drafts = \[\]" work/b$N/copies/Windows/main.gd || { echo "drafts in main.gd are not translated yet"; exit 1; }
[ -e $A ] && { echo "$A exists"; exit 1; }
cp $S/eCDP-Second-Shift.exe $S/eCDP-Second-Shift.apk $S/eCDP-Second-Shift.apk.idsig outputs/ && cp $S/web/* outputs/web/ || exit 1
python work/package.py work/b$N/copies/Windows | head -1
mkdir -p $A && cp -r outputs/web $A/ &&
cp outputs/eCDP-Second-Shift.exe outputs/eCDP-Second-Shift.apk outputs/eCDP-Second-Shift.apk.idsig outputs/eCDP-Second-Shift.ico outputs/eCDP-Second-Shift-source.zip outputs/README.md outputs/*-LICENSE.txt outputs/DotGothic16-OFL.txt $A/ || exit 1
MSYS2_ARG_CONV_EXCL="*" robocopy work\\b$N\\copies\\Windows archive\\Build$N-source /E /XD .godot /XF export_credentials.cfg /NFL /NDL /NJH /NJS /NP /MT:8 >/dev/null
cp HANDOFF.md archive/HANDOFF-Build$N.md
cmp $S/eCDP-Second-Shift.exe $A/eCDP-Second-Shift.exe && cmp $S/web/index.pck outputs/web/index.pck && ls $A | tr '\n' ' '
