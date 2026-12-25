"""What the same movement would weigh as pictures: every pour frame cropped to its content and stored as a small PNG."""
from PIL import Image
import glob,io
tot=px=0;f=sorted(glob.glob('out/pour/*.png'))
for n in f:
    im=Image.open(n).convert('RGBA');im=im.crop(im.getbbox()).quantize(64,method=Image.Quantize.FASTOCTREE);b=io.BytesIO();im.save(b,'PNG',optimize=True);tot+=len(b.getvalue());px+=im.width*im.height
print(len(f),'pictures',tot//1024,'KB on disk',px*4//1048576,'MB in graphics memory')
