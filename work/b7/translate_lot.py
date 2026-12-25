# Build 07: Lot & Lobby menu picture and cards in en, fr, ja, plus strings.dat for all words. Safe to rerun:
#   python work/b7/translate_lot.py      Wording lives in work/b4/words.py.
import sys
sys.path.insert(0,'work/b4')
import clean,translate as t
from translate import *
def cards(lang):
 T=lambda k:W[k][L.index(lang)];en=lang=='en';back=lambda im:None if en else blank(im,(4,367,34,379))
 def backword(b):
  if not en:put(b,T('back'),(11,733,67,759),20,(113,113,113))
 clean.SRC='work/b7/orig/'
 im=load('choice_lot');tile(im,(138,150,256,192) if not en else (185,149,256,162),108,27);back(im)
 if not en:
  clean.SRC='archive/Build03-source-before-languages/en/';ex=load('exercise');clean.SRC='work/b7/orig/'
  clone(im,(60,112,200,128),[(t.clean_ex,[])],(0,0),True)
  for y in(229,271,313,355):rows(im,(84,y-9,186,y+9),84)
  title(im,'t_study',lang)
 b=full(im)
 if not en:
  for y,k in((458,'fries'),(542,'hash'),(626,'lot'),(710,'eggs')):put(b,T(k),(110,y-18,396 if k=='lot' else 426,y+18),24,GREY)
  put(b,T('lot'),(60,222,452,254),24,WHITE);backword(b)
 save(b,lang,'choice_lot')
 calm=load('lc0').crop((0,0,256,192)) # no sparkles
 for c in range(3):
  im=load('lc%d'%c)
  if c<2:im.paste(calm,(0,0))
  e=4 if c==2 else 0 # the START screen sits 8 pixels higher, its bar 8 lower
  if en:rows(im,(160,48-e,227,58-e),147)
  else:
   unink(im,(7+e,17-e,122,48-e));rows(im,(143,20-e,249,66-e),142);blank(im,(150,121-e,247,137-e))
   tile(im,(44,162+e//2,212,184+e//2),4,24)
   if c<2:
    blank(im,(200,316,224,325));back(im);blank(im,(83,241,224,256));blank(im,(86,258,224,304))
   else:im.paste(Image.open('outputs/source/en/l_lobby.png').convert('RGB').resize((256,192),0),(0,192))
  b=full(im)
  if not en:
   ink=(0,0,0)
   put(b,T('before' if c<2 else 'begin_lot'),(18+e*2,38-e*2,252,92-e*2),22,ink,align='l')
   u=(292,36-e*2,498,92-e*2);put(b,T('t_study'),u,32,PINK,'round',stroke=4,edge=WHITE);put(b,T('t_study'),u,32,PINK,'round')
   put(b,T('lot_card'),(286,232-e*2,502,284-e*2),22,(40,40,40))
   put(b,T('tick' if c<2 else 'locations'),(20,320+e*2,492,361+e*2),23,(251,162,203))
   if c<2:
    put(b,T('tick_label'),(392,632,452,649),13,(203,0,97),least=9);backword(b)
    put(b,T('courtesy'),(170,480,446,514),24,ink,align='l');put(b,T(('prices','needs')[c]),(176,523,446,606),24,ink,align='l',valign='t')
   else:s=dots((512,768),T('start'),(110,520,402,600),62);b.paste(s,(0,0),s)
  save(b,lang,'lc%d'%c)
for lang in L:cards(lang)
clean.SRC='archive/Build03-source-before-languages/en/';t.SRC=clean.SRC;texts();print(made)
