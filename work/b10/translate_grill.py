# Build 10: menu pictures and cards in en, fr, ja, plus strings.dat for all words. Safe to rerun:
#   python work/b10/translate_grill.py      Wording lives in work/b4/words.py.
import sys
sys.path.insert(0,'work/b4')
import clean,translate as t
from translate import *
def behind(im):
 # Take START! away: the same machines stand on the upper screen of the grill station, moved by a few pixels.
 up=Image.open('outputs/source/en/s_shut.png').convert('RGB').crop((0,0,512,384)).resize((256,192),0);a,b=im.load(),up.load()
 def miss(d):return sum(a[x,y+192]!=b[x+d[0],y+d[1]] for x in range(92,240,3) for y in range(130,178,2))
 dx,dy=min(((i,j) for i in range(-6,7) for j in range(-8,9)),key=miss);print('grill moved by',dx,dy,'differs',miss((dx,dy)))
 box=(68,78,194,110);im.paste(up.crop((box[0]+dx,box[1]+dy,box[2]+dx,box[3]+dy)),(box[0],box[1]+192))
def median(k):
 # the upper screen without the drifting sparkles
 ims=[load(k+"_card%d"%i).crop((0,0,256,192)) for i in range(5)];px=[i.load() for i in ims];o=ims[0].copy();q=o.load()
 for x in range(256):
  for y in range(192):q[x,y]=Counter(p[x,y] for p in px).most_common(1)[0][0]
 return o
def cards(lang,pre,name):
 T=lambda k:W[k][L.index(lang)];en=lang=='en';back=lambda im:None if en else blank(im,(4,367,34,379))
 def backword(b):
  if not en:put(b,T('back'),(11,733,67,759),20,(113,113,113))
 clean.SRC='work/b10/orig/'
 im=load(pre+'_choice');tile(im,(138,150,256,192) if not en else (185,149,256,162),108,27);back(im)
 if not en:
  clean.SRC='archive/Build03-source-before-languages/en/';ex=load('exercise');clean.SRC='work/b10/orig/'
  clone(im,(50,112,206,128),[(t.clean_ex,[])],(0,0),True)
  title(im,'t_study',lang)
 b=full(im)
 if not en:put(b,S[LIST[name]][L.index(lang)-1],(60,222,452,254),24,WHITE);backword(b) # the list itself is drawn by the game
 save(b,lang,pre+'_choice')
 calm=median(pre)
 for c in range(6):
  im=load(pre+'_card%d'%c)
  if c<5:im.paste(calm,(0,0))
  if en:rows(im,(160,48,227,58),148)
  else:
   unink(im,(7,17,122,48));rows(im,(143,20,250,66),142);blank(im,(150,120,248,141))
   if c<5:
    tile(im,(44,162,212,184),4,24);blank(im,(200,316,224,325));back(im)
    if c!=4:blank(im,(83,241,224,256))
   if c==0:
    for y in(270,290,310):blank(im,(87,y-8,199 if y==310 else 224,y+8))
   if c in(1,2):blank(im,(95,318,165,330),(0,0,0))
   if c==4:
    px=im.load() # the lettering touches the badge, so only the ink goes
    for y in range(241,272):
     for x in range(84,224):
      if x>97 or max(px[x,y])<90:px[x,y]=WHITE
   if c==5:behind(im)
  if c==3 and name!='four':
   blank(im,(96,274,162,301))
   if not en:blank(im,(134,302,170,316))
  if c==3 and name=='four' and not en:blank(im,(80,274,200,304))
  b=full(im)
  if c==3 and name!='four':put(b,T({'ten':'38','teri':'80'}[name]),(120,550,396,600),38,(243,146,24),'round',stroke=1)
  if not en:
   ink=(0,0,0)
   put(b,T('before' if c<5 else 'begin'),(18,38,252,92),22,ink,align='l')
   put(b,T('t_study'),(292,36,498,92),32,PINK,'round',stroke=4,edge=WHITE);put(b,T('t_study'),(292,36,498,92),32,PINK,'round')
   put(b,T(name+'_card'),(286,229,502,284),22,(40,40,40))
   if c<5:
    put(b,T('tick'),(20,320,492,361),23,(251,162,203));put(b,T('tick_label'),(392,632,452,649),13,(203,0,97),least=9);backword(b)
    put(b,T(('expect','platen_temp','grill_temp','time','wash')[c]),(176 if c==4 else 170,480,446,514),24,ink,align='l')
   if c==0:
    for y,k in((539,'hot_patty'),(579,'juicy'),(619,'cooked_patty')):put(b,T(k),(176,y-16,398 if y==619 else 446,y+16),24,ink,align='l')
   if c in(1,2):put(b,T('led_'+name),(194,634,334,662),22,(65,251,0),align='l')
   if c==3 and name=='four':put(b,T('ask'),(150,546,420,622),24,ink)
   elif c==3:put(b,T('est'),(180,602,336,634),22,ink)
   if c==5:s=dots((512,768),T('start'),(110,540,402,620),62);b.paste(s,(0,0),s)
  save(b,lang,pre+'_card%d'%c)
LIST={'ten':'10:1 Patty','four':'4:1 Patty','teri':'Teriyaki Patty'}
for lang in L:
 for k,name in(('t','ten'),('f','four'),('k','teri')):cards(lang,k,name)
clean.SRC='archive/Build03-source-before-languages/en/';t.SRC=clean.SRC;texts();print(made)
