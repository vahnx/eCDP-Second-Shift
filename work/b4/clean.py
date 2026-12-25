# Build 04, step 1: take the words out of the pictures. Reads the untouched Build 03 art and works at the
# original 256 x 384 size. translate.py imports this and draws the words of each language back on.
from PIL import Image,ImageChops,ImageStat
SRC='archive/Build03-source-before-languages/en/'
def load(n):
 im=Image.open(SRC+n+'.png').convert('RGB');return im.resize((im.width//2,im.height//2),0)
def full(im):return im.resize((im.width*2,im.height*2),0)
def clone(im,box,sources=(),reach=(130,10),same=False):
 # Replace box with the best matching wordless patch, judged on a 4 pixel ring around it.
 # sources: (picture, [boxes that must not be copied]). same=True skips searching the picture itself.
 x0,y0,x1,y1=box;W,H=im.size;r=4
 X0,Y0,X1,Y1=max(0,x0-r),max(0,y0-r),min(W,x1+r),min(H,y1+r)
 ring=Image.new('L',(X1-X0,Y1-Y0),255);ring.paste(0,(x0-X0,y0-Y0,x1-X0,y1-Y0))
 want=im.crop((X0,Y0,X1,Y1));best=None
 for src,bad in ([] if same else [(im,[box])])+list(sources):
  for dy in range(-reach[1],reach[1]+1):
   for dx in range(-reach[0],reach[0]+1):
    a,b,c,d=X0+dx,Y0+dy,X1+dx,Y1+dy
    if a<0 or c>W or b<0 or d>H or any(a<q[2] and c>q[0] and b<q[3] and d>q[1] for q in bad):continue
    s=sum(ImageStat.Stat(ImageChops.difference(src.crop((a,b,c,d)),want),ring).mean)/3+0.01*abs(dy)+0.002*abs(dx)
    if best is None or s<best[0]:best=(s,dx,dy,src)
 s,dx,dy,src=best;im.paste(src.crop((x0+dx,y0+dy,x1+dx,y1+dy)),(x0,y0));return round(s,2),dx,dy
