# Puts the pictures of look.sh on sheets, eight to a sheet. Run from the project root.
from PIL import Image,ImageDraw
import glob,os
O='work/b32/wraps/shots/'
for f in glob.glob(O+'wall_*.png'): os.remove(f)
fs=sorted(glob.glob(O+'[ab]_*.png'))
for k in range(0,len(fs),8):
    W=Image.new('RGB',(4*400,2*600))
    for i,f in enumerate(fs[k:k+8]):
        im=Image.open(f).convert('RGB').resize((400,600),Image.LANCZOS); ImageDraw.Draw(im).text((130,286),os.path.basename(f)[:-4],fill='yellow'); W.paste(im,((i%4)*400,i//4*600))
    W.save(O+'wall_%d.png'%(k//8))
print(len(fs),'pictures')
