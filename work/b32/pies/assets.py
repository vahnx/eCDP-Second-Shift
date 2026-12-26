# Pictures of the Apple Pies in Modern. Run from the project root: python work/b32/pies/assets.py
# Drawn here at the DS's own size (256 x 192) and saved at twice that, into this chat's copy. Nothing is copied from a photo.
# From the DS game itself: the frier, the bench beside it and the wire basket.
import math,random
from pathlib import Path
from PIL import Image,ImageDraw
S=Path('outputs/source/en'); D=Path('work/b32/copies/pies/en')
K=(0,0,0,255)
def c(h,a=255): return tuple(int(h[i:i+2],16) for i in (0,2,4))+(a,)
def save(i,n): i.resize((i.width*2,i.height*2),0).save(D/('r_pies_'+n+'.png'))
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

# --- pies from above: baked ones have a lattice top, fried ones are smooth with blisters -----------------------
W,H=52,28
#            light     middle    dark      outline   filling
PAL={'raw':('fdf4dc','f0dcae','c8a870','8c7048','e8cc94'),'done':('fbd070','e8a038','a85c18','582c0c','c06818'),'burnt':('6c4428','44281a','20120c','000000','180c08'),
     'fraw':('fbf0d4','ecd6a8','c4a068','8c7048','ecd6a8'),'fried':('f0a840','cc7420','843c10','481c08','a04c14')}
def pie(kind,w=W,h=H):
    hi,md,lo,out,fil=PAL[kind]; i,d=blank(w,h); m=Image.new('L',(w,h)); ImageDraw.Draw(m).rounded_rectangle((0,0,w-1,h-1),5,fill=255); m=m.load(); a=soft(w,h,4,5); b=soft(w,h,3,11)
    ins=lambda x,y: 0<=x<w and 0<=y<h and m[x,y]>0
    fried=kind in('fraw','fried')
    for y in range(h):
        for x in range(w):
            if not ins(x,y): continue
            if not all(ins(x+p,y+q) for p,q in ((1,0),(-1,0),(0,1),(0,-1))): i.putpixel((x,y),c(out)); continue
            t=0.15+0.55*y/h+0.4*(a[x,y]/255-0.5); f=mix(hi,md,t*1.3) if t<0.75 else mix(md,lo,(t-0.75)*2)
            edge=min(x,w-1-x) if fried else min(x,w-1-x,y+1,h-y)
            if edge<5: # crimped with a fork
                f=c(lo) if ((x if edge in (y+1,h-y) and not fried else y)%3==0 and edge<4) else mix(hi,md,0.7)
                if edge==4: f=c(lo)
            elif fried:
                if b[x,y]>178: f=c(hi)
                elif b[x,y]>160: f=c(lo) if kind=='fried' else c(md)
            elif 5<=y<h-5:
                u,v=(x+y)%11,(x-y)%11 # the lattice: holes between two sets of strips
                if u<5 and v<5: f=c(fil) if u and v else c(lo)
            i.putpixel((x,y),f)
    if kind in('raw','fraw'):
        r=random.Random(4)
        for _ in range(26):
            x,y=r.randrange(3,w-3),r.randrange(3,h-3); i.putpixel((x,y),c(r.choice(('ffffff','d8ecfc'))))
    return i
P={k:pie(k) for k in PAL}
for k,i in P.items(): save(i,k)

