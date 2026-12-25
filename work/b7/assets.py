# Build 07 Lot & Lobby art from local reference captures in work/b3. Safe to rerun: writes only outputs/source/en/l_*.png and work/b7/orig.
from PIL import Image,ImageChops
from collections import Counter
S='work/b3/';O='outputs/source/en/'
I=lambda n:Image.open(S+n+'.png').convert('RGB')
low=lambda n:I(n).crop((0,384,512,768))
mode=lambda im:Counter(im.get_flattened_data()).most_common(1)[0][0]
def rows(im,box,x):
 for y in range(box[1],box[3]):im.paste(im.getpixel((x,y)),(box[0],y,box[2],y+1))
def tile(im,box,x0,n):
 s=im.crop((x0,box[1],x0+n,box[3]))
 for x in range(box[0],box[2]):im.paste(s.crop(((x-x0)%n,0,(x-x0)%n+1,s.height)),(x,box[1]))
def fill(o,a):
 # areas closed in by the outline belong to the item even where they match the background
 w,h=o.size;p=o.load();q=a.load();seen=set();st=[(x,y) for x in range(w) for y in(0,h-1)]+[(x,y) for y in range(h) for x in(0,w-1)]
 while st:
  x,y=st.pop()
  if (x,y) in seen or not(0<=x<w and 0<=y<h) or p[x,y][3]:continue
  seen.add((x,y));st+=[(x+1,y),(x-1,y),(x,y+1),(x,y-1)]
 for x in range(w):
  for y in range(h):
   if not p[x,y][3] and (x,y) not in seen:p[x,y]=q[x,y]+(255,)
def sprite(a,b,box,name,solid=True,clean=None):
 a=a.crop(box);b=b.crop(box);o=Image.new('RGBA',a.size);pa,pb,po=a.load(),b.load(),o.load()
 for y in range(a.height):
  for x in range(a.width):
   if max(abs(i-j) for i,j in zip(pa[x,y],pb[x,y]))>8:po[x,y]=pa[x,y]+(255,)
 if solid:fill(o,a)
 bb=o.getbbox();o=o.crop(bb);at=(box[0]+bb[0],box[1]+bb[1])
 if clean:o.paste(clean[1],tuple(clean[0][i]-at[i%2] for i in range(4)))
 o.save(O+name+'.png');print(name,'at',at,'size',o.size);return o
# scenes without buttons or bubbles
B={'soc':(380,232,512,384),'wc':(14,16,94,96),'out':(420,16,502,96)}
C={}
for n,base,fx in(('lobby','y_lobby',{'wc':'o_lot1_front','out':'o_lot1_front','soc':'o_lot1_sign'}),('wc','y_wc',{'out':'o_lotwc_sign','soc':'o_lotwc_mirror'}),('out','y_out',{'out':'o_lotout_lot','soc':'o_lotout_glass'})):
 im=low(base)
 for b,v in fx.items():im.paste(low(v).crop(B[b]),B[b][:2])
 im.save(O+'l_'+n+'.png');C[n]=im
W=(251,251,251)
sprite(low('y_lobby'),C['lobby'],B['wc'],'l_bwc',clean=((26,68,82,86),W))
sprite(low('y_lobby'),C['lobby'],B['out'],'l_bout',clean=((434,66,490,86),W))
sprite(low('y_wc'),C['wc'],B['out'],'l_bin',clean=((434,66,490,86),W))
sprite(low('y_out'),C['out'],B['soc'],'l_soc')
sprite(low('o_lot1_sign'),C['lobby'],(30,0,410,112),'l_say0',clean=((60,22,382,64),W))
sprite(low('o_lot1_chair'),C['lobby'],(60,10,440,126),'l_say1',clean=((92,36,412,78),W))
sprite(low('ring4'),C['lobby'],(180,20,372,200),'l_ring',False)
# upper screens: short and tall speech bubble
for n,src,box in(('l_top0','y_lobby',(280,84,490,220)),('l_top1','o_lot1_table1',(280,76,490,262))):
 im=I(src).crop((0,0,512,384));im.paste(mode(im.crop(box)),box);tile(im,(100,332,420,370),8,48);im.save(O+n+'.png')
# guide pages
def book(im,x,dither):
 # The checker only changes from left to right, so lift clean rows from beside the book.
 bg=mode(im.crop((x+20,560,x+180,592)))
 for y in range(410,486):
  im.paste(bg,(x+4,y,x+196,y+1));im.paste(im.crop((dither[0],y+80,dither[1],y+81)),(dither[0],y))
def page(src,name,text,x,head=None,num=328):
 im=I(src);tile(im,(130,18,384,62),80,48)
 if name=='l_tip':rows(im,(420,74,484,98),416)
 if head:rows(im,head,504 if False else 480)
 for t in text:rows(im,t,x)
 if name=='l_tip':im.paste((251,195,235),(340,338,472,362))
 else:rows(im,(num,338,470,362),num-4)
 book(im,32,(190,230));book(im,276,(280,322))
 im.paste(I('v_08').crop((420,640,512,768)),(420,640)) # greyed Advice button
 im.paste(W,(10,734,66,760));im.save(O+name+'.png');return im
p=page('v_02','l_page',[(36,132,470,336)],472,(30,94,478,126))
page('v_03','l_pagepic',[(36,132,278,336)],280,(30,94,478,126))
page('y_4b','l_tip',[(36,92,470,336)],472)
q=I('v_04');q.crop((0,0,76,76)).save(O+'l_mark.png')
q.crop((410,660,512,768)).save(O+'l_advice.png')
g=I('v_01');book(g,32,(190,230));g.crop((28,398,240,608)).save(O+'l_noprev.png')
g=I('v_08');book(g,276,(280,322));g.crop((272,398,484,608)).save(O+'l_nonext.png')
for a,b in(('l_sel','choice_lot'),('l_p0','lc0'),('l_p1','lc1'),('l_a1','lc2')):I(a).save('work/b7/orig/'+b+'.png')
