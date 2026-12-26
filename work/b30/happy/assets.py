# Pictures of Happy Meal in Modern. Run from the project root: python work/b30/happy/assets.py
# All drawn here at the DS's own size (256 x 192) and saved at twice that, into this chat's copy of the project.
# The box follows what crew videos show (RESEARCH.md): red, a yellow smile, brown inside, two arches as each handle. Toys are invented.
import math,sys
from pathlib import Path
from PIL import Image,ImageDraw
D=Path('work/b30/copies/happy/en')
SHOW=Path('work/b30/happy/shots'); SHOW.mkdir(parents=True,exist_ok=True)
K=(0,0,0,255); ALL=[]
RED='d81e2c'; REDL='f04850'; REDD='9c1020'; YEL='ffc81e'; YELD='c88808'; KR='c89a64'; KRL='dcb47e'; KRD='a07444'; KRX='805830'
def c(h,a=255): return tuple(int(h[i:i+2],16) for i in (0,2,4))+(a,)
def save(i,n): i.resize((i.width*2,i.height*2),0).save(D/(n+'.png')); ALL.append((n,i))
def blank(w,h,f=None): i=Image.new('RGBA',(w,h),c(f) if f else (0,0,0,0)); return i,ImageDraw.Draw(i)
def slab(d,x,y,w,h,f,hi='ffffff',lo='8b8b94',o=K):
    d.rectangle((x,y,x+w-1,y+h-1),fill=c(f),outline=c(o) if isinstance(o,str) else o)
    d.line((x+1,y+1,x+w-2,y+1),fill=c(hi)); d.line((x+1,y+1,x+1,y+h-2),fill=c(hi))
    d.line((x+2,y+h-2,x+w-2,y+h-2),fill=c(lo)); d.line((x+w-2,y+2,x+w-2,y+h-2),fill=c(lo))
def dither(i,box,f,k=2):
    for y in range(box[1],box[3]):
        for x in range(box[0],box[2]):
            if (x+y)%k==0: i.putpixel((x,y),c(f))
def handle(i,x0,y,w,h=13,inside=False):
    # Two arches side by side standing on a line that ends at y; the holes stay open.
    d=ImageDraw.Draw(i); f,e=(KR,KRX) if inside else (YEL,YELD)
    a=w//2
    for k in (0,1):
        q=(x0+k*a,y-h,x0+k*a+a,y+h)
        d.pieslice(q,180,360,fill=K); d.pieslice((q[0]+1,q[1]+1,q[2]-1,q[3]-1),180,360,fill=c(f))
        d.arc((q[0]+1,q[1]+1,q[2]-1,q[3]-1),270,360,fill=c(e))
        b=max(2,round(a*0.19)); m=(q[0]+b+1,q[1]+b,q[2]-b-1,q[3]-b); d.pieslice(m,180,360,fill=K)
        d.pieslice((m[0]+1,m[1]+1,m[2]-1,m[3]-1),180,360,fill=(0,0,0,0))
    d.rectangle((x0,y-1,x0+2*a,y),fill=c(f))
def smile(d,x,y,w,h):
    d.arc((x-w/2,y-h*1.4,x+w/2,y+h*0.6),25,155,fill=c(YEL),width=3)
    for s in (-1,1): d.line((x+s*w*0.47-2,y-h*0.05,x+s*w*0.47+2,y-h*0.35 if s<0 else y+h*0.0),fill=c(YEL),width=2)
def smile2(d,x,y,w,h):
    # A wide smile with a short bar across each end.
    for t in range(-20,21):
        u=t/20; px=x+u*w/2; py=y+h*(1-u*u)
        d.rectangle((px-1,py-1,px+1,py+1),fill=c(YEL))
    for s in (-1,1):
        px=x+s*w/2; d.line((px-3,y-s*0-1+(-2 if s>0 else 2)*-1,px+3,y-1+(-2 if s>0 else 2)),fill=c(YEL),width=2)

