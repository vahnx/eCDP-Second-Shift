import sys,glob,re,hashlib
from PIL import Image
from changes import *
def main(d,rs,a,b):
 last=None
 for f in sorted(glob.glob('work/b22/ref/%s/*.png'%d)):
  t=int(re.findall(r'_(-?\d+)\.',f)[0])
  if not a<=t<=b:continue
  im=Image.open(f).convert('RGB');s=[hashlib.md5(im.crop((264+2*x,2*y,264+2*x+2*w,2*y+2*h)).tobytes()).hexdigest()[:3] for x,y,w,h in rs]
  if last:
   c=[i for i in range(len(s)) if s[i]!=last[i]]
   if c:print(t,c,end='; ')
  last=s
main(sys.argv[1],[tuple(map(int,r.split(','))) for r in sys.argv[4:]],int(sys.argv[2]),int(sys.argv[3]))
