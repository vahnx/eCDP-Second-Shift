import json,sys;sys.path[:0]=['work/b18']
from phrases import *
U={k.lower():v for k,v in json.load(open('C:/Users/fishf/Documents/Codex/2026-12-24/stackshift-localization/outputs/StackShift/translations.json',encoding='utf8'))['ui'].items()}
def get(s,l):return U[' '.join(s.split()).lower()][('fr','ja').index(l)]
if __name__=='__main__':
 sys.stdout.reconfigure(encoding='utf-8')
 for l in('fr','ja'):
  for c,qs in enumerate(rows()):
   for q in qs:
    v=[get(s,l) for s in q]
    if len(set(v))<5:print('SAME ANSWERS',l,c,v)
    print(c,'|'.join(v))
