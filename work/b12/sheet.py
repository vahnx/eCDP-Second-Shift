# Contact sheets of the drawn screens: sheet.py scale out pattern...   (~ before a pattern shows the lower screen only)
import sys,glob
from PIL import Image,ImageDraw
s=float(sys.argv[1]);W=1540;x=y=h=0;S=Image.new('RGB',(W,2600));d=ImageDraw.Draw(S)
for q in sys.argv[3:]:
 low=q[0]=='~'
 for n in sorted(glob.glob('work/b12/shots/'+q.lstrip('~')+'.png')):
  im=Image.open(n).convert('RGB');im=im.crop((0,300,512,768)) if low else im
  im=im.resize((int(im.width*s),int(im.height*s)))
  if x+im.width>W:x=0;y+=h+11
  S.paste(im,(x,y+10));d.text((x,y),n.replace('\\','/').split('/')[-1][3:-4][-24:],fill='white');x+=im.width+3;h=im.height
S.crop((0,0,W,y+h+12)).save(sys.argv[2])