W,H,DEEP=76,54,30
def poly(d,p,f,o=K): d.polygon([(round(x),round(y)) for x,y in p],fill=c(f),outline=c(o) if isinstance(o,str) else o)
def tube(t):
    # The sleeve, from flat (t=0) to open (t=1). Walls turn about their creases, as a real one does.
    i,d=blank(150,120); a=t*math.pi/2; s=math.sin(a)
    dx=52*math.cos(a); dy=-DEEP*s; x0=8; y0=116; ins=6*s
    F=[(x0,y0),(x0+W,y0),(x0+W,y0-H),(x0,y0-H)]
    B=[(x0+dx+ins,y0+dy),(x0+dx+W-ins,y0+dy),(x0+dx+W-ins,y0+dy-H),(x0+dx+ins,y0+dy-H)]
    handle(i,round(B[3][0])+8,round(B[3][1]),round(B[2][0]-B[3][0])-16,inside=True)
    d=ImageDraw.Draw(i)
    poly(d,B,KR)
    if t>0: # the left wall from inside
        poly(d,[F[3],B[3],B[0],F[0]],KRD)
    if t==1: poly(d,[F[2],B[2],B[1],F[1]],KRD)
    else: poly(d,[F[2],B[2],B[1],F[1]],REDD if t>0 else RED)
    if t<1: # the slit for the flap, on the side panel
        m=lambda u,v:(F[1][0]+(B[1][0]-F[1][0])*u,F[1][1]+(B[1][1]-F[1][1])*u-H*v)
        d.line((m(.25,.62),m(.5,.52),m(.75,.62)),fill=c(REDL if t else REDD))
    back=i.copy()
    front=Image.new('RGBA',i.size); fd=ImageDraw.Draw(front)
    poly(fd,F,RED); fd.line((x0+1,y0-H+1,x0+W-1,y0-H+1),fill=c(REDL)); fd.line((x0+1,y0-H+1,x0+1,y0-2),fill=c(REDL))
    fd.line((x0+2,y0-1,x0+W-1,y0-1),fill=c(REDD)); fd.line((x0+W-1,y0-H+2,x0+W-1,y0-1),fill=c(REDD))
    smile2(fd,x0+W/2,y0-30,40,12)
    handle(front,x0+8,y0-H,W-16)
    return back,front
for k,t in enumerate((0,.3,.55,.8)):
    b,f=tube(t); b.alpha_composite(f); save(b,f'r_happy_tube{k}')
b,f=tube(1); save(b,'r_happy_back'); save(f,'r_happy_front')
# the folds at the sides: they point outwards until their tips are locked into the slits
EAR={}
for n in ('l','r'):
    i,d=blank(25,34); poly(d,[(18,28),(24,2),(24,33)],REDD); poly(d,[(18,28),(24,2),(3,17)],REDL); d.line((5,17,18,26),fill=c(RED)); d.line((3,17,18,28),fill=K)
    j,d=blank(25,34); poly(d,[(18,28),(24,2),(24,33)],REDD); poly(d,[(16,28),(20,18),(21,28)],REDL)
    if n=='r': i=i.transpose(0); j=j.transpose(0)
    EAR[n]=i; save(i,'r_happy_ear_'+n); save(j,'r_happy_ear_'+n+'_in')
def shut(k=1.0,name='r_happy_shut'):
    # Closed: the roof leans back to a ridge where the two handles meet.
    i,d=blank(150,120); x0,y0=8,116
    handle(i,x0+14,y0-H-24-2,W-28,inside=True); 
    d=ImageDraw.Draw(i)
    poly(d,[(x0,y0-H),(x0+W,y0-H),(x0+W-7,y0-H-25),(x0+7,y0-H-25)],REDL)
    d.line((x0+2,y0-H-1,x0+W-2,y0-H-1),fill=c(RED)); 
    for q in range(4): d.line((x0+9,y0-H-23+q*6,x0+W-9,y0-H-23+q*6),fill=c('e43440'))
    poly(d,[(x0,y0),(x0+W,y0),(x0+W,y0-H),(x0,y0-H)],RED)
    d.line((x0+1,y0-H+1,x0+W-1,y0-H+1),fill=c(REDL)); d.line((x0+1,y0-H+1,x0+1,y0-2),fill=c(REDL))
    d.line((x0+2,y0-1,x0+W-1,y0-1),fill=c(REDD)); d.line((x0+W-1,y0-H+2,x0+W-1,y0-1),fill=c(REDD))
    smile2(d,x0+W/2,y0-30,40,12)
    j=Image.new('RGBA',i.size); handle(j,x0+12,y0-H-23,W-24); i.alpha_composite(j)
    return i
