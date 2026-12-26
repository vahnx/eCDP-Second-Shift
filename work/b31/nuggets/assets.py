# Pictures of the Chicken McNuggets in Modern. Run from the project root: python work/b31/nuggets/assets.py
# Drawn here at the DS's own size (256 x 192) and saved at twice that, into this chat's copy. Nothing is copied from a photo.
# From the DS game itself: the frier, the bench, the holding cabinet (its lowest shelves say NUGG) and the wire basket.
import math,random
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
S=Path('outputs/source/en'); D=Path('work/b31/copies/nuggets/en')
K=(0,0,0,255); rnd=random.Random(7)
def c(h,a=255): return tuple(int(h[i:i+2],16) for i in (0,2,4))+(a,)
def save(i,n): i.resize((i.width*2,i.height*2),0).save(D/('r_nuggets_'+n+'.png')); print(n,i.size)
def blank(w,h,f=None): i=Image.new('RGBA',(w,h),c(f) if f else (0,0,0,0)); return i,ImageDraw.Draw(i)
def ds(name,low=True):
    i=Image.open(S/(name+'.png')).convert('RGBA')
    if low: i=i.crop((0,i.height-384,512,i.height))
    return i.resize((i.width//2,i.height//2),0)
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

# --- the four shapes: ball, bell, boot, bow tie -----------------------------------------------------------------
W,H=19,16
def shape(k):
    q=8; i=Image.new('L',(W*q,H*q)); d=ImageDraw.Draw(i)
    e=lambda x0,y0,x1,y1: d.ellipse((x0*q,y0*q,x1*q,y1*q),fill=255)
    p=lambda *a: d.polygon([(x*q,y*q) for x,y in a],fill=255)
    if k==0: e(2,0.6,17,15.4)
    if k==1: e(4.5,0.5,14.5,11); p((4.5,6),(14.5,6),(18,13),(1,13)); e(0.6,9.5,18.4,15.5)
    if k==2: e(1,0.6,10.5,10); p((1,5),(10.5,5),(11.5,8),(11,15),(2,15)); e(1,7.5,18.4,15.5)
    if k==3: e(0.6,1.4,9.6,14.6); e(9.4,1.4,18.4,14.6); p((6,3.5),(13,3.5),(13,12.5),(6,12.5))
    return i.resize((W,H),Image.LANCZOS).point(lambda v:255 if v>120 else 0)
def nugget(k,kind):
    m=shape(k).load(); i,d=blank(W,H); a=soft(W,H,3,k*5+1); b=soft(W,H,5,k*7+2)
    ins=lambda x,y: 0<=x<W and 0<=y<H and m[x,y]>0
    pal={'raw':('f8e6b4','e0bc74','b08444','fffbe8'),'done':('f0b048','c87820','70380c','ffd888')}[kind]
    for y in range(H):
        for x in range(W):
            if not ins(x,y): continue
            rim=not all(ins(x+p,y+r) for p,r in ((1,0),(-1,0),(0,1),(0,-1)))
            near=not all(ins(x+p,y+r) for p,r in ((2,0),(0,2),(1,2),(2,1)))
            t=a[x,y]/255*0.5+(y/H)*0.55
            f=mix(pal[0],pal[1],t)
            if near: f=mix(pal[1],pal[2],0.35)
            if b[x,y]>165 and y<H*0.6: f=c(pal[3])
            if kind=='done' and (x*7+y*11+k)%17==0: f=c('b0601c')
            if kind=='raw' and (x*5+y*9+k)%13==0: f=c('ffffff')
            i.putpixel((x,y),c('4c2408' if kind=='done' else '7c5c34') if rim else f)
    return i
N={(k,t):nugget(k,t) for k in range(4) for t in ('raw','done')}
for (k,t),i in N.items(): save(i,f'{t}{k}')

def heap(w,h,kind,many,seed,scale=1.0,gap=True):
    # Nuggets one over the other, cut to the size asked for
    i,_=blank(w,h); r=random.Random(seed)
    for n in range(many):
        p=N[r.randrange(4),kind].rotate(r.choice((0,90,180,270)),0,True)
        if scale!=1: p=p.resize((max(1,round(p.width*scale)),max(1,round(p.height*scale))),Image.LANCZOS); p.putalpha(p.getchannel('A').point(lambda v:255 if v>110 else 0))
        x=r.randrange(-2,max(1,w-p.width+3)); y=round((n/many)*(h-p.height)) + r.randrange(-1,2); q=Image.new('RGBA',(w,h)); q.paste(p,(x,max(0,min(h-p.height,y)))); i.alpha_composite(q)
    return i

# --- the wire basket of the DS, empty and with nuggets behind its wires ------------------------------------------
wire=ds('h_empty',False)
body=[(17,40),(43,40),(41,76),(15,76)]
def basket(kind,many,top,seed=3,frost=False):
    i,_=blank(*wire.size); m=Image.new('L',wire.size); ImageDraw.Draw(m).polygon([(16,top),(43,top),(41,76),(14,76)],fill=255)
    h,_=blank(*wire.size); h.paste(heap(29,78-top,kind,many,seed,0.62),(14,top))
    if frost: # frozen together: pale, hardly any gaps
        g=ImageDraw.Draw(h)
        for n in range(60):
            x,y=rnd.randrange(15,42),rnd.randrange(top+1,76)
            if h.getpixel((x,y))[3]: h.putpixel((x,y),c(rnd.choice(('ffffff','e8f4fc','d0e8f8'))))
    i.paste(h,(0,0),m); i.alpha_composite(wire); return i
save(wire,'basket'); save(basket('raw',26,52,frost=True),'basket_ice'); save(basket('raw',30,46,5),'basket_raw'); save(basket('done',30,46,5),'basket_done')
for n,t in enumerate((68,61,54)): save(basket('raw',8+8*n,t,4,True),f'basket_fill{n}')

# --- the bag, shut and torn open -------------------------------------------------------------------------------
def bag(is_open):
    i,d=blank(62,54); d.polygon([(4,5),(57,3),(60,48),(55,53),(6,52),(1,47)],fill=c('dcebf8'),outline=K)
    a=soft(62,54,5,9)
    for y in range(5,51):
        for x in range(4,57):
            if a[x,y]>150: i.putpixel((x,y),c('f4faff'))
            elif a[x,y]<70: i.putpixel((x,y),c('b8d0e8'))
    w=heap(46,15,'raw',14,8,0.6); i.alpha_composite(w,(8,33))
    d=ImageDraw.Draw(i); d.rectangle((7,12,54,31),fill=c('d01c24'),outline=c('801018')); d.rectangle((9,14,52,29),outline=c('f8c830'))
    f=ImageFont.truetype('C:/Windows/Fonts/arialbd.ttf',72); t=Image.new('L',(480,110)); ImageDraw.Draw(t).text((240,55),'NUGGETS',font=f,fill=255,anchor='mm'); t=t.resize((48,11),Image.LANCZOS).point(lambda v:255 if v>105 else 0); i.paste(c('ffffff'),(7,16),t)
    if is_open:
        d.polygon([(4,5),(57,3),(57,9),(50,7),(43,10),(36,7),(28,10),(20,7),(12,10),(4,8)],fill=c('8ca8c4'),outline=K)
    else:
        d.line((5,8,56,6),fill=c('8ca8c4')); d.rectangle((8,4,53,7),fill=c('ffffff'),outline=c('8ca8c4'))
    return i
b=bag(False); save(b,'bag'); save(bag(True).rotate(125,Image.NEAREST,True),'bag_tip')

# --- the bench beside the frier: the DS's, without the tray for fish -------------------------------------------
m=ds('p_16'); s=m.crop((170,40,171,126)).resize((52,86)); m.paste(s,(84,40)); save(m,'bench')
save(ds('p_6'),'frier'); save(ds('p_9'),'frying')

# --- the holding cabinet with room on the right NUGG shelf -----------------------------------------------------
m=ds('p_uhc2'); save(m,'cabinet')
d=ImageDraw.Draw(m); d.rectangle((84,89,152,92),fill=c('101010')); d.rectangle((84,93,152,102),fill=c('2e2e2e')); save(m,'cabinet_gap')

# --- the wire tray: small from the front, large from above -----------------------------------------------------
G=('e4c460','b08c20','6c5008','f8e8a0')
def small(full):
    i,d=blank(70,42); d.polygon([(8,8),(61,8),(69,34),(64,41),(5,41),(0,34)],fill=c(G[1]),outline=K); d.polygon([(12,11),(57,11),(63,31),(6,31)],fill=c(G[2]),outline=c('3c2c04'))
    if full:
        h=heap(54,24,'done',34,full,0.72); q=Image.new('L',(70,42)); ImageDraw.Draw(q).polygon([(12,6),(57,6),(63,30),(6,30)],fill=255); w,_=blank(70,42); w.paste(h,(8,6)); i.paste(w,(0,0),Image.composite(w.getchannel('A'),Image.new('L',(70,42)),q))
    else:
        for x in range(12,60,5): d.line((x,12,x+(x-35)//7,30),fill=c('c8c8d0'))
        for y in (16,21,26): d.line((10,y,59,y),fill=c('9c9ca8'))
    d.polygon([(1,32),(68,32),(64,40),(5,40)],fill=c(G[0]),outline=K); d.line((4,33,65,33),fill=c(G[3])); d.rounded_rectangle((20,33,49,38),2,fill=c('2e2e2e'),outline=K); return i
save(small(0),'tray_empty'); save(small(5),'tray')
i,d=blank(126,126); d.rounded_rectangle((0,0,125,125),8,fill=c(G[1]),outline=K); d.rounded_rectangle((2,2,123,123),7,outline=c(G[0])); d.line((8,1,117,1),fill=c(G[3])); d.rounded_rectangle((7,7,118,118),4,fill=c('5c4818'),outline=K); dither(i,(9,9,117,117),'66521e',4); d=ImageDraw.Draw(i)
for x in range(13,116,9): d.line((x,8,x,117),fill=c('8c8c98')); d.line((x+1,8,x+1,117),fill=c('403008'))
for y in range(17,116,18): d.line((8,y,117,y),fill=c('c4c4cc')); d.line((8,y+1,117,y+1),fill=c('403008'))
save(i,'wire')

# --- the four sauces: a pot with a foil lid, seen a little from above ----------------------------------------------
POT={'bbq':('8c2814','c0502c'),'sour':('f08030','ffb870'),'mustard':('d8a818','f8dc60'),'honey':('f8c048','ffe8a0')}
def pot(k,s=1):
    q=6; w,h=28,24; i=Image.new('RGBA',(w*q,h*q)); d=ImageDraw.Draw(i); L=lambda *a: [v*q for v in a]
    a,b=POT[k]
    d.polygon([(x*q,y*q) for x,y in ((2,9),(26,9),(22,22),(6,22))],fill=c('e8e8f0'),outline=K,width=q); d.line(L(5,12,8,21),fill=c('ffffff'),width=q)
    d.rounded_rectangle(L(0.5,1,27.5,14),3*q,fill=c(a),outline=K,width=q); d.rounded_rectangle(L(2,2.4,26,12.6),2*q,outline=c(b),width=q)
    if k=='bbq': d.polygon([(x*q,y*q) for x,y in ((14,3),(18,7.5),(17,11),(11,11),(10,7.5),(12,8))],fill=c('ffb030')); d.polygon([(x*q,y*q) for x,y in ((14,7),(16,9.5),(14,11),(12,9.5))],fill=c('fff0a0'))
    if k=='sour': d.ellipse(L(9.5,3.2,18.5,11.8),fill=c('78b428')); d.pieslice(L(9.5,3.2,18.5,11.8),90,270,fill=c('d8202c')); d.ellipse(L(10.8,4.4,17.2,10.6),outline=c('ffffff'),width=q//2)
    if k=='mustard':
        d.ellipse(L(9,3,19,12),fill=c('a8201c')); d.ellipse(L(12,5.4,16,9.6),fill=c('fff0a0'))
    if k=='honey':
        for x,y in ((11.2,7.5),(16.8,7.5)): d.polygon([((x+3*math.cos(n*math.pi/3))*q,(y+3.8*math.sin(n*math.pi/3))*q) for n in range(6)],fill=c('e08c10'),outline=c('9c5404'),width=q//2)
    i=i.resize((w,h),Image.LANCZOS); i.putalpha(i.getchannel('A').point(lambda v:255 if v>110 else 0)); return i
for k in POT: save(pot(k),'pot_'+k)

# --- boxes for 4, 6, 10 and 20: open (lid behind, base in front), shut, and small with the number ------------------
RE,YE='c81c24','ffc828'
def number(n,h):
    f=ImageFont.truetype('C:/Windows/Fonts/ariblk.ttf',h*8); t=Image.new('L',(h*20,h*12)); ImageDraw.Draw(t).text((h*10,h*6),str(n),font=f,fill=255,anchor='mm'); t=t.crop(t.getbbox()); return t.resize((max(1,round(t.width*h/t.height)),h),Image.LANCZOS).point(lambda v:255 if v>115 else 0)
def lid(i,box,n,h):
    x0,y0,x1,y1=box; d=ImageDraw.Draw(i); d.rectangle(box,fill=c(YE),outline=K); d.rectangle((x0+1,y1-(y1-y0)//4,x1-1,y1-1),fill=c(RE)); d.line((x0+1,y0+1,x1-1,y0+1),fill=c('fff0a0'))
    t=number(n,h); r=max(t.width,t.height)//2+4; X,Y=(x0+x1)//2,y0+(y1-y0)*2//5; d.ellipse((X-r,Y-r,X+r,Y+r),fill=c('ffffff'),outline=c(RE)); i.paste(c(RE),(X-t.width//2,Y-t.height//2),t)
SIZE={4:(48,42),6:(66,42),10:(104,42),20:(104,66)} # the base, whose floor starts 5 in from the edge
for n,(w,h) in SIZE.items():
    L=min(h,54); i,d=blank(w,L+h); 
    d.polygon([(3,0),(w-4,0),(w-1,L-1),(0,L-1)],fill=c('f4ead0'),outline=K); d.polygon([(8,4),(w-9,4),(w-7,L-5),(6,L-5)],fill=c('fbf6e6'),outline=c('d8c8a0'))
    d.rectangle((0,L,w-1,L+h-1),fill=c('e8dab8'),outline=K); d.rectangle((4,L+4,w-5,L+h-5),fill=c('c8b484'),outline=c('9c8858')); d.rectangle((5,L+7,w-6,L+h-6),fill=c('fbf6e6')); d.rectangle((1,L+h-4,w-2,L+h-2),fill=c(RE)); save(i,f'open{n}')
    i,d=blank(w,h+4); lid(i,(0,0,w-1,h-1),n,14 if h>50 else 11); d.rectangle((0,h-1,w-1,h+3),fill=c('901018'),outline=K); save(i,f'shut{n}')
    w2,h2=round(w*0.62),round(h*0.55)+6; i,d=blank(w2,h2+9); lid(i,(0,0,w2-1,h2-1),n,9); d.rectangle((0,h2-1,w2-1,h2+8),fill=c(RE),outline=K); d.line((1,h2,w2-2,h2),fill=c('f05860')); save(i,f'box{n}')

# --- the packing table: four bins of sauce at the back ----------------------------------------------------------
m,d=blank(256,192,'fbfbfb'); d.rectangle((0,0,255,45),fill=c('55555f')); dither(m,(0,0,256,45),'5f5f6a'); d=ImageDraw.Draw(m)
d.line((0,45,255,45),fill=K); d.line((0,46,255,46),fill=c('8b8b94')); d.line((0,47,255,47),fill=K); dither(m,(0,48,256,51),'d5d5dc'); d=ImageDraw.Draw(m)
for n,k in enumerate(POT):
    x=6+62*n; slab(d,x,3,58,40,'c3c3cd','eeeef2','70707c'); d.rectangle((x+3,6,x+54,28),fill=c('4c4c56'),outline=K); t,_=blank(256,192)
    for r in range(3):
        for q in range(3-r%2): t.alpha_composite(pot(k),(x+(-3 if r%2==0 else 8)+q*19,-4+r*7+2))
    w=t.crop((x+4,7,x+54,28)); m.paste(w,(x+4,7),w); d=ImageDraw.Draw(m); d.rectangle((x+3,30,x+54,40),fill=c('ffffff'),outline=c('70707c'))
d.rectangle((0,184,255,191),fill=c('b9b9c4')); d.line((0,183,255,183),fill=K); d.line((0,184,255,184),fill=c('ffffff')); d.line((0,188,255,188),fill=c('70707c')); save(m,'table')

# --- the menu picture --------------------------------------------------------------------------------------------
def icon(s):
    q=4; i=Image.new('RGBA',(s*q,s*q)); d=ImageDraw.Draw(i); d.rounded_rectangle((0,0,s*q-1,s*q-1),s*2//3,fill=c('5cb4e8'),outline=c('8c8c96'),width=4)
    for y in range(s*2,s*q-6,8):
        for x in range(8,s*q-8,8):
            if (x+y)//8%2: d.rectangle((x,y,x+3,y+3),fill=c('88ccf4'))
    z,_=blank(48,48)
    for k,x,y in ((3,6,6),(0,22,4),(1,14,12),(2,27,12),(0,4,15)): z.alpha_composite(N[k,'done'],(x,y))
    e=ImageDraw.Draw(z); e.polygon([(3,24),(45,24),(42,44),(6,44)],fill=c(RE),outline=K); e.line((4,25,44,25),fill=c('f05860')); e.ellipse((17,27,30,40),fill=c(YE)); z.paste(c(RE),(19,30),number(6,8).crop((0,0,9,8))) 
    z.alpha_composite(pot('bbq').resize((17,14),Image.LANCZOS),(31,33))
    p=z.resize((s*q,s*q),0); i.alpha_composite(p); return i.resize((s,s),Image.LANCZOS)
icon(96).save(D/'r_icon_nuggets.png'); icon(72).save(D/'r_small_nuggets.png')
# a sheet to look at
F=[f for f in sorted(D.glob('r_nuggets_*.png'))+[D/'r_icon_nuggets.png',D/'r_small_nuggets.png']]
Z=Image.new('RGB',(1500,1300),(90,130,90)); x=y=r=0
for f in sorted(F,key=lambda f:Image.open(f).height):
    p=Image.open(f).convert('RGBA')
    if x+p.width>1500: x=0; y+=r+4; r=0
    Z.paste(p,(x,y),p); x+=p.width+5; r=max(r,p.height)
Z.save('work/b31/nuggets/preview.png')
