"""Original above ours: pairs.py film[,film] [every] [x0,y0,x1,y1 in DS pixels] -> _p.png"""
import sys,json,os,re
from pathlib import Path
from PIL import Image,ImageDraw
project = Path("work/hash3d/copies/game/project.godot").read_text(encoding="utf-8")
name = re.search(r'^config/name="([^"]+)"', project, re.MULTILINE).group(1)
U = Path(os.environ["APPDATA"]) / "Godot" / "app_userdata" / name.replace(":", "-") / "look"
n=sys.argv[1].split(',');k=int(sys.argv[2]) if len(sys.argv)>2 else 1;b=tuple(map(int,sys.argv[3].split(','))) if len(sys.argv)>3 else(0,0,256,192)
R=[r for m in n for r in json.load(open(f'work/hash3d/cap/{m}.json'))[::k]];w,h=b[2]-b[0],b[3]-b[1];q=2 if w<140 else 1;w*=q;h*=q;c=1820//(w+4)
S=Image.new('RGB',(c*(w+4),(len(R)+c-1)//c*(2*h+18)),(0,120,120));g=ImageDraw.Draw(S)
for i,r in enumerate(R):
    for j,d in enumerate(('work/hash3d/cap',U)):
        x,y=i%c*(w+4),i//c*(2*h+18);S.paste(Image.open(f'{d}/{r[0]}.png').convert('RGB').crop((0,384,512,768)).resize((256,192),0).crop(b).resize((w,h),0),(x,y+12+j*(h+2)));g.text((x,y),f'{r[0]} f{r[1]} {r[2]/2:.0f},{r[3]/2-192:.0f}')
S.save('work/hash3d/_p.png');print(S.size,len(R))
