# Pictures of Li'L Donuts in Modern. Run from the project root: python work/b31/donuts/assets.py
# All drawn here at the DS's own size and saved at twice that, into this chat's copy of the project. Nothing from photos or the DS.
# Icing, filling and toppings follow the published descriptions (RESEARCH.md); shapes, station, box and bag are ours.
import math,random
from pathlib import Path
from PIL import Image,ImageDraw
D=Path('work/b31/copies/donuts/en'); SHOW=Path('work/b31/donuts/shots'); SHOW.mkdir(parents=True,exist_ok=True)
K=(0,0,0,255); ALL=[]
def c(h,a=255): return tuple(int(h[i:i+2],16) for i in (0,2,4))+(a,)
def save(i,n,own=False): i.resize((i.width*2,i.height*2),0).save(D/((n if own else 'r_donuts_'+n)+'.png')); ALL.append((n,i))
def blank(w,h,f=None): i=Image.new('RGBA',(w,h),c(f) if f else (0,0,0,0)); return i,ImageDraw.Draw(i)
def slab(d,x,y,w,h,f,hi='ffffff',lo='8b8b94'):
    d.rectangle((x,y,x+w-1,y+h-1),fill=c(f),outline=K)
    d.line((x+1,y+1,x+w-2,y+1),fill=c(hi)); d.line((x+1,y+1,x+1,y+h-2),fill=c(hi))
    d.line((x+2,y+h-2,x+w-2,y+h-2),fill=c(lo)); d.line((x+w-2,y+2,x+w-2,y+h-2),fill=c(lo))
def dither(i,box,f,k=2):
    for y in range(box[1],box[3]):
        for x in range(box[0],box[2]):
            if (x+y)%k==0: i.putpixel((x,y),c(f))
# --- donuts: light from the upper left, five tones each, dark to light -------------------------------------
DOUGH=['8a4a14','b06a24','cc8a3a','e0a654','f0c47c']; GLAZE=['94541c','bc7a30','dca050','f0c078','fff0c8']; FRIT=['5c2c0c','804418','a86428','c88440','ecc084']
CHOC=['2c1208','40200f','5a3018','744426','a87850']; MAPLE=['945818','b87830','d49848','e4b468','f8dca0']; PINK=['c8487c','e0689c','f48cb8','fcacd0','ffe0ee']
SUGAR=['c8bcb0','e0d8d0','f0ece8','fafafa','ffffff']; COOKIE=[]
RAIN=['e8283c','2c78e0','fce040','38b048','ffffff','f08020']
def tone(p,l,x,y):
    v=max(0,min(3.999,(l+0.25)*3.3)); n=int(v)
    if v-n>0.72 and (x+y)%2==0: n=min(4,n+1)
    return c(p[n])
def height(x,y,ring):
    # height of the dough at a place, middle 0, edge 1; and the place across the tube
    r=math.hypot(x,y)
    if ring:
        t=(r-0.63)/0.37
        return math.sqrt(1-t*t)*0.55 if abs(t)<1 else None
    return (1-r**2.6)**0.5*0.62 if r<1 else None
