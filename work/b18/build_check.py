# Writes check.dat (the 120 questions, right answer first) for all 18 languages and adds the wording of Build 18 to
# every strings.dat. Safe to rerun; run it after work/b17/words.py:  python work/b18/build_check.py
# en is the text of the supplied game, fr and ja come from the localization project, the other 15 from work/b18/lang.
import sys,json,re;sys.path[:0]=['work/b18']
from pathlib import Path
from phrases import *
import frja
OUT=Path('outputs/source');R=rows();Q,A,T=items()
UI=['Select a category to test','Test your knowledge with\na 10-question quiz.','Challenge the 10-Question Test!',"Let's study more and then try again!",'Q%d','Time']
FIX={'temperautre':'temperature'} # slips of the English text
FRJA={'fr':["Choisissez une catégorie","Testez vos connaissances\nen 10 questions.","Relevez le test de 10 questions !","Révisez encore et réessayez !","Q%d","Temps"],
 'ja':["テストする項目を選択してください","10問のテストで\n学んだことを確認しよう","10問のテストに挑戦！","eCDPを見直して再チャレンジしよう！","第%d問","タイム"]}
OLD=json.loads(Path('work/b18/quiz_old.json').read_text(encoding='utf8'))
def save(c,n,v):
 p=OUT/c/n;raw=json.dumps(v,ensure_ascii=False,indent=1)
 p.write_bytes((raw.replace('\n','\r\n') if n=='strings.dat' else raw).encode('utf8'))
def strings(c,ui):
 s=json.loads((OUT/c/'strings.dat').read_text(encoding='utf8'));s.update(zip(UI,ui));s['Assembly (Breakfast)']=s['Assembly (BF)'];save(c,'strings.dat',s)
def fixed(s):
 for a,b in FIX.items():s=s.replace(a,b)
 return s
def check(c,D):
 for i,k in enumerate(D):
  assert len(k)==10
  for j,q in enumerate(k):
   assert len(q)==5 and all(x.strip() for x in q),(c,i,j)
   if len(set(q[1:]))<4:print('SAME ANSWERS',c,i,j,q)
 save(c,'check.dat',D)
check('en',[[[fixed(s.rstrip()) for s in q] for q in k] for k in R])
for c in('fr','ja'):
 check(c,[[[re.sub(r' to ',' à ',frja.get(s,c)) if c=='fr' else frja.get(s,c) for s in q] for q in k] for k in R]);strings(c,FRJA[c])
SIZE=[10]*11+[20]*9+[22,len(T),7]
for f in sorted(Path('work/b18/lang').glob('*.txt')):
 c=f.stem;L=[l.split('|') for l in f.read_text(encoding='utf8').splitlines()]
 bad=[(n+1,len(l),k) for n,(l,k) in enumerate(zip(L,SIZE)) if len(l)!=k]
 if bad or len(L)!=len(SIZE):print('COUNT',c,len(L),bad);continue
 F=[x for l in L for x in l];q=F[:110];a=dict(zip(A,F[110:110+len(A)]));t=dict(zip(T,L[-2]));ui=[x.replace('/','\n') for x in L[-1]]
 S=json.loads((OUT/c/'strings.dat').read_text(encoding='utf8'));unit={'m':S['min'],'s':S['sec'],'h':ui.pop()};sp='' if c[:2]=='zh' or c=='ko' else ' '
 cold={flat(e):l for k,o in zip(R[0],OLD[c]) for e,l in zip(k[1:],o[1:])}
 iso=lambda s:'\u2066'+s+'\u2069' if c in('ar','ur') and re.search(r'\d',s) else s
 def num(s):
  s=re.sub(r'(\d)([msh])\b',lambda m:m[1]+sp+unit[m[2]],s)
  return iso(re.sub(r' to ',' – ',s))
 def ans(s):
  s=flat(s)
  if s in a:return a[s]
  if s in cold:return cold[s]
  k=split(s)
  return t[k[0]]%num(k[1]) if k else num(s)
 check(c,[OLD[c]]+[[[q[i*10+j]]+[ans(s) for s in R[i+1][j][1:]] for j in range(10)] for i in range(11)]);strings(c,ui)
print('done')
