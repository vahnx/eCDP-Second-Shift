# Build 04: writes en, fr and ja pictures, strings.dat and quiz.dat into outputs/source. Safe to rerun:
#   python work/b4/translate.py
# Edit words.py to change wording. Text shrinks to fit its box; the run stops if it would get too small.
import sys,json,math
sys.path.insert(0,'work/b4')
from pathlib import Path
from PIL import ImageDraw,ImageFont
from collections import Counter
from clean import *
from words import W,L,S
OUT=Path('outputs/source');LOC='C:/Users/fishf/Documents/Codex/2026-12-24/stackshift-localization/outputs/StackShift/translations.json'
WHITE=(251,251,251);PINK=(219,32,121);GREY=(89,89,89)
FONT={k:'work/b4/fonts/'+v for k,v in {'dot':'DotGothic16-Regular.ttf','round':'MPLUSRounded1c-Regular.ttf'}.items()}
def font(f,s):return ImageFont.truetype(FONT[f],s)
def mode(im,box):return Counter(im.crop(box).get_flattened_data()).most_common(1)[0][0]
def blank(im,box,c=None):im.paste(c or mode(im,box),box)
def unink(im,box):
 c=mode(im,box);px=im.load()
 for y in range(box[1],box[3]):
  for x in range(box[0],box[2]):
   if max(px[x,y])<130 and max(px[x,y])-min(px[x,y])<20:px[x,y]=c
def rows(im,box,x):
 for y in range(box[1],box[3]):im.paste(im.getpixel((x,y)),(box[0],y,box[2],y+1))
def tile(im,box,x0,n):
 # Repeat a wordless strip along each row. n must be a multiple of the dither step.
 s=im.crop((x0,box[1],x0+n,box[3]))
 for x in range(box[0],box[2],n):
  shift=(x-x0)%n
  part=Image.new('RGB',s.size);part.paste(s.crop((shift,0,n,s.height)),(0,0));part.paste(s.crop((0,0,shift,s.height)),(n-shift,0))
  im.paste(part.crop((0,0,min(n,box[2]-x),s.height)),(x,box[1]))
def put(im,text,box,size,fill,f='dot',align='c',valign='c',least=11,stroke=0,edge=None,gap=1.15):
 d=ImageDraw.Draw(im);x0,y0,x1,y1=box;ls=text.split('\n')
 while True:
  F=font(f,size);w=[d.textlength(t,font=F) for t in ls];lh=size*gap
  bb=[d.textbbox((0,0),t,font=F,anchor='ls') for t in ls]
  top=-bb[0][1];tall=top+lh*(len(ls)-1)+bb[-1][3]
  if max(w)<=x1-x0 and tall<=y1-y0:break
  size-=1
  assert size>=least,(text,box,'does not fit')
 y={'c':y0+(y1-y0-tall)/2,'t':y0,'b':y1-tall}[valign]+top
 for t,wt in zip(ls,w):
  x={'l':x0,'c':x0+(x1-x0-wt)/2,'r':x1-wt}[align]
  d.text((round(x),round(y)),t,font=F,fill=fill,anchor='ls',stroke_width=stroke,stroke_fill=edge or fill)
  y+=lh
# --- wordless parts -------------------------------------------------------------------------------------------
clean_ex=load('exercise');tile(clean_ex,(84,150,256,192),54,27)
def is_text(p):r,g,b=p;return r-g>22 or max(p)<176
def wipe(im,box):
 # Tile lettering already has a white outline, so removing the ink leaves a clean gap for the new words.
 px=im.load();hit=[(x,y) for y in range(box[1],box[3]) for x in range(box[0],box[2]) if is_text(px[x,y])]
 for x,y in hit:
  for dx in(-1,0,1):
   for dy in(-1,0,1):
    if box[0]<=x+dx<box[2] and box[1]<=y+dy<box[3]:px[x+dx,y+dy]=WHITE
TILES={ # title box, Japanese subtitle box, box for the new words
 'history':((14,232,106,253),(14,253,84,266),(15,229,82,262)),
 'exercise':((135,205,209,240),(135,241,190,254),(137,205,205,242)),
 'mgr':((13,306,66,342),(13,342,70,355),(15,308,68,346)),
 'challenge':((135,293,240,330),(135,330,190,351),(137,296,222,334)),
 'soc':((24,232,77,271),(24,272,79,285),(25,238,80,276)),
 'study':((142,218,235,240),(183,240,235,251),(144,219,222,240)),
 'check':((76,316,129,355),(76,355,143,367),(78,320,126,358))}
