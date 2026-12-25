# The SOC Guide of the supplied game as one structure: [category][item] = {title, sub, pages:[{text, flags, advice, film}]}
import sys;sys.path[:0]=['work/b17','work/b18']
from rom import rom;from dump import table
def guide(r=None):
 r=r or rom();cats=table(r.read('soc/soc_cp.bin'));o=[]
 for c,name in enumerate(cats):
  fp=r.read('soc/soc_fp%02d.bin'%c);n=fp[0];tp=table(r.read('soc/soc_tp%02d.bin'%c));items=[]
  for i in range(n):
   tx=table(r.read('soc/soc_dp%02d.%03d'%(c,i)));pages=[]
   for p in range(fp[1+i]):
    b=fp[0x10+i*0x20+p//2];b=b>>4 if p%2 else b&15;k='%02d%02d%02d'%(c,i,p)
    pages.append(dict(id=k,text=tx[p] if p<len(tx) else '',flags=b,advice=table(r.read('soc/soc_ap%s.bin'%k)) if b&4 else [],film=table(r.read('soc/soc_mt%s.bin'%k))[0] if b&2 else ''))
   items.append(dict(title=tp[i],sub=tp[n+i],texts=len(tx),pages=pages))
  o.append(dict(name=name,items=items))
 return o
if __name__=='__main__':
 sys.stdout.reconfigure(encoding='utf-8')
 G=guide()
 for c,k in enumerate(G):
  print('##',c,k['name'])
  for i,t in enumerate(k['items']):
   print(' #',i,repr(t['title']),repr(t['sub']),t['texts'],len(t['pages']))
   for p in t['pages']:
    print('  ',p['id'],p['flags'],repr(p['text']),p['advice'] or '',p['film'])