# --- cartons from above, the open end on the left: ours, with a pie and an apple, no words ----------------------
NEW=('c81c24','f0484c','ffc828','8c1018'); OLD=('f4e8c8','fffaea','2c8c44','b8a070')
def apple(d,x,y,r,f='d8202c',o='701018'):
    d.ellipse((x-r,y-r+1,x,y+r),fill=c(f)); d.ellipse((x-1,y-r+1,x+r,y+r),fill=c(f)); d.line((x-1,y-r+1,x+1,y-r-2),fill=c('5c3410')); d.line((x+2,y-r-1,x+r-1,y-r-2),fill=c('48a838')); d.point((x-r//2,y-1),fill=c('ffffff'))
def deco(i,pal,box):
    x0,y0,x1,y1=box; d=ImageDraw.Draw(i); d.rectangle(box,fill=c(pal[0]),outline=K); d.line((x0+1,y0+1,x1-1,y0+1),fill=c(pal[1])); d.rectangle((x0+1,y1-3,x1-1,y1-1),fill=c(pal[3])); 
    if pal is NEW:
        d.ellipse((x0+7,y0+4,x0+31,y1-5),fill=c(pal[2])); apple(d,x0+19,(y0+y1)//2,6)
        for k in range(3): d.line((x1-20+k*6,y0+5,x1-20+k*6,y1-6),fill=c(pal[2]))
    else:
        d.rectangle((x0+1,y0+4,x1-1,y0+6),fill=c(pal[2])); d.rectangle((x0+1,y1-7,x1-1,y1-5),fill=c(pal[2]))
        for k in range(3): apple(d,x0+11+k*16,(y0+y1)//2,4)
for n,pal in (('box',NEW),('sleeve',OLD)):
    i,d=blank(64,30); d.rectangle((4,10,62,20),fill=c(pal[0]),outline=K); d.line((5,11,61,11),fill=c(pal[1])); d.line((5,15,61,15),fill=c(pal[3])); d.line((14,11,14,19),fill=c(pal[3])); save(i,n+'_flat')
    i,d=blank(64,30); d.polygon([(8,2),(0,0),(0,5),(8,8)],fill=c('e8dcc4'),outline=K); d.polygon([(8,21),(0,24),(0,29),(8,27)],fill=c('e8dcc4'),outline=K); deco(i,pal,(8,1,63,28)); d.polygon([(8,2),(15,4),(15,25),(8,27)],fill=c('3c2414'),outline=K); save(i,n+'_open')
    i,d=blank(64,30)
    if pal is OLD: i.alpha_composite(P['fried'].resize((58,24),0),(3,3))
    deco(i,pal,(8,1,57,28) if pal is OLD else (4,1,60,28)); save(i,n+'_shut'); 
    # standing on the counter, seen from the front
    i,d=blank(46,26); d.polygon([(4,0),(42,0),(45,8),(0,8)],fill=c(pal[1]),outline=K); deco(i,pal,(0,8,45,25)) if False else None
    d.rectangle((0,8,45,25),fill=c(pal[0]),outline=K); d.rectangle((1,22,44,24),fill=c(pal[3])); 
    if pal is NEW: d.ellipse((14,9,31,23),fill=c(pal[2])); apple(d,22,16,5)
    else: d.rectangle((1,10,44,11),fill=c(pal[2])); apple(d,12,17,3); apple(d,23,17,3); apple(d,34,17,3)
    save(i,n+'_front')
i,d=blank(32,54); d.rectangle((0,0,31,53),fill=c(NEW[0]),outline=K); d.line((1,1,30,1),fill=c(NEW[1])); d.rectangle((1,49,30,52),fill=c(NEW[3])); d.ellipse((4,23,27,46),fill=c(NEW[2])); apple(d,15,35,7); save(i,'box_up')
i,d=blank(36,25); d.rectangle((0,0,35,24),fill=c(NEW[0]),outline=K); d.line((1,1,34,1),fill=c(NEW[1])); d.rectangle((1,18,34,23),fill=c(NEW[2])); d.line((1,17,34,17),fill=c(NEW[3])); apple(d,17,20,3); save(i,'box_mini')

# --- trays: from above with baking paper, and small from the front ---------------------------------------------
i,d=blank(128,124); d.rounded_rectangle((0,0,127,123),6,fill=c('9c9ca8'),outline=K); d.rounded_rectangle((2,2,125,121),5,outline=c('e0e0e8')); d.rounded_rectangle((5,5,122,118),4,fill=c('74747f'),outline=c('4c4c56')); d.rectangle((9,9,118,114),fill=c('f8f4e8'),outline=c('c8c0a8')); dither(i,(10,10,118,114),'f0ead8',4); d=ImageDraw.Draw(i); d.polygon([(118,9),(110,9),(118,17)],fill=c('d8d0b8'),outline=c('a8a088')); save(i,'sheet')
i,d=blank(128,124); d.rectangle((0,0,127,123),outline=K); d.rectangle((1,1,126,122),outline=c('c8c8d0')); 
for x in range(6,124,8): d.line((x,2,x,121),fill=c('a8a8b4')); d.line((x+1,2,x+1,121),fill=c('60606c'))
for y in range(20,122,26): d.line((2,y,125,y),fill=c('e0e0e8')); d.line((2,y+1,125,y+1),fill=c('60606c'))
save(i,'wire')
def small(kind,n):
    i,d=blank(88,32); d.polygon([(9,8),(78,8),(87,25),(0,25)],fill=c('f8f4e8'),outline=K); 
    q=P[kind].resize((26,11),Image.LANCZOS) if kind else None
    if q: q.putalpha(q.getchannel('A').point(lambda v:255 if v>110 else 0))
    if n==8: spots=[(x+(12-y)//3,y) for y in (3,14) for x in (6,26,46,66)]; q=P[kind].resize((17,9),Image.LANCZOS) ; q.putalpha(q.getchannel('A').point(lambda v:255 if v>110 else 0))
    else: spots=[(14,5),(48,5),(9,14),(53,14)][:n]
    for p in spots: i.alpha_composite(q,p)
    d.rectangle((0,25,87,30),fill=c('9c9ca8'),outline=K); d.line((1,26,86,26),fill=c('e8e8f0')); return i
for k in ('raw','done','burnt'):
    for n in (4,8): save(small(k,n),f'pan_{k}{n}')
for n in (1,2,3): save(small('done',n),f'pan_done{n}')

# --- the wire basket of the DS with pies standing in it --------------------------------------------------------
wire=ds('h_empty',False); save(wire,'basket')
for k in ('fraw','fried'):
    q=P[k].rotate(90,0,True).resize((13,32),Image.LANCZOS); q.putalpha(q.getchannel('A').point(lambda v:255 if v>110 else 0))
    for n in (1,2,3):
        i,_=blank(*wire.size)
        for j in range(n): i.alpha_composite(q,(16+j*8,40+j%2*2))
        i.alpha_composite(wire); save(i,f'basket_{k}{n}')

# --- tables ------------------------------------------------------------------------------------------------------
def table(wall='55555f',alt='5f5f6a',y=26):
    m,d=blank(256,192,'fbfbfb'); d.rectangle((0,0,255,y),fill=c(wall)); dither(m,(0,0,256,y),alt); d=ImageDraw.Draw(m)
    d.line((0,y,255,y),fill=K); d.line((0,y+1,255,y+1),fill=c('8b8b94')); d.line((0,y+2,255,y+2),fill=K); dither(m,(0,y+3,256,y+6),'d5d5dc'); d=ImageDraw.Draw(m)
    d.rectangle((0,184,255,191),fill=c('b9b9c4')); d.line((0,183,255,183),fill=K); d.line((0,184,255,184),fill=c('ffffff')); d.line((0,188,255,188),fill=c('70707c')); return m,d
def crate(kind): # the freezer box, open, with pies
    i,d=blank(88,104); d.polygon([(6,0),(81,0),(87,18),(0,18)],fill=c('b88850'),outline=K); d.rectangle((0,14,87,103),fill=c('d8ac70'),outline=K); d.rectangle((6,19,81,82),fill=c('6c4820'),outline=c('4c3010'))
    for y in range(3):
        for x in range(1): i.alpha_composite(P[kind],(10+x+y*3,22+y*15)); i.alpha_composite(P[kind],(24-y*2,28+y*15))
    d=ImageDraw.Draw(i); d.rectangle((1,83,86,102),fill=c('e4bc84')); d.line((1,83,86,83),fill=c('f8dcac')); apple(d,43,93,6); d.rectangle((8,87,28,99),fill=c('5cb4e8'),outline=c('2c6c9c'))
    for a in range(3): 
        p,q=5*math.cos(a*math.pi/3),5*math.sin(a*math.pi/3); d.line((18-p,93-q,18+p,93+q),fill=c('ffffff'))
    return i
m,d=table(); m.alpha_composite(crate('raw'),(8,56)); save(m,'lay')
m,d=table(); save(m,'pack')
b=ds('p_16'); t=b.crop((170,40,171,126)).resize((52,86)); b.paste(t,(84,40)); save(b,'bench')
q=crate('fraw').resize((66,78),Image.LANCZOS); q.putalpha(q.getchannel('A').point(lambda v:255 if v>110 else 0)); save(q,'crate')
save(ds('p_6'),'frier'); save(ds('p_9'),'frying')

# --- the oven, shut and open -------------------------------------------------------------------------------------
def oven(is_open):
    m,d=blank(256,192,'4c6c9c'); 
    for y in range(192):
        for x in range(256):
            if (x+y)%6==0: m.putpixel((x,y),c('587aac'))
    d.rectangle((0,150,255,191),fill=c('fbfbfb')); d.line((0,149,255,149),fill=K); d.line((0,150,255,150),fill=c('b9b9c4')); dither(m,(0,151,256,155),'d5d5dc'); d=ImageDraw.Draw(m)
    d.rectangle((60,144,74,150),fill=c('44444c'),outline=K); d.rectangle((190,144,204,150),fill=c('44444c'),outline=K)
    slab(d,48,3,168,143,'d0d0d8'); d.rectangle((51,6,212,38),fill=c('c81c24'),outline=c('701018')); d.rectangle((54,9,108,35),fill=c('14141c'),outline=K)
    d.rectangle((55,42,209,140),fill=c('b4b4c0'),outline=K); d.rectangle((60,46,204,132),fill=c('2c1008'),outline=K)
    for k,f in enumerate(('401808','5c240c','7c340c','98440c')): d.rectangle((64,50+k*20,200,68+k*20),fill=c(f)); dither(m,(64,66+k*20,201,70+k*20),'401808',3)
    d=ImageDraw.Draw(m)
    for y in (76,112): d.line((61,y,203,y),fill=c('c8c8d0')); d.line((61,y+1,203,y+1),fill=c('50505c'))
    if is_open:
        d.polygon([(209,42),(234,50),(234,148),(209,140)],fill=c('9c9ca8'),outline=K); d.polygon([(214,52),(229,57),(229,137),(214,131)],fill=c('6c7c8c'),outline=K)
    return m
m=oven(True); save(m,'oven_open'); save(oven(False),'oven')
i,d=blank(155,99) # the door with its window, over the tray
d.rectangle((0,0,154,98),outline=K); 
for k in range(1,9): d.rectangle((k,k,154-k,98-k),outline=c('d0d0d8' if k<8 else '50505c'))
d.line((1,1,153,1),fill=c('ffffff')); d.rectangle((9,9,145,89),fill=(255,150,40,46),outline=K)
for k in (0,4): d.line((24+k,60,50+k,20),fill=(255,255,255,120))
d.rounded_rectangle((52,91,102,96),2,fill=c('50505c'),outline=K); save(i,'door')

# --- the warmer: one shelf from the front to the back, and the bin ---------------------------------------------
m,d=table(y=8); slab(d,2,14,252,104,'c8c8d0'); d.rectangle((6,18,249,36),fill=c('c81c24'),outline=c('701018')); d.rectangle((6,38,249,112),fill=c('5c3414'),outline=K)
for k,f in enumerate(('fcb040','e08c28','b86820','905018')): d.rectangle((7,39+k*4,248,42+k*4),fill=c(f))
d.rectangle((7,104,248,111),fill=c('a8a8b4')); d.line((7,104,248,104),fill=c('ffffff')); save(m,'warmer')
def bin_(w,h):
    i,d=blank(w,h); d.polygon([(3,8),(w-4,8),(w-8,h-1),(7,h-1)],fill=c('70707c'),outline=K); d.rounded_rectangle((0,1,w-1,10),3,fill=c('9c9ca8'),outline=K); d.rectangle((6,4,w-7,7),fill=c('1c1c24'))
    for x in range(12,w-10,8): d.line((x,14,x+(w//2-x)//9,h-5),fill=c('50505c'))
    return i
save(bin_(50,52),'bin')

# --- the board of the lunch shift: freezer, oven, rack, warmer, bin, counter -----------------------------------------
m,d=blank(256,192,'4c6c9c'); dither(m,(0,0,256,140),'587aac',6); d=ImageDraw.Draw(m)
slab(d,2,2,56,74,'a8d0ec','ffffff','5c8cb0'); d.line((4,39,55,39),fill=c('5c8cb0'))
slab(d,62,2,90,74,'d0d0d8'); d.rectangle((65,5,148,20),fill=c('c81c24'),outline=c('701018')); d.rectangle((86,7,126,18),fill=c('14141c')); d.rectangle((66,24,147,71),fill=c('b4b4c0'),outline=K); d.rectangle((70,28,143,66),fill=c('7c340c'),outline=K); d.rectangle((71,29,142,40),fill=c('401808')); d.line((71,58,142,58),fill=c('c8c8d0'))
for y in (0,37):
    d.line((156,y+34,252,y+34),fill=K); d.rectangle((156,y+35,252,y+37),fill=c('c8c8d0')); d.line((156,y+38,252,y+38),fill=K)
d.rectangle((154,2,157,76),fill=c('9c9ca8'),outline=K); d.rectangle((250,2,253,76),fill=c('9c9ca8'),outline=K)
slab(d,2,79,198,61,'c8c8d0'); d.rectangle((4,81,197,137),fill=c('5c3414'),outline=K); d.rectangle((5,82,196,84),fill=c('fcb040')); d.rectangle((5,107,196,110),fill=c('a8a8b4')); d.rectangle((5,111,196,113),fill=c('fcb040')); d.rectangle((5,134,196,136),fill=c('a8a8b4'))
d.rectangle((0,142,255,191),fill=c('dcc8ac')); dither(m,(0,142,256,150),'c8b090'); d=ImageDraw.Draw(m); d.line((0,141,255,141),fill=K); d.rectangle((0,180,255,191),fill=c('fbfbfb')); d.line((0,179,255,179),fill=K); d.line((0,186,255,186),fill=c('b9b9c4')); save(m,'board'); save(bin_(48,56),'bin_board')

# --- people at the counter ---------------------------------------------------------------------------------------
def head(k):
    hair,skin,shirt,style=[('5c3010','fcd0a4','8c2430',1),('241c1c','d8985c','3c78c0',0),('e0b048','fcdcb8','48a050',2),('302420','8c5830','e8a020',0),('b04818','fcd0a4','7048a8',1),('c8c8cc','f4c8a0','447080',0)][k]
    q=4; i=Image.new('RGBA',(36*q,40*q)); d=ImageDraw.Draw(i); L=lambda *a:[v*q for v in a]; O=dict(outline=K,width=q)
    if style: d.rounded_rectangle(L(7,3,29,28 if style==1 else 22),8*q,fill=c(hair),**O)
    if style==2: d.ellipse(L(3,8,11,22),fill=c(hair),**O); d.ellipse(L(25,8,33,22),fill=c(hair),**O)
    d.rounded_rectangle(L(3,27,33,46),7*q,fill=c(shirt),**O); d.rectangle(L(15,23,21,29),fill=c(skin)); d.polygon(L(13,27,23,27,18,32),fill=c(skin))
    d.ellipse(L(8.5,5,27.5,26),fill=c(skin),**O); d.pieslice(L(8,2.5,28,21),180,360,fill=c(hair),outline=K,width=q); d.polygon(L(9,11,20,11,11,16),fill=c(hair)); d.polygon(L(27,11,19,11,26,15),fill=c(hair))
    for x in (13.5,22.5): d.ellipse(L(x-1.2,14.5,x+1.2,18.5),fill=c('301c14'))
    d.arc(L(14.5,17,21.5,22.5),25,155,fill=c('b04038'),width=q)
    i=i.resize((36,40),Image.LANCZOS); i.putalpha(i.getchannel('A').point(lambda v:255 if v>110 else 0)); return i
for k in range(6): save(head(k),f'head{k}')

# --- the menu picture --------------------------------------------------------------------------------------------
def icon(s):
    q=4; i=Image.new('RGBA',(s*q,s*q)); d=ImageDraw.Draw(i); d.rounded_rectangle((0,0,s*q-1,s*q-1),s*2//3,fill=c('78b83c'),outline=c('8c8c96'),width=4)
    for y in range(s*2,s*q-6,8):
        for x in range(8,s*q-8,8):
            if (x+y)//8%2: d.rectangle((x,y,x+3,y+3),fill=c('9cd460'))
    z,_=blank(48,48); p=P['done'].resize((42,22),0).rotate(20,0,True); z.alpha_composite(p,(z.width//2-p.width//2+3,1))
    b,e=blank(40,20); deco(b,NEW,(0,0,39,19)); z.alpha_composite(b,(4,26)); e=ImageDraw.Draw(z); e.ellipse((9,29,22,42),fill=c(NEW[2])); e.rectangle((23,28,41,42),fill=c(NEW[0]))
    for x in (28,33,38): e.line((x,30,x,40),fill=c(NEW[2]))
    apple(e,15,36,5); i.alpha_composite(z.resize((s*q,s*q),0)); return i.resize((s,s),Image.LANCZOS)
icon(96).save(D/'r_icon_pies.png'); icon(72).save(D/'r_small_pies.png')
F=sorted(D.glob('r_pies_*.png'))+[D/'r_icon_pies.png',D/'r_small_pies.png']
Z=Image.new('RGB',(1560,1560),(90,130,90)); x=y=r=0
for f in sorted(F,key=lambda f:Image.open(f).height):
    p=Image.open(f).convert('RGBA')
    if x+p.width>1560: x=0; y+=r+4; r=0
    Z.paste(p,(x,y),p); x+=p.width+5; r=max(r,p.height)
Z.save('work/b32/pies/preview.png'); print(len(F),'pictures')
