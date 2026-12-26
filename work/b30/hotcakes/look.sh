#!/bin/sh
# Pictures of every step of Hotcakes from its own copy, in work/b30/hotcakes/shots, with one sheet per part. Three parts at once, about 15 seconds.
cd "$(dirname "$0")/../../.." || exit 1
export G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe) W="$(pwd -W)" O=work/b30/hotcakes/shots; mkdir -p $O
[ $# -gt 0 ] || set -- mix grill table
for k in "$@"; do rm -f $O/${k}_*.png; done
printf '%s\n' "$@" | xargs -P 3 -I{} sh -c 'timeout -k 2 55 "$G" --path work/b30/copies/hotcakes --script "$W/work/b30/hotcakes/look.gd" -- "$W/$O" {} > $O/{}.log 2>&1; echo "{} exit $?"; grep -E -A2 "PROBLEM|DONE|SCRIPT ERROR|stuck" $O/{}.log | head -20'
python - "$@" <<'P'
import sys
from pathlib import Path
from PIL import Image,ImageDraw
O=Path('work/b30/hotcakes/shots')
for k in sys.argv[1:]:
    f=[x for x in sorted(O.glob(k+'_*.png')) if 'sheet' not in x.name]
    for s in range(0,len(f),8):
        W=Image.new('RGB',(4*400,2*612),(40,40,40)); d=ImageDraw.Draw(W)
        for i,x in enumerate(f[s:s+8]):
            p=Image.open(x).convert('RGB').resize((396,594)); W.paste(p,(i%4*400,i//4*612+14)); d.text((i%4*400+4,i//4*612+1),x.stem,fill=(255,255,0))
        W.save(O/f'sheet_{k}{s//8}.png')
P
