# Build 17 art: crew members, My History and the Recognition Chart, straight from the supplied game's own picture files.
# Writes outputs/source/en/w_*.png and outputs/source/crew_art.gd. Safe to rerun:  python work/b17/assets.py
# Pictures carry no words except the English ones named e_*; the game writes the other languages itself.
import sys;sys.path.insert(0,'work/b17')
from rom import rom;import nds
from PIL import Image
r=rom();D='data/';O='outputs/source/en/'
def rd(n):return r.read(D+n)
def scr(n,g,c):return nds.screen(rd(n+'.NSCR'),nds.Tiles(rd(g+'.NCGR')),nds.palette(rd(c+'.NCLR')))
class Set:
 def __init__(s,cer,cgr,clr):s.c=nds.Cells(rd(cer+'.NCER'));s.t=nds.Tiles(rd(cgr+'.NCGR'));s.p=nds.palette(rd(clr+'.NCLR'));s.a=nds.anims(rd(cer+'.NANR'))
 def pic(s,i):return nds.cell(s.c,i,s.t,s.p)
P={}
def add(name,st,anim,fix=None):
 fr=[]
 for cell,n in st.a[anim]:
  im,at=st.pic(cell)
  if im and fix:fix(im)
  fr.append((im,at,n))
 P[name]=fr
def wipe(im,b,keep=lambda x,y:False,c=(0,0,0,0)):
 z=im.load()
 for y in range(b[1],min(b[3],im.height)):
  for x in range(b[0],min(b[2],im.width)):
   if not keep(x,y):z[x,y]=c
S4=Set('sys_04_101','sys_04_100','sys_04_100');S9=Set('sys_09_001','sys_09_000','sys_09_000')
M1=Set('myd_01_001_jp','myd_01_000_jp','myd_01_000');T2=Set('tit_02_001','tit_02_000','tit_02_000')
for i in range(16):
 add('face%d'%i,S4,i+30 if i<8 else i+37);add('dot%d'%i,S9,i+16 if i<8 else i)
 body=Set(*(('myd_02_001_jp','myd_02_000_jp','myd_02_000') if i<8 else ('myd_03_001_jp','myd_03_000_jp','myd_03_000')))
 add('body%d'%i,body,i%8+1)
 if i in(0,8):add('shade%d'%(i//8),body,16)
 if i==0:
  for n,a in(('passed',13),('waiting',14),('new',15),('k_wait',9),('k_pass',10),('prev',11),('next',12)):add('b_'+n,body,a)
for n,a in(('row',66),('row_on',68),('row_frame',53),('row_pen',54),('knob',4),('knob_on',5),('bar',38),('bar_top',39),('bar_end',40),('back',0),('back_on',1)):add(n,S4,a)
# the graph without its two Japanese labels: above the top line, and in the last square
add('axis0',S9,0,lambda im:(wipe(im,(6,0,108,13)),wipe(im,(152,94,190,107))))
add('axis1',S9,1,lambda im:(wipe(im,(9,0,112,13)),wipe(im,(156,94,194,107))))
add('bubble',S9,7)
def kana(im):wipe(im,(0,0,im.width,11))
add('e_history',S9,24,kana)
for n,a in(('soc',0),('ses',2),('sec',4)):
 for k in(0,1):
  add('e_%s%d'%(n,k),M1,a+k)
  def blank(im):
   # the label without its word: the filling between its rounded ends
   from collections import Counter
   z=im.load();fill=Counter(z[x,y] for x in range(40,85) for y in range(3,11)).most_common(1)[0][0]
   edge=[y for y in range(im.height) if len({z[x,y] for x in range(45,80)})==1 and z[60,y][3]]
   top=[y for y in edge if y<8][-1];bottom=[y for y in edge if y>top+4][0]
   for y in range(top+1,bottom):
    for x in range(36,91):z[x,y]=fill
  add('%s%d'%(n,k),M1,a+k,blank)
for n,a in(('left',15),('left_on',16),('right',17),('right_on',18),('rank',23),('rank_on',24),('stamp',25),('stamp_on',26),('stamp_off',48),('ring',12),('i_passed',22),('i_new',47),('s_knob',13),('s_bar',39),('s_top',40),('s_end',41),('yes',49),('yes_on',50)):add(n,M1,a)
for i in range(12):add('icon%d'%i,M1,27+i)
for n,a in(('t_history',3),('t_exercise',6),('t_mgr',9),('t_challenge',12),('t_pen',0)):add(n,T2,a)
# one sheet, twice the size like all other pictures
shelf=[];W=2048;x=y=h=0;pos={};seen={}
flat=sorted(((n,k,im) for n,f in P.items() for k,(im,at,d) in enumerate(f) if im),key=lambda e:-e[2].height)
sheet=Image.new('RGBA',(W,2048))
for n,k,im in flat:
 key=(im.size,im.tobytes())
 if key in seen:pos[n,k]=seen[key];continue
 big=im.resize((im.width*2,im.height*2),0)
 if x+big.width>W:x=0;y+=h+2;h=0
 sheet.paste(big,(x,y));pos[n,k]=seen[key]=(x,y,big.width,big.height);x+=big.width+2;h=max(h,big.height)
sheet.crop((0,0,W,y+h)).save(O+'w_sheet.png',optimize=True)
with open('outputs/source/crew_art.gd','w',newline='\n') as f:
 f.write('# Made by work/b17/assets.py. Name: frames of [place on w_sheet.png, corner from the origin, length in 1/60 s].\nconst SHEET = {\n')
 for n,fr in P.items():
  f.write('\t"%s": [%s],\n'%(n,', '.join('[Rect2(%d,%d,%d,%d),Vector2(%d,%d),%d]'%(pos.get((n,k),(0,0,0,0))+(at[0]*2,at[1]*2,d)) for k,(im,at,d) in enumerate(fr))))
 f.write('}\n')
def back(name,*layers):
 o=Image.new('RGBA',(256,192),(0,0,0,255))
 for im,at in layers:o.alpha_composite(im.crop((0,0,256,192-at)),(0,at))
 o.convert('RGB').resize((512,384),0).save(O+name+'.png',optimize=True)
top=scr('sys_01_000','sys_01_000','sys_01_000').crop((0,0,256,192));low=scr('sys_02_001','sys_02_000','sys_02_000').crop((0,0,256,192))
grid=scr('sys_01_102','sys_01_100','sys_01_101')
back('w_top',(top,0));back('w_grid',(top,0),(grid,0));back('w_low',(low,0))
back('w_page',(low,0),(scr('myd_04_002','myd_04_000','myd_04_000'),23));back('w_page2',(low,0),(scr('myd_04_003','myd_04_000','myd_04_000'),23))
t=scr('sys_01_101','sys_01_100','sys_01_101').crop((0,159,256,192));t.resize((512,66),0).save(O+'w_chart_en.png',optimize=True)
print(len(P),'pictures',(W,y+h))