def donut(w=40,ring=False,ice=None,dough=DOUGH,sugar=0,top='',drip=0,line=None,hole=None,seed=3,puff=1.0,only=False):
    # only: just what lies on the dough, to be drawn over it
    h=round(w*0.88); i,d=blank(w,h); rx=(w/2-1)*puff; ry=(h/2-1)*puff; cx=(w-1)/2; cy=(h-1)/2; R=random.Random(seed); px=i.load()
    waves=[(R.uniform(0.012,0.035),n,R.uniform(0,6.3)) for n in (5,8,11)]
    grain={}
    for y in range(h):
        for x in range(w):
            u,v=(x-cx)/rx,(y-cy)/ry; z=height(u,v,ring)
            if z is None: continue
            e=0.05; zx=height(u+e,v,ring); zy=height(u,v+e,ring); zx=0 if zx is None else zx; zy=0 if zy is None else zy
            nx,ny=(z-zx)/e,(z-zy)/e; n=math.sqrt(nx*nx+ny*ny+1); l=(-0.45*nx-0.6*ny+0.75)/n
            a=math.atan2(v,u); r=math.hypot(u,v); rim=0.84+sum(k*math.sin(n_*a+o) for k,n_,o in waves); inner=0.40-sum(k*math.sin(n_*a+o) for k,n_,o in waves)*0.6
            iced=ice and r<rim and (not ring or r>inner)
            if iced:
                f=tone(ice,l+0.08,x,y)
                if r>rim-0.07 or ring and r<inner+0.07: f=c(ice[1 if l<0.75 else 2])
            else:
                if only and not sugar: continue
                l2=l
                if dough is DOUGH and 0.86<r<0.93 and not ring: f=c(DOUGH[4] if l>0.4 else DOUGH[3]) # the pale belt of a fried donut
                else: f=tone(dough,l2-0.05,x,y)
                if only: f=(0,0,0,0)
            if sugar and R.random()<[0,0.28,0.62,0.93][sugar] and r<0.97: f=tone(SUGAR,l+0.1,x,y)
            if f[3]: px[x,y]=f
    if not only: # a dark line round it
        src=i.copy(); s=src.load()
        for y in range(h):
            for x in range(w):
                if s[x,y][3] and any(not(0<=x+a<w and 0<=y+b<h) or not s[x+a,y+b][3] for a,b in ((1,0),(-1,0),(0,1),(0,-1))): px[x,y]=c('4a2408')
    if top=='sprinkles':
        spots=[]
        for t in range(4000):
            u,v=R.uniform(-.8,.8),R.uniform(-.8,.8); r=math.hypot(u,v)
            if not (0.47<r<0.76): continue
            x,y=round(cx+u*rx),round(cy+v*ry)
            if any(abs(x-a)+abs(y-b)<4*w/40 for a,b in spots): continue
            spots.append((x,y)); o=R.choice([(1,0),(0,1),(1,1),(1,-1)]) if w>24 else (0,0); f=c(R.choice(RAIN))
            d.line((x,y,x+o[0],y+o[1]),fill=f)
    if line:
        n=7; p=[]
        for k in range(n+1):
            v=-0.62+1.24*k/n; q=math.sqrt(max(0,0.72**2-v*v)); p.append((cx+(q if k%2 else -q)*rx,cy+v*ry))
        d.line(p,fill=c(line),width=1 if w<34 else 2)
    if hole: # where the filling went in
        x,y=round(cx),round(cy+ry*0.8); s=max(1,round(w/16)); d.ellipse((x-s-1,y-s,x+s+1,y+s),fill=c('5a2c0c')); d.ellipse((x-s,y-s,x+s,y+s-1),fill=c(hole))
    return i
def fritter(w):
    h=round(w*0.88); i,d=blank(w,h); R=random.Random(8); px=i.load(); cx,cy=(w-1)/2,(h-1)/2
    b=[(R.uniform(-.55,.55),R.uniform(-.5,.5),R.uniform(.2,.34)) for _ in range(16)]
    for y in range(h):
        for x in range(w):
            u,v=(x-cx)/(w/2-1),(y-cy)/(h/2-1); a=math.atan2(v,u); r=math.hypot(u,v)
            if r>0.93+0.07*math.sin(6*a+1)*math.cos(3*a): continue
            l=0.35
            for p,q,s in b:
                t=math.hypot(u-p,v-q)/s
                if t<1: l=max(l,0.95-0.55*t-(0.35*((u-p)+(v-q))/s))
            f=tone(FRIT,l-0.12,x,y)
            if l>0.93 or R.random()<0.03: f=c('fff0cc')
            px[x,y]=f
    s=i.copy().load()
    for y in range(h):
        for x in range(w):
            if s[x,y][3] and any(not(0<=x+a<w and 0<=y+b_<h) or not s[x+a,y+b_][3] for a,b_ in ((1,0),(-1,0),(0,1),(0,-1))): px[x,y]=c('3c1c08')
    return i
CUST='ffe07c'; CARA='d08838'; JAM='d81e3c'
def finished(k,w):
    return {'boston':lambda:donut(w,ice=CHOC,line='c08050',hole=CUST),'maple':lambda:donut(w,ice=MAPLE,line='fffaf0',hole=CARA),'jelly':lambda:donut(w,sugar=3,hole=JAM),
        'sprinkle':lambda:donut(w,ring=True,ice=PINK,top='sprinkles'),'glazed':lambda:donut(w,ring=True,ice=GLAZE,dough=GLAZE),'fritter':lambda:fritter(w)}[k]()
