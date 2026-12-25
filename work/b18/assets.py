# Build 18 art: Self Check, straight from the supplied game's own picture files. Safe to rerun:  python work/b18/assets.py
# Writes en/x_sheet.png, en/x_card.png, START! and FINISH! as pictures of their own, and outputs/source/check_art.gd.
import sys,json;sys.path[:0]=['work/b17','work/b4']
from rom import rom;import nds
from PIL import Image
r=rom();O='outputs/source/';rd=lambda n:r.read('data/'+n)
class Set:
 def __init__(s,n):s.c=nds.Cells(rd(n+'_001.NCER'));s.t=nds.Tiles(rd(n+'_000.NCGR'));s.p=nds.palette(rd(n+'_000.NCLR'));s.a=nds.anims(rd(n+'_001.NANR'))
 def pic(s,i):return nds.cell(s.c,i,s.t,s.p)
T=Set('sec_01');B=Set('sec_02');X=Set('tit_03');P={}
def add(name,st,anim,fix=None):
 P[name]=[]
 for cell,n in st.a[anim]:
  im,at=st.pic(cell)
  if im and fix:fix(im)
  P[name].append((im,at,n))
def kana(im):
 z=im.load()
 for y in range(12):
  for x in range(im.width):z[x,y]=(0,0,0,0)
add('title',T,2,kana)
for i in range(12):add('icon%d'%i,T,15+i)
for i in range(5):add('star%d'%i,T,47+i)
for i in range(1,9):add('gone%d'%i,T,26+i)
for n,a in(('back',0),('back_on',1),('knob',4),('knob_on',5),('right',6),('wrong',7),('row',9),('row_on',10),('bar',12),('bar_top',13),('bar_end',14),('pen',15),('frame',16),('n1',17),('n2',18),('n3',19),('up_on',26),('down_on',27)):add(n,B,a)
add('t_frame',X,12);add('t_pen',X,0)
t=nds.Tiles(r.read('sec/sec_gp0807.NCGR'));im,at=nds.cell(T.c,0,t,nds.palette(r.read('sec/sec_gp0807.NCLR')));P['uhc']=[(im,at,1)]
flat=sorted(((n,k,im) for n,f in P.items() for k,(im,at,d) in enumerate(f) if im),key=lambda e:-e[2].height)
W=1024;sheet=Image.new('RGBA',(W,2048));x=y=h=0;pos={};seen={}
for n,k,im in flat:
 key=(im.size,im.tobytes())
 if key in seen:pos[n,k]=seen[key];continue
 big=im.resize((im.width*2,im.height*2),0)
 if x+big.width>W:x=0;y+=h+2;h=0
 sheet.paste(big,(x,y));pos[n,k]=seen[key]=(x,y,big.width,big.height);x+=big.width+2;h=max(h,big.height)
sheet.crop((0,0,W,y+h)).save(O+'en/x_sheet.png',optimize=True)
with open(O+'check_art.gd','w',newline='\n') as f:
 f.write('# Made by work/b18/assets.py. Name: frames of [place on x_sheet.png, corner from the origin, length in 1/60 s].\nconst SHEET = {\n')
 for n,fr in P.items():f.write('\t"%s": [%s],\n'%(n,', '.join('[Rect2(%d,%d,%d,%d),Vector2(%d,%d),%d]'%(pos.get((n,k),(0,0,0,0))+(at[0]*2,at[1]*2,d)) for k,(im,at,d) in enumerate(fr))))
 f.write('}\n')
card=nds.screen(rd('soc_00_002.NSCR'),nds.Tiles(rd('soc_00_000.NCGR')),nds.palette(rd('soc_00_000.NCLR'))).crop((0,0,256,192)).convert('RGB').resize((512,384),0)
card.save(O+'en/x_card.png',optimize=True)
nds.screen(rd('soc_00_009.NSCR'),nds.Tiles(rd('soc_00_001.NCGR')),nds.palette(rd('soc_00_003.NCLR'))).crop((0,0,256,192)).convert('RGB').resize((512,384),0).save(O+'en/x_floor.png',optimize=True)
# START! and FINISH! with their origin at (150, 72) of a 300 x 80 picture
for n,a in(('start_word',2),('stop_word',3)):
 im,at=B.pic(B.a[a][0][0]);o=Image.new('RGBA',(300,80));big=im.resize((im.width*2,im.height*2),0);print(n,at,im.getbbox())
 o.paste(big,(150+at[0]*2,72+at[1]*2));o.save(O+'en/%s.png'%n,optimize=True)
import translate as t4,words
for i,l in enumerate(words.L):
 if l!='en':
  for n,w in(('start_word','start'),('stop_word','finish')):t4.dots((300,80),words.W[w][i],(10,8,290,72),58).save(O+l+'/%s.png'%n,optimize=True)
f=O+'blank/art.dat';art=json.load(open(f,encoding='utf8'))
for n,w in(('start_word','start'),('stop_word','finish')):
 art[n]=[dict(art['finish_word'][0],word=w)];Image.new('RGBA',(300,80)).save(O+'blank/%s.png'%n,optimize=True)
json.dump(art,open(f,'w',encoding='utf8',newline='\r\n' if b'\r\n' in open(f,'rb').read() else '\n'),ensure_ascii=False,indent=0)
print([(n,[f[2] for f in B.a[a]]) if 0 else (n,[k[1] for k in B.a[a]]) for n,a in(('n1',17),('pen',15),('frame',16))])
