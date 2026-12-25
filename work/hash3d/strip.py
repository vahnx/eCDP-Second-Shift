"""Film pictures side by side: strip.py name[,name] [every] -> _f.png (lower screen)"""
import sys,json
from PIL import Image,ImageDraw
n=sys.argv[1].split(',');k=int(sys.argv[2]) if len(sys.argv)>2 else 1;R=[r for m in n for r in json.load(open(f'work/hash3d/cap/{m}.json'))[::k]]
S=Image.new('RGB',(7*262,(len(R)+6)//7*206),(0,120,120));g=ImageDraw.Draw(S)
for i,r in enumerate(R):
    x,y=i%7*262,i//7*206;S.paste(Image.open(f'work/hash3d/cap/{r[0]}.png').convert('RGB').crop((0,384,512,768)).resize((256,192),0),(x,y+12));g.text((x,y),f'{r[0]} f{r[1]} pen {r[2]/2:.0f},{r[3]/2-192:.0f} {r[4]}')
S.save('work/hash3d/_f.png');print(S.size,len(R))
