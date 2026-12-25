# Build 12: menu pictures and cards in en, fr, ja, plus strings.dat for all words. Safe to rerun:
#   python work/b12/translate_cards.py      Wording lives in work/b4/words.py.
# CARDS lists the cards of an activity by kind, so the next activities only need a line each.
import sys
sys.path.insert(0,'work/b4')
import clean,translate as t
from translate import *
SRC11='work/b12/orig/'
# prefix: list entry, wording of the card name, cards, ticked lines, temperature title, LED, time, station picture behind START!
CARDS={
 'c_':('Cheeseburger','cb_card',('expect','prep','hold','wash','start'),('warm','fresh','looks','safe'),None,None,'3550','u_rack'),
 'g_':('Big Mac','bm_card',('expect','prep','hold','wash','start'),('warm','fresh','looks','safe'),None,None,'3550','u_rack'),
 'y_':('Teriyaki McBurger','tb_card',('expect','prep','hold','wash','start'),('warm','fresh','looks','safe'),None,None,'3550','u_rack'),
 'o_':('Filet-O-Fish','ff_card',('expect','prep','hold','wash','start'),('warm','fresh','looks','safe'),None,None,'3550','u_rack'),
}
def behind(im,pic,box):
 # Take START! away: the same machines stand on the upper screen of the station, moved by a few pixels.
 up=Image.open('outputs/source/en/'+pic+'.png').convert('RGB').crop((0,0,512,384)).resize((256,192),0);a,b=im.load(),up.load()
 pts=[(x,y) for x in range(20,240,3) for y in list(range(40,box[1]-2,3))+list(range(box[3]+2,180,2))]
 def miss(d):return sum(a[x,y+192]!=b[x+d[0],y+d[1]] for x,y in pts if 0<=x+d[0]<256 and 0<=y+d[1]<192)
 dx,dy=min(((i,j) for i in range(-40,41) for j in range(-8,9)),key=miss);print(pic,'moved by',dx,dy,'differs',miss((dx,dy)),'of',len(pts))
 # Only the lettering goes (pink, its dots and its violet edge), so nothing else of the station picture gets in.
 pink=lambda p:p[0]-p[1]>60 and p[2]-p[1]>30 or p[0]>240 and p[1]<250 and p[2]>225 and p[0]-p[1]>8 or max(abs(p[i]-(105,105,162)[i]) for i in range(3))<14
 hit=[(x,y) for x in range(box[0],box[2]) for y in range(box[1],box[3]) if pink(a[x,y+192])]
 for x,y in hit:
  for i in(-1,0,1):
   for j in(-1,0,1):a[x+i,y+j+192]=b[x+i+dx,y+j+dy]
def median(k,n):
 ims=[load(k+"card%d"%i).crop((0,0,256,192)) for i in range(n)];px=[i.load() for i in ims];o=ims[0].copy();q=o.load()
 for x in range(256):
  for y in range(192):q[x,y]=Counter(p[x,y] for p in px).most_common(1)[0][0]
 return o
def cards(lang,pre):
 entry,name,kinds,ticks,temp,led,secs,pic=CARDS[pre]
 T=lambda k:W[k][L.index(lang)];en=lang=='en';back=lambda im:None if en else blank(im,(4,367,34,379))
 def backword(b):
  if not en:put(b,T('back'),(11,733,67,759),20,(113,113,113))
 clean.SRC=SRC11
 im=load(pre+'choice');tile(im,(138,150,256,192) if not en else (185,149,256,162),108,27);back(im)
 if not en:
  clean.SRC='archive/Build03-source-before-languages/en/';ex=load('exercise');clean.SRC=SRC11
  clone(im,(50,112,206,128),[(t.clean_ex,[])],(0,0),True)
  title(im,'t_study',lang)
 b=full(im)
 if not en:put(b,S[entry][L.index(lang)-1],(60,222,452,254),24,WHITE);backword(b) # the list itself is drawn by the game
 save(b,lang,pre+'choice')
 calm=median(pre,len(kinds)-1)
 for c,kind in enumerate(kinds):
  im=load(pre+'card%d'%c);last=kind=='start'
  if not last:im.paste(calm,(0,0))
  if en:rows(im,(160,48,227,58),148)
  else:
   unink(im,(7,17,122,48));rows(im,(143,20,250,66),142);blank(im,(150,115,248,141))
   if last:behind(im,pic,(56,76,196,116))
   else:
    tile(im,(44,162,212,184),4,24);blank(im,(200,316,224,325));back(im)
    if kind not in('wash','hold'):blank(im,(83,241,224,256))
   if kind=='expect' and len(ticks)==4:
    for y in(269,289,309,329):blank(im,(87,y-9,224 if y<329 else 199,y+9))
   elif kind=='expect':blank(im,(87,262,224,283));blank(im,(87,283,224,314));blank(im,(87,314,199,332))
   if led and kind=='temp':blank(im,(83,318,178,330),(0,0,0))
   if kind in('wash','hold'):
    px=im.load() # the lettering touches the badge, so only the ink goes
    for y in range(241,272):
     for x in range(84,224):
      if x>97 or max(px[x,y])<90:px[x,y]=WHITE
  if kind in('time','prep'):blank(im,(60,270,226,304))
  b=full(im)
  if kind in('time','prep'):put(b,T(secs),(96,550,440,600),34,(243,146,24),'round',stroke=1)
  if not en:
   ink=(0,0,0)
   put(b,T('begin' if last else 'before'),(18,38,252,92),22,ink,align='l')
   put(b,T('t_study'),(292,36,498,92),32,PINK,'round',stroke=4,edge=WHITE);put(b,T('t_study'),(292,36,498,92),32,PINK,'round')
   put(b,T(name),(286,229,502,284),22,(40,40,40))
   if last:s=dots((512,768),T('start'),(110,546,402,626),62);b.paste(s,(0,0),s)
   else:
    put(b,T('tick'),(20,320,492,361),23,(251,162,203));put(b,T('tick_label'),(392,632,452,649),13,(203,0,97),least=9);backword(b)
    put(b,T(temp if kind=='temp' else kind),(176 if kind in('wash','hold') else 170,480,446,514 if kind!='hold' else 544),24,ink,align='l')
   if kind=='expect':
    if len(ticks)==4:
     for y,k in zip((538,578,618,658),ticks):put(b,T(k),(176,y-16,398 if y==658 else 446,y+16),24,ink,align='l')
    else:
     for y,k in zip((539,579,649),ticks):
      two='\n' in T(k);put(b,T(k),(176,y-16,398 if y==649 else 446,y+(46 if two else 16)),24 if not two else 22,ink,align='l',valign='t' if two else 'c')
   if led and kind=='temp':put(b,T(led),(170,634,350,662),22,(65,251,0),align='l')
  save(b,lang,pre+'card%d'%c)
if __name__=='__main__':
 for lang in L:
  for pre in CARDS:cards(lang,pre)
 clean.SRC='archive/Build03-source-before-languages/en/';t.SRC=clean.SRC;texts();print(made)
