# scores.py out.png: every score picture of the web runs on one sheet, with its age in minutes.
import glob,os,sys,time
from PIL import Image,ImageDraw
f=sorted(glob.glob('work/b14/web/*score*.png'));W,H=170,150;S=Image.new('RGB',(W*9,H*((len(f)+8)//9)));d=ImageDraw.Draw(S)
for i,n in enumerate(f):
 x,y=i%9*W,i//9*H;S.paste(Image.open(n).convert('RGB').crop((100,130,512,440)).resize((W-4,H-24)),(x,y+12));d.text((x,y),'%s %d'%(os.path.basename(n)[:-10],(time.time()-os.path.getmtime(n))/60),fill='white')
S.save(sys.argv[1]);print(len(f))
