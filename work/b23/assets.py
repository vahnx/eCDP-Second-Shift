# Art of Build 23: opening logos, buttons of the film player, and the figures and stars of the two menus.  python work/b23/assets.py
import sys;sys.path[:0]=['work/b20','work/b17']
from pack import *
T=('data/tit_08_000.NCGR','data/tit_08_000.NCLR')
for name,n in(('logo1','001'),('logo2','002'),('logo3','004')):bg(name,'data/tit_08_%s.NSCR'%n,*T)
P=Pack();F=std('soc_04')
rows=range(40,92) # beside the symbol the face is clean here; behind the words in the middle it is plain
three=lambda y,h:[((-60,y,29,h),rows),((-31,y,52,h),),((21,y,40,h),rows)]
kana=three(-31,16);head=three(-52,37)
for name,a in(('play',0),('play_on',1),('pause',3),('pause_on',4),('first',6),('first_on',7)):
 P.add(name,F,a,kana);P.add('b_'+name,F,a,head)
S=Set('data/tit_01_001_jp.NCER','data/tit_01_000_jp.NCGR','data/tit_01_000_jp.NCLR','data/tit_01_001_jp.NANR')
for i in range(9):P.add('m%d'%i,S,i)
D=Set('data/sys_03_000_jp.NCER','data/sys_03_000_jp.NCGR','data/sys_01_001.NCLR','data/sys_03_000_jp.NANR')
glint=[S.pic(c) for c in(28,29,30)] # the same star, stored in a shape our reader does not know yet
for i in range(5):P.P['star%d'%i]=[(*(glint[c-1] if c else (None,(0,0))),n) for c,n in D.a[i]]
E=std('tit_03');P.add('t_self',E,9);P.add('t_pen',E,0)
# The menu pictures have the figures and stars of one moment in them. These pieces of the plain screen go over them first.
sky=bg(None,'data/sys_01_000.NSCR','data/sys_01_000.NCGR','data/sys_01_000.NCLR').convert('RGBA')
mask=Image.new('L',(256,192))
for c in range(32,49):
 im,at=S.pic(c)
 if im:mask.paste(255,(128+at[0],96+at[1]),im.getchannel('A').point(lambda v:255 if v else 0))
plain=Image.new('RGBA',(256,192));plain.paste(sky,(0,0),mask);b=plain.getbbox();P.put('sky_main',plain.crop(b),b[:2])
for i,(x,y) in enumerate(((11,49),(192,14),(14,167))):P.put('sky%d'%i,sky.crop((x-9,y-9,x+9,y+9)),(x-9,y-9))
P.save('film_sheet','film_art.gd',by='work/b23/assets.py')
