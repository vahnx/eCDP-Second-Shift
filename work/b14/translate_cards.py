# Build 14: menu pictures, procedure cards and answer cards of Front Counter and Drive-Thru in en, fr, ja, plus
# strings.dat for all words. Safe to rerun after assets.py:  python work/b14/translate_cards.py
# Wording lives in work/b4/words.py.
import sys
sys.path.insert(0,'work/b4')
import clean,translate as t
from translate import *
CAP='work/b14/cap/';OLD='archive/Build03-source-before-languages/en/'
def cap(n):return Image.open(CAP+n+".png").convert("RGB").resize((256,384),0)
def median(ims):
 ims=[i.crop((0,0,256,192)) for i in ims];px=[i.load() for i in ims];o=ims[0].copy();q=o.load()
 for x in range(256):
  for y in range(192):q[x,y]=Counter(p[x,y] for p in px).most_common(1)[0][0]
 return o
def menubutton(im,e=0):
 # The player's own menu button: three light bars over the page edge at the top right.
 p=im.load();up=[p[x,3] for x in range(232,256)]
 for y in range(4,18):
  for x in range(232,254):
   k=p[x,y]
   inside=y>=14-e and x<250
   if inside:p[x,y]=p[228,y]
   elif y<14-e:p[x,y]=p[x-24,y]
def cards(lang,pre,entry,name):
 T=lambda k:W[k][L.index(lang)];en=lang=='en';back=lambda im:None if en else blank(im,(4,367,34,379))
 def backword(b):
  if not en:put(b,T('back'),(11,733,67,759),20,(113,113,113))
 im=cap(pre+'_menu');menubutton(im,-99);tile(im,(138,150,256,192) if not en else (185,149,256,162),108,27);back(im)
 if not en:
  clean.SRC=OLD;ex=load('exercise');clone(im,(50,112,206,128),[(t.clean_ex,[])],(0,0),True);title(im,'t_study',lang)
 b=full(im)
 if not en:put(b,S[entry][L.index(lang)-1],(60,222,452,254),24,WHITE);backword(b)
 save(b,lang,'v_'+pre+'_choice')
 ks=[cap(pre+'_k%d'%i) for i in range(5)];calm=median(ks[:4]);ink=(0,0,0)
 for c,im in enumerate(ks):
  last=c==4;e=4 if last else 0 # the START! screen sits 8 pixels higher, its bar lower
  if not last:im.paste(calm,(0,0))
  if not last:menubutton(im)
  if en:rows(im,(160,40 if last else 48,227,51 if last else 58),147)
  else:
   unink(im,(7+e,17-e,122,48-e));rows(im,(143,11 if last else 20,249,66-e),142);blank(im,(150,115-e,247,141-e));tile(im,(44,162+e//2,212,184+e//2),4,24)
   if last:
    clear=cap(pre+'_map');a=im.load();q=clear.load() # the same map without START!
    for x in range(256):
     for y in range(192,384):
      if not(x>=192 and y>=310):a[x,y]=q[x,y]
   else:
    back(im);blank(im,(200,316,224,325))
    if c==3:
     px=im.load() # the lettering touches the badge, so only the ink goes
     for y in range(241,272):
      for x in range(84,224):
       if x>97 or max(px[x,y])<90:px[x,y]=WHITE
    else:
     blank(im,(83,241,224,257));blank(im,(87,261,224,284));blank(im,(87,284,224,314));blank(im,(87,314,199,332))
  b=full(im)
  if not en:
   put(b,T('begin_lot' if last else 'before'),(18+e*2,38-e*2,252,92-e*2),22,ink,align='l')
   u=(292,36-e*2,498,92-e*2);put(b,T('t_study'),u,32,PINK,'round',stroke=4,edge=WHITE);put(b,T('t_study'),u,32,PINK,'round')
   put(b,T(name),(286,229-e*2,502,284-e*2),22,(40,40,40));put(b,T('target' if last else 'tick'),(20,320+e*2,492,361+e*2),23,(251,162,203))
   if last:s=dots((512,768),T('start'),(110,546,402,626),62);b.paste(s,(0,0),s)
   else:
    put(b,T('tick_label'),(392,632,452,649),13,(203,0,97),least=9);backword(b)
    put(b,T(('expect','taking','taking','wash')[c]),(176 if c==3 else 170,480,446,514),24,ink,align='l')
   if c==0:
    for y,k in((539,'speedy'),(579,'correct'),(619,'friendly')):put(b,T(k),(176,y-16,446,y+16),24,ink,align='l')
   if c==1:put(b,T('listen'),(176,526,446,612),24,ink,align='l',valign='t')
   if c==2:put(b,T('smile'),(176,526,446,584),24,ink,align='l',valign='t');put(b,T('repeat'),(176,606,396,664),24,ink,align='l',valign='t')
  save(b,lang,'v_%s_card%d'%(pre,c))
def answers(lang):
 for i in range(11):
  im=Image.open('work/b14/orig/v_card%d.png'%i).convert('RGBA');word=W['card%d'%i][L.index(lang)]
  if word:
   p=im.load();w,h=im.size
   hit=[(x,y) for x in range(w) for y in range(h//2,h) if p[x,y][3] and p[x,y][0]-p[x,y][1]>45]
   y0=min(y for _,y in hit)-2;y1=max(y for _,y in hit)+3
   for x,y in hit:
    for a in range(-2,3):
     for b in range(-2,3):
      if 6<=x+a<w-8 and y+b<h-8:p[x+a,y+b]=(251,251,251,255)
   box=(8,y0-4,w-10,min(h-9,y1+4));put(im,word,box,25,PINK+(255,),'round',stroke=5,edge=(251,251,251,255),least=14);put(im,word,box,25,PINK+(255,),'round',stroke=1,least=14)
  save(im,lang,'v_card%d'%i)
if __name__=='__main__':
 for lang in L:
  cards(lang,'fc','Front Counter','fc_card');cards(lang,'dt','Drive-Thru','dt_card');answers(lang)
 clean.SRC=OLD;t.SRC=OLD;texts();print(len(made))
