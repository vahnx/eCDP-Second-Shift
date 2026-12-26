"""Close-ups, original on top: zoom.py folder,folder picture:x0,y0,x1,y1 ... -> _z.png"""
import sys,os,re
from pathlib import Path
from PIL import Image
project = Path("work/hash3d/copies/game/project.godot").read_text(encoding="utf-8")
name = re.search(r'^config/name="([^"]+)"', project, re.MULTILINE).group(1)
U = Path(os.environ["APPDATA"]) / "Godot" / "app_userdata" / name.replace(":", "-") / "look"
D=['work/hash3d/cap']+[U if d=='ours' else d for d in sys.argv[1].split(',')];P=[(a.split(':')[0],tuple(map(int,a.split(':')[1].split(',')))) for a in sys.argv[2:]]
S=Image.new('RGB',(sum((b[2]-b[0])*4+6 for _,b in P),len(D)*(max(b[3]-b[1] for _,b in P)*4+6)),(0,120,120));x=0
for n,b in P:
    for j,d in enumerate(D):S.paste(Image.open(f'{d}/{n}.png').convert('RGB').crop((0,384,512,768)).resize((256,192),0).crop(b).resize(((b[2]-b[0])*4,(b[3]-b[1])*4),0),(x,j*(S.height//len(D))))
    x+=(b[2]-b[0])*4+6
S.save('work/hash3d/_z.png');print(S.size)
