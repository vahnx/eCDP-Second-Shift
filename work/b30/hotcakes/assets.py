# Pictures of Hotcakes in Modern. Run from the project root: python work/b30/hotcakes/assets.py
# All drawn here at the DS's own size (256 x 192) and saved at twice that, into this activity's own copy of the project.
# The hotcakes on the grill are painted by hotcakes.gd while they cook. Adverts of 1975 to 1994 were only looked at (RESEARCH.md), nothing is copied.
import random
from pathlib import Path
from PIL import Image,ImageDraw
D=Path('work/b30/copies/hotcakes/en')
K=(0,0,0,255)
rnd=random.Random(4)
def c(h,a=255): return tuple(int(h[i:i+2],16) for i in (0,2,4))+(a,)
def save(i,n): i.resize((i.width*2,i.height*2),0).save(D/('r_hotcakes_'+n+'.png')); print(n,i.size)
def blank(w,h,f=None): i=Image.new('RGBA',(w,h),c(f) if f else (0,0,0,0)); return i,ImageDraw.Draw(i)
def slab(d,x,y,w,h,f,hi='ffffff',lo='8b8b94',o=K):
    d.rectangle((x,y,x+w-1,y+h-1),fill=c(f),outline=o)
    d.line((x+1,y+1,x+w-2,y+1),fill=c(hi)); d.line((x+1,y+1,x+1,y+h-2),fill=c(hi))
    d.line((x+2,y+h-2,x+w-2,y+h-2),fill=c(lo)); d.line((x+w-2,y+2,x+w-2,y+h-2),fill=c(lo))
def dither(i,box,f,k=2):
    for y in range(box[1],box[3]):
        for x in range(box[0],box[2]):
            if (x+y)%k==0: i.putpixel((x,y),c(f))
def paste(m,i,x,y): m.paste(i,(x,y),i)