KINDS=['boston','maple','jelly','sprinkle','glazed','fritter']
for k in KINDS: save(finished(k,30),k); save(finished(k,20),k+'_s')
for n,p in enumerate((0.90,0.94,0.98,1.0)): save(donut(40,puff=p),'round%d'%n)
save(donut(40,ring=True),'ring')
for n,p in (('choc',CHOC),('maple',MAPLE)): save(donut(40,ice=p,only=True),'on_'+n)
save(donut(40,ring=True,ice=PINK,only=True),'on_pink')
i=donut(40,ring=True,ice=PINK,top='sprinkles',only=True); save(i,'on_sprinkles')
for n in (1,2,3): save(donut(40,sugar=n,only=True),'on_sugar%d'%n)
for n,f in (('custard',CUST),('caramel',CARA),('jam',JAM)):
    i,d=blank(9,6); d.ellipse((0,0,8,5),fill=c('5a2c0c')); d.ellipse((1,0,7,4),fill=c(f)); d.point((3,1),fill=K if 0 else c('ffffff')); save(i,'dot_'+n)
# --- stations -------------------------------------------------------------------------------------------------
def room():
    i,d=blank(256,192,'dfe6ea')
    for x in range(0,256,16): d.line((x,0,x,110),fill=c('c6d0d6'))
    for y in range(-2,110,16): d.line((0,y,256,y),fill=c('c6d0d6')); d.line((0,y+1,256,y+1),fill=c('f4f8fa'))
    d.rectangle((0,109,255,191),fill=c('d2d2dc')); dither(i,(0,112,256,192),'dadae4'); d.line((0,108,256,108),fill=K); d.line((0,109,256,109),fill=c('ffffff')); d.line((0,110,256,110),fill=c('ffffff'))
    return i,d
def rack(d,x,y,w,h):
    slab(d,x,y,w,h,'b4b8c4','f0f2f8','787c8c'); d.rectangle((x+4,y+4,x+w-5,y+h-5),fill=c('8c90a0'),outline=c('5c6070')); 
    for q in range(x+9,x+w-6,6): d.line((q,y+5,q,y+h-6),fill=c('a4a8b8'))
