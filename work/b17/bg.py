import sys;sys.path.insert(0,'work/b17')
from rom import rom;import nds
from PIL import Image
r=rom();D='data/'
def scr(n,g,c):return nds.screen(r.read(D+n+'.NSCR'),nds.Tiles(r.read(D+g+'.NCGR')),nds.palette(r.read(D+c+'.NCLR')))
L=[scr('sys_01_000','sys_01_000','sys_01_000'),scr('sys_02_001','sys_02_000','sys_02_000'),scr('sys_01_101','sys_01_100','sys_01_101'),scr('sys_01_102','sys_01_100','sys_01_101')]+[scr('myd_04_00%d'%k,'myd_04_000','myd_04_000') for k in(1,2,3)]
o=Image.new('RGB',(1040,530),(60,110,90))
for i,m in enumerate(L):print(m.size);o.paste(m,(i%4*260,i//4*264),m)
o.save('work/b17/look/bg.png')
