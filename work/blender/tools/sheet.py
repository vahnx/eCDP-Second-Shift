"""Contact sheet: python tools/sheet.py out.png columns scale file..."""
import sys
from PIL import Image, ImageDraw
out,cols,scale=sys.argv[1],int(sys.argv[2]),float(sys.argv[3])
ims=[(f,Image.open(f).convert('RGB')) for f in sys.argv[4:]]
w,h=[int(v*scale) for v in ims[0][1].size]
rows=-(-len(ims)//cols)
s=Image.new('RGB',(cols*(w+6),rows*(h+18)),'white');d=ImageDraw.Draw(s)
for i,(f,im) in enumerate(ims):
    x,y=i%cols*(w+6),i//cols*(h+18)
    s.paste(im.resize((w,h),Image.NEAREST),(x,y+14));d.text((x,y),f.replace('\\','/').split('/')[-1],fill='black')
s.save(out)
