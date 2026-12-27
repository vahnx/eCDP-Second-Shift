# Turns work/b26/text/<code>*.txt into work/b20/text/<code>.txt for build_soc.py.  python work/b26/build_pages.py [code ...]
# A line is "number text": | begins a new ■ point, a leading - leaves the ■ out, \ is a plain new line, =n takes the text of n.
# same.txt holds the =n lines that all languages of build 33 share.
# The headline of a page comes from titles.txt (English|French|Japanese|Spanish|Portuguese|Italian). The twelve languages of
# build 33 have theirs in titles/<code>.txt instead: one line for each different headline, in the order of heads() below.
# ar and ur are written without direction signs: rtl() puts them around numbers and Latin words.
import re,sys
from pathlib import Path
sys.path[:0]=['work/b20'];sys.stdout.reconfigure(encoding='utf-8')
import build_soc as b
H=Path('work/b26/text');L=b.texts();Path('work/b20/text').mkdir(exist_ok=True)
T=[x.split('|') for x in (H/'titles.txt').read_text(encoding='utf8').splitlines()]
want={int(x[1:].split(' ')[0]) for x in Path('work/b23/todo.txt').read_text(encoding='utf8').splitlines()}
FILMS={33,40,56,87,91,285,293,306,315,371,372,384,567,596,608,628,658,669,730,737}
OLD=['fr','ja','es','pt','it'];NEW=['de','pl','id','tr','ru','ko','zh','zh-TW','hi','bn','ar','ur']
END=re.compile(r'(:?) ?([①-⑦])$')
def heads():
 # different headlines, English spellings of the same one together, numbered ones once; "Within 90s" and the like are one, too
 o={}
 for x in T:
  if re.match(r'Within|12-16s',x[0]):k='W'
  else:k=tuple(re.sub(r' ?:? ?[①-⑦]$','',y) for y in (x[1],x[3]))
  o.setdefault(k,[]).append(x[0])
 return list(o.values())
def titles(l):
 v=(H/'titles'/(l+'.txt')).read_text(encoding='utf8').splitlines();g=heads();assert len(v)==len(g),(l,len(v),len(g));d={}
 for names,w in zip(g,v):
  for e in names:
   if names[0].startswith('Within'):
    t,m,s=w.split('/');n=e.replace('Within ','');n=re.sub(r'm(?= )',m,n);n=re.sub(r's$',s,n)
    d[e]=n if n[0]!='W' and 'Within' not in e else t.replace('%',n)
   else:
    q=END.search(e);d[e]=w+(q[1]+' '+q[2] if q else '')
 return d
def rtl(v):
 # each run of Latin letters and numbers is one block that reads from left to right
 o=[]
 for x in v.split('\n'):
  y=re.sub(r"[+\-]?[A-Za-z0-9](?:[A-Za-z0-9.:,'/°&×-]|[ \u00a0](?=[A-Za-z0-9±-])|± ?(?=\d))*(?<![.,:/ -])[%°]?",lambda m:'\u2066'+m[0]+'\u2069',x)
  c=re.search(r'[^\s■●・①-⑳]',y)
  if c and not re.match(r'[\u0600-\u06ff]',c[0]):y=y[:c.start()]+'\u200f'+y[c.start():]
  o.append(y)
 return '\n'.join(o)
def read(f,R):
 for x in f.read_text(encoding='utf8').splitlines():
  if not x:continue
  k,v=x.split(' ',1);assert int(k) not in R,(f.name,k);R[int(k)]=v.strip()
if __name__=='__main__':
 for l in sys.argv[1:] or OLD+NEW:
  R={}
  if l in OLD:title={x[0]:x[1+OLD.index(l)] for x in T};S=sorted(H.glob(l+'[0-9].txt'))
  else:
   if not (H/'titles'/(l+'.txt')).exists():print(l,'not written yet');continue
   title=titles(l);S=[H/'same.txt']+sorted(H.glob(l+'[0-9].txt'))
  for f in S:read(f,R)
  out=[];bad=[];num=[]
  for k in sorted(R):
   v=R[k]
   while v[0]=='=':v=R[int(v[1:])]
   v=('' if v[0]=='-' else '■')+v.lstrip('-').replace('|','\n■').replace('\\','\n')
   h=L[k].split('\n')[0]
   if h[0]!='■' and not re.match(r'\d\.',h):
    if h not in title:bad.append(h);continue
    v=title[h]+'\n'+v
   # a unit stays on the line of its number (not in fr and ja, whose pages were checked without it)
   if l not in('fr','ja'):v=re.sub(r'(?<=\d) (?=(?:s|g|h|min|cm|ml|oz|Sek|Std|dk|sn|sa|с|г|ч|мин|см|мл|m|dtk|mnt|jam|godz|gr|unc|मिनट|सेकंड|ग्राम|মিনিট|সেকেন্ড|গ্রাম|ث|د|غ|منٹ|سم|مل|س|سیکنڈ|گرام|мл)\b)','\u00a0',v)
   if l in('ar','ur'):v=rtl(v)
   # the numbers of the English text have to be there too (temperatures, seconds, pieces, grams): the ones that are not are listed
   if l in NEW:
    e=set(re.findall(r'\d+',re.sub(r'/ ?-?\d+°F(?: ?± ?\d+°F)?|/ ?-?[\d.]+(?:-[\d.]+)?(?:oz|in)\b|-?\d+°F-\d+°F|1/1?[04]th|/39-140°F|/34-39°F','',L[k])))
    n=set(re.findall(r'\d+',v.translate({0x9e6+i:str(i) for i in range(10)})))
    if e-n:num.append('%d:%s'%(k,','.join(sorted(e-n))))
   out.append('#%d %s'%(k,v))
  print(l,len(out),'missing',sorted(want-FILMS-set(R))[:30],'no title',bad)
  if num:print('  numbers to look at',' '.join(num))
  if out:(Path('work/b20/text')/(l+'.txt')).write_text('\n'.join(out),encoding='utf8',newline='\n')
