# Draws the loading screen and the Android launch icons into outputs/source.
# The top half is taken from the home screen picture (sh work/b14/shots.sh), so the menu appears under it without a jump.
# Run from the project root: python work/splash/make.py [home screen picture]
import sys
from PIL import Image, ImageDraw, ImageFont
OUT='outputs/source/'
INK=(0x15,0x27,0x43); PINK=(0xe8,0x1b,0x76); GOLD=(0xff,0xcb,0x48)
S=8
def curve(a,b,c,n=40): return [tuple((1-t)**2*a[i]+2*t*(1-t)*b[i]+t*t*c[i] for i in (0,1)) for t in [k/n for k in range(n+1)]]
def fries(size,scale,mono=False):
    # The shapes of icon.svg (256 wide) without its background, centred.
    im=Image.new('RGBA',(size*S,)*2,(0,0,0,0) if mono else INK+(0,)); d=ImageDraw.Draw(im)
    q=lambda p:((p[0]-128)*scale*S+size*S/2,(p[1]-125)*scale*S+size*S/2)
    gold,pink,mark=((255,255,255,255),)*2+((0,0,0,0),) if mono else (GOLD+(255,),PINK+(255,),(255,255,255,255))
    for l in [((90,160),(60,60)),((110,150),(96,38)),((128,140),(128,55)),((147,143),(163,34)),((166,144),(200,60))]:
        d.line([q(p) for p in l],gold,round(17*scale*S))
    box=[q(p) for p in curve((42,93),(128,143),(214,93))+[(192,216),(64,216)]]
    if mono: d.line(box[:41],(0,0,0,0),round(10*scale*S)) # a gap, or fries and box melt together
    d.polygon(box,pink)
    for y in (161,183): d.line([q(p) for p in ((87,y),(128,y-20),(169,y))],mark,round(10*scale*S),joint='curve')
    return im.resize((size,size),Image.LANCZOS)
home=Image.open(sys.argv[1] if len(sys.argv)>1 else 'work/b14/shots/en_00_home.png').convert('RGB')
assert home.size==(512,768)
im=Image.new('RGB',(512,768),INK); im.paste(home.crop((0,0,512,384)),(0,0))
f=fries(210,0.9); im.paste(f,(151,405),f)
# y 640 to 652 stays free: the web version shows its download bar there (head_include in export_presets.cfg).
d=ImageDraw.Draw(im); d.fontmode='1'
d.text((256,696),'Loading ・ Chargement ・ 読み込み中',(255,255,255),ImageFont.truetype(OUT+'pixel.ttf',16),anchor='mm')
im.save(OUT+'splash.png',optimize=True)
# Android shows about the middle two thirds of these.
fries(432,1.25).save(OUT+'icon_fg.png',optimize=True)
fries(432,1.25,True).save(OUT+'icon_mono.png',optimize=True)
Image.new('RGB',(432,432),INK).save(OUT+'icon_bg.png',optimize=True)
