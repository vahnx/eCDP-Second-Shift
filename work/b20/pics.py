# Contact sheet of all SOC page pictures
import sys;sys.path[:0]=['work/b20','work/b17'];sys.stdout.reconfigure(encoding='utf-8')
from guide import guide
from rom import rom;import nds
from PIL import Image
r=rom();G=guide(r);C=nds.Cells(r.read('data/soc_03_001.NCER'));A=nds.anims(r.read('data/soc_03_001.NANR'))
ps=[p for c in G for i in c['items'] for p in i['pages'] if p['flags']&1];o=Image.new('RGB',(20*98,15*98),'red');u={};miss=[]
for k,p in enumerate(ps):
 n='soc/soc_gp%s.'%p['id']
 if n+'NCGR' not in r.files:miss.append(p['id']);continue
 im,at=nds.cell(C,A[0][0][0],nds.Tiles(r.read(n+'NCGR')),nds.palette(r.read(n+'NCLR')));u.setdefault(im.tobytes(),[]).append(p['id']);o.paste(im,(k%20*98,k//20*98),im)
o.crop((0,0,1960,784)).save('work/b20/pics1.png');o.crop((0,784,1960,1470)).save('work/b20/pics2.png');print(len(ps),len(u),miss,im.size,at)
for c in G:
 for i in c['items']:
  for p in i['pages']:
   L=p['text'].split('\n')
   if len(L)>6 or L[0].startswith('■') or any(len(a.split('\n'))>6 for a in p['advice']):print(p['id'],repr(p['text']),[len(a.split('\n')) for a in p['advice']])
print(sum(len(k['pages'])>99 for c in G for k in c['items']),max(len(p['advice']) for c in G for i in c['items'] for p in i['pages']))
ch={x for c in G for i in c['items'] for p in i['pages'] for s in[p['text'],p['film'],i['title']]+p['advice'] for x in s};print(''.join(sorted(x for x in ch if ord(x)>126)))
for c in G:
 for i in c['items']:
  for p in i['pages']:
   if p['film']:print(p['id'],repr(p['film']))
