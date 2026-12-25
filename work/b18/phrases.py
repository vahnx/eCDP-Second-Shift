# The question texts of the supplied game, and the numbered list of what has to be put into words once per language.
import sys,re,json,unicodedata;sys.path[:0]=['work/b17','work/b18']
from rom import rom;from dump import table
TP=[(r'At least (.+)','At least %s'),(r'Within (.+)','Within %s'),(r'Less than (.+)','Less than %s'),(r'Under (.+)','Under %s'),(r'Up to (\d+)','Up to %s'),(r'Every (\d+[mh])','Every %s'),
 (r'(\d+) Hashbrowns','%s Hashbrowns'),(r'(\d+) patties','%s patties'),(r'(\d+) pieces','%s pieces'),(r'(\d+) portions','%s portions'),(r'Step (\d)','Step %s')]
NUM=r'-?\d+(?:[°/]\w+)*(?:/-?\d+°F)?'
def flat(s):return ' '.join(unicodedata.normalize('NFKC',s).split())
def plain(s):return not re.search(r'[A-Za-z]{2}',re.sub(r'\bto\b|cm|in\b','',s))
def rows():
 r=rom();o=[]
 for i in range(12):
  t=table(r.read('sec/sec_dp%02d.bin'%i));o.append([t[q:q+5] for q in range(0,50,5)])
 return o
def split(s):
 # template and its number, or None
 for p,t in TP:
  m=re.fullmatch(p,s)
  if m and plain(m[1]):return t,m[1]
def items():
 R=rows();Q=[flat(q[0]) for c in R[1:] for q in c];A=[]
 known={flat(a) for q in R[0] for a in q[1:]}
 for c in R[1:]:
  for q in c:
   for a in map(flat,q[1:]):
    if a in known or a in A or plain(a) or split(a) or re.fullmatch(r'More than \d+s',a):continue
    A.append(a)
 return Q,A,[t for _,t in TP]
if __name__=='__main__':
 sys.stdout.reconfigure(encoding='utf-8');Q,A,T=items();n=0
 for l in (Q,A,T):
  for s in l:n+=1;print(n,s)
