# Pictures of Drinks & Coffee in Modern. Run from the project root: python work/b31/drinks/assets.py
# Drawn here at the DS's own size (256 x 192) and saved at twice that, into this chat's copy. The counter with the drawer comes from
# the DS drinks station (v_drinks). Nothing is copied from a photo. Cups, lids and drinks are drawn by drinks.gd.
import random
from pathlib import Path
from PIL import Image,ImageDraw
D=Path('work/b31/copies/drinks/en')
K=(0,0,0,255)
rnd=random.Random(5)
def c(h,a=255): return tuple(int(h[i:i+2],16) for i in (0,2,4))+(a,)
def save(i,n): i.resize((i.width*2,i.height*2),0).save(D/(n+'.png')); print(n,i.size)
def blank(w,h): i=Image.new('RGBA',(w,h)); return i,ImageDraw.Draw(i)
def slab(d,x,y,w,h,f,hi='ffffff',lo='8b8b94',o=K):
    d.rectangle((x,y,x+w-1,y+h-1),fill=c(f),outline=o)
    d.line((x+1,y+1,x+w-2,y+1),fill=c(hi)); d.line((x+1,y+1,x+1,y+h-2),fill=c(hi))
    d.line((x+2,y+h-2,x+w-2,y+h-2),fill=c(lo)); d.line((x+w-2,y+2,x+w-2,y+h-2),fill=c(lo))
def dither(i,box,f,k=2):
    for y in range(box[1],box[3]):
        for x in range(box[0],box[2]):
            if (x+y)%k==0: i.putpixel((x,y),c(f))
ds=Image.open(D/'v_drinks.png').convert('RGBA').resize((256,192),0)

