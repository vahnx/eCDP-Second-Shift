# Turns work/b16/lang/<code>.txt into outputs/source/<code>/strings.dat and quiz.dat. Safe to rerun:
#   python work/b16/build_lang.py
# One phrase a line, in the order of "python work/b16/base.py 999 0"; @n marks line n; | is a line break.
import re,json
from pathlib import Path
from base import *
I=items();P=re.compile(r'%[.\d]*[dfs]')
TILE={'ru':'Само-\nпроверка','de':'Selbst-\ntest'} # Self Check on its narrow tile
def plain(s,code):
 # two line tile wording on one line
 s=re.sub(r'-\n(?=[^\W\d_])',lambda m:'' if s[m.end()].islower() else '-',s)
 return s.replace('\n','' if code[:2]=='zh' else ' ')
for f in sorted(Path('work/b16/lang').glob('*.txt')):
 code=f.stem;raw=f.read_text(encoding='utf8').splitlines();assert len(raw)==len(I),(code,len(raw))
 T={}
 for n,(k,l) in enumerate(zip(I,raw),1):
  m=re.match(r'@(\d+) ',l)
  if m:assert int(m[1])==n,(code,n);l=l[m.end():]
  if code=='bn':l=l.translate({0x9e6+i:48+i for i in range(10)})
  l=l.strip('\r').replace('|','\n');assert l.strip(),(code,n)
  src=k[1:] if k[0]=='=' else k
  if k[0] not in '@?':assert P.findall(src)==P.findall(l),(code,n,l)
  if code in('ar','ur'): # keep number pairs in their order inside right-to-left text
   l=re.sub(r'%[.\d]*[df]\s*[/:]\s*(%\d*d|\d+)',lambda m:'\u2066'+m[0]+'\u2069',l)
  T[k]=l
 mn,sc=T['min'],T['sec'];sp='' if code[:2]=='zh' or code=='ko' else ' '
 t=lambda m,s,e=1:('%d%s%s '%(m,sp,mn) if m else '')+'%d%s%s'%(s,sp,sc)+(' ± 5%s%s'%(sp,sc) if e else '')
 O={}
 for k in S:
  if k in T:O[k]=T[k]
  elif k in SAME:O[k]=k
  elif k in ALIAS:a=ALIAS[k];O[k]=('①' if k[0]=='①' else '')+(plain(T[a],code) if a[0]=='@' else T[a])
  elif k.startswith('SELF CHECK'):O[k]=T['Self Check']+'   /   '+T['French Fries']
  else:
   for tp,xs in TEMPLATES:
    for x in xs:
     if tp%x==k:O[k]=T[tp]%x
  assert k in O,k
 for k in W:
  if k in EN:v=T['@'+k]
  elif k in WALIAS:a=WALIAS[k];v=plain(T[a],code) if a[0]=='@' else T[a]
  else:v={'255':t(2,55),'245':t(2,45),'335':t(3,35),'200':'2%s%s'%(sp,mn),'230':t(2,30,0),'50':'50–55%s%s'%(sp,sc),'85':'85–90%s%s'%(sp,sc),'3550':'35–50%s%s'%(sp,sc),'82':t(0,82,0),'38':t(0,38,0),'80':t(0,80,0),
   'target':T['Target time: %02d:%02d']%(1,30),'locations':T['6 locations / %d clean']%0,'led_ten':'REG/MAC'}[k]
  O['@'+k]=v
 if code in TILE:O['@check']=TILE[code]
 for k in list(S):O['@S:'+k]=O[k]
 used={e['word'] for es in json.load(open('outputs/source/blank/art.dat',encoding='utf8')).values() for e in es}
 for k in list(O):
  if k.startswith('@S:') and k[1:] not in used:del O[k]
 assert all('@'+u in O for u in used)
 Q=[]
 same={'Potato Freezer':'Potato Freezer','Fresh and piping hot':'@hot','Salted just right':'@salted','In full bags':'@bag'}
 def ans(a):
  if a in same:return T[same[a]]
  if '='+a in T:return T['='+a]
  if '°' in a:return a
  if m:=re.fullmatch(r"Into (\d)'s",a):return T["=Into %s's"]%m[1]
  if m:=re.fullmatch(r'More than (\d+)s',a):return T['=More than %s s']%m[1]
  m=re.fullmatch(r'(\d)m (?:(\d+)s )?± 5s',a)
  return t(int(m[1]),int(m[2])) if m[2] else '%s%s%s ± 5%s%s'%(m[1],sp,mn,sp,sc)
 for i,q in enumerate(QUIZ):Q.append([T['?%d'%i]]+[ans(a) for a in q[1:]])
 d=Path('outputs/source')/code;d.mkdir(exist_ok=True)
 for n,v in(('strings',O),('quiz',Q)):(d/(n+'.dat')).write_text(json.dumps(v,ensure_ascii=False,indent=1),encoding='utf8')
 print(code,len(O),len(Q))
