# Packs sprites of the supplied game into one sheet at the DS's own size, for ui.gd. Used by the assets.py of Builds 20 to 23.
import sys;sys.path[:0]=['work/b17','work/b18']
from rom import rom;import nds
from PIL import Image
R=rom();O='outputs/source/'
class Set:
 def __init__(s,cer,cgr,clr,anr=None):
  s.c=nds.Cells(R.read(cer));s.t=nds.Tiles(R.read(cgr));s.p=nds.palette(R.read(clr));s.a=nds.anims(R.read(anr)) if anr else None
 def pic(s,i):return nds.cell(s.c,i,s.t,s.p)
def std(n,g=None):g=g or n;return Set('data/%s_001.NCER'%n,'data/%s_000.NCGR'%g,'data/%s_000.NCLR'%g,'data/%s_001.NANR'%n)
def wipe(im,at,box,rows=None,step=8):
 # Takes words off a button: box is x, y, w, h from the origin. The checked face only changes from left to right and
 # repeats every step rows, so each pixel takes the usual colour of its column in the given clean rows (from the top of
 # the picture). Without rows the button's own colour is painted there.
 z=im.load();n={};old=im.copy().load()
 usual=lambda l:max(set(l),key=l.count)
 base=usual([c for c in im.getdata() if c[3]])
 for y in range(max(0,box[1]-at[1]),min(im.height,box[1]-at[1]+box[3])):
  for x in range(max(0,box[0]-at[0]),min(im.width,box[0]-at[0]+box[2])):
   if z[x,y][3]:
    l=[old[x,v] for v in rows or () if v<im.height and (v-y)%step==0 and old[x,v][3]>0]
    z[x,y]=usual(l) if l else base
class Pack:
 def __init__(s):s.P={}
 def add(s,name,st,anim,wipes=()):
  s.P[name]=[]
  for cell,n in st.a[anim]:
   im,at=st.pic(cell)
   for w in wipes if im else ():wipe(im,at,*w)
   s.P[name].append((im,at,n))
 def cell(s,name,st,i,wipes=()):
  im,at=st.pic(i)
  for w in wipes:wipe(im,at,*w)
  s.P[name]=[(im,at,4)]
 def put(s,name,im,at=(0,0)):s.P[name]=[(im,at,4)]
 def save(s,sheet,script,width=512,by=''):
  flat=sorted(((n,k,im) for n,f in s.P.items() for k,(im,at,d) in enumerate(f) if im),key=lambda e:-e[2].height)
  o=Image.new('RGBA',(width,4096));x=y=h=0;pos={};seen={}
  for n,k,im in flat:
   key=(im.size,im.tobytes())
   if key in seen:pos[n,k]=seen[key];continue
   if x+im.width>width:x=0;y+=h+1;h=0
   o.paste(im,(x,y));pos[n,k]=seen[key]=(x,y,im.width,im.height);x+=im.width+1;h=max(h,im.height)
  o.crop((0,0,width,y+h)).save(O+'en/%s.png'%sheet,optimize=True)
  with open(O+script,'w',newline='\n') as f:
   f.write('# Made by %s. Name: frames of [place on %s.png, corner from the origin, length in 1/60 s], in DS pixels.\nconst SHEET = {\n'%(by,sheet))
   for n,fr in s.P.items():f.write('\t"%s": [%s],\n'%(n,', '.join('[Rect2(%d,%d,%d,%d),Vector2(%d,%d),%d]'%(pos.get((n,k),(0,0,0,0))+(at[0],at[1],d)) for k,(im,at,d) in enumerate(fr))))
   f.write('}\n')
  print(sheet,width,y+h,len(s.P))
def bg(name,scr,cgr,clr,clear=False):
 im=nds.screen(R.read(scr),nds.Tiles(R.read(cgr)),nds.palette(R.read(clr)),clear).crop((0,0,256,192))
 if name:(im if clear else im.convert('RGB')).save(O+'en/%s.png'%name,optimize=True)
 return im
