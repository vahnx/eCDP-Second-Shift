# Reads the service scripts and dialogue from a local checkpoint. dump.py fc|dt
import gzip,struct,sys,re
w=sys.argv[1];s=gzip.open('work/b3/%s_k5pre.state.gz'%w).read()
bg={'fc':0x0224ef8c,'dt':0x0224dc68}[w]
hits=[m.start() for m in re.finditer(rb'dscpd/',s)]
print(len(s),len(hits),[hex(h) for h in hits[:6]],s[hits[0]-8:hits[0]+40])
base=0x30
u=lambda a:struct.unpack_from('<I',s,base+a-0x02000000)[0]
def st(a):
 o=base+a-0x02000000;return s[o:s.index(b'\0',o)] if 0<a-0x02000000<0x400000 else b''
def txt(b):
 try:return b.decode('cp932')
 except Exception:return repr(b)
T,L=((0x020bf9b8,[0x118,0x18,0x20,0x18,0x20,0x18,0x68]) if w=='fc' else (0x020bf9a4,[200,0x28,0x28,0x18,200]))
for i,n in enumerate(L):
 p=u(T+i*4);print('--- script',i,hex(p))
 for k in range(n//8):
  a=p+k*8-0x02000000+base;op,b,h,q=struct.unpack_from('<BBHI',s,a);print(k,'op',op,b,h,repr(txt(st(q))) if op in(0,9) else '')
for a in ([0x0224f204,0x0224f16c,0x0224f428,0x0224f438] if w=='fc' else [0x0224de4c,0x0224e284,0x0224e294]+[u(x+8) for x in(0x0224df74,0x0224e060,0x0224e15c)]):print(hex(a),repr(txt(st(a))))
