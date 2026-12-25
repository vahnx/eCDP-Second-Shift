import sys;sys.path.insert(0,'work/b17')
from rom import rom;import nds
from PIL import Image
r=rom();rd=lambda n:r.read('data/'+n);o=Image.new('RGB',(256*5+16,192*2),'red')
for i,(s,g,c) in enumerate([('soc_00_002','soc_00_000','soc_00_000'),('soc_00_005','soc_00_000','soc_00_000'),('soc_00_006','soc_00_000','soc_00_000'),('soc_00_007','soc_00_000','soc_00_000'),('soc_00_008','soc_00_000','soc_00_000')]):
 o.paste(nds.screen(rd(s+'.NSCR'),nds.Tiles(rd(g+'.NCGR')),nds.palette(rd(c+'.NCLR'))).crop((0,0,256,192)).convert('RGB'),(i%5*260,i//5*196))
o.save('work/b20/bg.png')
