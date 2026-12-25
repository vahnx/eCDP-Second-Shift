# Our own reader for the DS picture files of the supplied game. Local use only: python work/b17/nds.py <rom> list [text]
# Formats: NitroFS, LZ10/LZ11, NCLR (palette), NCGR (tiles), NCER (cells), NANR (animations), NSCR (screens).
import struct,sys
from PIL import Image
u16=lambda d,o:struct.unpack_from('<H',d,o)[0]
u32=lambda d,o:struct.unpack_from('<I',d,o)[0]
s16=lambda d,o:struct.unpack_from('<h',d,o)[0]
def unlz(d):
 if len(d)<4 or d[0] not in(0x10,0x11):return d
 n=d[1]|d[2]<<8|d[3]<<16;o=4;r=bytearray()
 try:
  while len(r)<n:
   f=d[o];o+=1
   for b in range(8):
    if len(r)>=n:break
    if f&(0x80>>b):
     a=d[o];
     if d[0]==0x10:L=(a>>4)+3;D=((a&15)<<8|d[o+1])+1;o+=2
     elif a>>4==0:L=((a&15)<<4|d[o+1]>>4)+17;D=((d[o+1]&15)<<8|d[o+2])+1;o+=3
     elif a>>4==1:L=((a&15)<<12|d[o+1]<<4|d[o+2]>>4)+273;D=((d[o+2]&15)<<8|d[o+3])+1;o+=4
     else:L=(a>>4)+1;D=((a&15)<<8|d[o+1])+1;o+=2
     if D>len(r):return d
     for _ in range(L):r.append(r[-D])
    else:r.append(d[o]);o+=1
 except IndexError:return d
 return bytes(r)
class Rom:
 def __init__(s,p):
  s.d=d=open(p,'rb').read();fnt=u32(d,0x40);fat=u32(d,0x48);s.files={}
  def walk(i,path):
   e=fnt+(i&0xfff)*8;o=fnt+u32(d,e);f=u16(d,e+4)
   while d[o]:
    n=d[o]&127;name=d[o+1:o+1+n].decode('sjis');sub=d[o]&128;o+=1+n
    if sub:walk(u16(d,o),path+name+'/');o+=2
    else:s.files[path+name]=(u32(d,fat+f*8),u32(d,fat+f*8+4));f+=1
  walk(0xf000,'')
 def read(s,n):a,b=s.files[n];return unlz(s.d[a:b])
def sections(d):
 o=u16(d,12);r={}
 for _ in range(u16(d,14)):r[d[o:o+4]]=o+8;o+=u32(d,o+4)
 return r
def palette(d):
 o=sections(d)[b'TTLP'];n=u32(d,o+8);p=o+u32(d,o+12)
 n=min(n,(len(d)-p))
 return [tuple(((c>>k&31)*255+15)//31 for k in(0,5,10)) for c in(u16(d,p+i) for i in range(0,n,2))]
class Tiles:
 def __init__(s,d):
  o=sections(d)[b'RAHC'];s.h,s.w=u16(d,o),u16(d,o+2);s.bpp=4 if u32(d,o+4)==3 else 8
  s.map=u32(d,o+8);s.linear=u32(d,o+12)&1;n=u32(d,o+16);p=o+u32(d,o+20);s.d=d[p:p+n]
  s.shift={0x10:5,0x100010:6,0x200010:7,0x300010:8}.get(s.map,5)
 def px(s,t,x,y):
  if s.bpp==4:
   i=t*32+y*4+x//2
   return (s.d[i]>>(4*(x&1)))&15 if i<len(s.d) else 0
  i=t*64+y*8+x
  return s.d[i] if i<len(s.d) else 0
SIZES=[[(8,8),(16,16),(32,32),(64,64)],[(16,8),(32,8),(32,16),(64,32)],[(8,16),(8,32),(16,32),(32,64)]]
class Cells:
 def __init__(s,d):
  o=sections(d)[b'KBEC'];n=u16(d,o);ext=u16(d,o+2);t=o+u32(d,o+4);sz=16 if ext else 8;b=t+n*sz;s.cells=[]
  s.map=u32(d,o+8)
  for i in range(n):
   e=t+i*sz;c=u16(d,e);q=b+u32(d,e+4);s.cells.append([(u16(d,q+k*6),u16(d,q+k*6+2),u16(d,q+k*6+4)) for k in range(c)])
def anims(d):
 # [[(cell,frames)]] for each animation
 o=sections(d)[b'KNBA'];n=u16(d,o);seq=o+u32(d,o+4);fr=o+u32(d,o+8);dat=o+u32(d,o+12);r=[]
 for i in range(n):
  e=seq+i*16;c=u32(d,e)&0xffff;q=fr+u32(d,e+12);a=[]
  for k in range(c):
   p=dat+u32(d,q+k*8);a.append((u16(d,p),u16(d,q+k*8+4)))
  r.append(a)
 return r
def cell(cells,i,tiles,pal,box=None):
 # Picture of one cell and where its corner lies from the cell's origin
 parts=[];
 for a,b,c in cells.cells[i]:
  y=a&255;y-=256*(y>127);x=b&511;x-=512*(x>255);w,h=SIZES[a>>14][b>>14];parts.append((x,y,w,h,bool(b&0x1000),bool(b&0x2000),c&1023,c>>12,a>>13&1))
 if not parts:return None,(0,0)
 x0=min(p[0] for p in parts);y0=min(p[1] for p in parts);x1=max(p[0]+p[2] for p in parts);y1=max(p[1]+p[3] for p in parts)
 im=Image.new('RGBA',(x1-x0,y1-y0));z=im.load();sh={0:5,1:6,2:7,3:8}.get(cells.map,tiles.shift)
 for x,y,w,h,fx,fy,t,p,big in reversed(parts):
  t0=t<<sh>>(6 if tiles.bpp==8 else 5)
  for j in range(h):
   for k in range(w):
    u=w-1-k if fx else k;v=h-1-j if fy else j
    if tiles.linear:
     q=(t0*64)+v*w+u;c=0
     if tiles.bpp==4:c=(tiles.d[q//2]>>(4*(q&1)))&15 if q//2<len(tiles.d) else 0
     elif q<len(tiles.d):c=tiles.d[q]
    else:c=tiles.px(t0+(v//8)*(w//8)+u//8,u&7,v&7)
    if c:
     g=c if tiles.bpp==8 else p*16+c
     if g<len(pal):z[x-x0+k,y-y0+j]=pal[g]+(255,)
 return im,(x0,y0)
def screen(d,tiles,pal,clear=True):
 o=sections(d)[b'NRCS'];w,h=u16(d,o),u16(d,o+2);im=Image.new('RGBA',(w,h));z=im.load();q=o+12
 for i in range(w*h//64):
  e=u16(d,q+i*2);t=e&1023;p=e>>12
  for y in range(8):
   for x in range(8):
    c=tiles.px(t,7-x if e&1024 else x,7-y if e&2048 else y)
    if c or not clear:
     g=c if tiles.bpp==8 else p*16+c
     if g<len(pal):z[i%(w//8)*8+x,i//(w//8)*8+y]=pal[g]+(255,)
 return im
if __name__=='__main__':
 r=Rom(sys.argv[1])
 for n in sorted(r.files):
  if len(sys.argv)<4 or sys.argv[3] in n:print(n,r.files[n][1]-r.files[n][0])
