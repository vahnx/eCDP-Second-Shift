import gzip,struct,sys
for w in ('fc','dt'):
 s=gzip.open('work/b3/%s_ask.state.gz'%w).read();u=lambda a,f='<I':struct.unpack_from(f,s,0x30+a-0x02000000)[0]
 p=u(0x2239c4c);print(w,hex(p))
 if 0x2000000<p<0x2400000:print([hex(u(p+i)) for i in range(0,0x60,4)])
 print([u(0x223f9bc+i,'<i') for i in range(0,0x40,4)],[s[0x30+0x23f9bc+i] for i in range(32)])