def station(tubes=None,hot=False,shelf=False):
    # Blue wall and the DS counter. tubes: places of the cup holders in the front.
    i=Image.new('RGBA',(256,192),c('4b6697')); d=ImageDraw.Draw(i)
    dither(i,(0,0,256,121),'5a78ad',4)
    i.paste(ds.crop((0,121,256,192)),(0,121))
    d.rectangle((0,118,255,125),fill=c('eeebe0')); d.line((0,118,255,118),fill=K); d.line((0,126,255,126),fill=K)
    if tubes:
        slab(d,1,128,138,63,'9c9aa4','c4c2cc','6e6c78')
        for x,r in tubes:
            d.ellipse((x-r-3,133-0,x+r+3,133+2*r+6),fill=c('dcdce2'),outline=K)
            d.ellipse((x-r-1,135,x+r+1,133+2*r+4),fill=c('55535f'))
            y=136+r; h=int(r*2.3) # the cup lies with its foot to us
            d.polygon([(x-r,y),(x+r,y),(x+r-4,y+h),(x-r+4,y+h)],fill=c('fbfbf6'),outline=K); d.pieslice((x-r,y-r,x+r,y+r),180,360,fill=c('fbfbf6'),outline=K)
            d.rectangle((x-r+1,y-1,x+r-1,y+2),fill=c('fbfbf6'))
            b=y+int(h*0.45)
            for q in range(4): d.line((x-r+3+q//3,b+q,x+r-3-q//3,b+q),fill=c('6b3c1c' if hot else 'e02020') if q<3 else c('ffcb48'))
            d.ellipse((x-r+4,y+h-3,x+r-4,y+h+3),fill=c('e4e2da'),outline=K)
            d.line((x-r+4,y,x-r+6,y+h-5),fill=c('d8d6cc'))
    if shelf:
        slab(d,1,128,254,63,'9c9aa4','c4c2cc','6e6c78')
        d.rectangle((6,133,249,186),fill=c('4a4854'),outline=K); dither(i,(7,134,249,146),'3a3844'); d.rectangle((7,180,248,185),fill=c('b8b6c0')); d.line((7,180,248,180),fill=c('e4e2ea'))
        for x in (84,166): d.rectangle((x,134,x+2,180),fill=c('8b8994'),outline=None); d.line((x-1,134,x-1,180),fill=K); d.line((x+3,134,x+3,180),fill=K)
    return i,ImageDraw.Draw(i)

def cube(i,x,y,s=5):
    q=ImageDraw.Draw(i); f=rnd.choice(['e4f4ff','cfe8fa','f6fcff'])
    q.rectangle((x,y,x+s,y+s-1),fill=c(f),outline=c('86b4d4')); q.line((x+1,y+1,x+s-2,y+1),fill=c('ffffff')); q.point((x+1,y+2),fill=c('ffffff'))

# --- cups and ice --------------------------------------------------------------------------------------------
i,d=station([(26,11),(66,13),(110,15)])
slab(d,132,28,122,92,'d5d5dc'); slab(d,136,32,114,10,'eeeef2')
d.rectangle((138,46,247,104),fill=c('6c7c92'),outline=K); dither(i,(139,47,247,60),'55647a')
for y in range(64,102,4):
    for x in range(140+(y//4%2)*3,241,6): cube(i,x+rnd.randrange(-1,2),y+rnd.randrange(-1,2)+(3 if y==64 and (x//6)%3==0 else 0))
d.rectangle((138,46,247,104),outline=K); d.line((137,105,248,105),fill=c('ffffff'))
slab(d,140,108,106,9,'b9b9c4','eeeef2','83838f')
slab(d,54,114,52,5,'5b5b68','8b8b98','33333d') # mat for the cup
save(i,'r_drinks_ice')
for n in ('scoop','scoop_full'):
    i,d=blank(44,24)
    d.line((26,8,42,2),fill=K,width=6); d.line((26,8,41,2),fill=c('e02020'),width=4); d.line((28,6,40,1),fill=c('ff8080'))
    d.polygon([(1,7),(29,5),(27,17),(8,20),(1,15)],fill=c('b8c4d0'),outline=K); d.line((3,9,26,7),fill=c('f4faff')); d.line((8,18,25,16),fill=c('7f8c9a'))
    if n=='scoop_full':
        for x,y in ((3,3),(10,1),(17,1),(7,6),(14,5),(21,4)): cube(i,x,y)
    save(i,'r_drinks_'+n)

# --- drinks machine ------------------------------------------------------------------------------------------
i,d=station()
slab(d,38,-3,180,124,'d5d5dc'); slab(d,43,1,170,49,'3a3a4c','5a5a70','1c1c28')
d.rectangle((48,52,207,108),fill=c('24242e'),outline=K); dither(i,(49,53,207,64),'34343f')
slab(d,114,48,28,8,'eeeef2'); d.polygon([(121,56),(134,56),(131,61),(124,61)],fill=c('70707c'),outline=K)
slab(d,52,110,152,9,'5b5b68','8b8b98','33333d')
for x in range(58,200,6): d.line((x,113,x+3,113),fill=K)
slab(d,224,60,28,58,'eeeef2'); d.rectangle((227,66,248,112),fill=c('b9b9c4'),outline=K) # paper napkins
for y in range(70,112,5): d.line((229,y,246,y),fill=c('fbfbfb'))
save(i,'r_drinks_soda')

# --- cream, sugar and the pots ---------------------------------------------------------------------------------
i,d=station([(24,10),(64,12),(108,14)],True)
slab(d,4,-3,78,65,'d5d5dc'); d.rectangle((10,62,75,116),fill=c('83838f'),outline=K); dither(i,(11,63,75,76),'9d9daa')
slab(d,8,2,70,20,'eeeef2')
d.line((20,8,20,16),fill=c('fffbe8'),width=5); d.ellipse((17,5,23,10),fill=c('fffbe8'),outline=c('b8a878')); d.ellipse((60,6,68,12),fill=c('ffffff'),outline=c('9d9daa')); d.ellipse((56,11,64,17),fill=c('ffffff'),outline=c('9d9daa')); d.ellipse((64,11,72,17),fill=c('ffffff'),outline=c('9d9daa'))
slab(d,34,60,8,9,'70707c','b0b0bc','44444e'); slab(d,43,60,8,9,'70707c','b0b0bc','44444e')
slab(d,8,113,70,6,'5b5b68','8b8b98','33333d')
slab(d,94,114,48,5,'5b5b68','8b8b98','33333d') # mat for the cup
slab(d,164,-3,90,60,'2b2b36','55556b','15151f') # back of the brewer with a timer for each pot
for x in (188,231): d.rectangle((x-18,30,x+17,46),fill=c('0c140c'),outline=c('6a6a78')); slab(d,x-20,112,40,7,'4a4a56','8b8b98','24242e'); d.line((x-15,113,x+14,113),fill=c('ff7040'))
d.rectangle((147,100,157,117),fill=c('c8403c'),outline=K); d.line((149,102,149,115),fill=c('f08880'))
for x in range(148,157,2): d.line((x,92-(x%3),x,99),fill=c('e4bc80')); 
save(i,'r_drinks_coffee')
i,d=blank(5,44); d.rectangle((1,0,3,43),fill=c('e4bc80'),outline=K); d.line((2,1,2,42),fill=c('f8dcac')); save(i,'r_drinks_stick')

# --- brewer --------------------------------------------------------------------------------------------------
i,d=station(shelf=True)
slab(d,2,92,76,27,'c9c9d2'); d.rectangle((7,97,72,117),fill=c('6e7480'),outline=K); dither(i,(8,98,72,104),'596070'); d.ellipse((36,108,44,112),fill=K) # sink
d.line((12,96,12,70),fill=K,width=7); d.line((12,96,12,71),fill=c('d5d5dc'),width=5); d.line((12,70,34,70),fill=K,width=7); d.line((11,70,33,70),fill=c('d5d5dc'),width=5); d.rectangle((29,70,35,79),fill=c('9d9daa'),outline=K)
slab(d,92,-3,96,48,'d5d5dc'); slab(d,97,2,86,38,'2b2b36','55556b','15151f')
d.rectangle((100,6,141,20),fill=c('0c140c'),outline=c('6a6a78'))
slab(d,92,45,8,70,'b9b9c4'); slab(d,180,45,8,70,'b9b9c4'); d.rectangle((100,45,179,112),fill=c('55555f')); dither(i,(100,45,180,58),'44444e'); d.line((100,45,179,45),fill=K)
slab(d,92,110,96,9,'4a4a56','8b8b98','24242e'); d.line((118,112,161,112),fill=c('ff7040'))
slab(d,196,58,56,18,'2b2b36','55556b','15151f'); d.rectangle((205,60,243,73),fill=c('0c140c'),outline=c('6a6a78'))
slab(d,200,112,48,7,'4a4a56','8b8b98','24242e'); d.line((208,113,239,113),fill=c('ff7040'))
for n in range(9): # stack of filters
    y=176-n*3; d.ellipse((22,y-7,66,y+3),fill=c('fdfcf6'),outline=c('9a968a'))
d.ellipse((30,147,58,153),fill=c('e8e4d8'),outline=c('9a968a'))
save(i,'r_drinks_brew')
def pack(f,l,s):
    i,d=blank(38,30); d.rectangle((1,2,36,28),fill=c(f),outline=K); d.line((2,3,35,3),fill=c(l)); d.line((2,27,35,27),fill=c(s))
    for x in range(3,36,2): d.point((x,5),fill=c(s)); d.point((x,25),fill=c(s))
    d.ellipse((13,8,24,21),fill=c('fff4dc'),outline=c(s)) # a coffee bean on it
    d.ellipse((15,10,22,19),fill=c('6b3c1c')); d.line((19,10,18,14),fill=c('d8a868')); d.line((18,14,20,18),fill=c('d8a868')); return i
save(pack('8c5228','c08850','54300f'),'r_drinks_pack'); save(pack('f08820','ffc070','a85008'),'r_drinks_decaf')
i,d=blank(48,18); d.polygon([(0,2),(47,2),(38,17),(9,17)],fill=c('fdfcf6'),outline=c('9a968a'))
for x in range(5,45,4): d.line((x,3,24+(x-24)*0.72,16),fill=c('dcd8ca'))
d.ellipse((0,0,47,5),fill=c('eeeade'),outline=c('9a968a')); save(i,'r_drinks_filter')
i,d=blank(78,26); d.polygon([(4,3),(65,3),(56,22),(13,22)],fill=c('34343f'),outline=K); d.line((8,6,16,20),fill=c('6a6a78')); d.rectangle((30,21,39,25),fill=c('1c1c24'),outline=K)
d.rectangle((62,5,77,11),fill=c('24242e'),outline=K); d.line((64,6,75,6),fill=c('6a6a78')); d.ellipse((4,0,65,7),fill=c('15151c'),outline=K); save(i,'r_drinks_basket')

# --- the glass pot, by how full it is, and tipped to the left with its lip in the same place ---------------------
def pot(full):
    i,d=blank(44,46); X=4
    for y in range(12,44): # glass and coffee
        t=(y-12)/31; half=11+7*min(1,t*2.2) if t<0.45 else 18-3*max(0,t-0.8)*5
        x0=int(X+18-half); x1=int(X+17+half)
        for x in range(x0,x1+1):
            f=c('d4e4ee',90)
            if y>43-27*full: f=c('3a1c0a') if x>x0+3 else c('6b3c1c')
            i.putpixel((x,y),f)
        i.putpixel((x0,y),K); i.putpixel((x1,y),K)
        if t>0.3: i.putpixel((x0+3,y),c('ffffff',220))
    d.line((X+4,44,X+31,44),fill=K); d.rectangle((X+5,7,X+29,12),fill=c('24242e'),outline=K); d.polygon([(X+6,7),(X-2,7),(X+6,12)],fill=c('24242e'),outline=K)
    d.rectangle((X+8,3,X+26,7),fill=c('34343f'),outline=K); d.line((X+9,4,X+25,4),fill=c('6a6a78'))
    d.line((X+29,10,X+38,12),fill=K,width=4); d.line((X+37,12,X+38,32),fill=K,width=4); d.line((X+38,14,X+38,30),fill=c('55556b')); d.line((X+34,32,X+39,32),fill=K,width=3)
    return i
P={'full':0.95,'low':0.35,'empty':0.0}
for k,v in P.items(): save(pot(v),'r_drinks_pot_'+k)
inside=Image.new('L',(100,100)); e=pot(0); q=e.load() # the glass, where coffee can be
for y in range(13,44):
    for x in range(44):
        if q[x,y][3]==90: inside.putpixel((x+28,y+23),255)
for k in ('full','low'):
    for n,a in enumerate((8,22,36,50)): # the lip is at (2,7); keep it at (30,30) of the larger picture
        w=Image.new('RGBA',(100,100)); w.paste(e,(28,23)); w=w.rotate(a,0,False,center=(30,30)); m=inside.rotate(a,0,False,center=(30,30))
        spots=sorted(((y,x) for y in range(100) for x in range(100) if m.getpixel((x,y))),reverse=True)
        for y,x in spots[:int(len(spots)*(P[k]*0.86))]: w.putpixel((x,y),c('6b3c1c') if not m.getpixel((max(0,x-3),y)) else c('3a1c0a')) # its surface stays level
        save(w,'r_drinks_pour_%s%d'%(k,n))

# --- lids, straws and carrier -----------------------------------------------------------------------------------
i=Image.new('RGBA',(256,192),c('fbfbfb')); d=ImageDraw.Draw(i)
d.rectangle((0,0,255,54),fill=c('83838f')); dither(i,(0,0,256,14),'70707c'); d.line((0,54,255,54),fill=K); d.line((0,55,255,55),fill=c('d5d5dc')); d.line((0,56,255,56),fill=K)
dither(i,(0,57,256,62),'e4e2ea')
for x,w in ((8,68),(84,68),(160,88)): slab(d,x,5,w,46,'d5d5dc'); d.rectangle((x+4,9,x+w-5,46),fill=c('55535f'),outline=K); dither(i,(x+5,10,x+w-5,18),'44424e')
for n in range(7): # cold lids: clear and flat
    y=43-n*4; d.rectangle((18,y-3,65,y),fill=c('eef6fc'),outline=c('6888a0')); d.rectangle((24,y-5,59,y-3),fill=c('dcecf6'),outline=c('6888a0')); d.line((20,y-2,63,y-2),fill=c('ffffff'))
for n in range(6): # hot lids: raised, with a sip hole
    y=43-n*5; d.rectangle((96,y-2,139,y),fill=c('4a2c1c'),outline=K); d.rectangle((100,y-6,135,y-2),fill=c('6b4430'),outline=K); d.line((102,y-5,133,y-5),fill=c('a87858'))
for x in range(168,240,6): # straws in paper
    h=rnd.randrange(3); d.rectangle((x,14+h,x+4,45),fill=c('fdfdfd'),outline=c('8c8c9c')); d.line((x+2,17+h,x+2,44),fill=c('f0a0a8'))
slab(d,38,160,56,5,'d5d5dc') # mat for the cup
d.rectangle((0,184,255,191),fill=c('b9b9c4')); d.line((0,184,255,184),fill=K); d.line((0,185,255,185),fill=c('ffffff'))
save(i,'r_drinks_table')
i,d=blank(40,7); d.rectangle((0,1,39,5),fill=c('fdfdfd'),outline=c('70707c')); d.line((4,3,35,3),fill=c('f08890')); save(i,'r_drinks_straw')
i,d=blank(112,20); d.polygon([(6,8),(14,0),(97,0),(105,8),(105,19),(6,19)],fill=c('7c6650'),outline=K); d.line((14,2,97,2),fill=c('947c64')); save(i,'r_drinks_back')
i,d=blank(112,24); d.polygon([(0,0),(111,0),(104,23),(7,23)],fill=c('b8a48c'),outline=K)
dither(i,(8,8,104,22),'ac9880',3); d.line((1,1,110,1),fill=c('dccab4')); d.line((1,2,110,2),fill=c('dccab4')); d.line((8,22,103,22),fill=c('8c7860'))
for x in (21,56,91): d.arc((x-15,-9,x+15,7),0,180,fill=c('8c7860')); d.arc((x-15,-8,x+15,8),20,160,fill=c('dccab4'))
save(i,'r_drinks_front')
r=94; i,d=blank(r,r) # a cold lid from above, large: its buttons are drawn by the game
d.ellipse((0,0,r-1,r-1),fill=c('e2eef6'),outline=K); d.ellipse((4,4,r-5,r-5),fill=c('f4fafe'),outline=c('88a4b8')); d.ellipse((9,9,r-10,r-10),fill=c('dcebf5'),outline=c('88a4b8')); d.arc((6,6,r-7,r-7),190,260,fill=c('ffffff'),width=2)
d.line((41,46,52,46),fill=c('4a6478'),width=2); d.line((46,41,46,52),fill=c('4a6478'),width=2); save(i,'r_drinks_lid')

# --- icons -----------------------------------------------------------------------------------------------------
def glass(d,x,y,w,h,f,band,lid=True): # paper cup by its lower middle
    a=w//2; b=a-max(2,w//8); d.polygon([(x-a,y-h),(x+a,y-h),(x+b,y),(x-b,y)],fill=c('fbfbf6'),outline=K); d.line((x-a+2,y-h+2,x-b+2,y-2),fill=c('ffffff'))
    m=y-int(h*0.55); d.rectangle((x-a+2,m,x+a-2,m+h//4),fill=c(band)); d.line((x-a+3,m+h//4,x+a-3,m+h//4),fill=c('ffcb48'))
    d.rectangle((x-a-1,y-h-3,x+a+1,y-h),fill=c(f),outline=K)
def art(size,k):
    i,d=blank(size,size); d.rounded_rectangle((0,0,size-1,size-1),size//6,fill=c('28a0a0'),outline=c('8c8c96'))
    for y in range(size//2,size-1):
        for x in range(1,size-1):
            if (x+y)%2 and i.getpixel((x,y))==c('28a0a0'): i.putpixel((x,y),c('50c0b8'))
    s=size/36
    d.line((int(12*s),int(12*s),int(15*s),int(2*s)),fill=K,width=max(3,int(4*s))); d.line((int(12*s),int(12*s),int(15*s),int(3*s)),fill=c('f04048'),width=max(1,int(2*s)))
    glass(d,int(12*s),int(32*s),int(14*s),int(20*s),'eef6fc','e02020'); glass(d,int(25*s),int(32*s),int(12*s),int(15*s),'5a3826','8c5228')
    for x in (22,26): 
        for q in range(5): d.point((int(x*s)+(q//2)%2,int(12*s)-q),fill=c('ffffff'))
    save(i,k)
art(36,'r_small_drinks'); art(48,'r_icon_drinks')
for k,f,b in (('cold','eef6fc','e02020'),('hot','5a3826','8c5228')):
    i,d=blank(16,22); glass(d,8,21,12,16,f,b); save(i,'r_drinks_mini_'+k)
