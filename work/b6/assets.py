# Build 06 egg art from local reference captures (work/b3/G_*, J_*, e_*). Safe to rerun: writes only outputs/source/en/e_*.png and work/b6/orig.
from PIL import Image
S='work/b3/';O='outputs/source/en/'
I=lambda n:Image.open(S+n+'.png').convert('RGB')
info={}
def fill(o,a):
 # transparent areas fully inside the outline are white parts of the item, not background
 w,h=o.size;p=o.load();q=a.load();seen=set();st=[(x,y) for x in range(w) for y in(0,h-1)]+[(x,y) for y in range(h) for x in(0,w-1)]
 while st:
  x,y=st.pop()
  if (x,y) in seen or not(0<=x<w and 0<=y<h) or p[x,y][3]:continue
  seen.add((x,y));st+=[(x+1,y),(x-1,y),(x,y+1),(x,y-1)]
 for x in range(w):
  for y in range(h):
   if not p[x,y][3] and (x,y) not in seen:p[x,y]=q[x,y]+(255,)
SOLID=('e_egg','e_crack0','e_oil','e_steam0','e_steam1','e_steam2')
def sprite(a,b,box,name,point=None,tol=12,drop=()):
 a=(I(a) if isinstance(a,str) else a).crop(box);b=(I(b) if isinstance(b,str) else b).crop(box);o=Image.new('RGBA',a.size);pa,pb,po=a.load(),b.load(),o.load()
 for y in range(a.height):
  for x in range(a.width):
   if max(abs(i-j) for i,j in zip(pa[x,y],pb[x,y]))>tol:po[x,y]=pa[x,y]+(255,)
 for d in drop:o.paste((0,0,0,0),(d[0]-box[0],d[1]-box[1],d[2]-box[0],d[3]-box[1]))
 if name in SOLID:fill(o,a)
 bb=o.getbbox();o=o.crop(bb);o.save(O+name+'.png');at=(box[0]+bb[0],box[1]+bb[1])
 print(name,'at',at,'size',o.size,'grab',(point[0]-at[0],point[1]-at[1]) if point else '');return o,at
def patch(base,src,box):base=base.copy();base.paste((I(src) if isinstance(src,str) else src).crop(box),box[:2]);return base
topE=I('G_closed').crop((0,0,512,384));topC=I('J_placed').crop((0,0,512,384))
def frame(im,name,top=topE):
 im=(I(im) if isinstance(im,str) else im).copy();im.paste(top,(0,0));im.paste(max(im.crop((156,22,352,72)).getcolors(9999))[1],(156,22,352,72));im.save(O+name+'.png');return im
frame('G_closed','e_closed');op=frame('G_oiled','e_open')
frame('G_e1','e_1');frame('G_e2','e_2');e3=frame('G_wiped','e_3');done=I('G_alldone')
R=(280,470,346,530);M=(216,470,280,530)
frame(patch(e3,done,R),'e_4');frame(patch(patch(e3,done,R),done,M),'e_5');frame(done,'e_6')
frame('G_shut','e_shut');frame('G_timer','e_timer');frame('G_steam01','e_tray');frame('G_steam00','e_flash');stop=frame('J_stopC','e_stop')
frame('J_open','e_cooked');rings=frame('J_rings','e_rings');UL=(0,384,136,490)
g={}
for n in('carryR','trayR','carryM','trayM','carryL'):g[n]=patch(I('J_'+n),rings,UL)
frame(g['carryR'],'e_p1');frame(g['trayR'],'e_p2');frame(g['carryM'],'e_p3');frame(g['trayM'],'e_p4');frame(g['carryL'],'e_p5')
egg,at=sprite(g['trayM'],g['trayR'],(180,650,440,720),'e_plated')
last=g['carryL'].copy();last.paste(egg,(at[0]-64,at[1]),egg);frame(last,'e_p6')
cab=frame('J_placed','e_cab',topC);frame('J_l1','e_end',topC)
# empty places for lifted tools
J0=I('G_jug');J0.paste((251,251,251),(426,452,512,472)) # the lifted jug hangs just above its own place
for n,src,box in(('e_no_oil','G_oil_up',(424,520,482,650)),('e_no_scraper','G_scr',(0,600,150,706)),('e_no_jug',J0,(426,452,512,556)),('e_no_turner','J_turner',(0,554,136,634))):(I(src) if isinstance(src,str) else src).crop(box).save(O+n+'.png')
no_oil=patch(I('G_open'),'G_oil_up',(424,520,482,650));no_scr=patch(I('G_wiped'),'G_scr',(0,600,150,706));no_jug=patch(I('G_shut'),J0,(426,452,512,556));no_turn=patch(I('J_rings'),'J_turner',(0,554,136,634))
sprite('G_oil_up',no_oil,(0,384,130,500),'e_oil',(60,440))
sprite('G_spray02',no_oil,(330,384,512,518),'e_oil2');sprite('G_spray01','G_spray02',(260,400,400,504),'e_mist')
sprite('G_egg',I('G_e1'),(280,650,370,722),'e_egg',(320,690))
sprite('G_crack00','G_oiled',(200,384,300,440),'e_crack0');sprite('G_crack03','G_oiled',(190,384,300,510),'e_crack1');sprite('G_crack05','G_oiled',(200,384,300,510),'e_crack2')
for i,n in enumerate(('G_wipe01','G_wipe02','G_wipe06')):sprite(n,'G_wiped',(190,384,320,560),'e_hand%d'%i)
sprite('G_scr',no_scr,(370,560,460,740),'e_scraper',(420,600))
for i,n in enumerate(('G_prompt','G_turn4','G_turn6','G_turned00','G_turned01','G_turned02','G_turned03')):sprite(n,no_scr,(256,384,400,530),'e_turn%d'%i,(312,430))
sprite('G_jug',no_jug,(380,384,512,470),'e_jug',(440,430))
sprite('G_pour03',no_jug,(200,384,360,520),'e_pour0');sprite('G_pour04',no_jug,(200,384,360,520),'e_pour1')
for i,n in enumerate(('G_steam03','G_steam04','G_steam05')):sprite(n,'G_steam01',(130,384,400,560),'e_steam%d'%i)
sprite('J_turner',no_turn,(0,384,136,490),'e_turner',(60,440))
sprite('J_pickR',patch(g['carryR'],'J_turner',(0,554,136,634)),(250,384,400,600),'e_lift',(312,545))
sprite('J_cab',cab,(180,384,330,768),'e_box')
for n in('sel','p0','p1','p2','p3','p5'):I('e_'+n).save('work/b6/orig/'+{'sel':'choice_egg','p0':'ec0','p1':'ec1','p2':'ec2','p3':'ec3','p5':'ec4'}[n]+'.png')