def tiles(im,lang,names):
 for n in names:
  t,s,box=TILES[n];w=W[n][L.index(lang)]
  wipe(im,s)
  if w:wipe(im,t)
  px=im.load()
  if n=='study':blank(im,(183,240,235,253),WHITE)
  if n=='soc' and w:blank(im,(91,264,112,279),im.getpixel((90,276)))
  if n=='exercise':
   # The subtitle covered the left of the bun. Draw that part back.
   d=Image.new('L',im.size);ImageDraw.Draw(d).ellipse((179,239,215,257),fill=255)
   for y in range(241,254):
    for x in range(176,192):
     if d.getpixel((x,y)):px[x,y]=(186,186,186)
  if n=='history':
   # Rebuild the two figures behind the old words from the rows above and below.
   for x in range(48,104):
    for y in range(231 if w else 253,267):px[x,y]=px[x,230] if y<248 else px[x,267]
def tile_words(im,lang,names,off=0):
 for n in names:
  w=W[n][L.index(lang)]
  if w:put(im,w,tuple(v+off for v in TILES[n][2]),20 if lang=='fr' else 18,PINK,'round','l',least=9,stroke=0 if False else 2,edge=WHITE,gap=0.95);put(im,w,tuple(v+off for v in TILES[n][2]),20 if lang=='fr' else 18,PINK,'round','l',least=9,gap=0.95)
def selected(name,base,tile_name,lang):
 # Highlighted tile: recolour the wordless white tile the way the original highlight does.
 sel=load(name);un=load(base);cl=un.copy();tiles(cl,lang,[tile_name]);t,s,_=TILES[tile_name]
 area=(136,205,240,300) if tile_name=='exercise' else (143,221,234,300)
 best=min(((sum(1 for x in range(area[0],area[2],3) for y in range(area[1]+45,area[3]-22,2) if (sel.getpixel((x+dx,y+dy))[0]<200)!=(un.getpixel((x,y))[0]<200)),dx,dy) for dx in range(-3,4) for dy in range(-3,4)))
 _,dx,dy=best;m={}
 for x in range(*area[::2]):
  for y in range(area[1]+40,area[3]-20):m.setdefault(un.getpixel((x,y)),Counter())[sel.getpixel((x+dx,y+dy))]+=1
 m={k:v.most_common(1)[0][0] for k,v in m.items()};keys=list(m)
 def look(p):return m[p] if p in m else m[min(keys,key=lambda k:sum((a-b)**2 for a,b in zip(k,p)))]
 for box in ([t,s] if W[tile_name][L.index(lang)] else [s]):
  for y in range(box[1],box[3]+1):
   for x in range(box[0]-1,box[2]+1):
    if tile_name=='study' and x+dx>=239-0.36*(y+dy-220)-5:continue
    if tile_name=='exercise' and x>207:continue
    sel.putpixel((x+dx,y+dy),look(cl.getpixel((x,y))))
 return sel,dx,dy
