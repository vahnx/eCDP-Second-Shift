# Contact sheets: python work/b29/pizza/wall.py <out.png> <first> <last> [language]
import sys,glob
from PIL import Image
a,b=int(sys.argv[2]),int(sys.argv[3]); fs=sorted(glob.glob('work/b29/pizza/shots/%s_*.png'%(sys.argv[4] if len(sys.argv)>4 else 'en')))[a:b]
s=Image.new('RGB',(6*320,480*((len(fs)+5)//6)))
for i,f in enumerate(fs): s.paste(Image.open(f).convert('RGB').resize((320,480),Image.LANCZOS),(i%6*320,i//6*480))
s.save(sys.argv[1])