S=shut(); save(S,'r_happy_shut')
def small():
    # For the tray, about half as big, drawn again so that lines stay clean.
    i,d=blank(46,52)
    j=Image.new('RGBA',i.size); handle(j,7,14,30,9,True); i.alpha_composite(j,(1,-0))
    j=Image.new('RGBA',i.size); 
    d=ImageDraw.Draw(i); poly(d,[(1,26),(44,26),(40,13),(5,13)],REDL); d.line((3,25,42,25),fill=c(RED))
    poly(d,[(1,51),(44,51),(44,26),(1,26)],RED); d.line((2,27,43,27),fill=c(REDL)); d.line((2,27,2,49),fill=c(REDL)); d.line((3,50,43,50),fill=c(REDD)); d.line((43,28,43,50),fill=c(REDD))
    for t in range(-10,11):
        u=t/10; px=22+u*11; py=34+7*(1-u*u); d.rectangle((px-.5,py-.5,px+.5,py+.5),fill=c(YEL))
    d.line((9,34,12,33),fill=c(YEL)); d.line((32,33,35,34),fill=c(YEL))
    j=Image.new('RGBA',i.size); handle(j,8,15,28,9); i.alpha_composite(j)
    return i
save(small(),'r_happy_small')

# --- looking down into the box: its bottom, not flat yet and flat ---
def inside(n):
    i,d=blank(140,130)
    O=[(2,2),(137,2),(137,127),(2,127)]; I=[(26,24),(113,24),(113,105),(26,105)]
    for q,f in ((0,KRL),(1,KR),(2,KRL),(3,KRD)):
        poly(d,[O[q],O[(q+1)%4],I[(q+1)%4],I[q]],f)
    for g in (0,1): d.rectangle((2-g,2-g,137+g,127+g),outline=c(RED) if g==0 else K)
    x0,y0,x1,y1=27,25,112,104
    if n==2:
        d.rectangle((x0,y0,x1,y1),fill=c(KRL)); m=(y0+y1)//2
        d.line((x0,m,54,m),fill=c(KRX)); d.line((86,m,x1,m),fill=c(KRX))
        d.line((54,m,54,m-9),fill=c(KRX)); d.line((54,m-9,86,m-9),fill=c(KRX)); d.line((86,m-9,86,m),fill=c(KRX))
        d.line((x0,m+1,54,m+1),fill=c('eccc9c')); d.line((86,m+1,x1,m+1),fill=c('eccc9c'))
        for a in ((x0,y0,46,m),(x1,y0,94,m),(x0,y1,46,m),(x1,y1,94,m)): d.line(a,fill=c(KR))
    else:
        gap=16 if n==0 else 7
        d.rectangle((x0,y0,x1,y1),fill=c('2c2430')); m=(y0+y1)//2
        poly(d,[(x0,y0),(x1,y0),(x1-8,m-gap),(88,m-gap),(84,m-gap+9),(56,m-gap+9),(52,m-gap),(x0+8,m-gap)],KRL if n else KR)
        poly(d,[(x0,y1),(x1,y1),(x1-8,m+gap),(x0+8,m+gap)],KR if n else KRD)
        poly(d,[(x0,y0),(x0+15,m-6),(x0+15,m+6),(x0,y1)],KRD); poly(d,[(x1,y0),(x1-15,m-6),(x1-15,m+6),(x1,y1)],KRD)
        for y in range(y0,m-gap,6): d.line((x0+18,y+2,x1-18,y+2),fill=c(KRD if n==0 else KR))
    d.rectangle((26,24,113,105),outline=c(KRX))
    return i
for n in range(3): save(inside(n),f'r_happy_in{n}')

# --- what goes in ---
def burger(f,l,dk,mark):
    i,d=blank(34,26); d.ellipse((1,3,32,25),fill=c(f),outline=K); d.rectangle((3,14,30,19),fill=c(f))
    d.chord((3,4,30,20),180,360,fill=c(l)); d.arc((1,3,32,25),20,160,fill=c(dk),width=2); d.arc((1,3,32,25),0,360,fill=K)
    d.polygon([(11,8),(17,2),(23,8),(17,12)],fill=c(f),outline=c(dk)); d.line((17,3,17,11),fill=c(dk)); d.line((6,17,13,13),fill=c(dk)); d.line((28,17,21,13),fill=c(dk))
    d.rectangle((11,17,22,20),fill=c(mark)); return i
