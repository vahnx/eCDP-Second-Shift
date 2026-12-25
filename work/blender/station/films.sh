#!/bin/sh
# Replays the filmed pen movements in ours. films.sh "salt stir" -> _s.png with the original above ours
cd "$(dirname "$0")"; G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe)
timeout 100 "$G" --path game --disable-vsync res://look3d.tscn -- films 2>&1 | grep -E 'FILM|rror|at:' | cut -c1-200 | head -20
python - ${1:-salt stir carton fillbag} <<'P'
import json,sys,glob
from PIL import Image,ImageDraw
U=glob.glob('C:/Users/fishf/AppData/Roaming/Godot/app_userdata/eCDP Remastered/look')[0];N=sys.argv[1:]
S=Image.new('RGB',(9*200,len(N)*2*164),(0,90,90));g=ImageDraw.Draw(S)
for r,n in enumerate(N):
    R=json.load(open(f'../cap/{n}.json'));k=len(R)
    for i in range(9):
        a=R[min(k-1,2+i*(k-2)//9)]
        for j,p in enumerate((f'../cap/{a[0]}.png',f'{U}/{a[0]}.png')):
            x,y=i*200,(r*2+j)*164;S.paste(Image.open(p).convert('RGB').crop((0,384,512,768)).resize((256,192),0).resize((198,150),3),(x,y+12));g.text((x,y),f'{a[0]} f{a[1]} '+('ours' if j else 'original'))
S.save('_s.png')
P
