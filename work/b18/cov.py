import sys,json;sys.path[:0]=['work/b17','work/b18']
from rom import rom;from dump import table
sys.stdout.reconfigure(encoding='utf-8')
u={k.lower():v for k,v in json.load(open('C:/Users/fishf/Documents/Codex/2026-12-24/stackshift-localization/outputs/StackShift/translations.json',encoding='utf8'))['ui'].items()}
r=rom();miss=[];seen={}
for i in range(12):
 for s in table(r.read('sec/sec_dp%02d.bin'%i)):
  k=' '.join(s.split()).lower();seen[k]=s
  if k not in u:miss.append(s)
print(len(seen),'unique',len(set(miss)),'missing');print(list(set(miss))[:30])
