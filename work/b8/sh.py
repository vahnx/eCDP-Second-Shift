# lower screens only: sh.py out scale files...
import sys
from PIL import Image,ImageDraw
o,s,*f=sys.argv[1:];s=float(s);w=int(512*s);h=int(384*s);c=min(len(f),max(1,1540//w))
S=Image.new('RGB',(w*c,(h+12)*((len(f)+c-1)//c)));d=ImageDraw.Draw(S)
for i,n in enumerate(f):
 x,y=i%c*w,i//c*(h+12);S.paste(Image.open(n).convert('RGB').crop((0,384,512,768)).resize((w,h)),(x,y+12));d.text((x+2,y),n.split('/')[-1],fill='white')
S.save(o)
