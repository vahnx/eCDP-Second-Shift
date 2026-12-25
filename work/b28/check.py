# Checks the Challenge and the film titles of every language against the English:  python work/b28/check.py
import json,re,sys
from pathlib import Path
sys.stdout.reconfigure(encoding="utf-8")
O=Path('outputs/source');r=lambda l,n:json.loads((O/l/n).read_text(encoding='utf8'))
E=r('en','quiz.dat');F=sorted({p['f'] for c in r('en','soc.dat') for i in c['items'] for p in i['pages'] if 'f' in p})
script={'zh':'[\u4e00-\u9fff]','zh-TW':'[\u4e00-\u9fff]','ja':'[\u3040-\u9fff]','ko':'[\uac00-\ud7a3]','hi':'[\u0900-\u097f]','bn':'[\u0980-\u09ff]','ar':'[\u0600-\u06ff]','ur':'[\u0600-\u06ff]','ru':'[\u0400-\u04ff]'}
num=lambda s:sorted(re.findall(r'\d+',re.sub(r'(?<=\d)[.,\u202f\u00a0 ](?=\d\d)','',s)))
flat=lambda s:' '.join(s.split());same={};odd=0
for l in sorted(p.parent.name for p in O.glob('*/quiz.dat') if p.parent.name!='en'):
 Q=r(l,'quiz.dat');assert [len(c) for c in Q]==[50,50];seen={}
 for c in(0,1):
  for k in range(50):
   a,b=E[c][k],Q[c][k];n=c*50+k
   assert len(b)==5 and a[1]==b[1] and all(x and x==x.strip() and '\n' not in x for x in b[:1]+b[2:]),(l,n)
   if len({x.casefold() for x in b[2:]})<3:print(l,n,'SAME ANSWERS',b)
   if b[0] in seen:print(l,n,'QUESTION TWICE',b[0])
   seen[b[0]]=1
   if flat(a[0]).casefold()==b[0].casefold():print(l,n,'ENGLISH QUESTION',b[0])
   if l in script and not re.search(script[l],b[0]):print(l,n,'OTHER LETTERS',b[0])
   for x,y in zip(a[2:],b[2:]):
    if x.casefold()==y.casefold() and re.search('[A-Za-z]{3}',x):same.setdefault(x,[]).append(l)
    if re.search(r'\d',x) and num(x)!=num(y):print(l,n,'NUMBERS',x,'->',y);odd+=1
 S=r(l,'soc.dat')
 for f in F:
  t=S.get(f);assert t and t!=f and t.count('\n')==f.count('\n'),(l,f,t)
  for x,y in zip(f.split('\n'),t.split('\n')):
   if x==y and x!='～':print(l,'ENGLISH TITLE',x)
print(len(F),'titles')
for x,l in same.items():print('same answer:',x,'=',' '.join(l))
