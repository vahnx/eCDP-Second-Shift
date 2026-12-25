# wall.py out scale files... full screens; names starting with ~ show the lower screen only
import sys,os
from PIL import Image,ImageDraw
import builtins
o,s,*f=sys.argv[1:];f=[n for n in f if '/' in n or os.path.exists('work/b14/cap/'+n+'.png')];low=o.endswith('L.png');s=float(s);w=int(512*s);h=int((384 if low else 768)*s);c=min(len(f),max(1,1540//w))
S=Image.new('RGB',(w*c,(h+12)*((len(f)+c-1)//c)));d=ImageDraw.Draw(S)
for i,n in enumerate(f):
 x,y=i%c*w,i//c*(h+12);im=Image.open(n if '/' in n else 'work/b14/cap/'+n+'.png').convert('RGB')
 S.paste((im.crop((0,384,512,768)) if low else im).resize((w,h)),(x,y+12));d.text((x+2,y),n.split('/')[-1],fill='white')
S.save(o)
