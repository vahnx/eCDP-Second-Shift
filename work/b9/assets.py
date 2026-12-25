# Build 09 sausage art from local reference captures (work/b9/cap). Safe to rerun:
# writes only outputs/source/en/s_*.png and work/b9/orig.
from PIL import Image
C='work/b9/cap/';O='outputs/source/en/'
I=lambda n:Image.open(C+n+'.png').convert('RGB')
Z=lambda *b:(b[0],b[1],b[2],b[3])
def patch(base,src,*boxes):
 base=base.copy()
 for b in boxes:base.paste(src.crop(b),b[:2])
 return base
# --- upper screens: no label, no player menu button in the corner
def top(n):
 t=I(n).crop((0,0,512,384));t.paste(max(t.crop((156,22,352,72)).getcolors(9999))[1],(156,22,352,72));t.paste(t.getpixel((500,60)),(476,4,512,36));return t
grill,bar,frz,utop=top('A_shut'),top('A_opened'),top('A_frz1'),top('C_J')
bar.paste(Image.open(O+'right.png').convert('RGB').crop((0,312,512,384)),(0,312)) # the wordless bar of the fries
def frame(im,name,t=grill):im=im.copy();im.paste(t,(0,0));im.save(O+name+'.png');return im
def low(im,name):im.crop((0,384,512,768)).save(O+name+'.png')
shut,opened,raw=I('A_shut'),I('A_opened'),I('A_raw')
frame(shut,'s_shut');frame(opened,'s_open',bar);frame(opened,'s_grill');frame(raw,'s_raw');shut2=frame(I('A_shut2'),'s_shut2')
f0=frame(I('s_c1'),'s_frz',frz)
cook=frame(I('B_cook15'),'s_c0')
# --- grill with fewer patties. The turner stacks each column from the front row to the back.
none=I('C_w1');pile1=I('C_t108')
clear=(92,460,300,640);tray=(0,630,210,768)
empty=patch(cook,opened,clear) # tray, nothing on the grill
SPLIT=(196,201,206,212);Y=(462,502,540,578,636)
def cell(c,r):return (120,Y[r],SPLIT[r],Y[r+1]) if c else (SPLIT[r],Y[r],300,Y[r+1])
def state(c,r,stack,*boxes):
 # column c being worked on: rows above r still single, stack at row r taken from a capture
 b=patch(cook if not c else pile1,opened,clear)
 if c:b=patch(b,pile1,tray)
 for q in range(r):b=patch(b,cook,cell(c,q))
 if not c:
  for q in range(4):b=patch(b,cook,cell(1,q))
 return patch(b,stack,*boxes)
bgs={}
bgs['1']=frame(state(1,4,cook,(0,0,1,1)),'s_d0')
for c,k,caps in((0,'c',('B_A','B_B','B_C')),(1,'d',('C_F','C_G','C_H'))):
 for i,n in enumerate(caps):
  # the stack, without the brush in front of its lower left corner
  r=2-i;x0,x1=((206,276),(200,270),(196,264))[i] if not c else ((132,202),(128,198),(122,194))[i];y0,yb,y1=((537,572,577),(496,530,541),(450,490,503))[i];cut=((240,232,230),(148,160,154))[c][i];s=I(n)
  bgs[k+str(i+1)]=frame(state(c,r,s,(x0,y0,x1,yb),(cut,yb,x1,y1)),'s_%s%d'%(k,i+1))
bgs['c4']=frame(state(0,0,cook,(0,0,1,1)),'s_c4')
two=patch(patch(cook,opened,clear),none,(0,630,210,700));bgs['e']=frame(two,'s_e0')
bgs['d4']=frame(patch(pile1,opened,clear),'s_d4')
# --- films, lower screen only
def film(name,cap,ids):
 for i,n in enumerate(ids):low(I(cap+'%02d'%n) if not isinstance(n,str) else I(n),'s_%s%d'%(name,i))
film('open','A_open',range(1,12));film('close','A_close',range(1,12));film('cook','B_cook',range(1,16));film('lay','B_lay',(0,1,2,6,7,8,9,13))
for i in range(3):film('p%d'%i,'B_t%d'%(i+1),(0,2,4,6,8));film('q%d'%i,'C_t%d'%(i+1),(0,2,4,6,8))
# --- loose parts
def fill(o,a):
 w,h=o.size;p=o.load();q=a.load();seen=set();st=[(x,y) for x in range(w) for y in(0,h-1)]+[(x,y) for y in range(h) for x in(0,w-1)]
 while st:
  x,y=st.pop()
  if (x,y) in seen or not(0<=x<w and 0<=y<h) or p[x,y][3]:continue
  seen.add((x,y));st+=[(x+1,y),(x-1,y),(x,y+1),(x,y-1)]
 for x in range(w):
  for y in range(h):
   if not p[x,y][3] and (x,y) not in seen:p[x,y]=q[x,y]+(255,)
