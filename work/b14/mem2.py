import gzip,struct
R={}
for w in ('fc','dt'):
 s=gzip.open('work/b3/%s_a0.state.gz'%w).read()[0x30:0x30+0x400000]
 v=struct.unpack('<%di'%(len(s)//4),s);r={}
 for i in range(len(v)-4):
  a=v[i:i+4]
  if a[0]==0 and all(0<=x<=10 for x in a[1:]) and len(set(a[1:]))==3 and 0 in a[1:] and max(a)>0:r[hex(i*4+0x2000000)]=a
 R[w]=r;print(w,len(r),list(r.items())[:12])
print([(k,R['fc'][k],R['dt'][k]) for k in R['fc'] if k in R['dt']][:20])
