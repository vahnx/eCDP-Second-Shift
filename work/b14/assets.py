# Build 14 art from local captures (work/b14/cap): v_*.png for Front Counter and Drive-Thru, shared by service.gd.
# Every scene has one base picture (v_<scene>); a moment is only the rectangle that differs from it, and its corner goes
# into outputs/source/service_art.gd. Safe to rerun. Cards get their words in translate_cards.py.
import json,glob
from collections import Counter
from PIL import Image,ImageChops
C='work/b14/cap/';O='outputs/source/en/'
files={n:sorted((int(p[-10:-4]),p) for p in glob.glob(C+'f_%s_*.png'%n)) for n in('fc','dt','fb')}
def log(n,parts):
 r=[]
 for p in parts:r+=json.load(open('work/b14/'+p+'.log'))
 return [(f,json.loads(k)) for f,_,k in r]
LOG={'fc':log('fc',['fc_film1','fc_film2']),'fb':log('fb',['fb1','fb2','fb3'])}
def pic(n,f):return Image.open(min(files[n],key=lambda e:abs(e[0]-f))[1]).convert('RGB')
def begin(n,ev):return next(f for f,k in LOG[n] if k[4]==ev)
def low(im):return im.crop((0,384,512,768))
place={}
def moment(name,im,base):
 b=ImageChops.difference(im,base).getbbox()
 if not b:raise SystemExit('same as base: '+name)
 im.crop(b).save(O+'v_'+name+'.png');place[name]=[b[0],b[1]+384]
def scene(name,im):im.save(O+'v_'+name+'.png');return im
# counter, once for each customer: a the woman, b the man
SHOTS={'money0':(2,1330),'money1':(3,1470),'money2':(3,1522),'money3':(3,1544),'slip0':(3,1590),'slip1':(3,1640),'slip2':(3,1695),
 'bill0':(4,1728),'bill1':(4,1742),'cup0':(7,3030),'cup1':(7,3110),'box0':(10,3560),'box1':(10,3650),'fry0':(13,4070),'fry1':(13,4165),'lift0':(15,4319),'lift1':(15,4326),'lift2':(15,4350)}
def counter(n,tag):
 first=next(f for f,k in LOG[n] if k[1]==0 and k[0]==0 and k[4]==0 and f>100)
 base=scene('counter_'+tag,low(pic(n,first+60)))
 for k,(ev,f) in SHOTS.items():moment(k+'_'+tag,low(pic(n,begin(n,ev)+f-begin('fc',ev))),base)
def station(name,n,base,shots):
 b=scene(name,low(pic(n,base)))
 for k,f in shots.items():moment(k,low(pic(n,f)),b)
# --- upper screens
def mend(im,box,ink,step=4):
 # Take lettering off a dithered background: each inked pixel gets the nearest clean one a few dither steps away.
 p=im.load();bad={(x,y) for x in range(box[0],box[2]) for y in range(box[1],box[3]) if ink(p[x,y])}
 near=sorted(((i*step,j*step) for i in range(-24,25) for j in range(-1,2) if i or j),key=lambda d:abs(d[0])+abs(d[1])*3)
 new={}
 for x,y in bad:
  for i,j in near:
   if box[0]<=x+i<box[2] and box[1]<=y+j<box[3] and (x+i,y+j) not in bad:new[x,y]=p[x+i,y+j];break
 for q,c in new.items():p[q]=c
def upper(im,panel=False):
 # Without the player's menu button and without the running time.
 t=im.crop((0,0,512,384))
 if panel:
  t.paste(t.crop((436,0,476,14)),(472,0));t.paste((215,215,215),(472,14,500,40));t.paste(t.crop((496,40,512,64)),(496,16))
  mend(t,(150,328,400,362),lambda c:max(c)>75,8)
 else:t.paste(t.crop((436,0,476,40)),(472,0));mend(t,(150,338,400,372),lambda c:max(c)>75,8)
 return t
def talk(im):
 t=upper(im);magenta=lambda c:min(c)>200 or c[0]>c[1]+30
 mend(t,(8,130,100,158),magenta);mend(t,(414,130,506,158),magenta);return t
def white(im,box):
 p=im.load()
 for x in range(box[0],box[2]):
  for y in range(box[1],box[3]):
   if max(p[x,y])<254:p[x,y]=(255,255,255)
