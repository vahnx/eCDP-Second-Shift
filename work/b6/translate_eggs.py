# Build 06: egg menu picture and cards in en, fr, ja, plus strings.dat for all words. Safe to rerun:
#   python work/b6/translate_eggs.py      Wording lives in work/b4/words.py.
import sys
sys.path.insert(0,'work/b4')
import clean,translate as t
from translate import *
def cards(lang):
 T=lambda k:W[k][L.index(lang)];en=lang=='en';back=lambda im:None if en else blank(im,(4,367,34,379))
 def backword(b):
  if not en:put(b,T('back'),(11,733,67,759),20,(113,113,113))
 clean.SRC='work/b6/orig/'
 im=load('choice_egg');tile(im,(138,150,256,192) if not en else (185,149,256,162),108,27);back(im)
 if not en:
  clean.SRC='archive/Build03-source-before-languages/en/';ex=load('exercise');clean.SRC='work/b6/orig/'
  clone(im,(60,112,200,128),[(t.clean_ex,[])],(0,0),True)
  for y in(229,271,313,355):rows(im,(84,y-9,186,y+9),84)
  title(im,'t_study',lang)
 b=full(im)
 if not en:
  for y,k in((458,'fries'),(542,'hash'),(626,'lot'),(710,'eggs')):put(b,T(k),(110,y-18,396 if k=='eggs' else 426,y+18),24,GREY)
  put(b,T('eggs'),(60,222,452,254),24,WHITE);backword(b)
 save(b,lang,'choice_egg')
 calm=load('ec0').crop((0,0,256,192)) # no sparkles
 for c in range(5):
  im=load('ec%d'%c)
  if c<4:im.paste(calm,(0,0))
  if en:rows(im,(160,48,227,58),148)
  else:
   unink(im,(7,17,122,48));rows(im,(143,20,250,66),142);blank(im,(150,121,248,137))
   if c<4:
    tile(im,(44,162,212,184),4,24);blank(im,(200,316,224,325));back(im)
    if c==0:
     blank(im,(83,241,224,256))
     for y in(270,290,310):blank(im,(87,y-8,199 if y==310 else 224,y+8))
    if c==1:blank(im,(83,241,198,256))
    if c==2:
     px=im.load() # the second line touches the egg shell, so only the ink goes
     for y in range(241,270):
      for x in range(82,214):
       if y<256 or x<90 or max(px[x,y])<90:px[x,y]=WHITE
    if c==3:blank(im,(83,241,224,256))
  if c==1:
   if en:blank(im,(62,262,198,286));blank(im,(62,302,198,324))
   else:blank(im,(62,256,198,342))
  if c==4 and not en:
   # The same trolley stands on the upper screen of the station, 192 lines higher.
   src=Image.open('outputs/source/en/e_closed.png').convert('RGB').resize((256,384),0)
   im.paste(src.crop((60,54,200,103)),(60,246))
  b=full(im)
  if c==1:
   put(b,T('200'),(152,526,396,570),36,(243,146,24),'round',align='l',stroke=1);put(b,T('230'),(152,604,396,648),36,(243,146,24),'round',align='l',stroke=1)
  if not en:
   ink=(0,0,0)
   put(b,T('before' if c<4 else 'begin'),(18,38,252,92),22,ink,align='l')
   put(b,T('t_study'),(292,36,498,92),32,PINK,'round',stroke=4,edge=WHITE);put(b,T('t_study'),(292,36,498,92),32,PINK,'round')
   put(b,T('eggs'),(286,232,502,284),22,(40,40,40))
   if c<4:
    put(b,T('tick'),(20,320,492,361),23,(251,162,203));put(b,T('tick_label'),(392,632,452,649),13,(203,0,97),least=9);backword(b)
    put(b,T(('expect','time','room','wash')[c]),(170,480,446,514 if c!=2 else 532),24 if c!=2 else 20,ink,align='l',valign='c' if c!=2 else 't')
   if c==0:
    for y,k in((539,'cooked'),(579,'shape'),(619,'moist')):put(b,T(k),(176,y-16,398 if y==619 else 446,y+16),24,ink,align='l')
   if c==1:put(b,T('standard'),(154,572,396,600),22,ink,align='l');put(b,T('extended'),(154,650,386,678),22,ink,align='l')
   if c==4:s=dots((512,768),T('start'),(110,520,402,600),62);b.paste(s,(0,0),s)
  save(b,lang,'ec%d'%c)
for lang in L:cards(lang)
clean.SRC='archive/Build03-source-before-languages/en/';t.SRC=clean.SRC;texts();print(made)
