#!/bin/sh
# Measures all SOC Guide pages in the named languages (all five without a name) and draws a selection into work/b26/look_<code>.png
cd "$(dirname "$0")/../.." || exit 1
G=$(ls /c/Users/fishf/Documents/Codex/2026-12-24/stackshift-native/work/godot/*console.exe); W="$(pwd -W)"; mkdir -p work/b26/shots
P=$(python -c "
import json
B=json.load(open('outputs/source/en/soc.dat',encoding='utf8'));o=[]
for c,x in enumerate(B):
  I=x['items']
  for i in range(0,len(I),max(1,len(I)//3)):
    n=len(I[i]['pages']);k=min(n-1,2+c);o.append(f'{c},{i},{k}')
    p=I[i]['pages'][k]
    if 'a' in p and len(o)%2:o.append(f'{c},{i},{k},0')
print(' '.join(o[:34]+['5,0,6','7,0,2','6,0,2']))")
for l in ${@:-fr ja es pt it}; do (timeout 80 "$G" --path outputs/source --script "$W/work/b26/shots.gd" -- "$W/work/b26/shots" $l $P > work/b26/shots_$l.log 2>&1; grep -E "sizes|ENGLISH|PROBLEM|SCRIPT|DONE|^\[1" work/b26/shots_$l.log
cd work/b20; python sheet.py ../b26/shots ../b26/look_$l.png 0.5 $(for p in $P; do echo $l"_"$(echo $p | tr , -); done)) & done; wait
