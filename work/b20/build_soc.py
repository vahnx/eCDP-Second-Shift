# Writes soc.dat (English text of the SOC Guide: this language's) for 17 languages and the new entries of strings.dat.
# Safe to rerun; run it after work/b18/build_check.py:  python work/b20/build_soc.py
# Wording: titles.txt (lists), text/<language>.txt (pages: blocks of "number", see texts.py), and for the chapter
# Cleaning Store the older translations in keep_store.json. Texts without a translation stay English in the game.
import json,re,sys
from pathlib import Path
O=Path('outputs/source');H=Path('work/b20');B=json.loads((O/'en/soc.dat').read_text(encoding='utf8'))
UI=['Please choose a training area','Choose a training chapter\nto review',"Read about the basics\nof McDonald's operations.",'%d pages total','Movie']
T=['Fries & Hashbrowns','Getting Ready','Basketing (Auto)','Basketing (Manual)','Cooking','Sales Cooking','Maintenance','Cleaning Bathroom','Cleaning Outside','Cleaning PlayPlace','Micro-Organisms','Food Storage Temperature','Basic Hygiene','Hand Washing','Prevention of Contamination','Grill Cakes','Batch Cooking','Hot Holding','Assembly Drawings','Toasted & Steamed Buns','Premier Chicken Patty','Shrimp Portions','Apple Pie','Greeting','Taking Orders','Taking Payment','Making Orders','Giving the Order','Giving Thanks','Cold Dessert Summary','Giving Food','Thank You','Cashier','2-Platen','3-Platen','Hamburgers/Cheeseburgers','Soft-Serve','Hot Cakes']
SAME={'Grill Products':'Grilled Food','Fried Products':'Fried Food','Greetings':'Greeting','Teriyaki Burger':'Teriyaki McBurger','Quarter-Pounder':'Quarter Pounder','Double Quarter-Pounder':'Double Quarter Pounder'}
LATIN=['McNuggets','McFlurry','McShakes','Sundaes']
def texts():
 # every text of the pages once, in order
 o=[]
 for c in B:
  for i in c['items']:
   for p in i['pages']:
    for s in [p['t']]+p.get('a',[])+([p['f']] if 'f' in p else []):
     if s not in o:o.append(s)
 return o
def flow(s,l):
 # lines that only broke because of their width come together again
 return re.sub(r'\n(?!■)','' if l in('ja','zh','zh-TW') else ' ',s)
def write(l,line):
 f=O/l/'strings.dat';raw=f.read_text(encoding='utf8');S=json.loads(raw);w=[x.strip().replace('/','\n') if n<3 else x for n,x in enumerate(line)]
 S.update(zip(UI,w));t=dict(zip(T,w[5:]));miss=[]
 def word(s):
  s=SAME.get(s,s);v=t.get(s) or S.get(s) or (s if s in LATIN else None)
  if not v:miss.append(s)
  return v or s
 def title(s):
  if s in t or s in S or s in SAME:return word(s)
  m=re.fullmatch(r'([①-⑫]?)(.+?)( \((.+)\))?',s);k,b,q=m[1],m[2],m[4]
  if b+(m[3] or '') in t:return k+t[b+m[3]] if m[3] else k+t[b]
  return k+(word(b)+(' (%s)'%word(q) if q else ''))
 d={}
 for c in B:
  d[c['name']]=title(c['name'])
  for i in c['items']:d[i['title']]=title(i['title'])
 store=json.loads((H/'keep_store.json').read_text(encoding='utf8'))[l];en=store['en'];tr=store['tr'];flat=lambda s:' '.join(s.split())
 old={flat(a):b for a,b in zip(en,tr)}
 for p in B[1]['items'][1]['pages']:
  for s in [p['t']]+p.get('a',[]):
   k=flat(s);cut=s.find('\n')
   if k in old:d[s]=flow(old[k],l)
   elif cut>0 and flat(s[:cut]) in old and flat(s[cut:]) in old:d[s]=old[flat(s[:cut])]+'\n'+flow(old[flat(s[cut:])],l)
   else:miss.append(s)
 f2=H/'text'/(l+'.txt');got=0
 if f2.exists():
  L=texts()
  for m in re.finditer(r'^#(\d+) (.*(?:\n(?!#).*)*)',f2.read_text(encoding='utf8'),re.M):d[L[int(m[1])]]=m[2].strip();got+=1
  print(l,'pages',got,'of',len(L),'missing',[n for n,s in enumerate(L) if s not in d][:20])
 (O/l/'soc.dat').write_text(json.dumps(d,ensure_ascii=False,indent=0),encoding='utf8',newline='\n')
 (O/l/'strings.dat').write_bytes(json.dumps(S,ensure_ascii=False,indent=1).replace('\n','\r\n').encode('utf8'))
 if miss:print(l,'MISSING',miss)
if __name__=='__main__':
 sys.stdout.reconfigure(encoding='utf-8')
 for x in (H/'titles.txt').read_text(encoding='utf8').splitlines():
  l,*w=x.split('|');assert len(w)==len(UI)+len(T),(l,len(w));write(l,w)
