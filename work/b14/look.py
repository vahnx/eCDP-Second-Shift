# look.py out scale names...: pictures of outputs/source/en on magenta; screens show the lower half only
import sys
from PIL import Image,ImageDraw
W=1530;x=y=h=0;S=Image.new('RGB',(W,3000));d=ImageDraw.Draw(S);s=float(sys.argv[2])
for n in sys.argv[3:]:
 im=Image.open('outputs/source/en/%s.png'%n).convert('RGBA')
 if im.height==768:im=im.crop((0,384,512,768))
 b=Image.new('RGB',im.size,(255,0,255));b.paste(im,(0,0),im);im=b.resize((int(im.width*s),int(im.height*s)))
 if x+im.width>W:x=0;y+=h+13;h=0
 S.paste(im,(x,y+11));d.text((x,y),n,fill='white');x+=max(im.width,40)+3;h=max(h,im.height)
S.crop((0,0,W,y+h+14)).save(sys.argv[1])
