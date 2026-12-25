import sys,glob,re
from PIL import Image
def run(d,pts):
 last=None
 for f in sorted(glob.glob('work/b22/ref/%s/*.png'%d)):
  im=Image.open(f).convert('RGB');s=' '.join('%x%x%x'%tuple(v>>4 for v in im.getpixel((264+2*x,2*y))) for x,y in pts)
  if s!=last:print(re.findall(r'_(-?\d+)\.',f)[0],s);last=s
if __name__=='__main__':run(sys.argv[1],[tuple(map(int,a.split(','))) for a in sys.argv[2:]])
