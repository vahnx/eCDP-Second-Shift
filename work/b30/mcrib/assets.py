# Pictures of the McRib in Modern. Run from the project root: python work/b30/mcrib/assets.py
# All drawn here at the DS's own size (256 x 192) and saved at twice that, into this chat's copy. Nothing is copied from a photo.
# What things look like (patty with six bumps, amber pans, box of brown card and red): work/b30/mcrib/RESEARCH.md.
import math,random
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont,ImageFilter
D=Path('work/b30/copies/mcrib/en')
K=(0,0,0,255)
rnd=random.Random(4)
def c(h,a=255): return tuple(int(h[i:i+2],16) for i in (0,2,4))+(a,)
def save(i,n): i.resize((i.width*2,i.height*2),0).save(D/(n+'.png')); print(n,i.size)
def blank(w,h,f=None): i=Image.new('RGBA',(w,h),c(f) if f else (0,0,0,0)); return i,ImageDraw.Draw(i)
def slab(d,x,y,w,h,f,hi='ffffff',lo='8b8b94',o=K):
    d.rectangle((x,y,x+w-1,y+h-1),fill=c(f),outline=o)
    d.line((x+1,y+1,x+w-2,y+1),fill=c(hi)); d.line((x+1,y+1,x+1,y+h-2),fill=c(hi))
    d.line((x+2,y+h-2,x+w-2,y+h-2),fill=c(lo)); d.line((x+w-2,y+2,x+w-2,y+h-2),fill=c(lo))
def dither(i,box,f,k=2):
    for y in range(box[1],box[3]):
        for x in range(box[0],box[2]):
            if (x+y)%k==0: i.putpixel((x,y),c(f))
