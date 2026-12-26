# Upper screens of the steps with the most text, one row a language: python work/b29/pizza/langs.py <out.png> <step,step,...> <language ...>
import sys,glob
from PIL import Image
steps=sys.argv[2].split(','); ls=sys.argv[3:]
s=Image.new('RGB',(len(steps)*300,len(ls)*225))
for y,l in enumerate(ls):
    for x,n in enumerate(steps):
        i=Image.open(glob.glob('work/b29/pizza/shots/%s_%s_*.png'%(l,n))[0]).convert('RGB'); lower=n in ('00',)
        i=i.crop((0,384,512,768) if lower else (0,0,512,384)); s.paste(i.resize((300,225),Image.LANCZOS),(x*300,y*225))
s.save(sys.argv[1])