def title(im,key,lang,glow=(170,40,130)):
 # Large heading with glow and a faint reflection, bottom right of the upper screen.
 w=W[key][L.index(lang)];big=Image.new('L',(256,192));edge=big.copy()
 put(big,w,(84,160,250,183),22,255,'round','r',valign='b',least=14)
 put(edge,w,(84,160,250,183),22,255,'round','r',valign='b',least=14,stroke=1)
 im.paste(glow,(0,0),edge.crop((0,0)+im.size) if edge.size==im.size else fit(edge,im));im.paste(WHITE,(0,0),fit(big,im))
 r=big.crop((0,174,256,183)).transpose(Image.FLIP_TOP_BOTTOM).point(lambda v:v*45//100);mask=Image.new('L',im.size);mask.paste(r,(0,184));im.paste((190,190,235),(0,0),mask)
def fit(m,im):o=Image.new('L',im.size);o.paste(m,(0,0));return o
def dots(size,text,box,s,fill=(251,81,162),edge=(105,105,162),pitch=4):
 # LED sign lettering used by START! and FINISH!
 im=Image.new('RGBA',size);m=Image.new('L',size);put(m,text,box,s,255,'round',least=24,stroke=4)
 o=Image.new('L',size);put(o,text,box,s,255,'round',least=24,stroke=9)
 o=o.point(lambda v:255 if v>110 else 0);m=m.point(lambda v:255 if v>110 else 0)
 im.paste(edge+(255,),(0,0),o);im.paste(fill+(255,),(0,0),m);p=im.load();q=m.load()
 for y in range(1,size[1]-2,pitch):
  for x in range(1,size[0]-2,pitch):
   if all(q[x+i,y+j] for i in(-1,0,1,2) for j in(-1,0,1,2)):
    for i in(0,1):
     for j in(0,1):p[x+i,y+j]=(255,225,240,255)
 return im
made=[]
def save(im,lang,n):(OUT/lang).mkdir(exist_ok=True);im.save(OUT/lang/(n+'.png'));made.append(lang+'/'+n)
def w2(b):return tuple(v*2 for v in b)
# --- pictures with their own words -----------------------------------------------------------------------------
def pictures(lang):
 T=lambda k:W[k][L.index(lang)];en=lang=='en'
 def back(h):
  if not en:blank(h,(4,367,34,379))
 def backword(b,x=11):
  if not en:put(b,T('back'),(x,733,x+56,759),20,(113,113,113))
 for n in('main','pink'):
  im=load(n);tiles(im,lang,['history','mgr','challenge']+(['exercise'] if n=='main' else []))
  off=(0,0)
  if n=='pink':
   sel,dx,dy=selected('pink','main','exercise',lang);im.paste(sel.crop((128,196,256,290)),(128,196));off=dx
  if not en:
   clone(im,(100,106,250,120),[(clean_ex,[])],(0,0),True)
   if n=='pink':clone(im,(48,364,206,384),[(load('main'),[])],(0,0),True)
  tile_words(im,lang,['history','mgr','challenge'])
  tile_words(im,lang,['exercise'],0 if n=='main' else off)
  b=full(im)
  if not en:
   put(b,T('program'),(204,212,496,240),22,WHITE,'round')
   if n=='pink':put(b,T('practice'),(90,730,430,764),23,WHITE,stroke=2,edge=(138,8,65))
  save(b,lang,n)
 for n in('exercise','self'):
  im=load(n);tiles(im,lang,['soc','check']+(['study'] if n=='exercise' else []));off=0
  if n=='self':
   sel,dx,dy=selected('self','exercise','study',lang);im.paste(sel.crop((130,212,256,306)),(130,212));off=dx
   if not en:clone(im,(48,80,210,110),[(clean_ex,[])],(0,0),True)
  tile(im,(84,150,256,192) if not en else (190,149,256,162),54,27);back(im)
  tile_words(im,lang,['soc','check']);tile_words(im,lang,['study'],off)
  if not en:title(im,'t_exercise',lang)
  b=full(im)
  if n=='self' and not en:put(b,T('stylus'),(60,160,452,224),23,WHITE)
  backword(b,8);save(b,lang,n)
 for n in('study','choice','choice_hash'):
  im=load(n);tile(im,(138,150,256,192) if not en else (185,149,256,162),108,27);back(im)
  if not en:
   if n=='study':clone(im,(48,86,210,106),[(clean_ex,[])],(0,0),True)
   else:clone(im,(60,112,200,128),[(clean_ex,[])],(0,0),True)
   for y in(229,271,313,355):rows(im,(84,y-9,186,y+9),84)
   title(im,'t_study',lang)
  b=full(im)
  if not en:
   for y,k in((458,'fries'),(542,'hash'),(626,'lot'),(710,'eggs')):put(b,T(k),(110,y-18,426 if (n,k) not in(('choice','fries'),('choice_hash','hash')) else 396,y+18),24,GREY)
   if n=='study':put(b,T('choose'),(40,174,472,212),24,WHITE)
   else:put(b,T('fries' if n=='choice' else 'hash'),(60,222,452,254),24,WHITE)
   backword(b)
  save(b,lang,n)
 cards={'fries':0,'p1':1,'p2':2,'p3':3,'p4':4,'p5':5,'hc0':0,'hc1':1,'hc2':2,'hc3':4,'hc4':5}
 for n,c in cards.items():
  im=load('hc4' if n=='p5' and not en else n);hashy=n[0]=='h'
  if en:rows(im,(160,48,227,58),148)
  else:
   unink(im,(7,17,122,48));rows(im,(143,20,250,66),142);blank(im,(150,121,248,137))
   if c<5:
    tile(im,(44,162,212,184),4,24);blank(im,(200,316,224,325));back(im);blank(im,(83,241,224,256))
   if c==0:
    for y in(270,290,310):blank(im,(87,y-8,199 if y==310 else 224,y+8))
   if c==1:blank(im,(80,318,181,330) if not hashy else (95,318,165,330),(0,0,0))
   if c==2 and not hashy:blank(im,(96,305,200,321))
   if c==3:blank(im,(56,326,88,342));blank(im,(156,326,190,342))
  if c==2:blank(im,(56,274,222,301))
  if c==5 and not en:
   # Same kitchen without START!. Its arrow is avoided by borrowing the frier from the freezer view.
   im.paste(load('vat').crop((60,70,200,113)),(60,262));im.paste(load('freezer').crop((198,102,224,113)),(118,294))
  b=full(im)
  if c==2:put(b,T('245' if hashy else '255'),(112,546,424,600),38,(243,146,24),'round',stroke=1)
  if not en:
   ink=(0,0,0)
   put(b,T('before' if c<5 else 'begin'),(18,38,252,92),22,ink,align='l')
   put(b,T('t_study'),(292,36,498,92),32,PINK,'round',stroke=4,edge=WHITE);put(b,T('t_study'),(292,36,498,92),32,PINK,'round')
   put(b,T('hash_card' if hashy else 'fries'),(286,232,502,284),22,(40,40,40))
   if c<5:
    put(b,T('tick'),(20,320,492,361),23,(251,162,203));put(b,T('tick_label'),(392,632,452,649),13,(203,0,97),least=9);backword(b)
    put(b,T(('expect','temp','time','size','wash')[c]),(170,480,446,514),24,ink,align='l')
   if c==0:
    for y,k in((539,'hot'),(579,'crispy' if hashy else 'salted'),(619,'golden' if hashy else 'bag')):put(b,T(k),(176,y-16,398 if y==619 else 446,y+16),24,ink,align='l')
   if c==1:put(b,T('led_hash' if hashy else 'fries'),(192,634,328,662) if hashy else (164,634,358,662),22,(65,251,0),align='l')
   if c==2 and not hashy:put(b,T('vat'),(194,610,402,642),22,ink)
   if c==3:put(b,T('small'),(106,652,180,682),22,ink);put(b,T('large'),(310,652,382,682),22,ink)
   if c==5:s=dots((512,768),T('start'),(110,520,402,600),62);b.paste(s,(0,0),s)
  save(b,lang,n)
 if not en:save(dots((300,80),T('finish'),(10,8,290,72),58),lang,'finish_word')
 im=load('result');orig=im.copy()
 # The backdrop is an 8 pixel checker, so lift the area above by whole steps.
 for y0,y1,up in ([(150,162,16)] if en else [(150,166,16),(166,182,32),(182,192,40)]):
  im.paste(orig.crop((130,y0-up,256,y1-up)),(130,y0))
 if not en:title(im,'t_score',lang,(130,40,140))
 save(full(im),lang,'result')
 for n,k,c in(('pass','good',(150,30,110)),('fail','again',(0,97,195))):
  im=Image.open(SRC+n+'.png').convert('RGBA')
  if T('points'):
   im.paste((0,0,0,0),(98,0,180,72));put(im,T('points'),(107,34,150,72),26,(255,235,245) if n=='pass' else (225,242,255),'round',stroke=3,edge=PINK if n=='pass' else (24,130,219))
  if T(k):im.paste((0,0,0,0),(0,74,180,124));put(im,T(k),(5,82,175,118),30,WHITE,'round',stroke=3,edge=c)
  save(im,lang,n)
# --- stations: one wordless copy for all languages, labels are live text ---------------------------------------
def stations():
 g='freezer three four full rack slide h_bag h_freezer vat dip lower fast clock shake lift resume alarm drain transfer hang right h_vat h_oil h_timer h_ff h_alarm h_hung tray tip dump returning arches salt scoop mix loaded bag1 bag2 bag3 filled1 filled2 filled3 fries_end h_table0 h_table h_pile h_s1 h_s2 h_s3 h_end'.split()
 for n in g:
  im=load(n);blank(im,(78,11,176,36))
  if n in('slide','fast','resume','right'):tile(im,(30,162,226,184),4,24)
  if n in('clock','shake','lift'):blank(im,(129,154,147,171),(0,0,0));blank(im,(180,154,204,171),(0,0,0))
  if n in('fast','resume','clock','h_timer','h_ff'):blank(im,(221,214,251,226));blank(im,(220,214,222,222))
  save(full(im),'en',n)
def texts():
 q=json.load(open(SRC+'quiz.dat',encoding='utf8'));u={k.lower():v for k,v in json.load(open(LOC,encoding='utf8'))['ui'].items()}
 for i,lang in enumerate(('fr','ja')):
  json.dump({k:v[i] for k,v in S.items()},open(OUT/lang/'strings.dat','w',encoding='utf8'),ensure_ascii=False,indent=1)
  json.dump([[u[' '.join(s.split()).lower()][i] for s in r] for r in q],open(OUT/lang/'quiz.dat','w',encoding='utf8'),ensure_ascii=False,indent=1)
if __name__=='__main__':
 for lang in L:pictures(lang)
 stations();texts();print(len(made),'pictures')
