# Contact sheets of the screenshots: python work/b4/wall.py <language> <first> <last> <out.png>
import sys,glob
from PIL import Image,ImageDraw
l,a,b,o=sys.argv[1:];f=[x for x in sorted(glob.glob(f'work/b4/shots/{l}_*.png'))][int(a):int(b)];c=8;w,h=256,384
s=Image.new('RGB',(c*(w+4),-(-len(f)//c)*(h+14)),(60,60,60));d=ImageDraw.Draw(s)
for i,x in enumerate(f):
 p=(i%c*(w+4),i//c*(h+14));s.paste(Image.open(x).convert('RGB').resize((w,h),Image.LANCZOS),(p[0],p[1]+12));d.text(p,x[-30:-4],fill=(255,255,0))
s.save(o)
