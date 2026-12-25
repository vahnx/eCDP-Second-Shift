# Sheets of every animation's first cell: look.py out name cer cgr clr [anr]; also lists animations
import sys
sys.path.insert(0,'work/b17')
from rom import rom;import nds
from PIL import Image,ImageDraw
def sheet(r,out,cer,cgr,clr,anr):
 c=nds.Cells(r.read(cer));t=nds.Tiles(r.read(cgr));p=nds.palette(r.read(clr));a=nds.anims(r.read(anr))
 o=Image.new('RGB',(1500,1400),(60,110,90));g=ImageDraw.Draw(o);x=y=0;h=0
 for i,s in enumerate(a):
  if not s:continue
  im,at=nds.cell(c,s[0][0],t,p)
  if not im:continue
  if x+max(im.width,90)>1500:x=0;y+=h+16;h=0
  o.paste(im,(x,y+12),im);g.text((x,y),'%d %s%s'%(i,at,'' if len(s)<2 else ' x%d'%len(s)),fill='white');x+=max(im.width,90)+4;h=max(h,im.height)
 o.crop((0,0,1500,min(1400,y+h+16))).save(out);print(out,len(a),len(c.cells),t.bpp,hex(t.map),hex(c.map),t.linear)
if __name__=='__main__':
 r=rom()
 if sys.argv[1]=='list':
  for n in sorted(r.files):
   if any(k in n for k in sys.argv[2:]):print(n,r.files[n][1]-r.files[n][0])
 else:sheet(r,*sys.argv[1:])
