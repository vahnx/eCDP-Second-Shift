import sys;sys.path[:0]=['work/b20'];import os
from pack import *
import random
def cell2d(s,i,_=0):
 o=Image.new('RGBA',(512,256));z=o.load();px=s.t.px
 for a,b,c in reversed(s.c.cells[i]):
  y=(a&255)-256*((a&255)>127);x=(b&511)-512*((b&511)>255);w,h=nds.SIZES[a>>14][b>>14];t=c&1023;p=c>>12
  for v in range(h):
   for u in range(w):
    k=px(t//32*16+t%32//2+v//8*16+u//8,u&7,v&7)
    if k:z[x+u+256,y+v+128]=s.p[k]+(255,)
 bb=o.getbbox() or (256,128,257,129);return o.crop(bb),(bb[0]-256,bb[1]-128)
def S(n,pal=None):
 p='data/minidata/Cell/'+n;return Set(p+'.NCER',p+'.NCGR','data/minidata/Cell/'+(pal or n)+'.NCLR',p+'.NANR')
_c={}
def cap(f,low):
 if (f,low) not in _c:_c[f,low]=Image.open('work/b20/ref/%s.png'%f).convert('RGB').crop((0,384*low,512,384*low+384)).resize((256,192),0).load()
 return _c[f,low]
def find(im,at,f,low,n=1,pts=60):
 a=cap(f,low);z=im.load();P=[(x,y,z[x,y]) for y in range(im.height) for x in range(im.width) if z[x,y][3]];random.seed(1);P=random.sample(P,min(pts,len(P)));best=[]
 for y in range(-8,192-im.height//2):
  for x in range(-8,256-im.width//2):
   t=c=0;lim=best[0][0]*len(P) if len(best)>=n else 9e9
   for u,v,k in P:
    if 0<=x+u<256 and 0<=y+v<192:
     q=a[x+u,y+v];t+=abs(q[0]-k[0])+abs(q[1]-k[1])+abs(q[2]-k[2]);c+=1
     if t>lim:break
   else:
    if c>len(P)*.7:best=sorted(best+[(t/c,x-at[0],y-at[1])],key=lambda e:e[0])[:n]
 return [(round(e),x,y) for e,x,y in best]
