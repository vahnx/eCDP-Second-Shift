# Build 21 art: MGR Mode, straight from the supplied game's own files. Safe to rerun:  python work/b21/assets.py
import sys;sys.path[:0]=['work/b20']
from pack import *
P=Pack();A=std('tit_07');K=std('tit_04');M=std('tit_05');F=std('tit_06');B=std('sys_04');W=std('wif_01')
L=Set('data/lay_01_001.NCER','data/myd_04_001.NCGR','data/myd_04_000.NCLR','data/lay_01_001.NANR')
V=Set('data/myd_02_001_jp.NCER','data/myd_02_000_jp.NCGR','data/myd_02_000.NCLR','data/myd_02_001_jp.NANR')
S3=Set('data/sys_03_000_jp.NCER','data/sys_03_000_jp.NCGR','data/sys_01_001.NCLR','data/sys_03_000_jp.NANR');S3.t.shift=5
R3=Set('data/ran_01_000_jp.NCER','data/ran_01_000_jp.NCGR','data/ran_01_000.NCLR','data/ran_01_000_jp.NANR')
# menu tiles: the Japanese line goes in every language; b_* also loses the English words
def tile(name,a,kana,words):
 for k,s in((0,''),(1,'_on')):
  P.add(name+s,A,a+k,kana);P.add('b_'+name+s,A,a+k,kana+words)
R=lambda x,y,w,h,r=None:((x,y,w,h),r)
tile('verify',3,[R(-46,-17,74,9),R(28,-17,13,9,range(40,80)),R(-46,-9,22,4),R(-2,-9,30,4)],[R(-46,-37,74,21),R(28,-37,16,21,range(40,80))])
tile('wifi',6,[R(-37,24,18,11,range(4,28)),R(-19,24,62,13)],[R(-37,-10,18,34,range(4,28)),R(-19,-10,58,34)])
tile('entry',9,[R(-46,24,74,13),R(28,24,15,11,range(4,40))],[R(-46,4,74,20),R(28,4,15,20,range(4,40))])
tile('layout',12,[R(-37,22,24,13,range(3,24)),R(-13,22,55,15)],[R(-37,-14,24,36,range(3,24)),R(-13,-14,24,36),R(11,4,12,18)])
for n,a in(('verify',5),('wifi',8),('entry',11),('layout',14)):P.add('f_'+n,A,a)
P.add('pen',A,0)
for n,a in(('back',0),('back_on',1),('bar',26),('bar_on',28),('bar_off',29),('frame',55),('row_pen',54),('disk',41)):P.add(n,B,a)
for n,a in(('key1',0),('key2',2),('key3',4),('key4',6),('key5',8),('face',14)):P.add(n,K,a);P.add(n+'_on',K,a+1)
for i in range(16):P.add('head%d'%i,K,16+i);P.add('body%d'%i,M if i<8 else F,i%8)
for n,a in(('panel',8),('next',9),('cursor',10),('slot',11)):P.add(n,M,a)
for n,a in(('ds',0),('server',1),('wave',2),('wave2',8),('signal',6),('cross',9)):P.add(n,W,a)
for n,a in(('save',10),('save_on',11)):P.add('w_'+n,W,a,[R(-24,-10,48,20)])
for n,a in(('set',12),('set_on',13)):P.add('w_'+n,W,a,[R(-6,-12,32,24)])
for n,a in(('on',14),('on_on',15),('off',16),('off_on',17)):P.add('w_'+n,W,a)
P.add('w_panel',W,18,[R(-40,-30,80,20)])
P.add('l_panel',L,112)
for n,a in(('save',113),('save_on',114)):P.add('l_'+n,L,a,[R(-13,-9,28,20)])
for n,a in(('left',117),('left_on',118),('right',119),('right_on',120),('on',121),('on_on',122),('off',123),('off_on',124)):P.add('l_'+n,L,a)
def title(name,s,a):
 im,at=s.pic(s.a[a][0][0]);z=im.load()
 for y in range(12):
  for x in range(im.width):z[x,y]=(0,0,0,0)
 P.put(name,im,at)
title('t_mgr',M,12);title('t_verify',V,0);title('t_rank',R3,0);flat=S3.t;px=flat.px
def cell2d(i):
 # this set counts its tiles in rows of 32
 o=Image.new('RGBA',(256,64));z=o.load()
 for a,b,c in reversed(S3.c.cells[i]):
  y=(a&255)-256*((a&255)>127);x=(b&511)-512*((b&511)>255);w,h=nds.SIZES[a>>14][b>>14];t=c&1023;p=c>>12
  for v in range(h):
   for u in range(w):
    k=px(t+v//8*32+u//8,u&7,v&7)
    if k:z[x+168+u,y+41+v]=S3.p[p*16+k]+(255,)
 return o,(-168,-41)
class T:a=S3.a;pic=staticmethod(cell2d)
title('t_wifi',T,11)
for n,a in(('sys_01_104','t_entry'),('lay_01_005','t_layout')):
 im=bg(None,'data/%s.NSCR'%n,'data/%s.NCGR'%('sys_01_100' if n[0]=='s' else 'lay_07_000'),'data/%s.NCLR'%('sys_01_101' if n[0]=='s' else 'lay_07_000'),True)
 if n[0]=='s':P.put('steps',im.crop((0,16,144,26)),(0,16))
 P.put(a,im.crop((100,162,256,192)),(-156,-30))
P.save('mgr_sheet','mgr_art.gd',512,'work/b21/assets.py')
# lower screens with their panels
low=bg(None,'data/sys_02_001.NSCR','data/sys_02_000.NCGR','data/sys_02_000.NCLR')
for n,s in(('mgr_keys','sys_02_002'),('mgr_kana','sys_02_003')):
 o=low.copy();o.alpha_composite(bg(None,'data/%s.NSCR'%s,'data/sys_02_000.NCGR','data/sys_02_000.NCLR',True));o.convert('RGB').save(O+'en/%s.png'%n,optimize=True)
