# Pictures of the Snack Wraps in Modern. Run from the project root: python work/b32/wraps/assets.py
# Drawn here at the DS's own size (256 x 192) and saved at twice that, into this chat's copy. All our own; nothing is copied from a photo.
import math,random
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
D=Path('work/b32/copies/wraps/en')
K=(0,0,0,255)
def c(h,a=255): return tuple(int(h[i:i+2],16) for i in (0,2,4))+(a,)
def save(i,n): i.resize((i.width*2,i.height*2),0).save(D/('r_wraps_'+n+'.png'))
def blank(w,h,f=None): i=Image.new('RGBA',(w,h),c(f) if f else (0,0,0,0)); return i,ImageDraw.Draw(i)
def slab(d,x,y,w,h,f,hi='ffffff',lo='8b8b94',o=K):
    d.rectangle((x,y,x+w-1,y+h-1),fill=c(f),outline=o)
    d.line((x+1,y+1,x+w-2,y+1),fill=c(hi)); d.line((x+1,y+1,x+1,y+h-2),fill=c(hi))
    d.line((x+2,y+h-2,x+w-2,y+h-2),fill=c(lo)); d.line((x+w-2,y+2,x+w-2,y+h-2),fill=c(lo))
def dither(i,box,f,k=2):
    for y in range(box[1],box[3]):
        for x in range(box[0],box[2]):
            if (x+y)%k==0: i.putpixel((x,y),c(f))
