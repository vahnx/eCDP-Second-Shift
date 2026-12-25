# Contact sheet of loose parts on green: parts.py prefixes out.png
from PIL import Image,ImageDraw
import glob,sys
N=[n for n in sorted(glob.glob('outputs/source/en/['+sys.argv[1]+']_*.png')) if Image.open(n).width<500]
S=Image.new('RGB',(1500,1000),(90,200,90));d=ImageDraw.Draw(S);x=y=h=0
for n in N:
 i=Image.open(n).convert('RGBA')
 if x+i.width>1500:x=0;y+=h+14;h=0
 S.paste(i,(x,y+12),i);d.text((x,y),n[18:-4],fill='black');x+=i.width+30;h=max(h,i.height)
S.save(sys.argv[2])
