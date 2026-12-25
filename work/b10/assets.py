# Build 10 art for 10:1 (t_), 4:1 (f_) and Teriyaki Patty (k_) from local captures (work/b10/cap). Safe to rerun:
# writes only outputs/source/en/{t,f,k}_*.png and work/b10/orig. Everything that looks the same comes from sausage (s_*).
from PIL import Image
C='work/b10/cap/';O='outputs/source/en/'
I=lambda n:Image.open(C+n+'.png').convert('RGB')
OUT=lambda n:Image.open(O+n+'.png').convert('RGB')
src=open('work/b9/assets.py',encoding='utf8').read()
exec(src[src.index('def patch('):src.index('# --- upper screens')]) # patch
exec(src[src.index('def fill('):src.index("L=(0,384,512,768)")]) # fill, span, keep, sprite
L=(0,384,512,768)
grill=OUT('s_shut').crop((0,0,512,384));utop=OUT('s_uhc').crop((0,0,512,384));opened=OUT('s_grill')
def frame(im,name,t=grill):im=im.copy();im.paste(t,(0,0));im.save(O+name+'.png');return im
def low(im,name):im.crop(L).save(O+name+'.png')
clear=(92,440,300,626);tray=(0,630,210,768)
for N,k,rows in(('ten','t_',4),('four','f_',3),('teri','k_',4)):
 film=lambda name,cap,ids:[low(I(N+cap+'%02d'%n),k+name+str(i)) for i,n in enumerate(ids)]
 frame(I(N+'_raw'),k+'raw')
 cook=I(N+'_cook15');cook.paste(grill,(0,0));cook.save(O+k+'c0.png')
 film('close','_close',range(1,12));film('cook','_cook',range(1,16));film('lay','_lay',(0,1,2,6,7,8,9,13))
 for i in range(rows-1):film('p%d'%i,'B_t%d'%i,(0,2,4,6,8));film('q%d'%i,'C_t%d'%i,(0,2,4,6,8))
 # single patties: cells by column (0 right, 1 left) and row from the back
 SPLIT=(196,201,206,212) if rows==4 else (194,201,208);Y=(462,502,540,578,626) if rows==4 else (450,522,566,626)
 cell=lambda c,r:(110,Y[r],SPLIT[r],Y[r+1]) if c else (SPLIT[r],Y[r],300,Y[r+1])
 pile1=I(N+'C_t0%02d'%8) # one stack in the tray, turner on the grill
 def state(c,r):
  b=patch(cook if not c else pile1,opened,clear)
  if c:b=patch(b,pile1,tray)
  for q in range(r):b=patch(b,cook,cell(c,q))
  if not c:
   for q in range(rows):b=patch(b,cook,cell(1,q))
  return b
 frame(state(1,rows),k+'d0')
 for c,h,cap in((0,'c','B_'),(1,'d','C_')):
  for i in range(rows-1):
   b=state(c,rows-2-i);s=I(N+cap+str(i+1))
   if rows==4:
    x0,x1=((206,276),(200,270),(196,264))[i] if not c else ((132,202),(128,198),(122,194))[i];y0,yb,y1=((537,572,577),(496,530,541),(450,490,503))[i];cut=((240,232,230),(148,160,154))[c][i]
   else:
    x0,x1=((200,284),(196,280))[i] if not c else ((120,202),(114,196))[i];y0,yb,y1=((500,556,561),(442,508,513))[i];cut=((236,232),(152,150))[c][i]
   frame(patch(b,s,(x0,y0,x1,yb),(cut,yb,x1,y1)),k+h+str(i+1))
  end=state(c,0)
  frame(end,k+h+str(rows));globals()['end'+h]=end
 two=patch(patch(cook,opened,clear),I(N+'_w1'),(0,630,210,700));frame(two,k+'e0')
 sprite(I(N+'_frz1'),OUT('s_frz'),L,k+'pat',(256,624))
 sprite(I(N+'C_load'),endd,(40,500,240,680),k+'load',(140,600));keep(k+'load')
 if N!='teri':
  # the shaker, the napkin below it and the path to follow
  a,b=I(N+'_sh0'),I(N+'_sh1');home=(232,612,320,740)
  nap=patch(cook,b,home);frame(nap,k+'n0')
  sprite(cook,nap,home,k+'shaker',(262,680));keep(k+'shaker')
  o=Image.new('RGBA',(512,768));q=o.load();c=I(N+'_sh2')
  for im in(a,b,c):
   z=im.load()
   for x in range(90,310):
    for y in range(440,612):
     if z[x,y][0]>=225 and z[x,y][2]<70 and z[x,y][0]-z[x,y][2]>170:q[x,y]=z[x,y]+(255,)
  bb=o.getbbox();o.crop(bb).save(O+k+'path.png');keep(k+'path');print(k+'path at',bb)
 J,J1,K=I(N+'_J'),I(N+'_J1'),I(N+'_K');gap=patch(K,J1,(0,384,330 if N=='teri' else 240,768))
 frame(gap,k+'uhc',utop);sprite(J,gap,(60,384,200,680),k+'box',(128,640));frame(K,k+'uhc2',utop);frame(I(N+'_fin01'),k+'end',utop)
 for a,b in((N+'_menu',k+'choice'),*((N+'_k%d'%i,k+'card%d'%i) for i in range(6))):
  im=I(a);muf=Image.open('work/b8/orig/'+('choice_muf' if a.endswith('menu') else 'mc4')+'.png').convert('RGB');im.paste(muf.crop((470,0,512,40)),(470,0));im.save('work/b10/orig/'+b+'.png')
