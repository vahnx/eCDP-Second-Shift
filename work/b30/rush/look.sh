#!/bin/sh
# Pictures of every step of Drive-Thru Rush, in work/b30/rush/shots, three parts at once. sh work/b30/rush/look.sh
cd "$(dirname "$0")/../../.." || exit 1
export G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe) W="$(pwd -W)"; O=work/b30/rush/shots; mkdir -p $O; rm -f $O/[abc]_*.png
printf '%s\n' a b c | xargs -P 3 -I{} sh -c 'timeout -k 2 55 "$G" --path work/b30/copies/rush --script "$W/work/b30/rush/look.gd" -- "$W/work/b30/rush/shots" {} > work/b30/rush/shots/{}.log 2>&1; echo "{} exit $?"; grep -E -A2 "PROBLEM|DONE|SCRIPT ERROR|stuck" work/b30/rush/shots/{}.log | head -20'
python - <<'P'
import glob
from PIL import Image
for part in 'abc':
    fs=sorted(glob.glob('work/b30/rush/shots/%s_*.png'%part))
    for k in range(0,len(fs),10):
        s=Image.new('RGB',(5*320,2*480))
        for i,f in enumerate(fs[k:k+10]): s.paste(Image.open(f).convert('RGB').resize((320,480),Image.LANCZOS),(i%5*320,i//5*480))
        s.save('work/b30/rush/shots/wall_%s%d.png'%(part,k//10))
P