save(burger('f2f2f6','ffffff','b4b4c4','d81e2c'),'r_happy_burger')
save(burger('ffd23c','ffe682','c88c10','d81e2c'),'r_happy_cheese')
i,d=blank(32,27); poly(d,[(3,9),(28,9),(31,3),(0,3)],'f4d8a0'); poly(d,[(1,9),(30,9),(28,26),(3,26)],'e8b45c'); d.line((3,10,28,10),fill=c('ffdc98')); d.line((4,25,27,25),fill=c('b07828'))
for p in (6,13,20): d.ellipse((p,3,p+7,9),fill=c('d08828'),outline=c('804c10'))
d.rectangle((11,13,20,22),fill=c('ffffff'),outline=c('b07828')); d.line((14,15,14,18),fill=c(RED)); d.line((14,18,18,18),fill=c(RED)); d.line((17,15,17,21),fill=c(RED)); save(i,'r_happy_nuggets')
i,d=blank(28,38)
for k in range(8):
    x=4+k*2+(k%2); y=(k*7)%9; d.rectangle((x,y,x+3,22),fill=c('ffd050' if k%2 else 'f4b830'),outline=c('b87010'))
poly(d,[(2,14),(8,17),(19,17),(25,14),(22,37),(5,37)],'fafafa'); poly(d,[(4,29),(23,29),(22,37),(5,37)],RED); d.line((5,18,7,28),fill=c('d0d0da')); d.arc((8,19,14,31),180,360,fill=c(YEL),width=2); d.arc((13,19,19,31),180,360,fill=c(YEL),width=2); save(i,'r_happy_fries')
i,d=blank(32,30); d.rounded_rectangle((1,1,30,28),3,fill=c('d4f0c8'),outline=K); d.rectangle((2,2,29,6),fill=c('38a040')); d.rectangle((2,25,29,27),fill=c('38a040'))
for x,y in ((5,9),(15,8),(9,16),(18,16)): d.chord((x,y,x+10,y+9),200,380,fill=c('fff8d8'),outline=c('88a058')); d.arc((x,y,x+10,y+9),200,380,fill=c('d02830'))
save(i,'r_happy_apple')
i,d=blank(13,40); d.rounded_rectangle((1,1,11,38),2,fill=c('48c8c0'),outline=K); d.rectangle((2,2,10,5),fill=c('c8f4f0')); d.rectangle((2,34,10,37),fill=c('c8f4f0')); d.line((3,7,3,32),fill=c('a0ece4')); d.ellipse((3,15,9,21),fill=c('f05078'),outline=c('a01840')); d.point((5,17),fill=c('ffd0d8')); d.line((6,13,8,12),fill=c('207838')); save(i,'r_happy_yogurt')
i,d=blank(24,17); poly(d,[(1,4),(22,4),(19,16),(4,16)],'eeeef4'); d.ellipse((1,1,22,7),fill=c('8a3418'),outline=K); d.line((6,3,13,2),fill=c('d07848')); d.rectangle((7,9,16,13),fill=c('a03c18')); save(i,'r_happy_sauce')

# --- toys, all invented, each in a clear bag ---
def bag(num):
    i,d=blank(34,36); d.rounded_rectangle((1,1,32,34),3,fill=c('cfe4f4',235),outline=K); d.rectangle((2,2,31,5),fill=c('8cb4d8')); 
    for x in range(3,31,3): d.point((x,3),fill=c('ffffff'))
    return i,d
