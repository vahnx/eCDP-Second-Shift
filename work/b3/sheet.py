# contact sheet: sheet.py out.png scale file...
import sys
from PIL import Image,ImageDraw
o,s,*f=sys.argv[1:];s=float(s)
im=[Image.open(x).convert('RGB') for x in f];w=int(512*s);h=int(768*s);c=min(len(im),max(1,1600//w))
S=Image.new('RGB',(w*c,(h+12)*((len(im)+c-1)//c)));d=ImageDraw.Draw(S)
for i,m in enumerate(im):
 x,y=i%c*w,i//c*(h+12);S.paste(m.resize((w,h)),(x,y+12));d.text((x+2,y),f[i].split('/')[-1],fill='white')
S.save(o)
