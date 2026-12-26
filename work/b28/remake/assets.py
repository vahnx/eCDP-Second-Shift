# Pictures of the two Modern activities (McFlurry, Shaker Fries). Run from the project root: python work/b28/remake/assets.py
# Starts from the DS stations in outputs/source/en and draws the new machines and props at the DS's own size (256 x 192), saved at twice that.
import random
from pathlib import Path
from PIL import Image,ImageDraw
D=Path('outputs/source/en')
K=(0,0,0,255)
def c(h,a=255): return tuple(int(h[i:i+2],16) for i in (0,2,4))+(a,)
def src(n,box=None):
    i=Image.open(D/(n+'.png')).convert('RGBA'); i=i.crop(box) if box else i
    return i.resize((i.width//2,i.height//2),0)
def save(i,n): i.resize((i.width*2,i.height*2),0).save(D/(n+'.png')); print(n,i.size)
def slab(d,x,y,w,h,f,hi='ffffff',lo='8b8b94',o=K):
    # A box with a lit left and top edge and a shaded right and bottom one, as the DS stations have.
    d.rectangle((x,y,x+w-1,y+h-1),fill=c(f),outline=o)
    d.line((x+1,y+1,x+w-2,y+1),fill=c(hi)); d.line((x+1,y+1,x+1,y+h-2),fill=c(hi))
    d.line((x+2,y+h-2,x+w-2,y+h-2),fill=c(lo)); d.line((x+w-2,y+2,x+w-2,y+h-2),fill=c(lo))
def dither(i,box,f):
    p=i.load()
    for y in range(box[1],box[3]):
        for x in range(box[0],box[2]):
            if (x+y)%2: p[x,y]=c(f)

# --- soft serve and mixer: the DS drinks station with two new machines -------------------------------------
m=src('v_drinks'); d=ImageDraw.Draw(m)
d.rectangle((24,0,250,120),fill=c('4b6697'))
for y in range(121):
    for x in range(24,251):
        if (x+y)%4==0: m.putpixel((x,y),c('5a78ad'))
slab(d,24,-2,116,124,'d5d5dc') # the soft serve machine
slab(d,28,3,108,29,'eeeef2'); dither(m,(30,24,134,30),'dcdce4')
for i in range(2):
    x=52+56*i
    slab(d,x-20,8,40,15,'2b2b3d','55556b','15151f') # its display
    slab(d,x-22,36,44,78,'c3c3cd'); d.rectangle((x-19,39,x+18,110),fill=c('9d9daa')); dither(m,(x-19,39,x+19,58),'b2b2be')
    slab(d,x-12,34,24,14,'eeeef2') # head
    d.polygon([(x-7,48),(x+6,48),(x+3,57),(x-4,57)],fill=c('70707c'),outline=K); d.line((x-3,50,x-2,55),fill=c('c3c3cd'))
    slab(d,x-20,108,40,8,'5b5b68','8b8b98','33333d')
    for k in range(5): d.line((x-15+7*k,110,x-12+7*k,110),fill=K)
slab(d,147,-2,66,124,'d5d5dc') # the mixer
slab(d,151,4,58,34,'c81430','f05068','8a0a1e')
d.rectangle((158,10,201,17),fill=c('ffcb48'),outline=K)
for k in range(5): d.line((162+8*k,13,166+8*k,13),fill=c('c81430'))
slab(d,176,24,9,9,'ff5a5a','ffc0c0','a01010')
d.rectangle((152,42,207,108),fill=c('83838f'),outline=K); dither(m,(153,43,207,56),'9d9daa')
slab(d,170,38,20,11,'eeeef2'); slab(d,176,48,8,6,'70707c','b0b0bc','44444e')
slab(d,154,108,52,8,'5b5b68','8b8b98','33333d')
slab(d,219,46,31,75,'eeeef2') # spoon holder
d.rectangle((223,60,245,117),fill=c('b9b9c4'),outline=K)
d.rectangle((24,121,250,122),fill=c('e9e6da'))
save(m,'r_machine')

# --- toppings: the DS prep table with sweets in the tubs and syrups in the dispensers ----------------------
t=src('y_prep',(0,384,512,768)); d=ImageDraw.Draw(t)
d.rectangle((146,96,254,161),fill=t.getpixel((60,120)))
for y in range(82,98): # the lamp clips and the lettuce: the counter's edge without them
    for x in list(range(143,172))+(list(range(212,254)) if y<87 else []): t.putpixel((x,y),t.getpixel((180 if y>85 else 254,y)))
for y in range(160,164):
    for x in range(144,256): t.putpixel((x,y),t.getpixel((60,y)))
rnd=random.Random(4)
FOOD={'cookie':['2a1a16','3d2822','54382e','f4eee2'],'candy':['e02424','2468d8','28a040','f0b020','e06818','7a3c1c'],'berry':['d81838','f04058','a80c28','ff8894'],
      'honey':['e8961c','f8bc48','c87010','ffe090'],'nut':['a8683c','c88c58','7c4824','e4b884'],'mint':['58c898','88e0b8','389870','2a1a16']}
def food(i,box,k,step=3):
    q=ImageDraw.Draw(i)
    for y in range(box[1],box[3],step-1):
        for x in range(box[0]+(y//2)%2,box[2],step):
            h=rnd.choice(FOOD[k]); q.rectangle((x,y,min(x+step-1,box[2]-1),min(y+1,box[3]-1)),fill=c(h))
            if k=='candy': q.point((x,y),fill=c('ffffff'))
    # dark seams between the lumps
    for n in range((box[2]-box[0])*(box[3]-box[1])//14): q.point((rnd.randrange(box[0],box[2]),rnd.randrange(box[1],box[3])),fill=c('201818'))
WELL={'cookie':(154,43),'candy':(195,43),'berry':(234,43),'honey':(154,72),'nut':(195,72),'mint':(234,72)}
for k,(x,y) in WELL.items():
    w=16 if x!=234 else 15
    d.rectangle((x-w,y-10,x+w,y+10),fill=c('8d8d98'),outline=K); d.line((x-w+1,y-9,x+w-1,y-9),fill=c('c9c9d2'))
    food(t,(x-w+2,y-7,x+w-1,y+9),k)
SYRUP={'choc':'4a2410','caramel':'d88820','straw':'e83058'}
for k,x in zip(SYRUP,(22,66,111)):
    for yy in range(42,72): # the syrup seen in the cone
        half=max(1,int(13-(yy-40)*0.33))
        for xx in range(x-half,x+half):
            if (xx+yy)%5: t.putpixel((xx,yy),c(SYRUP[k]))
    d.line((x-7,44,x-3,60),fill=c('ffffff'))
    d.rectangle((x-2,72,x+1,79),fill=c(SYRUP[k]),outline=K)
save(t,'r_tops')

# --- small sprites -----------------------------------------------------------------------------------------
def blank(w,h): i=Image.new('RGBA',(w,h)); return i,ImageDraw.Draw(i)
i,d=blank(34,46) # syrup dispenser held over the cup, in three colours
for n,k in enumerate(SYRUP):
    i,d=blank(34,46); d.rectangle((3,0,30,6),fill=c('eeeef2'),outline=K); d.polygon([(4,6),(29,6),(20,36),(13,36)],fill=c('d5d5dc'),outline=K)
    d.polygon([(7,10),(26,10),(18,34),(15,34)],fill=c(SYRUP[k])); d.line((9,12,14,30),fill=c('ffffff')); d.rectangle((14,36,19,44),fill=c(SYRUP[k]),outline=K); save(i,'r_syrup_'+k)
for k in FOOD: # scoop with topping
    i,d=blank(38,18); d.line((22,9,37,3),fill=K,width=5); d.line((22,9,36,3),fill=c('c3c3cd'),width=3)
    d.ellipse((0,3,26,17),fill=c('9d9daa'),outline=K); food(i,(4,4,23,11),k); d.arc((0,3,26,17),0,180,fill=K); save(i,'r_scoop_'+k)
def spoon(kind): # 1990s: the hollow square plastic spoon that is the mixer; today: a metal beater, and a wooden spoon for the guest
    i,d=blank(12,48)
    if kind=='plastic':
        d.rectangle((3,0,8,33),fill=c('fbfbff'),outline=K); d.line((5,2,5,31),fill=c('c8c8d8')); d.rectangle((4,1,7,3),fill=c('70707c'))
        d.ellipse((0,31,11,47),fill=c('fbfbff'),outline=K); d.line((3,35,3,43),fill=c('c8c8d8'))
    if kind=='metal':
        d.rectangle((4,0,7,30),fill=c('b0b0bc'),outline=K); d.line((5,1,5,29),fill=c('ffffff'))
        d.rectangle((1,30,10,45),outline=K,fill=c('8d8d98')); d.rectangle((4,33,7,42),fill=(0,0,0,0),outline=K); d.line((2,31,2,44),fill=c('eeeef2'))
    if kind=='wood':
        d.rectangle((4,0,7,33),fill=c('d8a868'),outline=K); d.line((5,1,5,32),fill=c('f0cc94')); d.ellipse((1,30,10,47),fill=c('d8a868'),outline=K); d.line((4,34,4,42),fill=c('f0cc94'))
    return i
for k in ('plastic','metal','wood'): save(spoon(k),'r_spoon_'+k)

# paper bag of the shaker fries, from the DS drive-thru bag: open, folded, and with the arches in the middle
b=src('v_g6'); w,h=b.size
def bag(state):
    top=14; i=Image.new('RGBA',(w,h+top)); i.paste(b,(0,top)); q=ImageDraw.Draw(i)
    if state=='open':
        q.polygon([(0,top+1),(6,top-10),(w-7,top-10),(w-1,top+1),(w-7,top+8),(6,top+8)],fill=c('6e4a34'),outline=K)
        q.polygon([(3,top+1),(8,top-7),(w-9,top-7),(w-4,top+1)],fill=c('8b6248'))
        q.line((1,top+2,6,top+9),fill=c('f0ccaa')); q.line((6,top+9,w-7,top+9),fill=c('f0ccaa')); q.line((w-7,top+9,w-2,top+2),fill=c('f0ccaa'))
    else:
        i.paste((0,0,0,0),(0,0,w,top+12)); q=ImageDraw.Draw(i)
        q.rectangle((0,top+12,w-1,top+24),fill=c('d09c78'),outline=K); q.line((1,top+13,w-2,top+13),fill=c('f0ccaa')); q.line((1,top+22,w-2,top+22),fill=c('a87858'))
    return i
save(bag('open'),'r_bag_open'); save(bag('shut'),'r_bag_shut')

SEASON={'pickle':('3c9c3c','a4e07c','1c6424'),'cheddar':('f09018','ffd868','b05c08'),'pepper':('d02020','ff8c70','8c0c10')}
def emblem(q,k,x,y):
    if k=='pickle': q.ellipse((x-5,y-4,x+5,y+4),fill=c('8cc84c'),outline=c('1c6424')); [q.point(p,fill=c('e8ffc0')) for p in ((x-2,y-1),(x+1,y+1),(x+2,y-2),(x-1,y+2))]
    if k=='cheddar': q.polygon([(x-6,y+3),(x+5,y-4),(x+5,y+3)],fill=c('ffd020'),outline=c('b05c08')); q.point((x+1,y+1),fill=c('b05c08')); q.point((x+3,y-1),fill=c('b05c08'))
    if k=='pepper': q.line((x-5,y+3,x+3,y-1),fill=c('ff2818'),width=4); q.line((x+3,y-2,x+5,y-5),fill=c('38a038'),width=2)
for k,(f,l,s) in SEASON.items():
    for torn in (0,1):
        i,d=blank(26,34); y0=6 if torn else 0
        d.rectangle((1,y0,24,33),fill=c(f),outline=K); d.line((2,y0+1,2,32),fill=c(l)); d.line((23,y0+1,23,32),fill=c(s)); d.line((2,31,23,31),fill=c(s))
        if torn:
            for x in range(1,25): 
                e=6+(x%4)//2; [i.putpixel((x,yy),(0,0,0,0)) for yy in range(0,e)]; i.putpixel((x,e),K)
        else:
            for x in range(3,23,3): d.point((x,6),fill=c('ffffff')); d.point((x+1,6),fill=c('ffffff'))
            d.line((2,1,23,1),fill=c(l))
        d.ellipse((4,12,21,26),fill=c('fff8e8'),outline=c(s)); emblem(d,k,12,19); save(i,'r_pack_%s%s'%(k,'_torn' if torn else ''))

# a row of the DS list as a loose button, normal and pressed
for n,(f,y0,high) in {'r_row':('list',44,60),'r_row_on':('list_sel',36,78)}.items():
    x0,wide=(88,362) if f=='list' else (0,388)
    r=src(f,(x0,y0,x0+wide,y0+high)); k=Image.new('L',r.size); ImageDraw.Draw(k).rounded_rectangle((0,0,r.width-1,r.height-1),6,fill=255)
    if f=='list_sel': # without the pen above the row
        r=r.copy()
    r.putalpha(k); save(r,n)
# icons of the menu and the order panel, framed like the DS ones (48 x 48)
def icon(f,g):
    i,d=blank(48,48); d.rounded_rectangle((0,0,47,47),8,fill=c(f),outline=c('8c8c96'))
    for y in range(24,47):
        for x in range(1,47):
            if (x+y)%2 and i.getpixel((x,y))==c(f): i.putpixel((x,y),c(g))
    return i,d
i,d=icon('2a90e0','56b0f0')
s=spoon('plastic').rotate(-14,0,True); i.paste(s.crop((0,0,s.width,34)),(24,0),s.crop((0,0,s.width,34)))
for x,y,r in ((23,21,11),(17,23,7),(29,23,7)): d.ellipse((x-r,y-r+2,x+r,y+r-2),fill=c('fbfbfb'))
food(i,(16,17,31,20),'candy'); d.polygon([(10,24),(37,24),(33,44),(14,44)],fill=c('f4f4fa'),outline=K); d.polygon([(12,31),(35,31),(34,36),(13,36)],fill=c('e02020')); d.line((12,37,34,37),fill=c('ffcb48')); d.line((13,26,16,42),fill=c('ffffff'))
save(i,'r_icon_flurry')
i,d=icon('48b050','78d070')
f=src('v_f2') if (D/'v_f2.png').exists() else None
s=bag('shut').crop((0,26,w,h+14)).resize((26,31),0); i.paste(s,(11,9),s)
for x,y in ((5,10),(6,34),(41,12),(42,34)): d.arc((x-5,y-6,x+5,y+6),110 if x<20 else -70,250 if x<20 else 70,fill=c('ffffff'),width=2)
save(i,'r_icon_shaker')
i,d=icon('f0b020','ffd060'); s=src('v_box1_a'); g=src('v_f0'); g=g.crop((0,0,g.width,min(40,g.height))); i.paste(g,((48-g.width)//2,6),g); save(i,'r_icon_pickup')