def gloss(d): d.line((4,9,4,28),fill=c('ffffff')); d.line((5,30,9,32),fill=c('ffffff'))
i,d=bag(1) # robot
d.line((17,7,17,10),fill=K); d.point((17,7),fill=c(RED)); d.rectangle((11,10,23,18),fill=c('5890e0'),outline=K); d.rectangle((13,12,15,14),fill=c('fff080')); d.rectangle((19,12,21,14),fill=c('fff080')); d.line((14,16,20,16),fill=K)
d.rectangle((10,20,24,28),fill=c('3068c0'),outline=K); d.rectangle((14,22,20,25),fill=c('ffb030')); d.rectangle((7,20,9,26),fill=c('a8c4f0'),outline=K); d.rectangle((25,20,27,26),fill=c('a8c4f0'),outline=K); d.rectangle((11,29,15,32),fill=c('404870'),outline=K); d.rectangle((19,29,23,32),fill=c('404870'),outline=K); gloss(d); save(i,'r_happy_toy1')
i,d=bag(2) # dinosaur
poly(d,[(9,14),(13,9),(20,9),(23,12),(23,16),(17,17),(19,22),(25,26),(28,22),(29,27),(24,31),(10,31),(9,24)],'50b848'); d.rectangle((13,12,14,13),fill=K); d.line((18,14,22,14),fill=c('206820')); poly(d,[(12,20),(16,20),(17,29),(12,29)],'d8f0a0','d8f0a0')
for p in ((20,20),(23,23)): d.point(p,fill=c('207028'))
for x in (12,20): d.rectangle((x,30,x+3,33),fill=c('389030'),outline=K)
gloss(d); save(i,'r_happy_toy2')
i,d=bag(3) # rocket
poly(d,[(17,6),(22,13),(22,26),(12,26),(12,13)],'f4f4f8'); poly(d,[(17,6),(21,12),(13,12)],RED); d.ellipse((14,14,20,20),fill=c('60c8f0'),outline=K); poly(d,[(12,20),(7,28),(12,26)],RED); poly(d,[(22,20),(27,28),(22,26)],RED); poly(d,[(14,27),(20,27),(17,33)],'ffb020','e06010'); gloss(d); save(i,'r_happy_toy3')
i,d=bag(0) # one soft piece for the smallest
pts=[]
for k in range(10):
    r=13 if k%2==0 else 7; a=-math.pi/2+k*math.pi/5; pts.append((17+r*math.cos(a),20+r*math.sin(a)))
poly(d,pts,'ffd84c'); d.line(pts+[pts[0]],fill=c('e09818'),width=2); d.rectangle((13,17,14,19),fill=K); d.rectangle((20,17,21,19),fill=K); d.arc((13,18,21,25),20,160,fill=K); d.point([(12,22),(22,22)],fill=c('f07860')); gloss(d); save(i,'r_happy_toy0')

# --- drinks ---
i,d=blank(20,44); d.rectangle((6,1,13,6),fill=c('2868c8'),outline=K); poly(d,[(6,7),(13,7),(18,14),(18,42),(1,42),(1,14)],'fafaff'); d.rectangle((2,20,17,34),fill=c('58a0f0')); d.polygon([(2,28),(5,25),(9,28),(13,25),(17,28),(17,34),(2,34)],fill=c('ffffff')); d.line((2,22,17,22),fill=c('a8d0fc')); d.line((3,15,3,40),fill=c('ffffff')); d.line((16,15,16,41),fill=c('c0c8e0')); save(i,'r_happy_milk')
i,d=blank(24,42); d.line((16,8,19,0),fill=c('ffffff'),width=2); slab(d,2,8,20,34,'70c040','b8e890','388020'); d.ellipse((6,17,16,27),fill=c('e03030'),outline=c('801018')); d.line((11,17,13,14),fill=c('603010')); d.point((8,20),fill=c('ffb0b0')); d.rectangle((4,32,19,37),fill=c('f8f8e0')); save(i,'r_happy_juice')
i,d=blank(18,46); d.rectangle((5,1,12,5),fill=c('e8f4ff'),outline=K); poly(d,[(5,6),(12,6),(16,12),(16,45),(1,45),(1,12)],'a8dcf8'); d.rectangle((2,19,15,31),fill=c('2090d8')); d.line((4,25,7,23),fill=c('ffffff')); d.line((7,23,10,26),fill=c('ffffff')); d.line((10,26,13,24),fill=c('ffffff')); d.line((3,12,3,43),fill=c('ffffff')); save(i,'r_happy_water')

# --- stations ---
def counter(i,y):
    d=ImageDraw.Draw(i); d.rectangle((0,y,255,191),fill=c('d2d2da')); dither(i,(0,y,256,192),'dadae2'); d.line((0,y,255,y),fill=c('ffffff')); d.line((0,y-1,255,y-1),fill=K)