def tray(marks=True):
    i,d=blank(216,78); d.rounded_rectangle((0,2,215,77),6,fill=c('70748a')); d.rounded_rectangle((0,0,215,73),6,fill=c('c0c4d0'),outline=K); d.rounded_rectangle((2,2,213,71),5,outline=c('ffffff'))
    d.rounded_rectangle((6,5,209,68),3,fill=c('fdfaf0'),outline=c('888ca0'))
    for y in range(9,66,6):
        for x in range(10+(y//6%2)*3,207,6): d.point((x,y),fill=c('ece4cc'))
    for k in range(3):
        x=42+66*k; d.ellipse((x-19,13,x+19,45),outline=c('d8c89c')) if marks else 0
        d.rectangle((x-31,51,x+31,67),fill=c('ffffff'),outline=c('606478'))
    return i
save(tray(),'tray')
i,d=room(); rack(d,10,8,112,92); rack(d,134,8,112,92); save(i,'prep')
i,d=room() # the filling machine: three tanks with a window, three nozzles
slab(d,20,2,216,62,'c4c8d4','ffffff','80849a')
for k,(f,l) in enumerate(((CUST,'fff4c0'),(CARA,'eab070'),(JAM,'f46478'))):
    x=62+66*k; d.rectangle((x-25,7,x+25,37),fill=c('30344a'),outline=K); d.rectangle((x-23,14,x+23,35),fill=c(f)); d.line((x-23,13,x+23,13),fill=c(l)); d.line((x-20,16,x-20,32),fill=c(l)); d.line((x-19,16,x-19,26),fill=c(l))
    d.rectangle((x-27,41,x+27,57),fill=c('ffffff'),outline=c('606478'))
    d.rectangle((x-7,64,x+7,69),fill=c('9094a4'),outline=K); d.rectangle((x-3,69,x+3,80),fill=c('e4e8f0'),outline=K); d.line((x-1,70,x-1,79),fill=c('ffffff'))
save(i,'fill')
def bowl(d,x,y,p,flat=False):
    if flat:
        d.rounded_rectangle((x-30,y-26,x+30,y+26),4,fill=c('b0b4c4'),outline=K); d.rounded_rectangle((x-28,y-24,x+28,y+22),3,outline=c('ffffff')); d.rounded_rectangle((x-26,y-22,x+26,y+20),2,fill=c(p[2]),outline=c('70748a')); return
    d.ellipse((x-30,y-16,x+30,y+34),fill=c('8c90a4'),outline=K); d.ellipse((x-30,y-24,x+30,y+22),fill=c('d8dce8'),outline=K); d.arc((x-28,y-22,x+28,y+20),150,300,fill=c('ffffff'))
    d.ellipse((x-26,y-20,x+26,y+18),fill=c(p[1]),outline=c('50546a')); d.ellipse((x-24,y-16,x+24,y+17),fill=c(p[2])); d.arc((x-18,y-11,x+16,y+11),190,300,fill=c(p[4])); d.arc((x-10,y-6,x+10,y+6),20,140,fill=c(p[1]))
i,d=room(); X=(33,97,160,223)
for x,p in zip(X,(CHOC,MAPLE,PINK)): bowl(d,x,50,p)
bowl(d,223,54,SUGAR,True); R=random.Random(4)
for _ in range(150):
    x,y=R.randint(199,247),R.randint(34,72); d.point((x,y),fill=c(R.choice(['ffffff','ffffff','d8d0c8'])))
for x in X: d.rectangle((x-30,88,x+30,104),fill=c('ffffff'),outline=c('606478'))
save(i,'ice')
for n,p in (('choc',CHOC),('maple',MAPLE),('pink',PINK),('sugar',SUGAR)): # what covers the lower half of a donut in the bowl
    i,d=blank(48,22); d.pieslice((0,-22,47,21),0,180,fill=c(p[2])); 
    for x in range(1,47): 
        t=round(2*math.sin(x/3.5)); d.line((x,0,x,t),fill=(0,0,0,0)); 
        if i.getpixel((x,max(0,t)+1))[3]: d.point((x,max(0,t)),fill=c(p[4]))
    save(i,'dip_'+n)
i,d=room(); d.rounded_rectangle((12,14,116,82),5,fill=c('b0b4c4'),outline=K); d.rounded_rectangle((14,16,114,78),4,outline=c('ffffff')); d.rectangle((18,20,110,74),fill=c('f4ecdc'),outline=c('70748a')); R=random.Random(5)
for _ in range(520):
    x,y=R.randint(20,107),R.randint(22,71); o=R.choice([(2,0),(0,2),(1,1),(1,-1)]); d.line((x,y,x+o[0],y+o[1]),fill=c(R.choice(RAIN)))
slab(d,134,72,108,14,'a87848','d8ac78','744c24')
for x in (64,161,215): d.rectangle((x-27,88,x+27,104),fill=c('ffffff'),outline=c('606478'))
save(i,'top')
i,d=blank(48,20); d.pieslice((0,-22,47,19),0,180,fill=c('f4ecdc')); R=random.Random(6)
for _ in range(120):
    x,y=R.randint(3,43),R.randint(1,15)
    if (x-23)**2/440+y*y/300<0.8: o=R.choice([(2,0),(0,2),(1,1)]); d.line((x,y,x+o[0],y+o[1]),fill=c(R.choice(RAIN)))
save(i,'dip_sprinkles')
for n,p in (('choc',CHOC),('white',['c8b890','e4d8b8','f8f0dc','fffaf0','ffffff'])): # squeeze bottles, standing and tipped over
    i,d=blank(24,56); d.polygon([(11,1),(12,1),(15,13),(8,13)],fill=c('f0f0f4'),outline=K); d.rectangle((5,13,18,18),fill=c('db2079' if n=='choc' else '2c78c0'),outline=K)
    d.rounded_rectangle((2,18,21,55),4,fill=c(p[2]),outline=K); d.line((5,22,5,50),fill=c(p[4])); d.line((6,22,6,38),fill=c(p[3])); d.line((19,24,19,51),fill=c(p[1]))
    save(i,'bottle_'+n); save(i.transpose(Image.ROTATE_180),'squeeze_'+n)
# the display case above, the counter below
i,d=blank(256,192,'d2d2dc'); dither(i,(0,112,256,192),'dadae4'); slab(d,3,0,250,112,'50546c','a0a4bc','2c3044'); d.rectangle((8,3,247,106),fill=c('fff0cc'))
for r in range(2):
    y=3+52*r; dither(i,(9,y,248,y+10),'ffffff'); d.rectangle((8,y+35,247,y+51),fill=c('b0b4c4')); d.line((8,y+35,247,y+35),fill=c('ffffff')); d.line((8,y+34,247,y+34),fill=c('c8a868'))
    for k in range(3): x=11+80*k; d.rectangle((x-1,y+36,x+75,y+50),fill=c('ffffff'),outline=c('606478'))
    for k in (1,2): x=8+80*k; d.line((x,y,x,y+34),fill=c('b89c68')); d.line((x+1,y,x+1,y+34),fill=c('ffffff'))
for q in range(0,26): d.point((236-q,8+q),fill=c('ffffff')); d.point((230-q//2,8+q//2),fill=c('ffffff'))
d.line((0,112,256,112),fill=K); d.line((0,113,256,113),fill=c('ffffff')); save(i,'case')
# --- bags: a small one for each donut, a big one round them (a reviewer's account; the look is ours) ---------------
RED='d81e2c'; REDD='9c1020'; REDL='f04850'; YEL='ffc81e'
def arches(d,x,y): # 12 x 9
    for k in (0,1): d.arc((x+k*5,y,x+k*5+6,y+18),180,360,fill=c(YEL)); d.arc((x+k*5+1,y+1,x+k*5+5,y+18),180,360,fill=c('e0a000'))
def bag(w,h,state,big):
    # open: with its back edge showing; front: only what stands before the donuts; shut: folded over
    i,d=blank(w,h); m=7 if big else 5; f,l,dk=('fffaf0','ffffff','dcd0b8') if big else ('f4e4c4','fff8e4','d0b88c')
    if state=='open': d.polygon([(0,m),(4,0),(w-5,0),(w-1,m)],fill=c('a89468'),outline=K)
    top=0 if state=='shut' else m
    d.rectangle((0,top,w-1,h-1),fill=c(f),outline=K); d.line((1,top+1,1,h-2),fill=c(l)); d.line((2,top+1,w-3,top+1),fill=c(l)); d.polygon([(w-7,top+1),(w-2,top+1),(w-2,h-2),(w-7,h-7)],fill=c(dk))
    if state=='shut': d.rectangle((0,0,w-1,m),fill=c(l),outline=K); d.line((1,m+1,w-2,m+1),fill=c(dk))
    if big: d.rectangle((1,h-11,w-2,h-2),fill=c(RED)); d.line((1,h-11,w-2,h-11),fill=c(REDL)); d.line((1,h-2,w-2,h-2),fill=c(REDD)); arches(d,w//2-6,h//2-4)
    else:
        q=donut(15,ring=True,ice=PINK); i.alpha_composite(q,(w//2-8,h//2-2))
    return i
for n,w,h,big in (('big',62,72,True),('small',38,42,False)):
    save(bag(w,h,'open',big),n+'_open'); save(bag(w,h,'front',big),n+'_front'); save(bag(w,h-9,'shut',big),n+'_shut')
    i,d=blank(50,54) # a pile of them, seen from the front
    q=bag(w,h-9,'shut',big); s=30/q.width; q=bag(30,40 if big else 32,'shut',big)
    for k in range(4): i.alpha_composite(q,(2+k*5,12-k*3+(0 if big else 6)))
    save(i,n+'_pile')
i,d=blank(26,44) # tongs, closing at the bottom
for s in (-1,1): d.line((13,2,13+s*10,30),fill=K,width=5); d.line((13+s*10,30,13+s*8,42),fill=K,width=5)
for s in (-1,1): d.line((13,3,13+s*10,30),fill=c('d8dce8'),width=3); d.line((13+s*10,30,13+s*8,41),fill=c('b0b4c4'),width=3); d.line((13,4,13+s*9,28),fill=c('ffffff'))
save(i,'tongs')
i,d=blank(36,36); d.rounded_rectangle((0,0,35,35),5,fill=c('48b8a8')); [i.putpixel((x,y),c('6cd0c0')) for y in range(1,35) for x in range(1,35) if (x+y)%2==0 and y<20]; d.rounded_rectangle((0,0,35,35),5,outline=c('b8c4c8'))
i.alpha_composite(donut(31,ring=True,ice=PINK,top='sprinkles'),(3,5)); save(i,'r_small_donuts',True)
w=1300; sheet=Image.new('RGBA',(w,2600),(90,130,120,255)); x=y=h=0
for n,i in ALL:
    z=2; i=i.resize((i.width*z,i.height*z),0)
    if x+i.width>w: x=0; y+=h+6; h=0
    sheet.alpha_composite(i,(x,y)); x+=i.width+6; h=max(h,i.height)
sheet.crop((0,0,w,y+h)).save(SHOW/'art.png'); print(len(ALL),'pictures',y+h)
