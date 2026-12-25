# cmp.py out.png original:ours ...   original left, ours right, with the mean difference
import sys
from PIL import Image,ImageChops,ImageStat
n=[a.split(':') for a in sys.argv[2:]];o=Image.new('RGB',(len(n)*520,390),'white')
for i,(a,b) in enumerate(n):
 x,y=(Image.open(p+'.png').convert('RGB') for p in(a,b));print(a.split('/')[-1],b.split('/')[-1],[round(v,1) for v in ImageStat.Stat(ImageChops.difference(x,y)).mean])
 o.paste(x.resize((256,384)),(i*520,0));o.paste(y.resize((256,384)),(i*520+258,0))
o.save(sys.argv[1])
