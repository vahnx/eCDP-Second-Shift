# Turns work/b26/text/<fr|ja|es|pt|it>*.txt into work/b20/text/<code>.txt for build_soc.py.  python work/b26/build_pages.py
# A line is "number text": | begins a new ■ point, a leading - leaves the ■ out, \ is a plain new line, =n takes the text of n.
# The headline of a page comes from titles.txt (English|French|Japanese|Spanish|Portuguese|Italian).
import re,sys
from pathlib import Path
sys.path[:0]=['work/b20'];sys.stdout.reconfigure(encoding='utf-8')
import build_soc as b
H=Path('work/b26/text');L=b.texts();Path('work/b20/text').mkdir(exist_ok=True)
T=[x.split('|') for x in (H/'titles.txt').read_text(encoding='utf8').splitlines()]
want={int(x[1:].split(' ')[0]) for x in Path('work/b23/todo.txt').read_text(encoding='utf8').splitlines()}
FILMS={33,40,56,87,91,285,293,306,315,371,372,384,567,596,608,628,658,669,730,737}
for n,l in ((1,'fr'),(2,'ja'),(3,'es'),(4,'pt'),(5,'it')):
 title={x[0]:x[n] for x in T};R={}
 for f in sorted(H.glob(l+'*.txt')):
  for x in f.read_text(encoding='utf8').splitlines():
   k,v=x.split(' ',1);assert int(k) not in R,k;R[int(k)]=v
 out=[];bad=[]
 for k in sorted(R):
  v=R[k]
  if v[0]=='=':v=R[int(v[1:])]
  assert v[0]!='=',k
  v=('' if v[0]=='-' else '■')+v.lstrip('-').replace('|','\n■').replace('\\','\n')
  h=L[k].split('\n')[0]
  if h[0]!='■' and not re.match(r'\d\.',h):
   if h not in title:bad.append(h);continue
   v=title[h]+'\n'+v
  # a unit stays on the line of its number (not in fr and ja, whose pages were checked without it)
  if n>2:v=re.sub(r'(?<=\d) (?=(?:s|g|h|min|cm|ml|oz)\b)','\u00a0',v)
  # the numbers of the English text have to be there too (seconds, pieces, grams)
  out.append('#%d %s'%(k,v))
 print(l,len(out),'missing',sorted(want-FILMS-set(R))[:30],'no title',bad)
 if out:(Path('work/b20/text')/(l+'.txt')).write_text('\n'.join(out),encoding='utf8',newline='\n')