i,d=blank(256,192,'55555f'); dither(i,(0,0,256,40),'5f5f6a'); counter(i,40) # folding
d=ImageDraw.Draw(i); d.rectangle((92,62,247,184),fill=c('b8bcc8'),outline=c('70747f')); dither(i,(93,63,247,184),'c2c6d0'); d=ImageDraw.Draw(i)
for k in range(9): d.rectangle((6,176-k*5,80,180-k*5),fill=c(RED if k%2 else 'e8343e'),outline=c('600810')); d.line((8,177-k*5,78,177-k*5),fill=c(REDL))
d.rectangle((4,182,82,185),fill=c('8b8b94'))
# a notice on the wall: flat, open, handles together, sides locked
slab(d,6,3,244,34,'fbfbfb')
b,f=tube(1); j=b.copy(); j.alpha_composite(f); tu=Image.new('RGBA',(170,120)); tu.alpha_composite(EAR['l'],(0,34)); tu.alpha_composite(EAR['r'],(87,34)); tu.alpha_composite(S,(10,0))
for k,q in enumerate((tube(0)[0],j,tu,S)):
    if k==0: q.alpha_composite(tube(0)[1])
    q=q.crop(q.getbbox()); q=q.resize((round(q.width*28/92),round(q.height*28/92)),Image.LANCZOS); i.alpha_composite(q,(38+60*k-q.width//2,34-q.height))
    if k: d=ImageDraw.Draw(i); d.polygon([(3+60*k+2,17),(3+60*k+9,21),(3+60*k+2,25)],fill=c('db2079'))
save(i,'r_happy_fold')
i,d=blank(256,192,'fbfbfb'); counter(i,52); d=ImageDraw.Draw(i)
slab(d,2,0,252,50,'6a6a76','9a9aa8','3c3c46'); d.rectangle((6,3,249,42),fill=c('4a2c20'),outline=K); dither(i,(7,4,249,16),'8a4a20'); dither(i,(7,16,249,30),'6a3820',3) # warm shelf
d=ImageDraw.Draw(i); d.rectangle((6,2,249,4),fill=c('ffa040')); d.rectangle((6,39,249,42),fill=c('b9b9c4'),outline=K)
for x in (66,128,190): d.line((x,5,x,38),fill=c('2c1810'))
slab(d,3,58,76,130,'c3d8e8','ffffff','7088a0'); 
for y in (62,104,146): d.rectangle((8,y,73,y+37),fill=c('8ca8c0'),outline=c('405870')); d.line((9,y+1,72,y+1),fill=c('5c7890'))
slab(d,178,58,75,130,'f0c840','ffe890','b08818')
for x in (182,216):
    for y in (62,126): d.rectangle((x,y,x+33,y+57),fill=c('fff4d0'),outline=c('906c10'))
save(i,'r_happy_pack')
i,d=blank(256,192,'fbfbfb'); counter(i,128); d=ImageDraw.Draw(i)
slab(d,12,-2,232,120,'d5d5dc'); d.rectangle((20,6,235,108),fill=c('28486c'),outline=K); dither(i,(21,7,235,40),'36608c'); dither(i,(21,40,235,70),'305478',3); d=ImageDraw.Draw(i)
for x in (92,163): d.rectangle((x,6,x+2,108),fill=c('b9b9c4'),outline=K)
d.rectangle((20,55,235,58),fill=c('d5dde8'),outline=K); d.rectangle((20,105,235,109),fill=c('d5dde8'),outline=K)
save(i,'r_happy_cold')

# --- menu icon, 72 x 72 px: the closed box with a toy looking out behind it ---
def icon():
    i,d=blank(36,36)
    j=Image.new('RGBA',i.size); handle(j,8,11,18,8,True); i.alpha_composite(j)
    d=ImageDraw.Draw(i); poly(d,[(1,18),(32,18),(29,10),(4,10)],REDL); poly(d,[(1,35),(32,35),(32,18),(1,18)],RED); d.line((2,19,31,19),fill=c(REDL)); d.line((2,34,31,34),fill=c(REDD)); d.line((31,20,31,34),fill=c(REDD))
    for t in range(-9,10):
        u=t/9; px=17+u*9; py=24+5*(1-u*u); d.rectangle((px-.5,py-.5,px+.5,py+.5),fill=c(YEL))
    j=Image.new('RGBA',i.size); handle(j,7,11,20,9); i.alpha_composite(j); return i
save(icon(),'r_small_happy')

# contact sheet to look at
w=1500; sheet=Image.new('RGBA',(w,1500),(90,130,120,255)); x=y=h=0
for n,i in ALL:
    i=i.resize((i.width*2,i.height*2),0)
    if x+i.width>w: x=0; y+=h+6; h=0
    sheet.alpha_composite(i,(x,y)); x+=i.width+6; h=max(h,i.height)
sheet.crop((0,0,w,y+h)).save(SHOW/'art.png'); print(len(ALL),'pictures')
