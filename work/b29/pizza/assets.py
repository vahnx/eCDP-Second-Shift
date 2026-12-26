# Pictures of Personal Pizza in Modern. Run from the project root: python work/b29/pizza/assets.py
# All drawn here, at the DS's own size (256 x 192) and saved at twice that; only the Fast Forward button is the DS's own.
# The pizza itself is painted by pizza.gd while it is made.
import random
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
D=Path('outputs/source/en')
K=(0,0,0,255)
rnd=random.Random(9)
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
def arches(d,x,y,s,f='ffcb20',o=None):
    # Two arches, x and y are the middle of the foot.
    w=max(2,s//4)
    for k in (-1,1):
        a=(x+k*s//2-s//2,y-2*s,x+k*s//2+s//2,y+2*s)
        if o: d.arc((a[0]-1,a[1]-1,a[2]+1,a[3]+1),180,360,fill=c(o),width=w+2)
        d.arc(a,180,360,fill=c(f),width=w)

# --- toppings, one piece each ---
def piece(k):
    if k=='pepperoni':
        i,d=blank(11,11); d.ellipse((0,0,10,10),fill=c('c83020'),outline=c('781408')); d.arc((2,2,8,8),180,280,fill=c('ec6a50'))
        for p in ((4,6),(7,4),(6,8),(3,4)): d.point(p,fill=c('f0988a'))
    if k=='sausage':
        i,d=blank(8,8); d.polygon([(2,0),(6,1),(7,4),(5,7),(1,6),(0,3)],fill=c('9a5a34'),outline=c('4c2410')); d.point([(3,2),(2,3)],fill=c('d09468')); d.point([(5,4),(3,5)],fill=c('6c3818'))
    if k=='peppers':
        i,d=blank(10,8); d.arc((0,0,9,11),180,360,fill=c('14501c'),width=4); d.arc((1,1,8,10),180,360,fill=c('38a83c'),width=2); d.point([(3,2),(4,1)],fill=c('9ce880')); d.rectangle((0,6,2,7),fill=c('14501c')); d.rectangle((7,6,9,7),fill=c('14501c'))
    if k=='mushrooms':
        i,d=blank(10,9); d.pieslice((0,0,9,9),180,360,fill=c('e8d4b4'),outline=c('6c5038')); d.rectangle((3,5,6,8),fill=c('f4e8d0'),outline=c('6c5038')); d.line((3,4,6,4),fill=c('a08060')); d.line((3,2,5,1),fill=c('fffaf0'))
    if k=='onions':
        i,d=blank(10,7); d.arc((0,0,9,11),180,360,fill=c('9868a0'),width=3); d.arc((1,1,8,10),180,360,fill=c('fbf4fb'),width=2)
    if k=='ham':
        i,d=blank(9,8); d.rectangle((0,0,8,7),fill=c('f08c94'),outline=c('983c48')); d.line((2,2,6,2),fill=c('ffc4c4')); d.line((2,5,4,4),fill=c('ffc4c4'))
    if k=='pineapple':
        i,d=blank(10,8); d.polygon([(1,0),(8,0),(9,2),(6,7),(3,7),(0,2)],fill=c('ffdc38'),outline=c('a87008')); d.line((3,2,4,5),fill=c('d8a010')); d.line((6,2,5,5),fill=c('d8a010')); d.point((2,1),fill=c('fff6a8'))
    return i
KINDS=['pepperoni','sausage','peppers','mushrooms','onions','ham','pineapple']
for k in KINDS: save(piece(k),'r_top_'+k)

def shreds(i,box):
    d=ImageDraw.Draw(i); d.rectangle((box[0],box[1],box[2]-1,box[3]-1),fill=c('f0c860'))
    for n in range((box[2]-box[0])*(box[3]-box[1])//7):
        x,y=rnd.randrange(box[0],box[2]-3),rnd.randrange(box[1],box[3]-2); s=rnd.choice((-1,1)); d.line((x,y+(s<0),x+3,y+(s>0)),fill=c(rnd.choice(('fff6cc','ffe898','fff0b0','d8a840'))))

# --- the pizza table: sauce, eight tubs, crusts and the pan's place ---
m,d=blank(256,192,'fbfbfb')
d.rectangle((0,0,255,55),fill=c('55555f')); dither(m,(0,0,256,55),'5f5f6a')
d.line((0,54,255,54),fill=K); d.line((0,55,255,55),fill=c('8b8b94')); d.line((0,56,255,56),fill=K); dither(m,(0,57,256,60),'d5d5dc')
slab(d,3,2,58,50,'b9b9c4','eeeef2','70707c')
d.ellipse((8,5,55,48),fill=c('8d8d98'),outline=K); d.ellipse((11,8,52,45),fill=c('c02c14'),outline=c('4c1008'))
for r in (17,11,5): d.arc((31-r,26-r,32+r,27+r),200,330,fill=c('ec5a38')); d.arc((31-r,26-r,32+r,27+r),20,120,fill=c('8c1c0c'))
for n in range(26): 
    x,y=rnd.randrange(16,48),rnd.randrange(13,40); m.putpixel((x,y),c(rnd.choice(('2c6c24','ffa080','7c180c'))))
for n,k in enumerate(['cheese']+KINDS):
    x,y=64+48*(n%4),2+26*(n//4)
    slab(d,x,y,46,24,'c3c3cd','eeeef2','70707c'); d.rectangle((x+3,y+3,x+42,y+20),fill=c('4c4c56'),outline=K)
    if k=='cheese': shreds(m,(x+4,y+4,x+42,y+20)); continue
    p=piece(k)
    for q in range(46):
        r=p.rotate(rnd.choice((0,90,180,270)),0,True); t,_=blank(256,192); t.paste(r,(rnd.randrange(x+2,x+42),rnd.randrange(y+1,y+19)),r)
        w=t.crop((x+4,y+4,x+42,y+20)); m.paste(w,(x+4,y+4),w)
d=ImageDraw.Draw(m)
d.rectangle((0,178,255,191),fill=c('b9b9c4')); d.line((0,177,255,177),fill=K); d.line((0,178,255,178),fill=c('ffffff')); d.line((0,183,255,183),fill=c('70707c'))
slab(d,96,185,64,5,'d5d5dc')
for n in range(6): # the crusts, one on the other
    y=122-3*n; d.ellipse((3,y-37,77,y+37),fill=c('ecd09c'),outline=c('6c4418')); d.arc((4,y-36,76,y+36),20,160,fill=c('c89c60'))
d.ellipse((10,107-30,70,107+30),fill=c('f8e8c0'),outline=c('d8b478'))
for n in range(60):
    x,y=rnd.randrange(12,68),rnd.randrange(80,134)
    if (x-40)**2+(y-107)**2<780: d.point((x,y),fill=c(rnd.choice(('e4c890','fffaf0','d0a868'))))
save(m,'r_pizza')
i,d=blank(24,40) # ladle; its bowl is under the finger
d.line((13,1,12,27),fill=K,width=5); d.line((13,2,12,27),fill=c('c3c3cd'),width=3); d.line((12,3,11,26),fill=c('ffffff'))
d.ellipse((1,20,22,39),fill=c('9d9daa'),outline=K); d.ellipse((4,22,19,35),fill=c('d03a1c'),outline=c('6c1408')); d.arc((6,24,16,32),190,280,fill=c('ff8060')); save(i,'r_ladle')

# --- the oven: what is behind the pizza, and the front with a window ---
m,d=blank(256,192,'4b6697'); dither(m,(0,0,256,150),'5a78ad',4)
d.rectangle((0,150,255,191),fill=c('8d8d98')); d.line((0,150,255,150),fill=K); dither(m,(0,151,256,158),'70707c')
for x in range(0,256,32): d.line((x,151,x,191),fill=c('70707c'))
for x in (12,236): slab(d,x,122,9,58,'b9b9c4','eeeef2','70707c')
d.rectangle((66,40,190,124),fill=c('3c1408')); 
for y in range(60,112): d.line((70,y,186,y),fill=c(('5c1c08','742808','903808','b04c10')[min(3,(y-60)//13)]))
for y in range(60,111):
    if y%13>9: [m.putpixel((x,y),c(('742808','903808','b04c10','b04c10')[min(3,(y-60)//13)])) for x in range(70+y%2,186,2)]
d.rectangle((0,106,255,121),fill=c('70707c')); d.line((0,105,255,105),fill=K); d.line((0,122,255,122),fill=K)
d.rectangle((0,106,255,110),fill=c('a8a8b4'))
for x in range(0,256,5): d.line((x,106,x-2,110),fill=c('55555f'))
d.line((0,111,255,111),fill=K)
for x in range(4,256,14): d.ellipse((x,113,x+6,119),fill=c('c3c3cd'),outline=K)
save(m,'r_oven')
m,d=blank(256,192)
slab(d,64,2,128,162,'d5d5dc'); dither(m,(67,120,190,160),'c3c3cd'); d=ImageDraw.Draw(m)
slab(d,68,6,120,38,'c81430','f05068','8a0a1e')
d.rectangle((74,11,137,38),fill=c('1c1c28'),outline=K); d.line((75,39,138,39),fill=c('f05068'))
slab(d,146,12,34,26,'eeeef2'); d.ellipse((154,16,171,33),fill=c('ff5a5a'),outline=K); d.arc((157,19,167,29),180,280,fill=c('ffd0d0'))
slab(d,76,52,104,62,'9d9daa','c3c3cd','55555f'); m.paste((0,0,0,0),(81,57,175,109)); d.rectangle((80,56,175,109),outline=K)
for n in range(3): d.line((86+n*4,104-n*2,112+n*4,60),fill=c('ffffff',70)) 
d.rectangle((64,98,67,121),fill=c('2b2b3d')); d.rectangle((188,98,191,121),fill=c('2b2b3d'))
slab(d,76,126,104,28,'b9b9c4','eeeef2','70707c')
for y in range(131,151,4): d.line((84,y,171,y),fill=c('55555f')); d.line((84,y+1,171,y+1),fill=c('eeeef2'))
d.rectangle((70,164,78,190),fill=c('55555f'),outline=K); d.rectangle((178,164,186,190),fill=c('55555f'),outline=K)
save(m,'r_oven_front')
f=Image.open(D/'fast.png').convert('RGBA'); g=Image.open(D/'h_ff.png').convert('RGBA')
for n,s in (('r_skip',f),('r_skip_on',g)):
    b=s.crop((436,386,512,462)); b=b.resize((38,38),0); k=Image.new('L',b.size); ImageDraw.Draw(k).rounded_rectangle((1,2+(n=='r_skip_on'),34,36),5,fill=255); b.putalpha(k); save(b,n)

# --- the cutting table ---
m,d=blank(256,192,'fbfbfb')
d.rectangle((0,0,255,41),fill=c('55555f')); dither(m,(0,0,256,41),'5f5f6a'); d.line((0,41,255,41),fill=K); d.line((0,42,255,42),fill=c('8b8b94')); d.line((0,43,255,43),fill=K); dither(m,(0,44,256,47),'d5d5dc')
for n in range(4): # flat boxes on the shelf
    y=30-6*n; d.rectangle((146,y,242,y+7),fill=c('d0a878'),outline=K); d.rectangle((147,y+4,241,y+6),fill=c('a87c4c'))
slab(d,8,56,110,114,'d8a868','f4d4a0','a06c30')
for y in range(60,166,7):
    for x in range(11,115):
        if (x*3+y)%11<7: m.putpixel((x,y+((x//17)%2)),c('c89454'))
d=ImageDraw.Draw(m); d.rectangle((0,178,255,191),fill=c('b9b9c4')); d.line((0,177,255,177),fill=K); d.line((0,178,255,178),fill=c('ffffff')); d.line((0,183,255,183),fill=c('70707c'))
save(m,'r_cut')
i,d=blank(20,46) # the cutter: handle above, the wheel's lowest point is where it cuts
slab(d,7,0,7,22,'c81430','f05068','8a0a1e'); d.rectangle((8,21,12,30),fill=c('9d9daa'),outline=K); d.ellipse((1,26,19,44),fill=c('d5d5dc'),outline=K); d.arc((3,28,17,42),180,270,fill=c('ffffff')); d.ellipse((8,33,12,37),fill=c('55555f'),outline=K); save(i,'r_cutter')
# The box follows photos of the 1992 one (Canada and US, see MENU-RESEARCH.md): brown cardboard, a green and white checkered diamond,
# a red sign whose two Zs are the arches lying on their side, and boxes to tick for the kind on the front edge. Redrawn, not copied.
KRAFT,DARK,SHADE='c89c6a','a87c4c','8c643a'
def lid(w,h,k=8):
    # The printed top, drawn k times larger and made smaller.
    i=Image.new('RGBA',(w*k,h*k),c(KRAFT)); d=ImageDraw.Draw(i); mx,my=w*k/2,h*k/2; r=min(w,h)*k*0.45
    def dia(q,f): d.polygon([(mx,my-q),(mx+q,my),(mx,my+q),(mx-q,my)],fill=c(f))
    dia(r,'0c7a44'); dia(r*0.95,'f6f2e8'); n=8; q=r*0.88
    for u in range(n):
        for v in range(n):
            if (u+v)%2==0:
                t=lambda a,b:(mx+(a-b)/n*q,my-q+(a+b)/n*q)
                d.polygon([t(u,v),t(u+1,v),t(u+1,v+1),t(u,v+1)],fill=c('0c7a44'))
    bw,bh=r*1.68,r*0.70; x0,y0=mx-bw/2,my-bh/2
    d.rounded_rectangle((x0,y0,x0+bw,y0+bh),r*0.06,fill=c('d81c30'))
    def at(x,y): return (x0+bw*x,y0+bh*y)
    f=ImageFont.truetype('C:/Windows/Fonts/georgia.ttf',int(bh*0.82))
    for t,x in (('Pi',0.05),('a',0.785)): d.text(at(x,0.70),t,font=f,fill=c('fffaf0'),anchor='ls',stroke_width=k//4,stroke_fill=c('fffaf0'))
    for x in (0.32,0.55):
        pts=[(x,0.40),(x+.10,0.33),(x+.20,0.33),(x+.17,0.43),(x+.09,0.55),(x+.17,0.53),(x+.24,0.57),(x+.19,0.70),(x+.08,0.88)]
        d.line([at(*p) for p in pts],fill=c('ffc81e'),width=int(bh*0.095),joint='curve')
    s_=r*0.15; ax,ay=mx,my+r*0.60 # the small arches below the sign
    d.rounded_rectangle((ax-s_,ay-s_,ax+s_,ay+s_),s_*0.3,fill=c('f6f2e8'),outline=c('d81c30'),width=k//2+1)
    for z in (-1,1): d.arc((ax+z*s_*0.32-s_*0.34,ay-s_*0.6,ax+z*s_*0.32+s_*0.34,ay+s_*1.6),180,360,fill=c('d81c30'),width=k)
    return i
def solve(a,b):
    # Linear equations, by elimination.
    m=[list(map(float,r))+[float(v)] for r,v in zip(a,b)]; n=len(m)
    for i in range(n):
        j=max(range(i,n),key=lambda q:abs(m[q][i])); m[i],m[j]=m[j],m[i]; m[i]=[v/m[i][i] for v in m[i]]
        for q in range(n):
            if q!=i: m[q]=[v-m[q][i]*w for v,w in zip(m[q],m[i])]
    return [r[n] for r in m]
def ticks(d,x0,x1,y,h):
    # The front edge: a square to tick for each kind, and its name too small to read.
    for n in range(4):
        x=x0+(x1-x0)*n//4+3; d.rectangle((x,y,x+h,y+h),outline=c('c81c2c')); d.line((x+h+3,y+h//2,x+h+10,y+h//2),fill=c('2c6c40'))
i,d=blank(100,132) # the box, open: the lid stands up behind
d.polygon([(6,2),(93,2),(97,40),(2,40)],fill=c(DARK),outline=K); d.polygon([(10,6),(89,6),(92,37),(7,37)],fill=c('bc9060')); dither(i,(12,28,88,37),DARK); d=ImageDraw.Draw(i)
d.rectangle((0,40,99,131),fill=c('d8b080'),outline=K); d.rectangle((5,45,94,126),fill=c('bc9060'),outline=c(SHADE)); dither(i,(6,46,94,52),SHADE); save(i,'r_pbox_open')
i,d=blank(100,92); top=lid(98,82).resize((98,82),Image.LANCZOS); i.paste(top,(1,1))
# The sides: a small logo and "Made Fresh, Oven-Baked" on the left, "Real Cheese" and a heart on the right, too small to read.
d.rectangle((4,8,9,14),outline=c('c81c2c')); d.line((6,10,6,12),fill=c('c81c2c')); d.line((7,10,7,12),fill=c('c81c2c'))
for y in range(18,68):
    if y not in (27,28,36,37,38,46,47): d.point((6+(y*7%5<2),y),fill=c('2c6c40'))
    if y<62 and y not in (27,28,35,36,45,46,52,53): d.point((92+(y*5%7<3),y),fill=c('2c6c40'))
d.polygon([(90,67),(92,65),(93,66),(94,65),(96,67),(93,71)],fill=c('d81c30'))
d.rectangle((0,0,99,91),outline=K); d.line((1,1,98,1),fill=c('e0bc90')); d.line((1,1,1,82),fill=c('e0bc90')); d.rectangle((1,84,98,90),fill=c(DARK)); d.line((1,83,98,83),fill=c(SHADE)); ticks(d,4,98,85,4); save(i,'r_pbox_shut')
i,d=blank(76,36) # the same on the counter, leaning back
big=lid(76,76); W=big.width; k=8
quad=[(8*k,0),(68*k,0),(76*k,24*k),(0,24*k)]; src=[(0,0),(W,0),(W,W),(0,W)]; A=[];B=[]
for (x,y),(u,v) in zip(quad,src): A+=[[x,y,1,0,0,0,-u*x,-u*y],[0,0,0,x,y,1,-v*x,-v*y]]; B+=[u,v]
flat=big.transform((76*k,24*k),Image.PERSPECTIVE,solve(A,B),Image.BICUBIC).resize((76,24),Image.LANCZOS)
m=Image.new('L',(76,24)); ImageDraw.Draw(m).polygon([(8,0),(67,0),(75,24),(0,24)],fill=255); i.paste(flat.convert('RGB'),(0,0),m)
d.polygon([(8,0),(67,0),(75,24),(0,24)],outline=K)
d.rectangle((0,24,75,34),fill=c(DARK),outline=K); d.line((1,25,74,25),fill=c('d8b080')); d.line((1,33,74,33),fill=c(SHADE)); ticks(d,2,72,27,4); save(i,'r_pbox_small')

# --- icon, and the four icons of the menu at three quarters, so that four rows fit ---
i,d=blank(48,48); d.rounded_rectangle((0,0,47,47),8,fill=c('d83828'),outline=c('8c8c96'))
for y in range(24,47):
    for x in range(1,47):
        if (x+y)%2 and i.getpixel((x,y))==c('d83828'): i.putpixel((x,y),c('ec6048'))
d.ellipse((5,5,42,42),fill=c('d89848'),outline=K); d.ellipse((9,9,38,38),fill=c('ffe08c'),outline=c('c02c14'))
p=piece('pepperoni')
for x,y in ((18,9),(28,15),(10,17),(18,20),(27,26),(13,27)): i.paste(p,(x,y),p)
d.line((23,6,23,41),fill=c('7a3c14')); d.line((6,23,41,23),fill=c('7a3c14')); save(i,'r_icon_pizza')
for k in ('flurry','shaker','pizza','pickup'):
    Image.open(D/f'r_icon_{k}.png').convert('RGBA').resize((72,72),Image.LANCZOS).save(D/f'r_small_{k}.png')