def mix(a,b,t): return tuple(round(p+(q-p)*t) for p,q in zip(c(a),c(b)))
def soft(w,h,size,seed):
    # Soft patches from 0 to 1
    r=random.Random(seed); i=Image.new('L',(w//size+3,h//size+3)); i.putdata([r.randrange(256) for _ in range(i.width*i.height)])
    return i.resize((i.width*size,i.height*size),Image.BICUBIC).crop((0,0,w,h)).load()

# --- the patty: a slab with six bumps on each long side -------------------------------------------------------
def patty(w,h,kind,seed=1):
    i,d=blank(w,h); a=soft(w,h,4,seed); b=soft(w,h,7,seed+9); n=6
    def inside(x,y):
        if not (0<=x<w and 0<=y<h): return False
        u=(x+0.5)/w*n; bump=abs(math.sin(u*math.pi))
        edge=(1-bump**0.6)*(h*0.10+0.6)
        side=max(0,3-min(x,w-1-x))*0.8
        return y>=edge+side*(1 if y<h/2 else 0) and y<=h-1-edge-side*(1 if y>h/2 else 0) and 0<=x<w
    for y in range(h):
        for x in range(w):
            if not inside(x,y): continue
            rim=not all(inside(x+p,y+q) for p,q in ((1,0),(-1,0),(0,1),(0,-1)))
            u=(x+0.5)/w*n%1; groove=abs(u-0.5)>0.41 # the dents between the ribs; the flat side only shows them at its edges
            if kind!='sauce' and h*0.24<y<h*0.76: groove=False
            t=a[x,y]/255; q=b[x,y]/255
            if kind=='raw':
                f=mix('f6cfc4','ecb8ac',t); f=mix('fbe2da','f6cfc4',t*2) if t<0.4 else f
                if groove and t>0.35: f=mix('e2a89c','ecb8ac',t)
                o='9c5a50'
            elif kind=='done':
                f=mix('e8bc84','c98a4a',t)
                if q>0.52: f=mix('b8702c','8c4c1c',(q-0.52)*2.4)
                if groove: f=mix('a86830','84481c',t)
                o='4c2410'
            else:
                f=mix('a83414','84240c',t)
                if q>0.6: f=mix('c04c1c','a83414',t)
                if groove: f=c('6c1c08')
                if y<h*0.42 and t>0.66 and not groove: f=c('e88850') if t>0.76 else c('cc5c2c')
                o='3c0e04'
            i.putpixel((x,y),c(o) if rim else f)
    return i
save(patty(44,24,'raw'),'r_mcrib_raw'); save(patty(44,24,'done'),'r_mcrib_done')
save(patty(82,34,'done',3),'r_mcrib_patty'); save(patty(82,34,'sauce',3),'r_mcrib_sauced')
i,d=blank(50,40) # a hand's worth, on edge: the ribbed side and its bumps show
for n in range(4):
    p=patty(44,24,'raw',n+1); i.alpha_composite(p,(0+n*2,14-n*4))
save(i,'r_mcrib_stack')

# --- bun, about 14 cm: crown from above, and the cut sides --------------------------------------------------
def bun(kind,w=78,h=40):
    i,d=blank(w,h); a=soft(w,h,6,21 if kind=='top' else 33)
    r=h/2
    for y in range(h):
        for x in range(w):
            dx=max(r-x-0.5,x+0.5-(w-r),0); dy=y+0.5-r; q=math.hypot(dx,dy)/r
            if q>1: continue
            t=a[x,y]/255
            if kind=='top':
                l=(-dy/r)*0.5+0.5; f=mix('b86c24','f0b860',min(1,l*0.8+0.3*t)); 
                if q>0.86: f=mix('8c4c14','c8802c',l)
                if abs(dy+3+2*math.sin(x/9))<1.6 and 9<x<w-10: f=c('f8e0a8')
            elif kind=='raw':
                f=mix('fdf2d8','f4e0b4',t); 
                if q>0.88: f=c('d89c4c')
            else:
                f=mix('f0cc84','dca04c',t)
                if q<0.72 and t>0.62: f=mix('d89840','b8742c',(t-0.62)*2.4)
                if q>0.88: f=c('b46c24')
            i.putpixel((x,y),K if q>0.965 else f)
    if kind=='top':
        for n in range(110):
            x,y=rnd.randrange(5,w-5),rnd.randrange(4,h-6)
            if i.getpixel((x,y))[3] and math.hypot(max(r-x,x-(w-r),0),y-r)<r*0.8: i.putpixel((x,y),c(rnd.choice(('fff0b8','ffe070','fffbe8'))))
    else:
        for n in range(60):
            x,y=rnd.randrange(6,w-6),rnd.randrange(5,h-5)
            if math.hypot(max(r-x,x-(w-r),0),y-r)<r*0.8: i.putpixel((x,y),c('e4c890' if kind=='raw' else 'a8641c'))
    return i
save(bun('top'),'r_mcrib_crown'); save(bun('raw'),'r_mcrib_cut'); save(bun('toast'),'r_mcrib_toasted')

# --- toppings ------------------------------------------------------------------------------------------------
def sliver(n):
    i,d=blank(15,9); 
    if n==0: d.arc((0,1,14,14),200,340,fill=c('8c9470'),width=4); d.arc((1,2,13,13),200,340,fill=c('fdfdf4'),width=2)
    if n==1: d.arc((0,-6,14,7),20,160,fill=c('8c9470'),width=4); d.arc((1,-5,13,6),20,160,fill=c('f4f6e0'),width=2)
    if n==2: d.line((1,6,7,3,13,2),fill=c('8c9470'),width=4); d.line((2,6,7,3,12,2),fill=c('fdfdf4'),width=2)
    return i
for n in range(3): save(sliver(n),f'r_mcrib_onion{n}')
def pickle(s=18):
    i,d=blank(s,s); d.ellipse((0,0,s-1,s-1),fill=c('4c7418'),outline=c('283c08')); d.ellipse((2,2,s-3,s-3),fill=c('a8bc3c')); d.arc((2,2,s-3,s-3),180,290,fill=c('d8e078'))
    m=s/2-0.5
    for n in range(6):
        a=n*math.pi/3+0.3; x,y=m+math.cos(a)*s*0.21,m+math.sin(a)*s*0.21; d.ellipse((x-1,y-1,x+1,y+1),fill=c('e0e4a0')); d.point((x,y),fill=c('7c8c20'))
    return i
save(pickle(),'r_mcrib_pickle')

def steel(i,box,f='b9b9c4',f2='c9c9d3'):
    d=ImageDraw.Draw(i); d.rectangle((box[0],box[1],box[2]-1,box[3]-1),fill=c(f))
    for y in range(box[1],box[3]):
        for x in range(box[0],box[2]):
            if (x*3+y*7)%19<4 and y%3==0: i.putpixel((x,y),c(f2))
def floor(i,y0):
    d=ImageDraw.Draw(i); d.rectangle((0,y0,255,191),fill=c('b06038'))
    for y in range(y0,192,12): d.line((0,y,255,y),fill=c('8c4424'))
    for x in range(-60,300,20): d.line((x,192,x+(x-128)//8*-1,y0),fill=c('8c4424'))

# --- the grill, from above; the raised plate, the lowered one -----------------------------------------------
GX,GY,GW,GH=76,26,176,86
m,d=blank(256,192); steel(m,(0,0,256,192))
d=ImageDraw.Draw(m)
d.rectangle((0,0,255,18),fill=c('55555f')); dither(m,(0,0,256,18),'5f5f6a'); d.line((0,18,255,18),fill=K); d.line((0,19,255,19),fill=c('eeeef2'))
slab(d,GX-4,GY-5,GW+6,GH+9,'8d8d98','c3c3cd','55555f')
d.rectangle((GX,GY,GX+GW-3,GY+GH-1),fill=c('4c4038'),outline=K); s=soft(256,192,9,5); s2=soft(256,192,3,6)
for y in range(GY+1,GY+GH-1):
    for x in range(GX+1,GX+GW-3):
        t=s[x,y]/255*0.75+s2[x,y]/255*0.25; m.putpixel((x,y),mix('6c5c4c','382c24',t) if (x+y)%2 else mix('665648','342820',t))
d.line((GX+1,GY+1,GX+GW-4,GY+1),fill=c('8c7c68'))
# the freezer drawer with the patties
slab(d,3,27,64,82,'d5d5dc','ffffff','8b8b94'); d.rectangle((7,31,62,104),fill=c('5a8cc0'),outline=K); d.rectangle((8,32,61,38),fill=c('3c648c'))
for n in range(5): m.alpha_composite(patty(44,24,'raw',n+3),(13+(n%2)*2,74-n*8))
d=ImageDraw.Draw(m)
for x,y in ((10,40),(59,46),(10,72),(58,80),(12,98),(56,100)): d.line((x-1,y,x+1,y),fill=c('eef8ff')); d.line((x,y-1,x,y+1),fill=c('eef8ff'))
# control panel
slab(d,72,114,180,26,'3a3a44','6c6c78','1c1c24'); d.rectangle((77,118,123,135),fill=c('0c140c'),outline=K); d.line((78,136,124,136),fill=c('6c6c78'))
# the shelf in front
d.rectangle((0,142,255,191),fill=c('9d9daa')); d.line((0,141,255,141),fill=K); d.line((0,142,255,142),fill=c('eeeef2')); dither(m,(0,144,256,148),'8b8b94')
save(m,'r_mcrib_grill')
i,d=blank(38,18); slab(d,0,0,38,18,'e4e4ea'); save(i,'r_mcrib_key'); i,d=blank(38,18); slab(d,0,0,38,18,'ffd23c','fff2b0','c08410'); save(i,'r_mcrib_key_on')
i,d=blank(GW-2,24) # raised: seen from its front edge
slab(d,0,0,GW-2,16,'b9b9c4','ffffff','70707c'); slab(d,4,14,GW-10,9,'b0683c','d89468','6c3418')
for x in (30,GW-36): slab(d,x,3,9,8,'55555f','8b8b94','2b2b3d')
save(i,'r_mcrib_platen_up')
i,d=blank(GW-2,GH+4) # down: its top
slab(d,0,0,GW-2,GH+4,'b9b9c4','ffffff','70707c'); steel(i,(3,3,GW-5,GH),'c3c3cd','d5d5dc'); d=ImageDraw.Draw(i); slab(d,14,12,GW-30,GH-28,'a8a8b4','e4e4ea','70707c')
for x in (26,GW-34): slab(d,x,24,8,34,'55555f','8b8b94','2b2b3d')
slab(d,30,34,GW-60,9,'2b2b3d','6c6c78','14141c'); d.rectangle((2,GH-2,GW-5,GH+1),fill=c('b0683c')); d.line((1,GH-3,GW-4,GH-3),fill=K); save(i,'r_mcrib_platen_down')
i,d=blank(30,50) # spatula
slab(d,3,0,24,24,'d5d5dc','ffffff','8b8b94')
for x in (9,14,19): d.rectangle((x,5,x+1,17),fill=c('70707c'))
d.rectangle((13,24,17,31),fill=c('9d9daa'),outline=K); slab(d,11,30,9,20,'2b2b3d','6c6c78','14141c'); save(i,'r_mcrib_spatula')

# --- amber pans: lying across under the grill, and standing up for the sauce -----------------------------------
A,A2,A3='e0a818','fcd85c','94680c'
def amber(i,box,sauce=None):
    d=ImageDraw.Draw(i); x0,y0,x1,y1=box
    d.rounded_rectangle((x0,y0,x1,y1),5,fill=c(A),outline=c('5c3c04')); d.rounded_rectangle((x0+1,y0+1,x1-1,y1-1),4,outline=c(A2))
def pan_tall(sauce):
    i,d=blank(98,126); amber(i,(0,0,97,125)); d=ImageDraw.Draw(i)
    d.rounded_rectangle((5,3,92,107),4,fill=c('c48c10'),outline=c(A3))
    if sauce:
        t=soft(98,126,8,12); u=soft(98,126,3,13)
        for y in range(6,105):
            for x in range(8,90):
                v=t[x,y]/255*0.7+u[x,y]/255*0.3; i.putpixel((x,y),mix('9c3010','701c08',v))
                if v<0.3 and (x+y)%2: i.putpixel((x,y),c('c4502c'))
        d.rounded_rectangle((7,5,90,105),4,outline=c('58380a'))
    else:
        for y in range(8,104,2): d.line((10,y,87,y),fill=c('b8820c'))
        d.line((48,6,48,104),fill=c('d8a020'))
    for x in (30,54): d.rounded_rectangle((x,112,x+14,120),3,fill=c('7c5408'),outline=c(A3)) # the grip
    d.line((6,109,90,109),fill=c(A2)); return i
save(pan_tall(False),'r_mcrib_tray'); save(pan_tall(True),'r_mcrib_pan')
i,d=blank(168,42); amber(i,(0,0,167,41)); d=ImageDraw.Draw(i); d.rounded_rectangle((12,4,155,36),4,fill=c('c48c10'),outline=c(A3))
for y in range(7,35,2): d.line((15,y,152,y),fill=c('b8820c'))
for x in (3,159): d.rounded_rectangle((x,12,x+5,29),2,fill=c('7c5408'),outline=c(A3))
save(i,'r_mcrib_tray_flat')
i,d=blank(26,74) # the serving fork: its tines are under the finger
slab(d,9,0,8,34,'2b2b3d','6c6c78','14141c'); d.rectangle((11,34,14,50),fill=c('c3c3cd'),outline=K)
d.polygon([(4,50),(21,50),(24,56),(1,56)],fill=c('d5d5dc'),outline=K)
for x in (1,6,11,16,21): d.rectangle((x,56,x+3,73),fill=c('d5d5dc'),outline=K); d.line((x+1,57,x+1,71),fill=c('ffffff'))
save(i,'r_mcrib_fork')

# --- the holding cabinet over a steel table -------------------------------------------------------------------
m,d=blank(256,192); steel(m,(0,60,256,192)); d=ImageDraw.Draw(m)
d.rectangle((0,0,255,60),fill=c('24242c')); dither(m,(0,0,256,22),'2e2e38'); d=ImageDraw.Draw(m)
d.line((0,1,255,1),fill=c('6c6c78')); d.rectangle((0,24,255,55),fill=c('0c0c10')); d.line((0,23,255,23),fill=K)
for y in (30,38,46): d.line((0,y,255,y),fill=c('16161e'))
d.line((0,24,255,24),fill=c('5c3818')) # warm light under the roof
dither(m,(0,25,256,29),'3c2410'); d=ImageDraw.Draw(m)
d.rectangle((0,56,255,62),fill=c('55555f')); d.line((0,56,255,56),fill=c('b9b9c4')); d.line((0,63,255,63),fill=K); dither(m,(0,64,256,68),'9d9daa')
slab(ImageDraw.Draw(m),18,5,220,15,'c3c3cd','ffffff','70707c')
save(m,'r_mcrib_cabinet')

# --- the bun toaster, from the front ----------------------------------------------------------------------------
m,d=blank(256,192,'4b6697'); dither(m,(0,0,256,140),'5a78ad',4); steel(m,(0,140,256,192)); d=ImageDraw.Draw(m); d.line((0,139,255,139),fill=K); d.line((0,140,255,140),fill=c('ffffff'))
slab(d,2,42,86,94,'e8e8ee'); d.rectangle((6,46,83,131),fill=c('fbfbfb')); dither(m,(6,46,84,132),'eeeef4',4); d=ImageDraw.Draw(m) # tray with the bun
slab(d,2,130,86,12,'9d9daa','d5d5dc','55555f')
save(m,'r_mcrib_toaster')
i,d=blank(140,146) # its front, which hides a bun that slides in
slab(d,0,10,140,112,'c3c3cd','ffffff','70707c'); steel(i,(3,13,137,118),'c3c3cd','d5d5dc'); d=ImageDraw.Draw(i)
slab(d,12,0,116,16,'9d9daa','eeeef2','55555f'); d.rectangle((18,3,121,9),fill=c('2b1408'),outline=K); d.line((19,8,120,8),fill=c('ff8030'))
for r in range(6):
    for q in range(12): d.rounded_rectangle((18+q*9,32+r*7,24+q*9,34+r*7),1,fill=c('55555f'))
slab(d,14,82,112,20,'3a3a44','6c6c78','1c1c24'); d.ellipse((22,87,31,96),fill=c('ff5a5a'),outline=K); d.ellipse((108,87,117,96),fill=c('38c048'),outline=K)
d.rectangle((8,108,131,121),fill=c('1c1c24'),outline=K); save(i,'r_mcrib_toaster_front')

# --- the prep table: onions, pickles, lettuce, cheese ---------------------------------------------------------
m,d=blank(256,192,'fbfbfb'); d.rectangle((0,0,255,45),fill=c('55555f')); dither(m,(0,0,256,45),'5f5f6a'); d=ImageDraw.Draw(m)
d.line((0,45,255,45),fill=K); d.line((0,46,255,46),fill=c('8b8b94')); d.line((0,47,255,47),fill=K); dither(m,(0,48,256,51),'d5d5dc'); d=ImageDraw.Draw(m)
for n,k in enumerate(('onion','pickle','lettuce','cheese')):
    x=6+62*n; slab(d,x,4,58,37,'c3c3cd','eeeef2','70707c'); d.rectangle((x+4,8,x+53,36),fill=c('4c4c56'),outline=K); t,e=blank(256,192)
    for q in range(70):
        px,py=rnd.randrange(x-4,x+50),rnd.randrange(3,36)
        if k=='onion': p=sliver(q%3).rotate(rnd.choice((0,90,180,270)),0,True)
        elif k=='pickle': p=pickle(15)
        elif k=='lettuce':
            p,e2=blank(14,5); e2.line((0,3,5,1,13,2),fill=c(rnd.choice(('9cd048','c8e888','74b030','e4f4b4'))),width=2)
        else: continue
        t.alpha_composite(p,(max(0,px),py))
    if k=='cheese':
        for q in range(4): ImageDraw.Draw(t).polygon([(x+5+q*3,32-q*5),(x+40+q*3,32-q*5),(x+44+q*2,20-q*4),(x+9+q*3,20-q*4)],fill=c('ffb020'),outline=c('b86c08'))
    w=t.crop((x+5,9,x+53,36)); m.paste(w,(x+5,9),w)
d=ImageDraw.Draw(m); d.rectangle((0,180,255,191),fill=c('b9b9c4')); d.line((0,179,255,179),fill=K); d.line((0,180,255,180),fill=c('ffffff')); d.line((0,185,255,185),fill=c('70707c')); slab(d,96,186,64,5,'d5d5dc')
save(m,'r_mcrib_table')

# --- the box: open it lies flat with two halves; shut; and small on the counter ----------------------------------
i,d=blank(108,120)
for y in (0,60):
    d.polygon([(7,y),(100,y),(107,y+7),(107,y+52),(100,y+59),(7,y+59),(0,y+52),(0,y+7)],fill=c('f2f2f4'),outline=K)
    d.rectangle((8,y+7,99,y+52),fill=c('fbfbfb'),outline=c('c3c3cd')); d.line((9,y+8,98,y+8),fill=c('d5d5dc')); d.line((9,y+9,98,y+9),fill=c('e4e4ea'))
    d.line((1,y+7,8,y+7),fill=c('c3c3cd')); d.line((99,y+7,106,y+7),fill=c('c3c3cd'))
d.line((8,59,99,59),fill=c('9d9daa')); d.line((8,60,99,60),fill=c('9d9daa')); save(i,'r_mcrib_box_open')
KR,KR2,RE,RE2='c89c6a','a87c4c','a81c1c','c83430'
def lid(w,h,k=8):
    # brown card above, a pool of sauce with a wavy edge below, two pickle slices, and the name. Our own arrangement.
    i=Image.new('RGBA',(w*k,h*k),c(KR)); d=ImageDraw.Draw(i); W,H=w*k,h*k
    pts=[(x,H*(0.62+0.09*math.sin(x/W*7.2+0.6)+0.03*math.sin(x/W*17))) for x in range(0,W+1,4)]
    d.polygon(pts+[(W,H),(0,H)],fill=c(RE)); d.line(pts,fill=c(RE2),width=k)
    for x,y,r in ((0.76,0.46,0.24),(0.89,0.62,0.22)):
        r*=H; x*=W; y*=H; d.ellipse((x-r,y-r,x+r,y+r),fill=c('3c7020')); d.ellipse((x-r*.84,y-r*.84,x+r*.84,y+r*.84),fill=c('8cc048')); d.ellipse((x-r*.5,y-r*.5,x+r*.5,y+r*.5),fill=c('b4d878'))
        for n in range(6): a=n*math.pi/3; q=r*0.36; d.ellipse((x+math.cos(a)*q-r*.08,y+math.sin(a)*q-r*.08,x+math.cos(a)*q+r*.08,y+math.sin(a)*q+r*.08),fill=c('f0f4cc'))
    f=ImageFont.truetype('C:/Windows/Fonts/arialbd.ttf',int(H*0.36)); d.text((W*0.07,H*0.44),'McRib',font=f,fill=c('8c1414'),anchor='ls',stroke_width=k//5,stroke_fill=c('8c1414'))
    return i
def arches(d,x,y,s,f='ffc820'):
    for k in (-1,1): d.arc((x+k*s*0.45-s*0.5,y-s*1.5,x+k*s*0.45+s*0.5,y+s*1.5),180,360,fill=c(f),width=max(2,round(s*0.25)))
def front(w,h,k=6):
    i=Image.new('RGBA',(w*k,h*k),c(RE)); d=ImageDraw.Draw(i); d.rectangle((0,h*k*0.82,w*k,h*k),fill=c(KR2)); arches(d,w*k/2,h*k*0.78,h*k*0.42); return i
i,d=blank(108,64); i.paste(lid(106,46).resize((106,46),Image.LANCZOS),(1,1)); i.paste(front(106,14).resize((106,14),Image.LANCZOS),(1,48))
d.rectangle((0,0,107,62),outline=K); d.line((1,47,106,47),fill=c('701010')); d.line((1,1,106,1),fill=c('e4c090')); save(i,'r_mcrib_box_shut')
i,d=blank(76,40); q=lid(76,34); W,H=q.size; T=Image.new('RGBA',(76,24)); src=q.resize((304,96),Image.LANCZOS)
for y in range(24): # narrower at the back
    a=8*(1-y/23); row=src.crop((0,y*4,304,y*4+4)).resize((round(76-2*a),1),Image.LANCZOS); T.paste(row,(round(a),y))
i.paste(T,(0,0),T); i.paste(front(76,14).resize((76,14),Image.LANCZOS),(0,24)); d.polygon([(8,0),(67,0),(75,23),(75,38),(0,38),(0,23)],outline=K); d.line((1,24,74,24),fill=c('701010')); save(i,'r_mcrib_box_small')

# --- the sandwich from the side: order card and icon --------------------------------------------------------------
def side(w=64,h=34):
    k=6; i=Image.new('RGBA',(w*k,h*k)); d=ImageDraw.Draw(i)
    def r(x0,y0,x1,y1,q,f,o='5c2c0c'): d.rounded_rectangle((x0*k,y0*k,x1*k,y1*k),q*k,fill=c(f),outline=c(o),width=k)
    r(5,22,w-5,32,5,'e0a050'); d.rounded_rectangle((8*k,23*k,(w-8)*k,26*k),k,fill=c('f4d49c'))
    r(1,15,w-1,25,4,'8c280c','3c0e04')
    for n in range(6):
        x=(4+n*(w-8)/6); d.rounded_rectangle(((x+1)*k,16.4*k,(x+(w-8)/6-1)*k,19*k),k,fill=c('d0602c'))
    for x in (6,20,39,52): d.rounded_rectangle((x*k,23*k,(x+3)*k,(27+x%3)*k),k,fill=c('8c280c'))
    for x in (13,34): r(x,12.4,x+15,15.6,1.4,'98b030','3c5410')
    for x in (7,17,27,31,45,51): d.line((x*k,12.6*k,(x+6)*k,(11+x%2)*k),fill=c('fdfdf0'),width=int(1.5*k))
    d.pieslice((4*k,-1*k,(w-4)*k,25*k),180,360,fill=c('d08c38'),outline=c('5c2c0c'),width=k); d.rectangle((5*k,11.6*k,(w-5)*k,12.6*k),fill=c('f4d49c')); d.arc((8*k,1.2*k,(w-8)*k,24*k),200,300,fill=c('f4c878'),width=int(1.6*k))
    q=random.Random(2)
    for n in range(46):
        a=q.uniform(3.35,6.1); z=q.uniform(0.35,0.86); x,y=w/2+math.cos(a)*(w/2-5)*z,12+math.sin(a)*12*z; d.ellipse(((x-.4)*k,(y-.4)*k,(x+.5)*k,(y+.5)*k),fill=c('fff4c8'))
    return i.resize((w,h),Image.LANCZOS)
save(side(),'r_mcrib_side')
def icon(s,tile):
    i=Image.new('RGBA',(s*4,s*4)); d=ImageDraw.Draw(i); d.rounded_rectangle((0,0,s*4-1,s*4-1),s*2//3,fill=c('ffc83c'),outline=c('8c8c96'),width=4)
    for y in range(s*2,s*4-6,8):
        for x in range(8,s*4-8,8):
            if (x+y)//8%2: d.rectangle((x,y,x+3,y+3),fill=c('ffdc78'))
    p=side(64,34).resize((int(s*3.5),int(s*3.5*34/64)),0); i.alpha_composite(p,(int(s*0.25),int(s*1.05))); return i.resize((s,s),Image.LANCZOS)
b=icon(96,0); b.save(D/'r_icon_mcrib.png'); icon(72,0).save(D/'r_small_mcrib.png'); print('icons')