def span(o):
 # Close holes that are open to one side, where the item and what lies behind it have the same colour.
 p=o.load()
 for y in range(o.height):
  xs=[x for x in range(o.width) if p[x,y][3]]
  for x in range(xs[0],xs[-1]) if xs else ():
   if not p[x,y][3]:p[x,y]=p[x-1,y]
def keep(name):
 # Drop stray pixels: keep only the largest connected piece.
 im=Image.open(O+name+'.png');p=im.load();seen={};best=[]
 for x in range(im.width):
  for y in range(im.height):
   if p[x,y][3] and (x,y) not in seen:
    st=[(x,y)];seen[x,y]=1;g=[]
    while st:
     a,b=st.pop();g.append((a,b))
     for q in((a+i,b+j) for i in(-1,0,1) for j in(-1,0,1)):
      if 0<=q[0]<im.width and 0<=q[1]<im.height and q not in seen and p[q][3]:seen[q]=1;st.append(q)
    if len(g)>len(best):best=g
 best=set(best)
 for x in range(im.width):
  for y in range(im.height):
   if (x,y) not in best:p[x,y]=(0,0,0,0)
 im.save(O+name+'.png')
def sprite(a,b,box,name,point=None,solid=True,tol=12,hull=False):
 a=(I(a) if isinstance(a,str) else a).crop(box);b=(I(b) if isinstance(b,str) else b).crop(box);o=Image.new('RGBA',a.size);pa,pb,po=a.load(),b.load(),o.load()
 for y in range(a.height):
  for x in range(a.width):
   if max(abs(i-j) for i,j in zip(pa[x,y],pb[x,y]))>tol:po[x,y]=pa[x,y]+(255,)
 if solid:fill(o,a)
 if hull:span(o)
 bb=o.getbbox();o=o.crop(bb);o.save(O+name+'.png');at=(box[0]+bb[0],box[1]+bb[1])
 print(name,'at',at,'size',o.size,'grab',(point[0]-at[0],point[1]-at[1]) if point else '')
L=(0,384,512,768)
sprite('A_frz1',f0,L,'s_pat',(256,624))
sprite('A_clean02',shut2,L,'s_hand0');sprite('A_clean05',shut2,L,'s_hand1');sprite('A_clean08',shut2,L,'s_hand2')
sprite('B_tr1',shut2,L,'s_tray0',(300,500),hull=True);sprite('s_i_1',shut2,L,'s_tray1',(200,544),hull=True);sprite('C_tr2',shut2,L,'s_tray2',(150,640),hull=True)
sprite('B_9',cook,(80,570,150,668),'s_brush',tol=16);keep('s_brush')
sprite('B_9',cook,(276,576,350,626),'s_turner',(320,604),tol=5,hull=True)
sprite('C_F',bgs['d1'],(98,576,206,634),'s_tools',(182,662),tol=3)
sprite('C_u3',bgs['d4'],(60,530,190,650),'s_load',(140,600));keep('s_load')
sprite('B_E',pile1,(0,660,60,696),'s_rest1')
sprite('C_I',two,(30,660,200,768),'s_rest2',(110,730))
sprite('C_w0',two,(120,620,250,768),'s_wash',(180,720),tol=5)
right,left=I('C_J1'),I('C_K');gap=patch(left,right,(0,384,240,768));frame(gap,'s_uhc',utop)
sprite('C_J',gap,(60,384,190,660),'s_box',(128,640));frame(left,'s_uhc2',utop);frame(I('C_fin01'),'s_end',utop)
import os
for a,b in(('A_menu','choice_sau'),*(('A_c%d'%i,'sc%d'%i) for i in range(6))):
 im=I(a);muf=Image.open('work/b8/orig/'+('choice_muf' if a=='A_menu' else 'mc4')+'.png').convert('RGB');im.paste(muf.crop((470,0,512,40)),(470,0));im.save('work/b9/orig/'+b+'.png')
