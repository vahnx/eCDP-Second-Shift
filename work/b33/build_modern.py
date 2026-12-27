# Wording of the nine activities of Build 30 (McRib to Apple Pies) for every language but English.
# Run last of the word scripts, after work/b29/pizza/words.py:  python work/b33/build_modern.py
# modern/<code>.txt holds one phrase a line in the order of keys.json, with a ## line before each activity.
# ^ stands for the sign that starts right-to-left text, { } for the signs around a number in it.
# Written by Claude, not checked by native readers.
import json,re,sys
from pathlib import Path
sys.stdout.reconfigure(encoding='utf-8')
H=Path('work/b33');K=json.loads((H/'keys.json').read_text(encoding='utf8'))
COUNT=[('mcrib',41),('hotcakes',43),('happy',37),('rush',51),('nuggets',38),('drinks',78),('donuts',47),('wraps',41),('pies',71)]
# older words that are too long for the order list of Drive-Thru Rush
SHORT={'it':{'Red Pepper':'Piccante'}}
SPEC=lambda s:re.findall(r'%[ds]',s)
WORDS={'2':'two','1':'one','3':'three','6':'six'}
def nums(s):return sorted(re.findall(r'\d+',s))
def read(l):
 part={};name=None
 for x in (H/'modern'/(l+'.txt')).read_text(encoding='utf8').splitlines():
  if x.startswith('## '):name=x[3:];part[name]=[];continue
  assert x==x.strip() and x,(l,name,repr(x));part[name].append(x)
 assert [(k,len(v)) for k,v in part.items()]==COUNT,(l,[(k,len(v)) for k,v in part.items()])
 v=[x for p in part.values() for x in p]
 for k,w in zip(K,v):
  assert SPEC(k)==SPEC(w),(l,k,w)
  if nums(k)!=nums(w):print(l,'NUMBERS',k,'->',w)
  assert w.count('{')==w.count('}'),(l,w)
 return [w.replace('^','\u200f').replace('{','\u2066').replace('}','\u2069') for w in v]
if __name__=='__main__':
 assert sum(n for k,n in COUNT)==len(K);done=[]
 for f in sorted((H/'modern').glob('*.txt')):
  l=f.stem;v=read(l);p=Path('outputs/source')/l/'strings.dat';s=json.loads(p.read_text(encoding='utf8'));s.update(zip(K,v));s.update(SHORT.get(l,{}))
  with open(p,'w',encoding='utf8',newline='\r\n') as o:o.write(json.dumps(s,ensure_ascii=False,indent=1))
  done.append(l)
 print(len(done),'languages',len(K),'phrases:',' '.join(done))
