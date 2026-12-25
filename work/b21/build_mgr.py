# Adds the wording of MGR Mode to strings.dat of 17 languages. Safe to rerun; run it after work/b20/build_soc.py:  python work/b21/build_mgr.py
# words.txt: one line per language, in the order of KEYS; / is a new line except in the entries of WHOLE.
import json,re,sys
from pathlib import Path
O=Path('outputs/source');H=Path('work/b21')
KEYS=json.loads((H/'keys.json').read_text(encoding='utf8'));WHOLE=[KEYS.index('%d/10 crews')]
def write(l,w,K=KEYS,whole=WHOLE):
 f=O/l/'strings.dat';S=json.loads(f.read_text(encoding='utf8'));assert len(w)==len(K),(l,len(w),len(K))
 S.update({k:x if n in whole else x.replace('/','\n') for n,(k,x) in enumerate(zip(K,w))})
 f.write_bytes(json.dumps(S,ensure_ascii=False,indent=1).replace('\n','\r\n').encode('utf8'))
if __name__=='__main__':
 for x in (H/'words.txt').read_text(encoding='utf8').splitlines():
  l,*w=x.split('|');write(l,w)
