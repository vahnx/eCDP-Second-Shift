import sys;sys.path[:0]=['work/b20']
from pack import *
from PIL import ImageDraw
o=Image.new('RGB',(1500,1500),(90,120,90));d=ImageDraw.Draw(o);x=y=h=0
for n in('00UpSp00','00DwSp00','10UpSp00','10DwSp00','10UpSp10','10DwSp10'):
 p='data/minidata/Cell/'+n
 s=Set(p+'.NCER',p+'.NCGR',p+'.NCLR',p+'.NANR')
 print(n,len(s.c.cells),[[c for c in a] for a in s.a][:24])
 for i in range(len(s.c.cells)):
  im,at=s.pic(i)
  if not im:continue
  if x+im.width>1500 or i==0:x=0;y+=h+14;h=0
  o.paste(im,(x,y+12),im);d.text((x,y),'%d %s'%(i,at));x+=max(im.width,52)+4;h=max(h,im.height)
print(y+h);o.crop((0,0,1500,min(1500,y+h+14))).save('work/b22/look/cells.png')
b=Image.new('RGB',(1040,600))
for k,n in enumerate(('00UpBg00','00DwBg00','00DwBg01','10UpBg00','10DwBg00','10UpBg10','20UpBg00','20DwBg00')):
 p='data/minidata/bg/'+n;b.paste(bg('',p+'.NSCR',p+'.NCGR',p+'.NCLR').convert('RGB'),(k%4*260,k//4*200))
b.save('work/b22/look/bgs.png')
