# Build 16: one wordless copy of every picture with words (outputs/source/blank) and the list of what is written
# where (outputs/source/blank/art.dat). The languages added in Build 16 share both; the game writes the words.
# Reuses the picture scripts of builds 4 to 14 with the drawing swapped for recording. Safe to rerun:
#   python work/b16/blank.py
import sys,json,re
sys.path.insert(0,'work/b4')
from pathlib import Path
from PIL import Image
import words
class K(str):pass
def k(key,sample):o=K(sample);o.key=key;return o
FR=1
words.W={a:(k(a,b[FR] or b[0]),) for a,b in words.W.items()}
words.S={a:(k('S:'+a,b[0]),) for a,b in words.S.items()}
words.L=('blank',)
import clean,translate as t
OLD='archive/Build03-source-before-languages/en/'
log=[];art={}
def rgb(c):
 if isinstance(c,int):c=(c,)*3
 return '%02x%02x%02x'%tuple(c[:3])
def put(im,text,box,size,fill,f='dot',align='c',valign='c',least=11,stroke=0,edge=None,gap=1.15):
 log.append({'word':text.key,'box':list(box),'size':size,'fill':rgb(fill),'font':f,'align':align,'valign':valign,'least':least,'stroke':stroke,'edge':rgb(edge or fill),'gap':gap,'lines':text.count('\n')+1})
def title(im,key,lang,glow=(170,40,130)):
 log.append({'word':key,'box':[168,320,500,366],'size':44,'fill':'fbfbfb','font':'round','align':'r','valign':'b','least':20,'stroke':2,'edge':rgb(glow),'gap':1.15,'lines':1,'title':True})
def dots(size,text,box,s,*a,**kw):
 log.append({'word':text.key,'box':list(box),'size':s,'fill':'fb51a2','font':'round','align':'c','valign':'c','least':24,'stroke':9,'edge':'6969a2','gap':1.15,'lines':1,'led':True})
 return Image.new('RGBA',size)
def save(im,lang,n):
 out=Path('outputs/source/blank');out.mkdir(exist_ok=True);im.save(out/(n+'.png'),optimize=True);art[n]=list(log);log.clear()
 small=im.size[0]<512
 # words of the menu tiles were placed on the half size picture
 if n in HALF:
  for e in art[n]:
   if e.get('half'):
    e['box']=[v*2 for v in e['box']];e['size']*=2;e['least']*=2;e['stroke']*=2;del e['half']
HALF=('main','pink','exercise','self')
def tile_words(im,lang,names,off=0):
 for n in names:
  if isinstance(off,tuple):off=off[0]
  t0=len(log);t.put(im,words.W[n][0],tuple(v+off for v in t.TILES[n][2]),18,t.PINK,'round','l',least=8,stroke=2,edge=t.WHITE,gap=0.95)
  log[t0]['half']=True
t.put=put;t.title=title;t.dots=dots;t.save=save;t.tile_words=tile_words;t.texts=lambda:None
t.pictures('blank')
for f in ('b6/translate_eggs','b7/translate_lot','b8/translate_muf','b9/translate_sau','b10/translate_grill','b11/translate_cards','b12/translate_cards','b13/translate_cards','b14/translate_cards'):
 clean.SRC=OLD;t.SRC=OLD
 src=open('work/'+f+'.py',encoding='utf8').read();exec(compile(src,f,'exec'),{'__name__':'__main__'})
json.dump(art,open('outputs/source/blank/art.dat','w',encoding='utf8'),ensure_ascii=False,indent=0)
fr={p.stem for p in Path('outputs/source/fr').glob('*.png')}
print(len(art),'missing',fr-set(art),'extra',set(art)-fr)