def mix(a,b,t): t=max(0,min(1,t)); return tuple(round(p+(q-p)*t) for p,q in zip(c(a),c(b)))
def soft(w,h,size,seed):
    r=random.Random(seed); i=Image.new('L',(w//size+3,h//size+3)); i.putdata([r.randrange(256) for _ in range(i.width*i.height)])
    return i.resize((i.width*size,i.height*size),Image.BICUBIC).crop((0,0,w,h)).load()
def small(i,w,h): # shrink and keep hard edges
    i=i.resize((w,h),Image.LANCZOS); i.putalpha(i.getchannel('A').point(lambda v:255 if v>110 else 0)); return i
def text(s,h,wide=None,face='ariblk'):
    f=ImageFont.truetype(f'C:/Windows/Fonts/{face}.ttf',h*8); t=Image.new('L',(h*10*len(s)+80,h*14)); ImageDraw.Draw(t).text((20,h*2),s,font=f,fill=255); t=t.crop(t.getbbox())
    return t.resize((wide or max(1,round(t.width*h/t.height)),h),Image.LANCZOS).point(lambda v:255 if v>115 else 0)

# --- the tortilla from above, 101 across. FOLD and SIDE are where it is folded; the game uses the same numbers ----------
R=50; FOLD=26; SIDE=-16
def skin(x,y,a,b,back=False):
    t=a[x,y]/255; f=mix('fbf0d4','ecd6a4',t*0.8)
    if b[x,y]>206: f=mix('dca868','b87838',(b[x,y]-206)/50)
    elif b[x,y]>186: f=c('ecc890')
    if back: f=tuple(round(v*0.95) for v in f[:3])+(255,)
    return f
def tortilla(back=False):
    i,_=blank(101,101); a=soft(101,101,9,4+back); b=soft(101,101,7,13+back)
    for y in range(101):
        for x in range(101):
            r=math.hypot(x-R,y-R)
            if r>R: continue
            f=skin(x,y,a,b,back)
            if r>R-3.2: f=mix('ecd6a4','c89858',(r-R+3.2)/3)
            if r>R-1.1: f=c('5c3c14')
            i.putpixel((x,y),f)
    return i
T=tortilla(); B=tortilla(True)
save(T,'tort')
def edge(i,box): # a folded edge: dark line and a light one beside it
    p=i.load(); x0,y0,x1,y1=box
    for y in range(y0,y1+1):
        for x in range(x0,x1+1):
            if p[x,y][3]: p[x,y]=c('5c3c14')
flap=B.crop((0,R+FOLD,101,101)).transpose(Image.FLIP_TOP_BOTTOM); edge(flap,(0,flap.height-1,100,flap.height-1)); save(flap,'flap') # 25 high, lower edge on the fold
cut=T.crop((0,0,101,R+FOLD+1)); edge(cut,(0,cut.height-1,100,cut.height-1)); save(cut,'cut')
both=cut.copy(); both.alpha_composite(flap,(0,cut.height-flap.height))
left=B.crop((0,0,R+SIDE+1,cut.height)); left=left.transpose(Image.FLIP_LEFT_RIGHT); edge(left,(0,0,0,left.height-1)); save(left,'left') # 35 wide, left edge on the fold

# --- fillings --------------------------------------------------------------------------------------------------------
def pinch(kind,seed,w=30,h=34):
    q=random.Random(seed); i,d=blank(w,h)
    pal={'lettuce':('4c8c20','78b830','a8d858','dcf4a0'),'cheese':('b86810','f0980c','ffb828','ffe49c')}[kind]
    for n in range(34 if kind=='lettuce' else 30):
        x,y=q.gauss(w/2,w/6.5),q.gauss(h/2,h/6.5); g=q.random()*math.pi; l=q.uniform(3,6)
        p=(x-math.cos(g)*l,y-math.sin(g)*l,x+math.cos(g)*l,y+math.sin(g)*l); f=q.choice(pal[1:])
        if n%5==0 and kind=='cheese': f='fff0c8' # the white one of the two cheeses
        d.line((p[0],p[1]+1,p[2],p[3]+1),fill=c(pal[0])); d.line(p,fill=c(f))
    return i
P={(k,n):pinch(k,n*3+(7 if k=='cheese' else 1)) for k in ('lettuce','cheese') for n in range(4)}
for (k,n),i in P.items(): save(i,f'{k}{n}')
def strip(kind,w=22,h=68):
    i,_=blank(w,h); a=soft(w,h,4,5 if kind=='crispy' else 8); b=soft(w,h,3,21); pal=('f4bc58','cc7c20','5c2c08') if kind=='crispy' else ('f0d0a0','c48c54','5c3814')
    def ins(x,y):
        m=(w-1)/2+math.sin(y*0.09)*1.6; half=(w/2-2.5)*min(1,math.sqrt(max(0,1-((y-(h-1)/2)/(h/2))**6)))+(1.1*math.sin(y*0.9) if kind=='crispy' else 0); return 0<=x<w and 0<=y<h and abs(x-m)<=half
    for y in range(h):
        for x in range(w):
            if not ins(x,y): continue
            rim=not all(ins(x+p,y+r) for p,r in ((1,0),(-1,0),(0,1),(0,-1))); f=mix(pal[0],pal[1],a[x,y]/255*0.6+x/w*0.5)
            if kind=='crispy':
                if b[x,y]>180: f=c('ffe4a0')
                elif b[x,y]<60: f=c('b0641c')
                if (x*5+y*3)%23==0: f=c('3c2008') # black pepper
            elif (y+x//2)%11 in (0,1): f=c('643410')
            i.putpixel((x,y),c(pal[2]) if rim else f)
    return i
C={k:strip(k) for k in ('crispy','grilled')}
for k in C: save(C[k],k)

# --- rolled up: 30 wide, 78 high, open at the top ----------------------------------------------------------------------
def top(d,x,y,w): # what looks out of the open end
    q=random.Random(5)
    d.ellipse((x,y,x+w,y+9),fill=c('8c6430'),outline=c('5c3c14'))
    for n in range(26): d.line((x+3+q.random()*(w-6),y+q.random()*5-3,x+3+q.random()*(w-6),y+3+q.random()*4),fill=c(q.choice(('78b830','a8d858','4c8c20','ffb828'))))
    d.rounded_rectangle((x+w//2-6,y-6,x+w//2+6,y+6),4,fill=c('d8892c'),outline=c('5c2c08')); d.line((x+w//2-3,y-3,x+w//2+2,y-4),fill=c('ffe4a0'))
def roll(n):
    i,d=blank(30,84); a=soft(30,84,7,30+n); b=soft(30,84,6,50+n); top(d,1,8,27)
    m,e=blank(30,84); e.rounded_rectangle((0,13,29,83),6,fill=c('ffffff')); e.ellipse((1,6,28,18),fill=(0,0,0,0)); p=m.load()
    for y in range(84):
        for x in range(30):
            if not p[x,y][3]: continue
            f=skin(x,y,a,b); s=abs(x-11)/18; f=tuple(round(v*(1.02-0.33*s*s)) if v<250 else round(250*(1.02-0.33*s*s)) for v in f[:3]); f=tuple(min(255,v) for v in f)+(255,)
            if any(not(0<=x+u<30 and 0<=y+v<84) or not p[x+u,y+v][3] for u,v in ((1,0),(-1,0),(0,1),(0,-1))): f=c('5c3c14')
            i.putpixel((x,y),f)
    x=(24,17,8)[n]; d=ImageDraw.Draw(i); d.line((x,17,x-2,81),fill=c('a87838')); d.line((x+1,17,x-1,81),fill=c('fff4d8')) # the seam turns round
    return i
for n in range(3): save(roll(n),f'roll{n}')

# --- the paper: a sheet, its turned-over side, and the finished parcel ---------------------------------------------------
RED,YEL='d02028','ffc828'
def prints(d,w,h,x0=0): # our own pattern: slanted red and yellow dashes
    for y in range(4,h-4,11):
        for x in range(4+(y//11%2)*7,w-6,14): d.line((x,y+3,x+4,y),fill=c(RED if (x//14+y//11)%2 else YEL),width=2)
i,d=blank(112,122,'f4f4f8'); prints(d,112,122);
g,_=blank(112,122); g.paste(i); veil=Image.new('RGBA',(112,122),c('fbfbfb',196)); g.alpha_composite(veil); d=ImageDraw.Draw(g); d.rectangle((0,0,111,121),outline=c('8b8b94')); d.line((1,120,110,120),fill=c('c8c8d0')); save(g,'paper')
def out(w,h):
    i,d=blank(w,h,'fbfbfb'); prints(d,w,h); d.rectangle((0,0,w-1,h-1),outline=c('70707c')); return i
save(out(40,122),'paper_left')
def parcel(kind=None):
    i,d=blank(40,92); r=roll(1); i.alpha_composite(r.crop((0,0,30,40)),(5,0)); p=out(40,72); e=ImageDraw.Draw(p)
    for y in range(72):
        for x in range(1,39):
            s=abs(x-15)/25; v=p.getpixel((x,y)); p.putpixel((x,y),tuple(round(q*(1-0.24*s*s)) for q in v[:3])+(255,))
    e.rectangle((0,0,39,71),outline=K); e.rectangle((1,55,38,65),fill=c(RED)); t=text('WRAP',7,30); p.paste(c('ffffff'),(5,57),t); e.line((29,1,27,54),fill=c('a0a0ac'))
    i.alpha_composite(p,(0,20))
    if kind: i.alpha_composite(sticker(kind,30),(5,32))
    return i
def sticker(kind,s):
    q=4; i=Image.new('RGBA',(s*q,s*q)); d=ImageDraw.Draw(i); f=RED if kind=='crispy' else '2c8c3c'
    d.ellipse((1,1,s*q-2,s*q-2),fill=c(f),outline=K,width=q); d.ellipse((q*2,q*2,s*q-1-q*2,s*q-1-q*2),outline=c('ffffff'),width=q//2+1); i=small(i,s,s); d=ImageDraw.Draw(i)
    if s>40:
        z=small(C[kind].rotate(60,Image.BICUBIC,True),30,20); i.alpha_composite(z,((s-30)//2,7)) # the game writes the word below
    else:
        z=small(C[kind].rotate(60,Image.BICUBIC,True),s-10,(s-10)*2//3); i.alpha_composite(z,(5,s//2-(s-10)//3))
    return i
for k in C: save(sticker(k,56),'sticker_'+k); save(sticker(k,30),'seal_'+k); save(parcel(k),'done_'+k)
save(parcel(),'parcel')
def lying(k): return small(parcel(k).rotate(-90,Image.NEAREST,True),66,29)
for k in C: save(lying(k),'small_'+k)

# --- four bottles of sauce, standing and turned over ----------------------------------------------------------------------
SAUCE={'ranch':('f4eedc','ffffff','c8c0a0'),'pepper':('e4602c','ff9c6c','a83414'),'honey':('ecb41c','ffe070','a87808'),'chipotle':('8c3818','c46c40','54200c')}
def bottle(k):
    a,b,e=SAUCE[k]; i,d=blank(30,54)
    d.polygon([(13,0),(16,0),(19,12),(10,12)],fill=c('f8f8fc'),outline=K); d.rounded_rectangle((6,11,23,17),2,fill=c(RED if k=='pepper' else 'e8e8f0'),outline=K)
    d.rounded_rectangle((2,16,27,53),5,fill=c(a),outline=K); d.line((5,21,5,47),fill=c(b)); d.line((6,20,6,48),fill=c(b)); d.line((25,21,25,49),fill=c(e)); d.line((24,22,24,50),fill=c(e))
    d.rectangle((3,28,26,44),fill=c('ffffff'),outline=c(e)); m=(14,36)
    if k=='ranch': # a green leaf of herbs
        for x,y in ((10,36),(14,33),(18,36),(14,39)): d.ellipse((x-2,y-2,x+2,y+2),fill=c('5ca030'),outline=c('306814'))
    if k=='pepper': d.polygon([(8,33),(14,32),(20,35),(22,40),(16,39),(10,38)],fill=c('e02818'),outline=c('7c1008')); d.line((8,33,6,31),fill=c('306814'))
    if k=='honey': d.polygon([(14,30),(19,33),(19,39),(14,42),(9,39),(9,33)],fill=c('f8c048'),outline=c('9c5404'))
    if k=='chipotle': d.polygon([(14,30),(19,37),(17,42),(11,42),(9,37)],fill=c('e8501c'),outline=c('54200c')); d.polygon([(14,36),(16,40),(12,40)],fill=c('ffd860'))
    return i
for k in SAUCE: save(bottle(k),'b_'+k); save(bottle(k).transpose(Image.ROTATE_180),'u_'+k)

# --- the table: lettuce, cheese, crispy and grilled chicken at the back ------------------------------------------------------
m,d=blank(256,192,'fbfbfb'); d.rectangle((0,0,255,45),fill=c('55555f')); dither(m,(0,0,256,45),'5f5f6a'); d=ImageDraw.Draw(m)
d.line((0,45,255,45),fill=K); d.line((0,46,255,46),fill=c('8b8b94')); d.line((0,47,255,47),fill=K); dither(m,(0,48,256,51),'d5d5dc'); d=ImageDraw.Draw(m)
for n,k in enumerate(('lettuce','cheese','crispy','grilled')):
    x=4+63*n; hot=n>1; slab(d,x,3,59,40,'e4a818' if hot else 'c3c3cd','ffe070' if hot else 'eeeef2','8c6408' if hot else '70707c'); d.rectangle((x+4,7,x+54,30),fill=c('5c4410' if hot else '4c4c56'),outline=K); t,_=blank(256,192)
    if hot:
        for q in range(5): t.alpha_composite(C[k].rotate(90+(12,-8,5,-12,9)[q],Image.NEAREST,True).resize((44,18),0),(x+4+(q%2)*8,4+q*5-2))
    else:
        for q in range(14): t.alpha_composite(P[k,q%4].rotate(q*90),(x-4+(q*13)%36,-8+(q*7)%22))
    w=t.crop((x+5,8,x+54,30)); m.paste(w,(x+5,8),w); d=ImageDraw.Draw(m); d.rectangle((x+4,32,x+54,41),fill=c('ffffff'),outline=c('70707c'))
d.rectangle((0,187,255,191),fill=c('b9b9c4')); d.line((0,186,255,186),fill=K); d.line((0,187,255,187),fill=c('ffffff')); save(m,'table')

# --- the warming place: a pile of tortillas and a steamer, seen from the front --------------------------------------------------
m,d=blank(256,192,'4c6898');
for y in range(0,112):
    for x in range(256):
        if (x+y)%4==0: m.putpixel((x,y),c('5878a8'))
d=ImageDraw.Draw(m); d.rectangle((0,112,255,191),fill=c('b9b9c4')); d.line((0,111,255,111),fill=K); d.line((0,112,255,112),fill=c('ffffff'))
for y in range(116,192,5):
    for x in range((y*3)%11,256,11): m.putpixel((x,y),c('cfcfd8'))
d=ImageDraw.Draw(m); d.ellipse((6,148,98,184),fill=c('8b8b94')); save(m,'warm')
def flat(w=80,h=24,seed=3): # a tortilla lying flat, from the side
    i=T.resize((w,h),Image.LANCZOS); i.putalpha(i.getchannel('A').point(lambda v:255 if v>110 else 0)); z,d=blank(w,h+2); d.ellipse((0,2,w-1,h+1),fill=c('c89858'),outline=c('5c3c14')); z.alpha_composite(i); ImageDraw.Draw(z).ellipse((0,0,w-1,h-1),outline=c('5c3c14')); return z
save(flat(),'flat')
i,_=blank(84,46)
for n in range(8): i.alpha_composite(flat(),((n*3)%4,20-n*3+(n==0)))
save(i,'pile')
def base(d,y): # the lower half of the steamer
    slab(d,2,y,132,40,'c3c3cd','f4f4f8','70707c'); d.rectangle((6,y+36,20,y+43),fill=c('3c3c44'),outline=K); d.rectangle((116,y+36,130,y+43),fill=c('3c3c44'),outline=K); slab(d,40,y+14,56,18,'e8e8f0'); t=text('STEAM',8,42,'arialbd'); return t,(47,y+19)
i,d=blank(136,118); d.polygon([(10,4),(125,4),(131,62),(4,62)],fill=c('c3c3cd'),outline=K); d.polygon([(17,10),(118,10),(122,56),(13,56)],fill=c('8b8b94'),outline=c('50505c'))
for x in range(24,118,12):
    for y in range(18,52,10): d.ellipse((x,y,x+3,y+3),fill=c('50505c'))
d.rounded_rectangle((44,0,91,7),3,fill=c('282830'),outline=K); d.line((47,2,88,2),fill=c('70707c'))
d.polygon([(8,62),(127,62),(133,74),(2,74)],fill=c('70707c'),outline=K); d.ellipse((22,59,113,75),fill=c('50505c'),outline=c('3c3c44')); t,p=base(d,74); i.paste(c('2c5c9c'),p,t); save(i,'open')
i,d=blank(136,92); d.rounded_rectangle((3,10,132,50),8,fill=c('d8d8e0'),outline=K); d.line((10,13,125,13),fill=c('ffffff')); d.line((8,16,8,44),fill=c('ffffff')); d.rectangle((4,40,131,47),fill=c('a8a8b4')); d.rounded_rectangle((44,2,91,13),4,fill=c('282830'),outline=K); d.line((48,5,87,5),fill=c('70707c'))
for x in (24,34,102,112): d.rectangle((x,22,x+4,30),fill=c('50505c'),outline=K)
t,p=base(d,48); i.paste(c('2c5c9c'),p,t); save(i,'shut')

# --- the menu picture -----------------------------------------------------------------------------------------------------------
def icon(s):
    q=4; i=Image.new('RGBA',(s*q,s*q)); d=ImageDraw.Draw(i); d.rounded_rectangle((0,0,s*q-1,s*q-1),s*2//3,fill=c('78b838'),outline=c('8c8c96'),width=4)
    for y in range(s*2,s*q-6,8):
        for x in range(8,s*q-8,8):
            if (x+y)//8%2: d.rectangle((x,y,x+3,y+3),fill=c('a0d460'))
    z,_=blank(96,96); w=parcel('crispy').rotate(-28,Image.NEAREST,True); z.alpha_composite(w,((96-w.width)//2,(96-w.height)//2))
    i.alpha_composite(z.resize((round(s*q*0.94),)*2,Image.LANCZOS),(round(s*q*0.03),)*2); return i.resize((s,s),Image.LANCZOS)
icon(96).save(D/'r_icon_wraps.png'); icon(72).save(D/'r_small_wraps.png')
Z=Image.new('RGB',(1500,1150),(90,130,90)); x=y=r=0
for f in sorted(list(D.glob('r_wraps_*.png'))+[D/'r_icon_wraps.png',D/'r_small_wraps.png'],key=lambda f:Image.open(f).height):
    p=Image.open(f).convert('RGBA')
    if x+p.width>1500: x=0; y+=r+4; r=0
    Z.paste(p,(x,y),p); x+=p.width+5; r=max(r,p.height)
Z.save('work/b32/wraps/preview.png')