def bubble(name,im,calm,inside):
 # The balloon alone: every pixel that differs from the calm screen, so either customer can stand behind it.
 d=ImageChops.difference(im.crop((0,0,512,150)),calm.crop((0,0,512,150)));b=d.getbbox();print(name,b)
 white(im,inside);r=im.crop((0,0,512,150)).convert('RGBA');r.putalpha(Image.merge('RGB',[c.point(lambda v:255 if v else 0) for c in d.split()]).convert('L').point(lambda v:255 if v else 0))
 r.paste((255,255,255,255),inside);r.crop(b).save(O+'v_'+name+'.png');place[name]=[b[0],b[1]]
def face(name,im,calm):
 b=ImageChops.difference(im.crop((0,0,512,330)),calm.crop((0,0,512,330))).getbbox();print(name,b)
 im.crop(b).save(O+'v_'+name+'.png');place[name]=[b[0],b[1]]
def cards():
 g=json.load(open('work/b14/cards.json'));mask=None;out={}
 bases={'fc':low(pic('fc',371))}
 for i in range(11):
  n,a,b,s=[v for v in g[str(i)] if v[0]=='fc'][0] if any(v[0]=='fc' for v in g[str(i)]) else g[str(i)][0]
  im=Image.open([p for f,p in files[n] if a<=f<b][-1]).convert('RGB');x=(42,127,212)[s]*2;box=(x-66,628,x+66,764);out[i]=im.crop(box)
  if n=='fc' and a<1200:
   d=ImageChops.difference(im.crop(box),pic('fc',371).crop(box)).convert('L').point(lambda v:255 if v else 0);mask=d if mask is None else ImageChops.lighter(mask,d)
 b=mask.getbbox();print('card',b);place['card']=[b[0]-66,628+b[1]]
 for i,im in out.items():
  r=im.convert('RGBA');r.putalpha(mask);r.crop(b).save('work/b14/orig/v_card%d.png'%i)
if __name__=='__main__':
 import os;os.makedirs('work/b14/orig',exist_ok=True)
 counter('fc','a');counter('fb','b')
 station('post','dt',300,{})
 station('drinks','fc',2179,dict(d1=2188,d2=2248,d3=2308,d4=2352,d5=2395,d6=2434,d7=2454,d8=2469,d9=2476,d10=2532,d11=2805,d12=2835,d13=2902))
 station('boxes','fc',3289,dict(b1=3302,b2=3315,b3=3322,b4=3328,b5=3334,b6=3408))
 b=Image.open(O+'v_boxes.png').convert('RGB')
 for k,f in dict(g0=2237,g1=2245,g2=2253,g3=2261,g5=2352,g6=2399,g7=2449).items():moment(k,low(pic('dt',f)),b)
 station('frying','fc',3919,dict(f0=3848,f2=3948))
 b=Image.open(O+'v_frying.png').convert('RGB')
 for k,f in dict(h0=2701,h1=2749,h2=2785,h3=2810,h4=2915,h5=2966).items():moment(k,low(pic('dt',f)),b)
 station('window','dt',4410,dict(w0=3067,w1=3133,w2=3181,w3=3498,w4=3714,w5=3770,w7=4342))
 calm=talk(pic('fc',159));calm.save(O+'v_talk.png')
 face('man',talk(pic('fb',next(f for f,k in LOG['fb'] if k[0]==1)+40)),calm);face('driver',talk(pic('dt',160)),calm)
 bubble('left',talk(pic('fc',371)),calm,(30,22,326,92));r=Image.open(O+'v_left.png').transpose(Image.Transpose.FLIP_LEFT_RIGHT);r.save(O+'v_right.png');place['right']=[158,0]
 t=upper(pic('fc',2273),True);white(t,(18,30,250,76));p=t.load()
 for box,c in(((326,18,470,76),(215,215,215)),((290,230,496,262),(255,255,255))):t.paste(c,box)
 t.save(O+'v_order.png')
 u=upper(pic('dt',1258),True);d=u.crop((278,14,320,78));d.save(O+'v_three.png');place['three']=[278,14]
 cards()
 open('outputs/source/service_art.gd','w',encoding='utf8',newline='').write('extends RefCounted\n# Written by work/b14/assets.py: where each picture v_<name>.png belongs on the screen.\nconst at = {\n'+''.join('\t"%s":Vector2(%d,%d),\n'%(k,v[0],v[1]) for k,v in place.items() if len(v)==2)+'}\n')
 print(len(place))
