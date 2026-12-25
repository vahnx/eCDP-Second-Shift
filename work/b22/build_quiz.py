# Adds the wording of the Challenge to strings.dat of 17 languages, and quiz.dat for the languages with translated questions
# (work/b22/lang/<code>.txt: question|right|wrong|wrong, 100 lines). Safe to rerun, after build_mgr.py:  python work/b22/build_quiz.py
import sys,json,re
from pathlib import Path
sys.path[:0]=['work/b21']
import build_mgr as m
C=json.loads(Path('work/b22/comments.json').read_text());O=Path('outputs/source')
K=["Challenge the McDonald's","Please choose a quiz course.","Take a 10-Question Quiz!","Beginner\nCourse","Advance\nCourse","Start","Retry","McDonald's Trivia\nAim for 100 points!","Food Safety Quiz\nHow many can you get right?"]+C
for x in Path('work/b22/words.txt').read_text(encoding='utf8').splitlines():
 l,*w=x.split('|')
 old=json.loads((O/l/'strings.dat').read_text(encoding='utf8'))
 for k,v in zip(K,w):
  if k in old and old[k]!=v.replace('/','\n') and '-f' not in sys.argv:print(l,'changes',repr(k),old[k],'->',v)
 m.write(l,w,K,())
E=json.loads((O/'en/quiz.dat').read_text(encoding='utf8'))
for f in sorted(Path('work/b22/lang').glob('*.txt')):
 r=[x.split('|') for x in f.read_text(encoding='utf8').splitlines() if x.strip()];assert len(r)==100 and all(len(q)==4 for q in r),(f.name,len(r),[n for n,q in enumerate(r) if len(q)!=4])
 d=[[[r[c*50+k][0],E[c][k][1]]+r[c*50+k][1:] for k in range(50)] for c in(0,1)]
 (O/f.stem/'quiz.dat').write_bytes(json.dumps(d,ensure_ascii=False,indent=0).encode('utf8'));print(f.stem)