def arches(d,x,y,s_,f):
    w=max(2,s_//4)
    for k in (-1,1): d.arc((x+k*s_//2-s_//2,y-s_*3//2,x+k*s_//2+s_//2,y+s_*3//2),180,360,fill=c(f),width=w)
LETTERS={'H':'101 101 111 101 101','O':'111 101 101 101 111','T':'111 010 010 010 010','C':'111 100 100 100 111','A':'111 101 111 101 101','K':'101 101 110 101 101','E':'111 100 110 100 111','S':'111 100 111 001 111'}
def print_(d,word,x,y,f,k):
    for n,l in enumerate(word):
        for b,row in enumerate(LETTERS[l].split()):
            for a,v in enumerate(row):
                if v=='1': d.rectangle((x+(n*4+a)*k,y+b*k,x+(n*4+a)*k+k-1,y+b*k+k-1),fill=c(f))
# --- the grill, from above: splash guard, plate, gutter and front with its knobs ---
m,d=blank(256,192,'4c4a52')
for y in range(46,150):
    for x in range(256):
        if rnd.random()<0.06: m.putpixel((x,y),c(rnd.choice(('56545c','434149','5e5c64'))))
for n in range(46): # scraper marks
    x,y=rnd.randrange(0,240),rnd.randrange(50,148); w=rnd.randrange(8,34); d.line((x,y,x+w,y),fill=c(rnd.choice(('55535b','454349'))))
d.rectangle((0,0,255,43),fill=c('b9b9c4')); dither(m,(0,30,256,43),'a4a4b0'); d.line((0,0,255,0),fill=c('eeeef2'))
for x in range(0,256,64): d.line((x,1,x,42),fill=c('9d9daa')); d.line((x+1,1,x+1,42),fill=c('d5d5dc'))
d.rectangle((0,43,255,45),fill=K); d.line((0,44,255,44),fill=c('70707c')); dither(m,(0,46,256,50),'3a3840')
d.rectangle((0,148,255,155),fill=c('1c1c24')); d.line((0,148,255,148),fill=K); d.line((0,149,255,149),fill=c('70707c'))
d.rectangle((0,156,255,191),fill=c('fbf4e0')); d.line((0,156,255,156),fill=K); d.line((0,157,255,157),fill=c('ffffff')); dither(m,(0,184,256,192),'dccdb9'); d.line((0,183,255,183),fill=c('c8b8a0'))
for x in (24,104,232):
    d.ellipse((x-9,162,x+9,180),fill=c('2b2b3d'),outline=K); d.ellipse((x-6,164,x+6,176),fill=c('4c4c5c')); d.line((x,165,x,170),fill=c('ffffff')); d.ellipse((x+12,164,x+15,167),fill=c('ff5a3a'),outline=K)
slab(d,0,46,54,102,'c3c3cd','eeeef2','8b8b94'); dither(m,(2,130,52,146),'b0b0bc'); d=ImageDraw.Draw(m); d.ellipse((8,126,46,142),fill=c('9d9daa'),outline=c('55555f')) # a shelf for the dispenser
save(m,'grill')
# --- batter dispenser: a steel pot on wire legs, a black handle and a lever on top; the batter comes out below ---
i,d=blank(60,72)
for a,b in ((13,4),(24,18),(36,42),(47,56)): d.line((a,44,b,70),fill=K,width=4); d.line((a,45,b,69),fill=c('d5d5dc'),width=2)
d.polygon([(22,50),(38,50),(35,60),(25,60)],fill=c('8d8d98'),outline=K)
d.rectangle((0,24,14,31),fill=c('2b2b3d'),outline=K); d.line((2,26,12,26),fill=c('5c5c70'))
d.rectangle((12,14,48,50),fill=c('b9b9c4'),outline=K); d.rectangle((15,15,19,49),fill=c('ffffff')); d.rectangle((24,15,26,49),fill=c('d5d5dc')); d.rectangle((39,15,47,49),fill=c('8d8d98')); d.line((13,44,47,44),fill=c('70707c'))
d.ellipse((12,8,48,20),fill=c('9d9daa'),outline=K); d.ellipse((15,10,45,18),fill=c('f8e8bc'),outline=c('70707c'))
d.line((8,6,52,2),fill=K,width=4); d.line((9,6,51,2),fill=c('d5d5dc'),width=2); d.line((30,4,30,13),fill=K,width=3); d.line((30,4,30,13),fill=c('d5d5dc'))
save(i,'gun')
# --- the timer on the wall behind the grill ---
i,d=blank(104,36); slab(d,0,0,104,36,'9d9daa','d5d5dc','55555f'); d.rectangle((6,4,97,20),fill=c('10141c'),outline=K); d.line((7,21,97,21),fill=c('eeeef2'))
for x in (34,62): d.ellipse((x,23,x+9,32),fill=c('fbfbfb'),outline=K)
save(i,'timer')
# --- turner: a wide steel blade, its handle towards the player ---
i,d=blank(48,84)
d.rectangle((18,42,29,83),fill=c('2b2b3d'),outline=K); d.line((20,44,20,83),fill=c('5c5c70')); d.rectangle((20,32,27,43),fill=c('8d8d98'),outline=K)
d.polygon([(2,2),(45,2),(47,28),(38,34),(9,34),(0,28)],fill=c('b9b9c4'),outline=K); d.line((3,3,44,3),fill=c('ffffff')); d.line((3,4,44,4),fill=c('eeeef2'))
for x in range(8,42,3): d.line((x,8,x-1,28),fill=c('c8c8d2'))
d.line((10,33,37,33),fill=c('70707c')); save(i,'turner')

# --- food and packets, one each ---
def sausage():
    i,d=blank(32,26); d.ellipse((0,2,31,25),fill=c('4c2410'),outline=K); d.ellipse((0,0,31,22),fill=c('8c5030'),outline=K)
    for n in range(60):
        x,y=rnd.randrange(3,29),rnd.randrange(3,20)
        if ((x-15.5)/14)**2+((y-11)/9.5)**2<1: i.putpixel((x,y),c(rnd.choice(('6c3818','b07850','a4683c','5c2c14'))))
    d.arc((3,2,28,19),190,260,fill=c('c08c60')); return i
def eggs():
    i,d=blank(38,26)
    for x,y,r in ((8,14,7),(18,9,8),(29,13,8),(14,18,7),(24,18,7)): d.ellipse((x-r-1,y-r-1,x+r+1,y+r+1),fill=K)
    for x,y,r in ((8,14,7),(18,9,8),(29,13,8),(14,18,7),(24,18,7)): d.ellipse((x-r,y-r,x+r,y+r),fill=c('f8c838')); d.ellipse((x-r+1,y-r,x+r-2,y+r-3),fill=c('ffe468'))
    for n in range(26):
        x,y=rnd.randrange(4,34),rnd.randrange(4,22)
        if i.getpixel((x,y))[3] and i.getpixel((x,y))!=K: d.line((x,y,x+2,y+1),fill=c(rnd.choice(('fff6b0','e8a820','ffeea0'))))
    return i
def muffin():
    i,d=blank(32,28); d.ellipse((0,4,31,27),fill=c('d8b078'),outline=K); d.ellipse((0,0,31,22),fill=c('f4e0b4'),outline=K); d.ellipse((4,3,27,19),fill=c('d89c50'))
    for n in range(70):
        x,y=rnd.randrange(4,28),rnd.randrange(3,19)
        if ((x-15.5)/12)**2+((y-11)/8)**2<1: i.putpixel((x,y),c(rnd.choice(('f8e4b8','b87430','f0c888'))))
    return i
def hash_():
    i,d=blank(38,24); d.rounded_rectangle((0,2,37,23),9,fill=c('8c4c10'),outline=K); d.rounded_rectangle((0,0,37,20),9,fill=c('d88c28'),outline=K)
    for n in range(80):
        x,y=rnd.randrange(3,34),rnd.randrange(2,18); d.point((x,y),fill=c(rnd.choice(('f8c860','b06818','ffe08c'))))
    return i
def cup(top,line,mark):
    # A small tub with a foil lid, seen from slightly above.
    i,d=blank(30,28); d.polygon([(2,9),(27,9),(23,26),(6,26)],fill=c('fbfbfb'),outline=K); d.line((21,12,19,24),fill=c('b9b9c4')); d.line((23,11,21,24),fill=c('d5d5dc'))
    d.ellipse((0,1,29,17),fill=c(line),outline=K); d.ellipse((2,2,27,14),fill=c(top)); d.arc((4,3,25,12),190,260,fill=c('ffffff')); mark(d); return i
def syrup():
    def f(d): d.polygon([(14,4),(17,8),(17,10),(15,12),(13,12),(11,10),(11,8)],fill=c('ffc848')); d.point((13,9),fill=c('ffffff'))
    return cup('8c3c10','5c2408',f)
def butter():
    def f(d): d.rectangle((9,6,19,10),fill=c('ffe040'),outline=c('c89000')); d.line((10,7,18,7),fill=c('fff6a8'))
    return cup('f8f0d0','c8b890',f)
def jelly():
    def f(d):
        for x,y in ((13,6),(16,6),(12,8),(15,8),(17,8),(14,10)): d.ellipse((x-1,y-1,x+1,y+1),fill=c('e8b0ff'))
    return cup('8038a0','4c1868',f)
def ketchup():
    i,d=blank(30,20); d.rectangle((0,3,29,16),fill=c('d82018'),outline=K); d.line((1,4,28,4),fill=c('ff7860'))
    for x in range(1,29,2): d.point((x,2),fill=K); d.point((x,17),fill=K)
    d.ellipse((10,6,18,14),fill=c('ff5a3a'),outline=c('8c0c08')); d.line((14,6,15,4),fill=c('40a030')); d.line((3,6,3,13),fill=c('ffffff')); d.line((26,6,26,13),fill=c('ffffff')); return i
def fork():
    i,d=blank(34,16)
    for y,k in ((2,0),(10,1)):
        d.line((1,y+2,22,y+2),fill=K,width=5); d.line((2,y+2,22,y+2),fill=c('fbfbfb'),width=2)
        if k: d.rectangle((21,y-1,33,y+5),fill=c('fbfbfb'),outline=K); d.line((24,y+4,32,y+4),fill=c('b9b9c4'))
        else:
            d.rectangle((21,y-1,33,y+5),fill=c('fbfbfb'),outline=K); d.line((26,y+1,33,y+1),fill=K); d.line((26,y+3,33,y+3),fill=K)
    return i
FOOD={'sausage':sausage(),'eggs':eggs(),'muffin':muffin(),'hash':hash_()}
SIDES={'syrup':syrup(),'butter':butter(),'jelly':jelly(),'ketchup':ketchup()}
for k,v in {**FOOD,**SIDES,'fork':fork()}.items(): save(v,k)

# --- the packing table: four warm trays above, five bins below ---
BINS={'syrup':SIDES['syrup'],'butter':SIDES['butter'],'fork':fork(),'jelly':SIDES['jelly'],'ketchup':SIDES['ketchup']}
m,d=blank(256,192,'fbfbfb')
d.rectangle((0,0,255,45),fill=c('55555f')); dither(m,(0,0,256,45),'5f5f6a'); d.line((0,44,255,44),fill=K); d.line((0,45,255,45),fill=c('8b8b94')); d.line((0,46,255,46),fill=K); dither(m,(0,47,256,50),'d5d5dc')
for n,k in enumerate(FOOD):
    x=2+63*n; slab(d,x,3,61,38,'e8b818','ffe468','a87808'); d.rectangle((x+4,7,x+56,36),fill=c('7c5808'),outline=K); d.rectangle((x+5,8,x+55,10),fill=c('5c4004'))
    p=FOOD[k]; paste(m,p,x+31-p.width//2-7,8); paste(m,p,x+31-p.width//2+7,11 if p.height<27 else 9)
    d=ImageDraw.Draw(m); d.rectangle((x+4,37,x+56,38),fill=c('e8b818'))
d.rectangle((0,146,255,191),fill=c('b9b9c4')); d.line((0,145,255,145),fill=K); d.line((0,146,255,146),fill=c('ffffff'))
for n,(k,p) in enumerate(BINS.items()):
    x=1+51*n; slab(d,x,149,50,41,'d5d5dc','ffffff','8b8b94'); d.rectangle((x+3,153,x+46,186),fill=c('4c4c56'),outline=K)
    t,_=blank(256,192)
    spots=((2,154),(17,155),(0,162),(14,163),(21,162)) if p.height>24 else ((8,155),(12,161),(6,166),(10,172)) if k=='fork' else ((6,156),(17,160),(8,166),(16,170))
    for q,w in spots: t.paste(p,(x+q,w),p)
    w=t.crop((x+4,154,x+46,186)); m.paste(w,(x+4,154),w)
    d=ImageDraw.Draw(m); d.rectangle((x+1,186,x+48,189),fill=c('d5d5dc')); d.line((x+3,186,x+46,186),fill=K); d.line((x,190,x+49,190),fill=K)
slab(d,178,68,76,11,'8d8d98','d5d5dc','55555f'); d.line((184,73,247,73),fill=c('d83828')) # the sealer's hot wire
save(m,'table')
def bag(shut):
    i,d=blank(60,62)
    d.polygon([(1,2),(58,2),(59,58),(55,61),(4,61),(0,58)],fill=c('d8ecf8',90),outline=c('6c8ca4'))
    for x in (7,10): d.line((x,14,x-3,54),fill=c('ffffff',220))
    d.line((50,10,53,30),fill=c('ffffff',200))
    if shut:
        d.rectangle((1,3,58,8),fill=c('f0f8ff'),outline=c('6c8ca4'))
        for x in range(4,57,3): d.line((x,5,x,7),fill=c('9cb8cc'))
    else: d.arc((3,-2,56,7),0,180,fill=c('6c8ca4'))
    return i
save(bag(0),'bag'); save(bag(1),'bag_shut')
i,d=blank(76,16); slab(d,0,2,76,11,'3878c0','80b8f0','1c4880'); d.rectangle((26,0,49,15),fill=c('2b2b3d'),outline=K); d.line((28,2,47,2),fill=c('5c5c70')); save(i,'arm')

# --- the mixing table: a steel bowl, the bag of mix, a jug with a line, a whisk, the dispenser on its legs ---
m,d=blank(256,192,'fbfbfb'); d.rectangle((0,0,255,55),fill=c('4b6697')); dither(m,(0,0,256,55),'5a78ad',4)
d.line((0,56,255,56),fill=K); d.line((0,57,255,57),fill=c('8b8b94')); d.line((0,58,255,58),fill=K); dither(m,(0,59,256,62),'d5d5dc')
d.rectangle((0,178,255,191),fill=c('b9b9c4')); d.line((0,177,255,177),fill=K); d.line((0,178,255,178),fill=c('ffffff')); d.line((0,183,255,183),fill=c('70707c'))
d.ellipse((190,160,248,174),fill=c('c3c3cd'),outline=K) # drip plate
slab(d,124,0,8,9,'c3c3cd'); slab(d,112,2,14,6,'c3c3cd'); d.rectangle((112,7,117,11),fill=c('9d9daa'),outline=K); d.ellipse((130,0,143,12),fill=c('d83828'),outline=K); d.arc((132,2,140,9),180,280,fill=c('ffb0a0')) # the tap
save(m,'mix')
i,d=blank(108,108); d.ellipse((0,2,107,107),fill=c('8d8d98'),outline=K); d.ellipse((0,0,107,104),fill=c('d5d5dc'),outline=K); d.ellipse((6,6,101,98),fill=c('9d9daa'),outline=c('55555f')); d.arc((2,2,105,102),180,270,fill=c('ffffff'),width=2); d.arc((9,9,98,95),20,110,fill=c('d5d5dc'),width=3); save(i,'bowl')
i,d=blank(50,58); d.polygon([(4,6),(45,6),(48,56),(1,56)],fill=c('fbfbfb'),outline=K); d.polygon([(4,6),(45,6),(42,1),(7,1)],fill=c('d5d5dc'),outline=K); d.line((44,10,46,54),fill=c('c8c8d2')); d.line((42,10,44,54),fill=c('e4e4ea'))
arches(d,24,24,10,'e0a010')
for y,w in ((28,13),(32,9)): d.line((24-w,y,24+w,y),fill=c('2b2b3d'),width=2)
for y in (40,44,48): d.line((10,y,38-(y%3)*5,y),fill=c('9d9daa'))
save(i,'sack')
i,d=blank(46,44); d.arc((26,8,44,34),270,90,fill=K,width=5); d.arc((27,9,43,33),270,90,fill=c('b8d4e8'),width=3); d.polygon([(2,3),(35,3),(33,42),(5,42)],fill=c('e8f4fc'),outline=K); d.polygon([(2,3),(0,0),(8,3)],fill=c('e8f4fc'),outline=K); save(i,'jug') # its water is drawn by the game
i,d=blank(26,66); d.rectangle((10,0,15,30),fill=c('2b2b3d'),outline=K); d.line((11,2,11,28),fill=c('5c5c70'))
for a,b in ((0,25),(4,21),(8,17)): d.ellipse((a,28,b,64),outline=c('3c3c4c'),width=2); d.arc((a,28,b,64),180,280,fill=c('d5d5dc'))
save(i,'whisk')

# --- the white foam base; its separate lid leans behind it ---
i,d=blank(130,96)
d.rounded_rectangle((8,0,121,27),8,fill=c('f4f4f8'),outline=K); d.rounded_rectangle((14,4,115,27),6,fill=c('e0e0e8')); dither(i,(15,16,115,27),'d0d0da'); d=ImageDraw.Draw(i); d.line((9,27,120,27),fill=K)
d.rounded_rectangle((0,32,129,95),9,fill=c('ffffff'),outline=K); d.rounded_rectangle((7,37,122,87),8,fill=c('e4e4ea'),outline=c('b9b9c4')); d.rounded_rectangle((9,40,120,86),8,fill=c('f4f4f8')); d.line((10,92,119,92),fill=c('c8c8d2')); d.line((8,93,121,93),fill=c('b0b0bc'))
save(i,'open')
i,d=blank(130,74) # the lid on: printed, as in 1995
d.rounded_rectangle((0,6,129,73),9,fill=c('d5d5dc'),outline=K); d.rounded_rectangle((0,0,129,64),9,fill=c('ffffff'),outline=K); d.rounded_rectangle((9,6,120,56),9,fill=c('f4f4f8'),outline=c('c8c8d2')); d.line((3,68,126,68),fill=c('b0b0bc'))
d.rounded_rectangle((55,11,74,27),2,outline=c('e07030')); arches(d,64,24,8,'e07030'); print_(d,'HOTCAKES',33,34,'e07030',2); save(i,'shut')
i,d=blank(76,34) # the same on the counter
d.polygon([(8,1),(67,1),(75,21),(75,31),(0,31),(0,21)],fill=c('d5d5dc'),outline=K); d.polygon([(8,0),(67,0),(75,21),(0,21)],fill=c('ffffff'),outline=K); d.polygon([(13,3),(62,3),(68,17),(7,17)],fill=c('f0f0f5'),outline=c('c8c8d2')); d.line((2,26,73,26),fill=c('b0b0bc')); save(i,'small')

# --- icon ---
i,d=blank(48,48); d.rounded_rectangle((0,0,47,47),8,fill=c('3878c0'),outline=c('8c8c96'))
for y in range(24,47):
    for x in range(1,47):
        if (x+y)%2 and i.getpixel((x,y))==c('3878c0'): i.putpixel((x,y),c('60a0e0'))
d.ellipse((3,26,44,45),fill=c('ffffff'),outline=K)
for n in range(3):
    y=33-7*n; d.ellipse((7,y-7,40,y+8),fill=c('f0d090'),outline=K); d.ellipse((7,y-9,40,y+5),fill=c('d8924a'),outline=c('8c4c18')); d.arc((10,y-8,37,y+3),190,270,fill=c('f0b870'))
d.polygon([(12,14),(30,13),(35,18),(32,21),(31,30),(28,31),(27,22),(16,21),(15,27),(12,26),(12,19)],fill=c('8c3c10')); d.line((14,16,26,15),fill=c('d88838'))
d.polygon([(18,11),(26,9),(30,12),(22,15)],fill=c('fff0a0'),outline=c('b88810')); d.polygon([(18,11),(22,15),(22,18),(18,14)],fill=c('f0d060'),outline=c('b88810')); d.polygon([(22,15),(30,12),(30,15),(22,18)],fill=c('ffe060'),outline=c('b88810'))
big=i.resize((96,96),0); big.save(D/'r_icon_hotcakes.png'); big.resize((72,72),Image.LANCZOS).save(D/'r_small_hotcakes.png')

# all on one sheet, to look at
W=Image.new('RGB',(1100,1000),(110,140,110)); x=y=h=0
for f in sorted(D.glob('r_hotcakes_*.png'))+[D/'r_icon_hotcakes.png',D/'r_small_hotcakes.png']:
    p=Image.open(f).convert('RGBA')
    if x+p.width>1100: x,y,h=0,y+h+6,0
    W.paste(p,(x,y),p); x+=p.width+6; h=max(h,p.height)
Path('work/b30/hotcakes/shots').mkdir(exist_ok=True); W.save('work/b30/hotcakes/shots/art.png')
