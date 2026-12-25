import sys;sys.path.insert(0,'work/b17')
from rom import rom;import nds
from PIL import Image
r=rom();c=nds.Cells(r.read('data/sec_01_001.NCER'));o=Image.new('RGB',(600,100),(60,110,90))
for i,n in enumerate(('0000','0007','0106','0609','0807')):
 im,at=nds.cell(c,0,nds.Tiles(r.read('sec/sec_gp%s.NCGR'%n)),nds.palette(r.read('sec/sec_gp%s.NCLR'%n)));o.paste(im,(i*110,0),im)
o.save('work/b18/gp.png')
