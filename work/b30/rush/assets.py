# Pictures of Drive-Thru Rush. Run from the project root: python work/b30/rush/assets.py [output folder]
# Drawn here at the DS's own size (256 x 192) and saved at twice that. The car at the window and its driver are cut from the
# DS's own Drive-Thru picture (v_post) and painted in eight colours, and the burger is its Big Mac box; the rest is ours.
import sys
from pathlib import Path
from PIL import Image,ImageDraw
S=Path('outputs/source/en'); D=Path(sys.argv[1] if len(sys.argv)>1 else 'work/b30/copies/rush/en')
K=(0,0,0,255)
def c(h,a=255): return tuple(int(h[i:i+2],16) for i in (0,2,4))+(a,)
def save(i,n): i.resize((i.width*2,i.height*2),0).save(D/(n+'.png')); print(n,i.size)
def ds(n): i=Image.open(S/(n+'.png')).convert('RGBA'); return i.resize((i.width//2,i.height//2),0)
def blank(w,h,f=None): i=Image.new('RGBA',(w,h),c(f) if f else (0,0,0,0)); return i,ImageDraw.Draw(i)
def slab(d,x,y,w,h,f,hi='ffffff',lo='8b8b94',o=K):
    d.rectangle((x,y,x+w-1,y+h-1),fill=c(f),outline=o)
    d.line((x+1,y+1,x+w-2,y+1),fill=c(hi)); d.line((x+1,y+1,x+1,y+h-2),fill=c(hi))
    d.line((x+2,y+h-2,x+w-2,y+h-2),fill=c(lo)); d.line((x+w-2,y+2,x+w-2,y+h-2),fill=c(lo))
def dither(i,box,f,k=2):
    for y in range(box[1],box[3]):
        for x in range(box[0],box[2]):
            if (x+y)%k==0: i.putpixel((x,y),c(f))
def arches(d,x,y,s,f='ffcb20'):
    for k in (-1,1): d.arc((x+k*s//2-s//2,y-2*s,x+k*s//2+s//2,y+2*s),180,360,fill=c(f),width=max(1,s//3))

# --- eight cars: the big one at the window, the one on the ticket, and the one on the map ---
PAINT=['ffffff','ee3a34','4a80f0','ffd428','44b858','ff9030','b070e0','f48cc0']
HAIR=[None,'6a3c1c','20202c','8c5a28','5a2c14','303038','c08838','70401c']
COAT=['f08c28','4a78d8','e04848','3c9c5c','f0c030','8858c0','d8d8e4','48a8c8']
post=ds('v_post')
car=post.crop((66,45,226,145)) # 160 x 100, the driver near (84,60)
W,H=car.size; px=car.load(); stack=[(x,0) for x in range(W)]+[(0,0)]; seen=set()
while stack: # take the blue sky off
    x,y=stack.pop()
    if (x,y) in seen or not (0<=x<W and 0<=y<H): continue
    r,g,b,a=px[x,y]
    if b-r<38 or r+g+b<120: continue
    seen.add((x,y)); stack+=[(x+1,y),(x-1,y),(x,y+1),(x,y-1)]
for p in seen: px[p]=(0,0,0,0)
def lum(p): return (p[0]*3+p[1]*5+p[2]*2)/10
for n,(paint,hair,coat) in enumerate(zip(PAINT,HAIR,COAT)):
    i=car.copy(); q=i.load(); t=c(paint); h=c(hair) if hair else None; j=c(coat)
    for y in range(H):
        for x in range(W):
            r,g,b,a=q[x,y]
            if not a: continue
            face=66<x<104 and 32<y<90
            if max(r,g,b)-min(r,g,b)<46 and lum((r,g,b))>118 and n>0:
                l=lum((r,g,b))/235; q[x,y]=tuple(min(255,int(v*min(l,1)+max(0,l-1)*200)) for v in t[:3])+(255,)
            elif face and r>200 and 90<g<190 and b<90 and y>66: # jacket
                l=lum((r,g,b))/165; q[x,y]=tuple(min(255,int(v*l)) for v in j[:3])+(255,)
            elif face and h and lum((r,g,b))<62 and 33<y<58 and 68<x<101 and (r,g,b)!=(0,0,0): q[x,y]=h
    save(i,'r_rush_car%d'%n)
    dark=tuple(int(v*0.72) for v in t[:3])+(255,)
    i,d=blank(25,13) # from the side
    d.polygon([(5,5),(8,1),(16,1),(20,5)],fill=c('9cc4e0'),outline=K); d.line((12,1,12,5),fill=K)
    d.rectangle((1,5,23,9),fill=t,outline=K); d.line((2,8,22,8),fill=dark); d.point((22,6),fill=c('ffe680'))
    for x in (4,16): d.ellipse((x,7,x+5,12),fill=c('303038'),outline=K); d.point((x+2,9),fill=c('d0d0d8')); d.point((x+3,10),fill=c('d0d0d8'))
    save(i,'r_rush_side%d'%n)
    i,d=blank(22,12) # from above, driving to the right
    for x in (3,14): d.rectangle((x,0,x+4,11),fill=K)
    d.rounded_rectangle((0,1,21,10),3,fill=t,outline=K); d.rectangle((6,2,14,9),fill=c('88b0cc'),outline=dark); d.rectangle((8,3,12,8),fill=t); d.line((20,3,20,3),fill=c('ffffd0')); d.line((20,8,20,8),fill=c('ffffd0'))
    save(i,'r_rush_top%d'%n)

# --- food, about 28 x 30, standing on its lower edge ---
box=ds('v_b1'); W,H=box.size; px=box.load()
for x0,y0 in ((0,0),(W-1,0),(0,H-1),(W-1,H-1)):
    base=px[x0,y0]; st=[(x0,y0)]
    while st:
        x,y=st.pop()
        if 0<=x<W and 0<=y<H and px[x,y][3] and sum(abs(px[x,y][k]-base[k]) for k in range(3))<40 and sum(px[x,y][:3])>60: px[x,y]=(0,0,0,0); st+=[(x+1,y),(x-1,y),(x,y+1),(x,y-1)]
save(box,'r_rush_burger')
def cup(w,h,band):
    i,d=blank(w,h+6); y=6
    d.polygon([(1,y+2),(w-2,y+2),(w-5,h+5),(4,h+5)],fill=c('fbfbfb'),outline=K)
    d.line((w-6,y+4,w-8,h+3),fill=c('d5dde6'),width=2)
    d.rectangle((4,h-3,w-5,h+1),fill=c(band)); d.line((4,h+2,w-5,h+2),fill=c('ffcb48')); d.polygon([(0,h),(3,h-4),(4,h+6),(0,h+6)],fill=(0,0,0,0)); d.polygon([(w-1,h),(w-4,h-4),(w-5,h+6),(w-1,h+6)],fill=(0,0,0,0))
    d.line((1,y+2,4,h+5),fill=K); d.line((w-2,y+2,w-5,h+5),fill=K); d.line((4,h+5,w-5,h+5),fill=K)
    return i,d
i,d=cup(20,24,'e02020'); d.line((11,0,10,8),fill=K,width=3); d.line((11,1,10,8),fill=c('f05050')); d.rounded_rectangle((0,5,19,9),1,fill=c('dfe8f0'),outline=K); d.line((2,6,17,6),fill=c('ffffff')); arches(d,10,20,3); save(i,'r_rush_cola')
BITS={'cookie':('2a1a16','54382e'),'candy':('e02424','2468d8','28a040','f0b020'),'berry':('d81838','f04058'),'honey':('e8961c','c87010')}
TINT={'cookie':'e8dcd4','candy':'fbf0dc','berry':'fbc4d0','honey':'fbe6b0'}
for k in BITS:
    i,d=cup(22,20,'2f86d8'); d.line((15,0,12,9),fill=K,width=3); d.line((15,1,12,9),fill=c('e8c080'))
    d.ellipse((1,3,20,13),fill=c(TINT[k]),outline=K); d.rectangle((3,9,18,11),fill=c('fbfbfb')); d.line((2,10,19,10),fill=K)
    for n in range(13):
        x,y=4+(n*5)%14,5+(n*3)%4; d.rectangle((x,y,x+1,y),fill=c(BITS[k][n%len(BITS[k])]))
    for n in range(5): d.point((7+n*2,15+n%2),fill=c(BITS[k][n%len(BITS[k])]))
    save(i,'r_rush_flurry_'+k)
for k in ('pickle','cheddar','pepper'):
    i,d=blank(24,31); d.rectangle((1,2,22,30),fill=c('d8a070'),outline=K); d.rectangle((2,3,21,8),fill=c('b8804c')); d.line((2,9,21,9),fill=c('7c5030')); d.line((3,10,3,28),fill=c('ecc098')); d.line((20,10,20,29),fill=c('b8804c')); d.polygon([(2,29),(2,26),(21,22),(21,29)],fill=c('e02020')); d.line((1,30,22,30),fill=K)
    p=ds('r_pack_'+k).crop((3,8,23,28)).resize((14,14),0); d.rectangle((4,10,19,25),fill=c('ffffff'),outline=K); i.paste(p,(5,11),p); save(i,'r_rush_shaker_'+k)
for k in ('pepperoni','sausage','cheese'):
    i,d=blank(32,22); d.polygon([(4,3),(27,3),(31,15),(0,15)],fill=c('d8a868'),outline=K); d.rectangle((0,15,31,21),fill=c('b8804c'),outline=K); d.line((1,16,30,16),fill=c('ecc890'))
    d.polygon([(15,4),(25,9),(16,14),(6,9)],fill=c('ffffff'),outline=c('2c7c34'))
    d.ellipse((9,4,22,14),fill=c('fbe2a4'),outline=c('9a5a24'))
    if k!='cheese':
        for x,y in ((11,7),(17,5),(18,9),(13,10)): d.ellipse((x,y,x+2,y+2),fill=c('c83020' if k=='pepperoni' else '7a4020'))
    else:
        for x,y in ((12,7),(18,6),(16,10)): d.point((x,y),fill=c('d08030'))
    arches(d,15,20,2,'e02020'); save(i,'r_rush_pizza_'+k)

# --- the bag, the carrier, the parking sign ---
i,d=blank(54,50); d.polygon([(3,10),(7,1),(46,1),(50,10)],fill=c('7c5030'),outline=K); dither(i,(8,3,46,9),'8c6038'); d=ImageDraw.Draw(i)
d.rectangle((3,10,50,49),fill=c('d8a070'),outline=K); d.line((4,11,49,11),fill=c('f0c8a0')); d.line((4,12,4,48),fill=c('ecc098')); d.line((49,12,49,48),fill=c('b8804c')); d.polygon([(4,48),(4,44),(49,37),(49,48)],fill=c('e02020')); arches(d,41,48,4); save(i,'r_rush_bag')
j=i.copy(); d=ImageDraw.Draw(j); d.rectangle((0,0,53,9),fill=(0,0,0,0)); d.rectangle((3,10,50,18),fill=c('ecc098'),outline=K); d.line((4,17,49,17),fill=c('b8804c')); save(j,'r_rush_bag_shut') # its top folded over
i,d=blank(58,16); d.rounded_rectangle((0,2,57,15),4,fill=c('b0a498'),outline=K); d.line((4,3,53,3),fill=c('d8d0c4')); dither(i,(3,9,55,14),'94887c'); d=ImageDraw.Draw(i); d.line((28,3,28,14),fill=c('70685c')); save(i,'r_rush_carrier')
i,d=blank(30,42); d.rectangle((13,26,16,41),fill=c('9d9daa'),outline=K); slab(d,1,1,28,27,'2468d8','70a0ff','123c8c')
d.rectangle((10,6,13,22),fill=c('ffffff')); d.rectangle((10,6,19,8),fill=c('ffffff')); d.rectangle((10,14,19,16),fill=c('ffffff')); d.rectangle((18,7,21,15),fill=c('ffffff')); save(i,'r_rush_park')

# --- the present window: shelf on the left, window on the right, counter below; the car goes behind the frame ---
def sky(i,x0,y0,x1,y1):
    for y in range(y0,y1):
        for x in range(x0,x1): i.putpixel((x,y),c('5a7fb4' if (x+y)%2 else '4b6fa6') if (x-y//2)%90<60 else c('6a90c4' if (x+y)%2 else '5a7fb4'))
back,d=blank(256,160,'fbf6d0'); sky(back,96,0,256,104)
d=ImageDraw.Draw(back); d.rectangle((96,88,255,104),fill=c('70707c')); dither(back,(96,88,256,104),'7c7c88')
save(back,'r_rush_back')
f,d=blank(256,160)
d.rectangle((0,0,97,106),fill=c('55555f'),outline=K) # rack
for n in range(3):
    y=1+35*n; d.rectangle((3,y,94,y+30),fill=c('3a3a46')); dither(f,(3,y,95,y+9),'2c2c36'); d=ImageDraw.Draw(f)
    d.rectangle((1,y+30,96,y+34),fill=c('c3c3cd'),outline=K); d.line((2,y+31,95,y+31),fill=c('ffffff'))
for x in (33,64): d.line((x,1,x,31),fill=c('55555f'))
for y0,y1,x0,x1 in ((0,4,98,256),(0,104,98,104),(0,104,250,256)): # frame
    d.rectangle((x0,y0,x1-1,y1),fill=c('3a3a42'),outline=K)
d.line((102,4,102,100),fill=c('70707c')); d.line((99,3,254,3),fill=c('70707c'))
d.rectangle((98,98,255,106),fill=c('c3c3cd'),outline=K); d.line((99,99,254,99),fill=c('ffffff')) # sill
d.rectangle((0,107,255,159),fill=c('fbfbfb')); d.line((0,107,255,107),fill=K); dither(f,(0,108,256,112),'d5d5dc'); dither(f,(0,150,256,160),'e4e4ea')
save(f,'r_rush_front')
# --- the parking lot, with the same counter below ---
l,d=blank(256,160); sky(l,0,0,256,46); d=ImageDraw.Draw(l)
for x,h,w in ((0,16,60),(54,24,44),(150,20,70),(214,28,42)): d.rectangle((x,46-h,x+w,46),fill=c('3c5a84'))
d.rectangle((0,40,255,47),fill=c('3c8c44'),outline=c('1c5024')); dither(l,(1,41,255,47),'54a85c'); d=ImageDraw.Draw(l)
d.rectangle((0,48,255,106),fill=c('70707c')); dither(l,(0,48,256,107),'787884'); d=ImageDraw.Draw(l)
for x in (20,232): d.polygon([(x,48),(x+4,48),(x+(8 if x>99 else -8)+4,106),(x+(8 if x>99 else -8)-2,106)],fill=c('f4f4f8'))
d.rectangle((0,107,255,159),fill=c('fbfbfb')); d.line((0,107,255,107),fill=K); dither(l,(0,108,256,112),'d5d5dc'); dither(l,(0,150,256,160),'e4e4ea')
save(l,'r_rush_lot')

# --- menu icons: a car at the window with a clock ---
top=Image.new('RGBA',(48,48),c('2f6fd0'))
for n,s in (('r_small_rush',36),('r_icon_rush',48)):
    i,d=blank(s,s); d.rounded_rectangle((0,0,s-1,s-1),6 if s==36 else 8,fill=c('2f6fd0')); dither(i,(3,3,s-3,s//2),'3f80e0'); d=ImageDraw.Draw(i)
    y=s-15; d.rectangle((0,s-9,s-1,s-6),fill=c('50505c'))
    d.polygon([(6,y),(11,y-8),(s-14,y-8),(s-8,y)],fill=c('bfe0f4'),outline=K); d.line((s//2-1,y-8,s//2-1,y),fill=K)
    d.rounded_rectangle((3,y,s-4,y+7),2,fill=c('ee3a34'),outline=K); d.line((5,y+1,s-7,y+1),fill=c('ff8a80')); d.rectangle((s-7,y+2,s-6,y+3),fill=c('ffe680'))
    for x in (7,s-15): d.ellipse((x,y+4,x+7,y+11),fill=c('303038'),outline=K); d.rectangle((x+3,y+7,x+4,y+8),fill=c('d0d0d8'))
    r=6 if s==36 else 9; x=s-r-4; yy=r+3; d.ellipse((x-r,yy-r,x+r,yy+r),fill=c('ffffff'),outline=K); d.line((x,yy,x,yy-r+2),fill=c('db2079'),width=2 if s==48 else 1); d.line((x,yy,x+r-3,yy),fill=K)
    m=Image.new('L',(s,s),0); ImageDraw.Draw(m).rounded_rectangle((0,0,s-1,s-1),6 if s==36 else 8,fill=255); o,_=blank(s,s); o.paste(i,(0,0),m); save(o,n)
