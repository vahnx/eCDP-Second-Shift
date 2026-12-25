# Lists the Self Check words of the supplied game
import sys,struct;sys.path.insert(0,'work/b17')
from rom import rom
def table(d):
 n=struct.unpack_from('<H',d)[0];return [d[o:d.index(b'\0',o)].decode('cp932') for o in struct.unpack_from('<%dH'%n,d,2)]
if __name__=='__main__':
 sys.stdout.reconfigure(encoding='utf-8');r=rom()
 for i in range(12):
  t=table(r.read('sec/sec_dp%02d.bin'%i));print('##',i,len(t))
  for q in range(0,len(t),5):print(q//5,' | '.join(x.replace('\n','\\') for x in t[q:q+5]))
 print(table(r.read('sec/sec_tp.bin')),table(r.read('sec/sec_cp.bin')))
